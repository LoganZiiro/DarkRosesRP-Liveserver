-- server.lua - Database Height Scaling Script für ESX
-- Basierend auf tgiann-ped-scale Funktionalität

ESX = exports["es_extended"]:getSharedObject()
local scaledPlayers = {}
local isScalingEnabled = true

-- Konfiguration
local Config = {
    -- Datenbank Spalten
    heightColumn = 'height', -- Name der Spalte in der users Tabelle
    defaultHeight = 180,     -- Standard Größe in cm wenn kein Wert in DB
    
    -- Skalierungs Parameter
    baseHeight = 180,        -- Basis Größe (180cm = 1.0 scale)
    minHeight = 160,         -- Minimum Größe (160cm = 0.8 scale)
    maxHeight = 200,         -- Maximum Größe (200cm = 1.2 scale)
    scaleStep = 5,           -- Alle 5cm = 1% Unterschied
    maxScalePercent = 20,    -- Maximum 20% Abweichung
    
    -- Update Intervall
    updateInterval = 5000,   -- Alle 5 Sekunden prüfen
    
    -- Debug Modus
    debug = true
}

-- Hilfsfunktionen
local function debugPrint(message)
    if Config.debug then
        print("[HEIGHT-SCALE] " .. message)
    end
end

-- Zentimeter zu Skalierung umrechnen
local function cmToScale(heightCm)
    if not heightCm or heightCm <= 0 then
        heightCm = Config.defaultHeight
    end
    
    -- Auf nächste 5cm runden
    heightCm = math.floor((heightCm + 2.5) / Config.scaleStep) * Config.scaleStep
    
    -- Limits anwenden
    if heightCm <= Config.minHeight then
        heightCm = Config.minHeight
        debugPrint("Größe begrenzt auf Minimum: " .. heightCm .. "cm")
    elseif heightCm >= Config.maxHeight then
        heightCm = Config.maxHeight
        debugPrint("Größe begrenzt auf Maximum: " .. heightCm .. "cm")
    end
    
    -- Skalierung berechnen
    local heightDifference = heightCm - Config.baseHeight
    local scalePercent = (heightDifference / Config.scaleStep) * 1 -- 1% pro 5cm
    local scale = 1.0 + (scalePercent / 100)
    
    debugPrint("Umrechnung: " .. heightCm .. "cm -> " .. scalePercent .. "% -> Scale: " .. scale)
    return scale, heightCm, scalePercent
end

local function clampScale(scale)
    local minScale = 1.0 - (Config.maxScalePercent / 100) -- 0.8
    local maxScale = 1.0 + (Config.maxScalePercent / 100) -- 1.2
    return math.max(minScale, math.min(maxScale, scale))
end

-- Haupt Skalierungsfunktion
local function scalePlayerHeight(playerId, scale)
    local playerPed = GetPlayerPed(playerId)
    if not DoesEntityExist(playerPed) then
        return false
    end
    
    scale = clampScale(scale)
    
    -- Entity Matrix für Größenänderung verwenden
    local matrix = {
        GetEntityMatrix(playerPed)
    }
    
    -- Skalierungsmatrix anwenden
    local scaleMatrix = {
        matrix[1] * scale,    -- Right vector X
        matrix[2] * scale,    -- Right vector Y  
        matrix[3] * scale,    -- Right vector Z
        matrix[4],            -- Forward vector X
        matrix[5],            -- Forward vector Y
        matrix[6],            -- Forward vector Z
        matrix[7],            -- Up vector X
        matrix[8],            -- Up vector Y
        matrix[9] * scale,    -- Up vector Z (Höhe)
        matrix[10],           -- Position X
        matrix[11],           -- Position Y
        matrix[12]            -- Position Z
    }
    
    SetEntityMatrix(playerPed, table.unpack(scaleMatrix))
    
    scaledPlayers[playerId] = {
        scale = scale,
        lastUpdate = GetGameTimer()
    }
    
    debugPrint("Spieler " .. playerId .. " auf Größe " .. scale .. " skaliert")
    return true
end

-- Größe aus Datenbank abrufen
local function getPlayerHeightFromDB(identifier, callback)
    MySQL.Async.fetchAll('SELECT ' .. Config.heightColumn .. ' FROM users WHERE identifier = ?', {
        identifier
    }, function(result)
        local heightCm = Config.defaultHeight
        
        if result[1] and result[1][Config.heightColumn] then
            heightCm = tonumber(result[1][Config.heightColumn]) or Config.defaultHeight
        end
        
        local scale, actualHeight, scalePercent = cmToScale(heightCm)
        
        debugPrint("DB-Abfrage für " .. identifier .. ": " .. heightCm .. "cm -> " .. actualHeight .. "cm (" .. scalePercent .. "%) -> Scale: " .. scale)
        callback(scale, actualHeight, scalePercent)
    end)
end

-- Spieler initialisieren
local function initializePlayer(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    getPlayerHeightFromDB(xPlayer.identifier, function(scale, heightCm, scalePercent)
        TriggerClientEvent('height-scale:applyScale', source, scale)
        
        -- Info an Spieler senden (optional)
        if Config.debug then
            TriggerClientEvent('esx:showNotification', source, 
                'Größe gesetzt: ' .. heightCm .. 'cm (' .. scalePercent .. '%)')
        end
    end)
end

-- Events
RegisterNetEvent('esx:playerLoaded', function(playerId, xPlayer)
    Wait(2000) -- Kurz warten bis Spieler vollständig geladen
    initializePlayer(playerId)
end)

RegisterNetEvent('height-scale:requestUpdate', function()
    local source = source
    initializePlayer(source)
end)

-- Admin Command zum manuellen Setzen der Größe
RegisterCommand('setheight', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    -- Admin Check
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Keine Berechtigung!')
        return
    end
    
    local targetId = tonumber(args[1])
    local heightCm = tonumber(args[2])
    
    if not targetId or not heightCm then
        TriggerClientEvent('esx:showNotification', source, 
            '~r~Verwendung: /setheight [ID] [Größe in cm]~n~Beispiel: /setheight 1 185')
        return
    end
    
    if heightCm < 140 or heightCm > 220 then
        TriggerClientEvent('esx:showNotification', source, 
            '~r~Größe muss zwischen 140cm und 220cm liegen!')
        return
    end
    
    local targetPlayer = ESX.GetPlayerFromId(targetId)
    if not targetPlayer then
        TriggerClientEvent('esx:showNotification', source, '~r~Spieler nicht gefunden!')
        return
    end
    
    local scale, actualHeight, scalePercent = cmToScale(heightCm)
    
    -- In Datenbank speichern (Original-Wert)
    MySQL.Async.execute('UPDATE users SET ' .. Config.heightColumn .. ' = ? WHERE identifier = ?', {
        heightCm,
        targetPlayer.identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('height-scale:applyScale', targetId, scale)
            TriggerClientEvent('esx:showNotification', source, 
                '~g~Größe gesetzt: ' .. actualHeight .. 'cm (' .. scalePercent .. '%)')
            TriggerClientEvent('esx:showNotification', targetId, 
                '~b~Deine Größe wurde auf ' .. actualHeight .. 'cm gesetzt (' .. scalePercent .. '%)')
        end
    end)
end, true)

-- Command zum Zurücksetzen der Größe
RegisterCommand('resetheight', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    -- Admin Check
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Keine Berechtigung!')
        return
    end
    
    local targetId = tonumber(args[1]) or source
    TriggerClientEvent('height-scale:resetScale', targetId)
    TriggerClientEvent('esx:showNotification', source, '~g~Größe zurückgesetzt')
end, true)

-- ESX Callback für Client
ESX.RegisterServerCallback('height-scale:getPlayerHeight', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(Config.defaultHeight, 1.0, 0)
        return 
    end
    
    getPlayerHeightFromDB(xPlayer.identifier, function(scale, heightCm, scalePercent)
        cb(heightCm, scale, scalePercent)
    end)
end)

-- Command zum Anzeigen der aktuellen Größe
RegisterCommand('myheight', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    getPlayerHeightFromDB(xPlayer.identifier, function(scale, heightCm, scalePercent)
        local scaleText = scalePercent >= 0 and "+" .. scalePercent .. "%" or scalePercent .. "%"
        TriggerClientEvent('esx:showNotification', source, 
            '~b~Deine Größe: ' .. heightCm .. 'cm (' .. scaleText .. ')')
    end)
end)

print("^2[HEIGHT-SCALE]^7 ESX Database Height Scaling Script geladen")