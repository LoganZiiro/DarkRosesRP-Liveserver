-- Item-System Integration für DarkRoses MapBuilder
-- Unterstützt ESX und QBCore

-- ===========================================
-- ESX INTEGRATION
-- ===========================================

if GetResourceState('es_extended') == 'started' then
    local ESX = nil
    
    -- ESX initialisieren
    TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
    if not ESX then
        ESX = exports['es_extended']:getSharedObject()
    end
    
    -- Item verwenden beim Platzieren
    RegisterNetEvent('mapbuilder:useItem')
    AddEventHandler('mapbuilder:useItem', function(itemName)
        local source = source
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if xPlayer then
            local item = xPlayer.getInventoryItem(itemName)
            if item and item.count > 0 then
                xPlayer.removeInventoryItem(itemName, 1)
                TriggerClientEvent('mapbuilder:itemUsed', source, itemName)
                TriggerClientEvent('mapbuilder:showNotification', source, 'Item verwendet: ' .. item.label, 'success')
            else
                TriggerClientEvent('mapbuilder:showNotification', source, 'Du hast dieses Item nicht!', 'error')
            end
        end
    end)
    
    -- Item zurückgeben beim Entfernen
    RegisterNetEvent('mapbuilder:returnItem')
    AddEventHandler('mapbuilder:returnItem', function(itemName)
        local source = source
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if xPlayer then
            xPlayer.addInventoryItem(itemName, 1)
            local item = xPlayer.getInventoryItem(itemName)
            TriggerClientEvent('mapbuilder:showNotification', source, 'Item zurückgegeben: ' .. (item and item.label or itemName), 'info')
        end
    end)
    
    -- Job-Daten für ESX
    function getPlayerJob(source)
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer and xPlayer.job then
            return xPlayer.job.name
        end
        return 'unemployed'
    end
end

-- ===========================================
-- QBCORE INTEGRATION
-- ===========================================

if GetResourceState('qb-core') == 'started' then
    local QBCore = exports['qb-core']:GetCoreObject()
    
    -- Item verwenden beim Platzieren
    RegisterNetEvent('mapbuilder:useItem')
    AddEventHandler('mapbuilder:useItem', function(itemName)
        local source = source
        local Player = QBCore.Functions.GetPlayer(source)
        
        if Player then
            local item = Player.Functions.GetItemByName(itemName)
            if item and item.amount > 0 then
                Player.Functions.RemoveItem(itemName, 1)
                TriggerClientEvent('mapbuilder:itemUsed', source, itemName)
                TriggerClientEvent('mapbuilder:showNotification', source, 'Item verwendet: ' .. item.label, 'success')
            else
                TriggerClientEvent('mapbuilder:showNotification', source, 'Du hast dieses Item nicht!', 'error')
            end
        end
    end)
    
    -- Item zurückgeben beim Entfernen
    RegisterNetEvent('mapbuilder:returnItem')
    AddEventHandler('mapbuilder:returnItem', function(itemName)
        local source = source
        local Player = QBCore.Functions.GetPlayer(source)
        
        if Player then
            Player.Functions.AddItem(itemName, 1)
            local item = Player.Functions.GetItemByName(itemName)
            TriggerClientEvent('mapbuilder:showNotification', source, 'Item zurückgegeben: ' .. (item and item.label or itemName), 'info')
        end
    end)
    
    -- Job-Daten für QBCore
    function getPlayerJob(source)
        local Player = QBCore.Functions.GetPlayer(source)
        if Player and Player.PlayerData.job then
            return Player.PlayerData.job.name
        end
        return 'unemployed'
    end
end

-- ===========================================
-- ITEM KONFIGURATION FÜR ESX
-- ===========================================

-- Beispiel Items für ESX (in deiner items.sql)
local esxItems = {
    -- SQL für ESX Items
    [[
    INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
    ('ramp', 'Rampen', 1000, 0, 1),
    ('barrier', 'Barrieren', 500, 0, 1),
    ('cone', 'Kegel', 200, 0, 1);
    ]],
    
    -- Server.cfg Einträge
    [[
    # ESX MapBuilder Items
    ensure es_extended
    ensure DarkRoses_MapBuilder
    ]]
}

-- ===========================================
-- ITEM KONFIGURATION FÜR QBCORE
-- ===========================================

-- Beispiel Items für QBCore (in deiner qb-core/shared/items.lua)
local qbcoreItems = {
    -- Items für QBCore
    [[
    -- In qb-core/shared/items.lua hinzufügen:
    ['ramp'] = {
        ['name'] = 'ramp',
        ['label'] = 'Rampen',
        ['weight'] = 1000,
        ['type'] = 'item',
        ['image'] = 'ramp.png',
        ['unique'] = false,
        ['useable'] = true,
        ['shouldClose'] = true,
        ['combinable'] = nil,
        ['description'] = 'Ein Set verschiedener Rampen für den MapBuilder'
    },
    ['barrier'] = {
        ['name'] = 'barrier',
        ['label'] = 'Barrieren',
        ['weight'] = 500,
        ['type'] = 'item',
        ['image'] = 'barrier.png',
        ['unique'] = false,
        ['useable'] = true,
        ['shouldClose'] = true,
        ['combinable'] = nil,
        ['description'] = 'Ein Set verschiedener Barrieren für den MapBuilder'
    },
    ['cone'] = {
        ['name'] = 'cone',
        ['label'] = 'Kegel',
        ['weight'] = 200,
        ['type'] = 'item',
        ['image'] = 'cone.png',
        ['unique'] = false,
        ['useable'] = true,
        ['shouldClose'] = true,
        ['combinable'] = nil,
        ['description'] = 'Ein Set verschiedener Kegel für den MapBuilder'
    }
    ]],
    
    -- Server.cfg Einträge
    [[
    # QBCore MapBuilder Items
    ensure qb-core
    ensure DarkRoses_MapBuilder
    ]]
}

-- ===========================================
-- USAGE EXAMPLES
-- ===========================================

-- Item im Spiel verwenden
-- /use ramp
-- /use barrier
-- /use cone

-- Mapper direkt öffnen
-- /mapper ramp
-- /mapper barrier
-- /mapper cone

-- Mapper mit F6 öffnen (konfigurierbar in config.lua)

-- ===========================================
-- INSTALLATION
-- ===========================================

-- 1. Kopiere diese Datei in dein MapBuilder Verzeichnis
-- 2. Füge die entsprechenden Items zu deinem Framework hinzu
-- 3. Stelle sicher, dass dein Framework (ESX oder QBCore) läuft
-- 4. Starte den MapBuilder neu

-- ===========================================
-- FRAMEWORK ERKENNUNG
-- ===========================================

-- Das System erkennt automatisch welches Framework läuft:
-- - ESX: Prüft auf 'es_extended' Resource
-- - QBCore: Prüft auf 'qb-core' Resource
-- - Fallback: Standard-Verhalten ohne Item-System

-- ===========================================
-- USAGE EXAMPLES
-- ===========================================

-- Item im Spiel verwenden
-- /use ramp
-- /use barrier
-- /use cone

-- Mapper direkt öffnen
-- /mapper ramp
-- /mapper barrier
-- /mapper cone

-- Mapper mit F6 öffnen (konfigurierbar in config.lua)
