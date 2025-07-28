-- client.lua - Client-seitiges Height Scaling Script (ESX Version)

ESX = exports["es_extended"]:getSharedObject()
local currentScale = 1.0
local isScaling = false
local originalMatrix = nil

-- Konfiguration
local Config = {
    updateInterval = 1000,   -- Update alle 1 Sekunde
    debug = false,
    enableInVehicle = false  -- Skalierung in Fahrzeugen deaktivieren
}

local function debugPrint(message)
    if Config.debug then
        print("[HEIGHT-SCALE CLIENT] " .. message)
    end
end

-- Haupt Skalierungsfunktion
local function applyHeightScale(scale)
    local playerPed = PlayerPedId()
    if not DoesEntityExist(playerPed) then
        return false
    end
    
    -- Prüfen ob Spieler in Fahrzeug ist
    if IsPedInAnyVehicle(playerPed, false) and not Config.enableInVehicle then
        debugPrint("Skalierung in Fahrzeug übersprungen")
        return false
    end
    
    -- Original Matrix speichern falls noch nicht gespeichert
    if not originalMatrix then
        originalMatrix = {
            GetEntityMatrix(playerPed)
        }
    end
    
    -- Matrix für Skalierung erstellen
    local matrix = {
        GetEntityMatrix(playerPed)
    }
    
    -- Angepasste Skalierungsmatrix
    local scaleMatrix = {
        matrix[1] * scale,    -- Right vector
        matrix[2] * scale,
        matrix[3] * scale,
        matrix[4],            -- Forward vector (unverändert)
        matrix[5],
        matrix[6],
        matrix[7],            -- Up vector 
        matrix[8],
        matrix[9] * scale,    -- Up vector Z für Höhe
        matrix[10],           -- Position (unverändert)
        matrix[11],
        matrix[12]
    }
    
    SetEntityMatrix(playerPed, table.unpack(scaleMatrix))
    currentScale = scale
    isScaling = true
    
    debugPrint("Größe angewendet: " .. scale)
    return true
end

-- Skalierung zurücksetzen
local function resetHeightScale()
    local playerPed = PlayerPedId()
    if not DoesEntityExist(playerPed) or not originalMatrix then
        return
    end
    
    SetEntityMatrix(playerPed, table.unpack(originalMatrix))
    currentScale = 1.0
    isScaling = false
    originalMatrix = nil
    
    debugPrint("Skalierung zurückgesetzt")
end

-- Events vom Server
RegisterNetEvent('height-scale:applyScale', function(scale)
    if not scale or scale <= 0 then
        scale = 1.0
    end
    
    -- Kleine Verzögerung für bessere Stabilität
    Wait(100)
    applyHeightScale(scale)
end)

RegisterNetEvent('height-scale:resetScale', function()
    resetHeightScale()
end)

-- Thread für kontinuierliche Skalierungsanwendung
CreateThread(function()
    while true do
        Wait(Config.updateInterval)
        
        if isScaling and currentScale ~= 1.0 then
            local playerPed = PlayerPedId()
            
            -- Prüfen ob Ped noch existiert
            if DoesEntityExist(playerPed) then
                -- Prüfen ob Skalierung noch aktiv ist (kann durch Animationen zurückgesetzt werden)
                local currentMatrix = {
                    GetEntityMatrix(playerPed)
                }
                
                -- Ungefähre Prüfung ob Skalierung noch aktiv ist
                local currentAppliedScale = math.abs(currentMatrix[9])
                local expectedScale = math.abs(currentScale)
                local scaleDifference = math.abs(currentAppliedScale - expectedScale)
                
                -- Wenn Unterschied zu groß, Skalierung erneut anwenden
                if scaleDifference > 0.1 then
                    debugPrint("Skalierung erneut anwenden - Differenz: " .. scaleDifference)
                    applyHeightScale(currentScale)
                end
            end
        end
    end
end)

-- Beim Spawnen die Größe vom Server anfordern
RegisterNetEvent('esx:playerLoaded', function(xPlayer, isNew)
    Wait(2000) -- Warten bis alles geladen ist
    TriggerServerEvent('height-scale:requestUpdate')
end)

-- Beim Respawn die Größe erneut anwenden
AddEventHandler('esx:onPlayerSpawn', function()
    if currentScale ~= 1.0 then
        Wait(1000)
        TriggerServerEvent('height-scale:requestUpdate')
    end
end)

-- Standard playerSpawned Event als Backup
AddEventHandler('playerSpawned', function()
    if currentScale ~= 1.0 then
        Wait(1000)
        TriggerServerEvent('height-scale:requestUpdate')
    end
end)

-- Callback für andere Scripts
exports('getCurrentScale', function()
    return currentScale
end)

exports('isScaling', function()
    return isScaling
end)

exports('applyScale', function(scale)
    return applyHeightScale(scale)
end)

exports('resetScale', function()
    resetHeightScale()
end)

-- Admin Menü Integration (optional)
RegisterCommand('heightmenu', function()
    local playerData = ESX.GetPlayerData()
    if not playerData or (playerData.group ~= 'admin' and playerData.group ~= 'superadmin') then
        return
    end
    
    ESX.TriggerServerCallback('height-scale:getPlayerHeight', function(heightCm, scale, scalePercent)
        local scaleText = scalePercent >= 0 and "+" .. scalePercent .. "%" or scalePercent .. "%"
        ESX.ShowNotification('~b~Aktuelle Größe: ' .. heightCm .. 'cm (' .. scaleText .. ') - Scale: ' .. scale)
    end)
end)

-- Command wurde entfernt - wird nur über server.lua (/myheight) bereitgestellt

print("^2[HEIGHT-SCALE CLIENT]^7 ESX Client Height Scaling Script geladen")