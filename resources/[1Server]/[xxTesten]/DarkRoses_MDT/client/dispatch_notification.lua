-- Dispatch Notification System (für Streifen)
-- Zeigt Benachrichtigungen für zugewiesene Einsätze an

local currentNotification = nil
local notificationActive = false

-- Empfange Benachrichtigung vom Server
RegisterNetEvent('dispatch:receiveNotification')
AddEventHandler('dispatch:receiveNotification', function(data)
    print('[Dispatch] Received notification:', json.encode(data))
    
    currentNotification = data
    notificationActive = true
    
    -- Zeige Notification UI
    showDispatchNotification(data)
end)

function showDispatchNotification(data)
    -- Sound abspielen
    PlaySoundFrontend(-1, "Security_Pick_Up", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
    
    -- Benachrichtigung anzeigen
    SendNUIMessage({
        type = 'dispatch:showNotification',
        data = data
    })
    
    -- Keybinds aktivieren
    Citizen.CreateThread(function()
        while notificationActive and currentNotification do
            Citizen.Wait(0)
            
            -- E drücken = Annehmen
            if IsControlJustPressed(0, 38) then -- E Key
                acceptDispatchCall()
                break
            end
            
            -- X drücken = Ablehnen
            if IsControlJustPressed(0, 73) then -- X Key
                rejectDispatchCall()
                break
            end
            
            -- Disable controls while notification is active
            DisableControlAction(0, 38, true) -- E
            DisableControlAction(0, 73, true) -- X
        end
    end)
end

function acceptDispatchCall()
    if not currentNotification then return end
    
    print('[Dispatch] Accepting call:', currentNotification.callId)
    
    -- Sende Bestätigung an Server
    TriggerServerEvent('dispatch:acceptCall', {
        callId = currentNotification.callId,
        unitId = currentNotification.unitId
    })
    
    -- Benachrichtigung schließen
    closeNotification()
    
    -- Sound abspielen
    PlaySoundFrontend(-1, "OK", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
    
    -- Notify player
    TriggerEvent('chat:addMessage', {
        color = { 0, 255, 0 },
        multiline = true,
        args = { 
            "[Leitstelle]", 
            string.format("✅ Einsatz angenommen: %s | Standort: %s", 
                currentNotification.title, 
                currentNotification.location)
        }
    })
end

function rejectDispatchCall()
    if not currentNotification then return end
    
    print('[Dispatch] Rejecting call:', currentNotification.callId)
    
    -- Sende Ablauf an Server
    TriggerServerEvent('dispatch:rejectCall', {
        callId = currentNotification.callId,
        unitId = currentNotification.unitId
    })
    
    -- Benachrichtigung schließen
    closeNotification()
    
    -- Sound abspielen
    PlaySoundFrontend(-1, "ERROR", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
    
    -- Notify player
    TriggerEvent('chat:addMessage', {
        color = { 255, 0, 0 },
        multiline = true,
        args = { 
            "[Leitstelle]", 
            string.format("❌ Einsatz abgelehnt: %s", currentNotification.title)
        }
    })
end

function closeNotification()
    notificationActive = false
    currentNotification = nil
    
    SendNUIMessage({
        type = 'dispatch:hideNotification'
    })
end

-- Verhindere Auto-Schließung nach timeouts
RegisterNetEvent('dispatch:callAccepted')
AddEventHandler('dispatch:callAccepted', function(data)
    if data.success then
        TriggerEvent('chat:addMessage', {
            color = { 0, 255, 0 },
            args = { "[Leitstelle]", "Einsatz bestätigt!" }
        })
    end
end)

RegisterNetEvent('dispatch:callRejected')
AddEventHandler('dispatch:callRejected', function(data)
    if data.success then
        TriggerEvent('chat:addMessage', {
            color = { 255, 165, 0 },
            args = { "[Leitstelle]", "Einsatz abgelehnt" }
        })
    end
end)

print('[Dispatch Notification] Client script loaded')

