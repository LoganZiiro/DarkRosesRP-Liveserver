-- Server-seitige Item-Integration für DarkRoses MapBuilder
-- Unterstützt ESX und QBCore

local itemSystem = nil

-- Framework erkennen und initialisieren
CreateThread(function()
    -- ESX Integration
    if GetResourceState('es_extended') == 'started' then
        itemSystem = 'esx'
        print('[MapBuilder] ESX Server Integration aktiviert')
    end
    
    -- QBCore Integration
    if GetResourceState('qb-core') == 'started' then
        itemSystem = 'qbcore'
        print('[MapBuilder] QBCore Server Integration aktiviert')
    end
    
    -- Kein Framework erkannt
    if not itemSystem then
        print('[MapBuilder] Kein unterstütztes Framework erkannt. Server Item-System deaktiviert.')
    end
end)

-- Spieler Job abrufen (Server-seitig)
function getPlayerJob(source)
    if itemSystem == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer and xPlayer.job then
            return xPlayer.job.name
        end
    elseif itemSystem == 'qbcore' then
        local QBCore = exports['qb-core']:GetCoreObject()
        local Player = QBCore.Functions.GetPlayer(source)
        if Player and Player.PlayerData.job then
            return Player.PlayerData.job.name
        end
    end
    
    return 'unemployed'
end

-- Item verwenden (Server-seitig)
function useItem(source, itemName)
    if itemSystem == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if xPlayer then
            local item = xPlayer.getInventoryItem(itemName)
            if item and item.count > 0 then
                xPlayer.removeInventoryItem(itemName, 1)
                return true, item.label
            end
        end
    elseif itemSystem == 'qbcore' then
        local QBCore = exports['qb-core']:GetCoreObject()
        local Player = QBCore.Functions.GetPlayer(source)
        
        if Player then
            local item = Player.Functions.GetItemByName(itemName)
            if item and item.amount > 0 then
                Player.Functions.RemoveItem(itemName, 1)
                return true, item.label
            end
        end
    end
    
    return false, nil
end

-- Item zurückgeben (Server-seitig)
function returnItem(source, itemName)
    if itemSystem == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if xPlayer then
            xPlayer.addInventoryItem(itemName, 1)
            local item = xPlayer.getInventoryItem(itemName)
            return true, item and item.label or itemName
        end
    elseif itemSystem == 'qbcore' then
        local QBCore = exports['qb-core']:GetCoreObject()
        local Player = QBCore.Functions.GetPlayer(source)
        
        if Player then
            Player.Functions.AddItem(itemName, 1)
            local item = Player.Functions.GetItemByName(itemName)
            return true, item and item.label or itemName
        end
    end
    
    return false, itemName
end

-- Export für andere Scripts
exports('getItemSystem', function()
    return itemSystem
end)

exports('isItemSystemActive', function()
    return itemSystem ~= nil
end)

exports('getPlayerJob', getPlayerJob)
exports('useItem', useItem)
exports('returnItem', returnItem)
