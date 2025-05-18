-- apps/phone/client.lua

-- ESX initialisieren
local ESX = nil
local currentCall = nil
local callActive = false
local phoneProps = nil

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

-- Anruf starten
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
            
            -- Hier könnten Animationen oder andere Effekte gestartet werden
            StartCallAnimation()
        else
            cb({success = false})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Anruf fehlgeschlagen: Nummer nicht verfügbar')
        end
    end, number)
end)

-- Anruf annehmen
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
            
            -- Animation starten
            StartCallAnimation()
        else
            cb({success = false})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Fehler beim Annehmen des Anrufs')
        end
    end, currentCall.id)
end)

-- Anruf ablehnen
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
            
            -- Animation stoppen
            StopCallAnimation()
        else
            cb({success = false})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Fehler beim Ablehnen des Anrufs')
        end
    end, currentCall.id)
end)

-- Anruf beenden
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
            
            -- Animation stoppen
            StopCallAnimation()
        else
            cb({success = false})
            
            -- Benachrichtigung anzeigen
            ESX.ShowNotification('Fehler beim Beenden des Anrufs')
        end
    end, currentCall.id, data.duration or 0)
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
    
    -- Klingelton abspielen
    PlayCallSound()
end)

-- Anruf angenommen (für ausgehende Anrufe)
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
    end
end)

-- Anruf beendet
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
        
        -- Animation stoppen
        StopCallAnimation()
    end
end)

-- Anruf abgelehnt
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
        
        -- Animation stoppen
        StopCallAnimation()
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

-- Telefonieren Animation starten
function StartCallAnimation()
    -- Hier könnte eine Animation gestartet werden
    -- z.B. Telefon ans Ohr halten
    if Config.Debug then
        print("^3[DEBUG][phone:StartCallAnimation] ^7Animation gestartet")
    end
    
    -- Beispiel für eine einfache Animation
    local playerPed = PlayerPedId()
    
    -- Animation Dictionary und Name setzen
    RequestAnimDict("cellphone@")
    while not HasAnimDictLoaded("cellphone@") do
        Citizen.Wait(0)
    end
    
    -- Animation spielen
    TaskPlayAnim(playerPed, "cellphone@", "cellphone_call_listen_base", 2.0, 2.0, -1, 51, 0, false, false, false)
    
    -- Telefonprop erstellen
    local x, y, z = table.unpack(GetEntityCoords(playerPed))
    local propName = "prop_amb_phone"
    phoneModel = GetHashKey(propName)
    
    RequestModel(phoneModel)
    while not HasModelLoaded(phoneModel) do
        Citizen.Wait(0)
    end
    
    local phoneObject = CreateObject(phoneModel, x, y, z + 0.2, true, true, true)
    AttachEntityToEntity(phoneObject, playerPed, GetPedBoneIndex(playerPed, 28422), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(phoneModel)
    
    -- Prop in Variable speichern, um ihn später entfernen zu können
    phoneProps = phoneObject
end

-- Telefonieren Animation stoppen
function StopCallAnimation()
    -- Hier könnte eine Animation gestoppt werden
    if Config.Debug then
        print("^3[DEBUG][phone:StopCallAnimation] ^7Animation gestoppt")
    end
    
    -- Animation stoppen
    local playerPed = PlayerPedId()
    ClearPedTasks(playerPed)
    
    -- Telefonprop entfernen, wenn er existiert
    if phoneProps then
        DeleteObject(phoneProps)
        phoneProps = nil
    end
end

-- Klingelton abspielen
function PlayCallSound()
    -- Hier könnte ein Klingelton abgespielt werden
    if Config.Debug then
        print("^3[DEBUG][phone:PlayCallSound] ^7Klingelton abgespielt")
    end
    
    -- Beispiel für das Abspielen eines Tons
    -- PlaySoundFrontend(-1, "Remote_Ring", "Phone_SoundSet_Michael", 1)
end

-- Registriere die App in der Konfiguration
Citizen.CreateThread(function()
    Citizen.Wait(2000) -- Warten bis ESX geladen ist
    
    -- Füge die Telefon-App zur Konfiguration hinzu (falls sie noch nicht existiert)
    if Config.Apps then
        local exists = false
        for _, app in ipairs(Config.Apps) do
            if app.screen == "phone" then
                exists = true
                break
            end
        end
        
        if not exists then
            -- ID finden, die noch nicht verwendet wird
            local maxId = 0
            for _, app in ipairs(Config.Apps) do
                if app.id > maxId then
                    maxId = app.id
                end
            end
            
            -- App zur Konfiguration hinzufügen
            table.insert(Config.Apps, {
                id = maxId + 1,
                name = "Telefon",
                icon = "img/phone-app.png",
                screen = "phone",
                enabled = true
            })
            
            if Config.Debug then
                print("^2[DarkRoses_Phone] ^7Telefon-App zur Konfiguration hinzugefügt")
            end
        end
    end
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
        -- Animation stoppen und Props entfernen
        if phoneProps then
            DeleteObject(phoneProps)
            phoneProps = nil
        end
        
        -- Animation stoppen
        local playerPed = PlayerPedId()
        ClearPedTasks(playerPed)
    end
end)