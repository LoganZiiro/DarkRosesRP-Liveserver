-- apps/phone/client.lua - MODULARE VERSION

-- ESX initialisieren
local ESX = nil
local currentCall = nil
local callActive = false

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

-- Anrufliste abrufen
RegisterNUICallback('getCallHistory', function(data, cb)
    ESX.TriggerServerCallback('phone:getCallHistory', function(calls)
        cb({calls = calls})
    end)
end)

-- Anruf starten - MIT MODULARER ANIMATION
RegisterNUICallback('startCall', function(data, cb)
    local number = data.number
    if not number or number == '' then
        cb({success = false})
        return
    end
    
    ESX.TriggerServerCallback('phone:startCall', function(success, callData)
        if success then
            currentCall = callData
            callActive = true
            cb({success = true})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Anruf gestartet: ' .. number)
            
            -- MODULAR: Animation-Event senden
            if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
                if Config.Debug then
                    print("^2[DEBUG][PhoneApp] ^7Trigger Call-Animation Event")
                end
                TriggerEvent('phone:startCallAnimation')
            end
        else
            cb({success = false})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Anruf fehlgeschlagen: Nummer nicht verfügbar')
        end
    end, number)
end)

-- Anruf annehmen - MIT MODULARER ANIMATION
RegisterNUICallback('acceptCall', function(data, cb)
    if not currentCall then
        cb({success = false})
        return
    end
    
    ESX.TriggerServerCallback('phone:acceptCall', function(success)
        if success then
            -- Anruf ist jetzt aktiv
            callActive = true
            cb({success = true})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Anruf angenommen')
            
            -- MODULAR: Animation-Event senden
            if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
                if Config.Debug then
                    print("^2[DEBUG][PhoneApp] ^7Trigger Call-Animation Event (Accept)")
                end
                TriggerEvent('phone:startCallAnimation')
            end
        else
            cb({success = false})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Fehler beim Annehmen des Anrufs')
        end
    end, currentCall.id)
end)

-- Anruf ablehnen - MODULARE ANIMATION STOPPEN
RegisterNUICallback('rejectCall', function(data, cb)
    if not currentCall then
        cb({success = false})
        return
    end
    
    ESX.TriggerServerCallback('phone:rejectCall', function(success)
        if success then
            currentCall = nil
            callActive = false
            cb({success = true})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Anruf abgelehnt')
            
            -- MODULAR: Animation-Event senden
            if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
                if Config.Debug then
                    print("^3[DEBUG][PhoneApp] ^7Trigger Stop-Call-Animation Event (Reject)")
                end
                TriggerEvent('phone:stopCallAnimation')
            end
        else
            cb({success = false})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Fehler beim Ablehnen des Anrufs')
        end
    end, currentCall.id)
end)

-- Anruf beenden - MODULARE ANIMATION STOPPEN
RegisterNUICallback('endCall', function(data, cb)
    if not currentCall then
        cb({success = false})
        return
    end
    
    ESX.TriggerServerCallback('phone:endCall', function(success)
        if success then
            currentCall = nil
            callActive = false
            cb({success = true})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Anruf beendet')
            
            -- MODULAR: Animation-Event senden
            if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
                if Config.Debug then
                    print("^3[DEBUG][PhoneApp] ^7Trigger Stop-Call-Animation Event (End)")
                end
                TriggerEvent('phone:stopCallAnimation')
            end
        else
            cb({success = false})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Fehler beim Beenden des Anrufs')
        end
    end, currentCall.id, data.duration or 0)
end)

-- Person zu laufendem Anruf einladen (Gruppenanruf)
RegisterNUICallback('inviteToGroupCall', function(data, cb)
    if not currentCall or not data.number or data.number == '' then
        cb({success = false})
        return
    end

    ESX.TriggerServerCallback('phone:inviteToGroupCall', function(success)
        cb({success = success})

        if success then
            ESX.ShowNotification('Einladung gesendet an ' .. data.number)
        end
    end, currentCall.id, data.number)
end)

-- Gruppenanruf-Einladung annehmen
RegisterNUICallback('acceptGroupCall', function(data, cb)
    if not currentCall then
        cb({success = false})
        return
    end

    ESX.TriggerServerCallback('phone:acceptGroupCall', function(success, result)
        if success then
            callActive = true
            cb({success = true, participants = result and result.participants or {}})

            ESX.ShowNotification('Gruppenanruf beigetreten')

            if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
                TriggerEvent('phone:startCallAnimation')
            end
        else
            cb({success = false})
            ESX.ShowNotification('Fehler beim Beitreten des Gruppenanrufs')
        end
    end, currentCall.id)
end)

-- Gruppenanruf-Einladung ablehnen
RegisterNUICallback('rejectGroupCall', function(data, cb)
    if not currentCall then
        cb({success = false})
        return
    end

    ESX.TriggerServerCallback('phone:rejectGroupCall', function(success)
        if success then
            currentCall = nil
            callActive = false
        end
        cb({success = success})
    end, currentCall.id)
end)

-- Kontakt nach Nummer suchen
RegisterNUICallback('findContactByNumber', function(data, cb)
    if not data.number then
        cb({contact = nil})
        return
    end
    
    ESX.TriggerServerCallback('phone:findContactByNumber', function(contact)
        cb({contact = contact})
    end, data.number)
end)

-- Eingehender Anruf vom Server
RegisterNetEvent('phone:incomingCall')
AddEventHandler('phone:incomingCall', function(callData)
    currentCall = callData
    
    -- Benachrichtigung anzeigen
    local callerName = callData.name or callData.number
    ESX.ShowNotification('Eingehender Anruf: ' .. callerName)
    
    -- UI benachrichtigen
    SendNUIMessage({
        action = "incomingCall",
        name = callData.name,
        number = callData.number,
        id = callData.id
    })
    
    -- OPTIONAL: Anruf-Animation für eingehende Anrufe (manche bevorzugen erst beim Annehmen)
    -- if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
    --     TriggerEvent('phone:startCallAnimation')
    -- end
end)

-- Anruf angenommen (für ausgehende Anrufe) - MIT MODULARER ANIMATION
RegisterNetEvent('phone:callAccepted')
AddEventHandler('phone:callAccepted', function(callId)
    if currentCall and currentCall.id == callId then
        -- UI benachrichtigen
        SendNUIMessage({
            action = "callAccepted"
        })
        
        -- Anruf ist jetzt aktiv
        callActive = true
        
        -- Benachrichtigung anzeigen
        ESX.ShowNotification('Anruf verbunden')
        
        -- MODULAR: Animation-Event senden
        if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            if Config.Debug then
                print("^2[DEBUG][PhoneApp] ^7Trigger Call-Animation Event (Accepted)")
            end
            TriggerEvent('phone:startCallAnimation')
        end
    end
end)

-- Anruf beendet - MODULARE ANIMATION STOPPEN
RegisterNetEvent('phone:callEnded')
AddEventHandler('phone:callEnded', function(callId)
    if currentCall and currentCall.id == callId then
        -- UI benachrichtigen
        SendNUIMessage({
            action = "callEnded"
        })
        
        -- Anruf zurücksetzen
        currentCall = nil
        callActive = false
        
        -- Benachrichtigung anzeigen
        ESX.ShowNotification('Anruf beendet')
        
        -- MODULAR: Animation-Event senden
        if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            if Config.Debug then
                print("^3[DEBUG][PhoneApp] ^7Trigger Stop-Call-Animation Event (Ended)")
            end
            TriggerEvent('phone:stopCallAnimation')
        end
    end
end)

-- Anruf abgelehnt - MODULARE ANIMATION STOPPEN
RegisterNetEvent('phone:callRejected')
AddEventHandler('phone:callRejected', function(callId)
    if currentCall and currentCall.id == callId then
        -- UI benachrichtigen
        SendNUIMessage({
            action = "callRejected"
        })
        
        -- Anruf zurücksetzen
        currentCall = nil
        callActive = false
        
        -- Benachrichtigung anzeigen
        ESX.ShowNotification('Anruf wurde abgelehnt')
        
        -- MODULAR: Animation-Event senden
        if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            if Config.Debug then
                print("^3[DEBUG][PhoneApp] ^7Trigger Stop-Call-Animation Event (Rejected)")
            end
            TriggerEvent('phone:stopCallAnimation')
        end
    end
end)

-- Eingehende Gruppenanruf-Einladung
RegisterNetEvent('phone:incomingGroupCall')
AddEventHandler('phone:incomingGroupCall', function(callData)
    currentCall = {
        id = callData.callId,
        number = callData.inviterNumber,
        isGroupInvite = true
    }

    ESX.ShowNotification('Gruppenanruf-Einladung: ' .. callData.inviterNumber)

    SendNUIMessage({
        action = "incomingGroupCall",
        number = callData.inviterNumber,
        id = callData.callId,
        participants = callData.participants
    })
end)

-- Neuer Teilnehmer im Gruppenanruf beigetreten
RegisterNetEvent('phone:groupParticipantJoined')
AddEventHandler('phone:groupParticipantJoined', function(data)
    if currentCall and currentCall.id == data.callId then
        SendNUIMessage({
            action = "groupParticipantJoined",
            number = data.number
        })
    end
end)

-- Teilnehmer hat den Gruppenanruf verlassen
RegisterNetEvent('phone:groupParticipantLeft')
AddEventHandler('phone:groupParticipantLeft', function(data)
    if currentCall and currentCall.id == data.callId then
        SendNUIMessage({
            action = "groupParticipantLeft",
            number = data.number,
            status = data.status
        })
    end
end)

-- Anrufliste aktualisiert
RegisterNetEvent('phone:updateCallHistory')
AddEventHandler('phone:updateCallHistory', function()
    -- UI benachrichtigen
    SendNUIMessage({
        action = "updateCallHistory"
    })
end)

-- Prüfen, ob der Spieler einen aktiven Anruf hat (für andere Ressourcen)
function HasActiveCall()
    return callActive
end

-- Prüfen, ob der Spieler einen eingehenden Anruf hat (für andere Ressourcen)
function HasIncomingCall()
    return currentCall ~= nil and not callActive
end

-- Export für andere Ressourcen
exports('hasActiveCall', HasActiveCall)
exports('hasIncomingCall', HasIncomingCall)

-- Aufräumen bei Ressource-Stopp
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        -- MODULAR: Animation stoppen
        if callActive and Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            TriggerEvent('phone:stopCallAnimation')
        end
    end
end)