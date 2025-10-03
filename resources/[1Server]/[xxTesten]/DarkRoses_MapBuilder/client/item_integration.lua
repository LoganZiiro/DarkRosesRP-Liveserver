-- Item-Integration für DarkRoses MapBuilder
-- Unterstützt ESX und QBCore

local itemSystem = nil

-- Universelle Item-Use Funktion
local function handleItemUse(itemName)
    print('[MapBuilder] Item verwendet: ' .. tostring(itemName))
    if Config.Items[itemName] then
        print('[MapBuilder] Item gefunden in Config, öffne Mapper')
        TriggerEvent('mapbuilder:openMapper', itemName)
        return true
    else
        print('[MapBuilder] Item nicht in Config gefunden: ' .. tostring(itemName))
    end
    return false
end

-- Framework erkennen und initialisieren
CreateThread(function()
    -- ESX Integration
    if GetResourceState('es_extended') == 'started' then
        local ESX = exports['es_extended']:getSharedObject()
        itemSystem = 'esx'
        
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
        
        -- ESX Item Use Events
        RegisterNetEvent('esx:useItem')
        AddEventHandler('esx:useItem', function(itemName)
            handleItemUse(itemName)
        end)
        
        RegisterNetEvent('esx_inventory:useItem')
        AddEventHandler('esx_inventory:useItem', function(itemName)
            handleItemUse(itemName)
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
        
        print('[MapBuilder] ESX Integration aktiviert')
    end
    
    -- QBCore Integration
    if GetResourceState('qb-core') == 'started' then
        local QBCore = exports['qb-core']:GetCoreObject()
        itemSystem = 'qbcore'
        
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
        
        -- QBCore Item Use Events
        RegisterNetEvent('QBCore:Client:UseItem')
        AddEventHandler('QBCore:Client:UseItem', function(item)
            handleItemUse(item.name)
        end)
        
        RegisterNetEvent('qb-inventory:client:useItem')
        AddEventHandler('qb-inventory:client:useItem', function(item)
            handleItemUse(item.name)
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
        
        print('[MapBuilder] QBCore Integration aktiviert')
    end
    
    -- Kein Framework erkannt
    if not itemSystem then
        print('[MapBuilder] Kein unterstütztes Framework erkannt. Item-System deaktiviert.')
        
        -- Fallback: Items werden nicht verbraucht
        RegisterNetEvent('mapbuilder:useItem')
        AddEventHandler('mapbuilder:useItem', function(itemName)
            local source = source
            TriggerClientEvent('mapbuilder:itemUsed', source, itemName)
            TriggerClientEvent('mapbuilder:showNotification', source, 'Item verwendet: ' .. itemName, 'success')
        end)
    end
    
    -- Universelle Item-Use Events (für alle möglichen Inventar-Systeme)
    RegisterNetEvent('inventory:useItem')
    AddEventHandler('inventory:useItem', function(itemName)
        print('[MapBuilder] inventory:useItem Event: ' .. tostring(itemName))
        handleItemUse(itemName)
    end)
    
    RegisterNetEvent('inventory:client:useItem')
    AddEventHandler('inventory:client:useItem', function(item)
        print('[MapBuilder] inventory:client:useItem Event: ' .. tostring(item and item.name))
        if item and item.name then
            handleItemUse(item.name)
        end
    end)
    
    RegisterNetEvent('ox_inventory:useItem')
    AddEventHandler('ox_inventory:useItem', function(itemName)
        print('[MapBuilder] ox_inventory:useItem Event: ' .. tostring(itemName))
        handleItemUse(itemName)
    end)
    
    -- Weitere mögliche Item-Use Events
    RegisterNetEvent('esx:useItem')
    AddEventHandler('esx:useItem', function(itemName)
        print('[MapBuilder] esx:useItem Event: ' .. tostring(itemName))
        handleItemUse(itemName)
    end)
    
    RegisterNetEvent('QBCore:Client:UseItem')
    AddEventHandler('QBCore:Client:UseItem', function(item)
        print('[MapBuilder] QBCore:Client:UseItem Event: ' .. tostring(item and item.name))
        if item and item.name then
            handleItemUse(item.name)
        end
    end)
    
    -- Debug: Alle Events loggen
    AddEventHandler('onResourceStart', function(resourceName)
        if resourceName == GetCurrentResourceName() then
            print('[MapBuilder] Resource gestartet, Item-Use Events registriert')
        end
    end)
end)

-- Spieler Job abrufen (Client-seitig)
function getPlayerJob()
    if itemSystem == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()
        local playerData = ESX.GetPlayerData()
        if playerData and playerData.job then
            return playerData.job.name
        end
    elseif itemSystem == 'qbcore' then
        local QBCore = exports['qb-core']:GetCoreObject()
        local playerData = QBCore.Functions.GetPlayerData()
        if playerData and playerData.job then
            return playerData.job.name
        end
    end
    
    return 'unemployed'
end

-- Export für andere Scripts
exports('getItemSystem', function()
    return itemSystem
end)

exports('isItemSystemActive', function()
    return itemSystem ~= nil
end)

exports('getPlayerJob', getPlayerJob)
