-- modules/position/client.lua
local ESX = nil

-- Diese Variablen müssen global sein, damit sie in der Hauptdatei client.lua erreichbar sind
phonePositionX = 50 -- Standard: Mitte
phonePositionY = 50 -- Standard: Mitte

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

-- Telefon-Position festlegen
function SetPhonePosition()
    -- Verwende die native Funktion direkt
    local screenW, screenH = GetActiveScreenResolution()
    
    -- Konvertiere Prozent in Pixel (mit Berücksichtigung der Telefongröße)
    local phoneWidth = 300 -- Breite des Telefoncontainers
    local phoneHeight = 600 -- Höhe des Telefoncontainers
    
    local posX = (screenW * (phonePositionX / 100)) - (phoneWidth / 2)
    local posY = (screenH * (phonePositionY / 100)) - (phoneHeight / 2)
    
    -- Stelle sicher, dass das Telefon nicht außerhalb des Bildschirms positioniert wird
    posX = math.max(0, math.min(screenW - phoneWidth, posX))
    posY = math.max(0, math.min(screenH - phoneHeight, posY))
    
    -- Setze die Position
    SendNUIMessage({
        action = "setPhonePosition",
        posX = posX,
        posY = posY
    })
end

-- Telefonposition speichern
RegisterNUICallback('setPhonePosition', function(data, cb)
    if not data.positionX or not data.positionY then
        cb({success = false})
        return
    end
    
    -- Positions-Werte validieren
    local posX = tonumber(data.positionX)
    local posY = tonumber(data.positionY)
    
    if not posX or not posY or posX < 0 or posX > 100 or posY < 0 or posY > 100 then
        cb({success = false})
        return
    end
    
    -- Position aktualisieren
    phonePositionX = posX
    phonePositionY = posY
    
    -- An Server senden zur Speicherung
    TriggerServerEvent('phone:setPhonePosition', posX, posY)
    
    -- Position anwenden
    SetPhonePosition()
    
    cb({success = true})
end)

-- Telefonposition abrufen
RegisterNUICallback('getPhonePosition', function(data, cb)
    ESX.TriggerServerCallback('phone:getPhonePosition', function(position)
        if position then
            phonePositionX = position.positionX
            phonePositionY = position.positionY
            SetPhonePosition()
        end
        
        cb({
            positionX = phonePositionX,
            positionY = phonePositionY
        })
    end)
end)

-- Vorschau der Telefonposition (nur temporär)
RegisterNUICallback('previewPhonePosition', function(data, cb)
    if not data.positionX or not data.positionY then
        cb({success = false})
        return
    end
    
    -- Positions-Werte validieren
    local posX = tonumber(data.positionX)
    local posY = tonumber(data.positionY)
    
    if not posX or not posY or posX < 0 or posX > 100 or posY < 0 or posY > 100 then
        cb({success = false})
        return
    end
    
    -- Position temporär aktualisieren (ohne zu speichern)
    local screenW, screenH = GetActiveScreenResolution()
    local phoneWidth = 300
    local phoneHeight = 600
    
    local phoneX = (screenW * (posX / 100)) - (phoneWidth / 2)
    local phoneY = (screenH * (posY / 100)) - (phoneHeight / 2)
    
    -- Stelle sicher, dass das Telefon nicht außerhalb des Bildschirms positioniert wird
    phoneX = math.max(0, math.min(screenW - phoneWidth, phoneX))
    phoneY = math.max(0, math.min(screenH - phoneHeight, phoneY))
    
    -- Sende Nachricht an NUI
    SendNUIMessage({
        action = "setPhonePosition",
        posX = phoneX, 
        posY = phoneY
    })
    
    cb({success = true})
end)

-- Bei Aktualisierung der Telefonposition vom Server
RegisterNetEvent('phone:updatePhonePosition')
AddEventHandler('phone:updatePhonePosition', function(posX, posY)
    phonePositionX = posX
    phonePositionY = posY
    
    -- Position anwenden
    SetPhonePosition()
    
    -- UI über Aktualisierung informieren
    SendNUIMessage({
        action = "updatePhonePosition",
        positionX = posX,
        positionY = posY
    })
end)