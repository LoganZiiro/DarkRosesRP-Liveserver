-- server.lua - Database Height Scaling Script für ESX
-- 180cm = Standard Größe (Scale 1.0)

ESX = exports["es_extended"]:getSharedObject()
local scaledPlayers = {}
local isScalingEnabled = true

-- Konfiguration - ANGEPASST für 180cm Standard
local Config = {
    -- Datenbank Spalten
    heightColumn = 'height', -- Name der Spalte in der users Tabelle
    defaultHeight = 180,     -- Standard Größe in cm (Scale 1.0)
    
    -- Skalierungs Parameter
    baseHeight = 180,        -- Basis Größe (180cm = 1.0 scale) - NORMAL GROSS
    minHeight = 150,         -- Minimum Größe (150cm = 0.75 scale) - SEHR KLEIN
    maxHeight = 210,         -- Maximum Größe (210cm = 1.25 scale) - SEHR GROSS
    
    -- Skalierungs-Berechnung
    scaleRange = 0.5,        -- +/- 0.5 scale range (0.5 bis 1.5)
    heightRange = 60,        -- 60cm range (150cm bis 210cm)
    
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

-- KORRIGIERTE Zentimeter zu Skalierung Umrechnung
local function cmToScale(heightCm)
    if not heightCm or heightCm <= 0 then
        heightCm = Config.defaultHeight
    end
    
    -- Auf nächste 5cm runden für saubere Werte
    heightCm = math.floor((heightCm + 2.5) / 5) * 5
    
    -- Limits anwenden
    if heightCm < Config.minHeight then
        heightCm = Config.minHeight
        debugPrint("Größe begrenzt auf Minimum: " .. heightCm .. "cm")
    elseif heightCm > Config.maxHeight then
        heightCm = Config.maxHeight
        debugPrint("Größe begrenzt auf Maximum: " .. heightCm .. "cm")
    end
    
    -- KORREKTE Skalierung: 180cm = 1.0 als Basis
    -- 150cm = 0.83 scale (etwa 17% kleiner)
    -- 180cm = 1.0 scale (Standard)
    -- 210cm = 1.17 scale (etwa 17% größer)
    
    local scale = heightCm / Config.baseHeight -- Einfache proportionale Skalierung
    
    -- Sicherheitsgrenzen
    scale = math.max(0.75, math.min(1.25, scale))
    
    -- Prozent-Anzeige relativ zu 180cm
    local percentFromBase = ((heightCm - Config.baseHeight) / Config.baseHeight) * 100
    
    debugPrint("KORRIGIERTE Umrechnung: " .. heightCm .. "cm -> Scale: " .. string.format("%.3f", scale) .. " (" .. string.format("%.1f", percentFromBase) .. "% von 180cm)")
    debugPrint("Berechnung: " .. heightCm .. " / " .. Config.baseHeight .. " = " .. string.format("%.3f", scale))
    
    return scale, heightCm, math.floor(percentFromBase)
end

-- Skalierung mit Sicherheitsgrenzen
local function clampScale(scale)
    local minScale = 0.75  -- 150cm entspricht
    local maxScale = 1.25  -- 210cm entspricht
    return math.max(minScale, math.min(maxScale, scale))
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
        
        debugPrint("DB-Abfrage für " .. identifier .. ": " .. heightCm .. "cm -> " .. actualHeight .. "cm (" .. scalePercent .. "%) -> Scale: " .. string.format("%.3f", scale))
        callback(scale, actualHeight, scalePercent)
    end)
end

-- Spieler initialisieren
local function initializePlayer(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    getPlayerHeightFromDB(xPlayer.identifier, function(scale, heightCm, scalePercent)
        TriggerClientEvent('height-scale:applyScale', source, scale)
        
        -- Info an Spieler senden
        local scaleText = scalePercent >= 0 and "+" .. scalePercent .. "%" or scalePercent .. "%"
        TriggerClientEvent('esx:showNotification', source, 
            '~b~Charaktergröße: ' .. heightCm .. 'cm (' .. scaleText .. ' von Standard)')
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
            '~r~Verwendung: /setheight [ID] [Größe in cm]~n~' ..
            '~w~Bereich: ' .. Config.minHeight .. 'cm - ' .. Config.maxHeight .. 'cm~n~' ..
            '~y~Standard: ' .. Config.baseHeight .. 'cm~n~' ..
            '~g~Beispiel: /setheight 1 175')
        return
    end
    
    if heightCm < 140 or heightCm > 220 then
        TriggerClientEvent('esx:showNotification', source, 
            '~r~Größe muss zwischen 140cm und 220cm liegen!~n~' ..
            '~w~Empfohlen: ' .. Config.minHeight .. 'cm - ' .. Config.maxHeight .. 'cm')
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
            
            local scaleText = scalePercent >= 0 and "+" .. scalePercent .. "%" or scalePercent .. "%"
            TriggerClientEvent('esx:showNotification', source, 
                '~g~Größe gesetzt: ' .. actualHeight .. 'cm (' .. scaleText .. ')~n~' ..
                '~w~Scale: ' .. string.format("%.3f", scale))
            TriggerClientEvent('esx:showNotification', targetId, 
                '~b~Deine Größe wurde auf ' .. actualHeight .. 'cm gesetzt (' .. scaleText .. ')')
        end
    end)
end, true)

-- Command zum Zurücksetzen der Größe auf Standard (180cm)
RegisterCommand('resetheight', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    -- Admin Check
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Keine Berechtigung!')
        return
    end
    
    local targetId = tonumber(args[1]) or source
    local targetPlayer = ESX.GetPlayerFromId(targetId)
    if not targetPlayer then
        TriggerClientEvent('esx:showNotification', source, '~r~Spieler nicht gefunden!')
        return
    end
    
    -- Auf Standard-Größe (180cm) setzen
    MySQL.Async.execute('UPDATE users SET ' .. Config.heightColumn .. ' = ? WHERE identifier = ?', {
        Config.defaultHeight,
        targetPlayer.identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('height-scale:applyScale', targetId, 1.0)
            TriggerClientEvent('esx:showNotification', source, 
                '~g~Größe auf Standard zurückgesetzt: ' .. Config.defaultHeight .. 'cm')
            TriggerClientEvent('esx:showNotification', targetId, 
                '~b~Deine Größe wurde auf Standard zurückgesetzt: ' .. Config.defaultHeight .. 'cm')
        end
    end)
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
            '~b~Deine Größe: ' .. heightCm .. 'cm (' .. scaleText .. ')~n~' ..
            '~w~Scale: ' .. string.format("%.3f", scale) .. '~n~' ..
            '~y~Standard: ' .. Config.baseHeight .. 'cm')
    end)
end)

-- Admin Command für Größen-Übersicht
RegisterCommand('heightinfo', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    -- Admin Check
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        return
    end
    
    TriggerClientEvent('esx:showNotification', source, 
        '~b~Größen-System Übersicht:~n~' ..
        '~w~Standard: ' .. Config.baseHeight .. 'cm (Scale 1.0)~n~' ..
        '~g~Minimum: ' .. Config.minHeight .. 'cm (Scale 0.75)~n~' ..
        '~r~Maximum: ' .. Config.maxHeight .. 'cm (Scale 1.25)~n~' ..
        '~y~Commands: /setheight, /resetheight, /myheight')
end, true)

-- Automatische Datenbank-Spalten Erstellung (falls nicht vorhanden)
CreateThread(function()
    Wait(5000) -- Warten bis MySQL bereit ist
    
    MySQL.Async.execute([[
        ALTER TABLE users ADD COLUMN IF NOT EXISTS ]] .. Config.heightColumn .. [[ INT DEFAULT ]] .. Config.defaultHeight .. [[
    ]], {}, function(result)
        if Config.debug then
            print("^2[HEIGHT-SCALE]^7 Datenbank-Spalte '" .. Config.heightColumn .. "' überprüft/erstellt")
        end
    end)
end)

-- Export für andere Scripts
exports('getPlayerHeightFromDB', getPlayerHeightFromDB)

print("^2[HEIGHT-SCALE]^7 ESX Database Height Scaling Script geladen")
print("^3[HEIGHT-SCALE]^7 Standard: " .. Config.baseHeight .. "cm, Bereich: " .. Config.minHeight .. "-" .. Config.maxHeight .. "cm")