-- Item-Use Hooks für verschiedene Inventar-Systeme
-- Diese Datei fängt alle möglichen Item-Use Events ab

local itemHooks = {}

-- Hook für ESX
if GetResourceState('es_extended') == 'started' then
    -- ESX Standard Item Use
    RegisterNetEvent('esx:useItem')
    AddEventHandler('esx:useItem', function(itemName)
        print('[MapBuilder] ESX Item Use: ' .. tostring(itemName))
        if Config.Items[itemName] then
            print('[MapBuilder] ESX Item gefunden, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', itemName)
        else
            print('[MapBuilder] ESX Item nicht in Config: ' .. tostring(itemName))
        end
    end)
    
    -- ESX Inventory Item Use
    RegisterNetEvent('esx_inventory:useItem')
    AddEventHandler('esx_inventory:useItem', function(itemName)
        print('[MapBuilder] ESX Inventory Item Use: ' .. tostring(itemName))
        if Config.Items[itemName] then
            print('[MapBuilder] ESX Inventory Item gefunden, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', itemName)
        else
            print('[MapBuilder] ESX Inventory Item nicht in Config: ' .. tostring(itemName))
        end
    end)
    
    print('[MapBuilder] ESX Item Hooks registriert')
end

-- Hook für QBCore
if GetResourceState('qb-core') == 'started' then
    -- QBCore Standard
    RegisterNetEvent('QBCore:Client:UseItem')
    AddEventHandler('QBCore:Client:UseItem', function(item)
        print('[MapBuilder] QBCore Item Use: ' .. tostring(item and item.name))
        if item and item.name and Config.Items[item.name] then
            TriggerEvent('mapbuilder:openMapper', item.name)
        end
    end)
    
    -- QBCore Inventory
    RegisterNetEvent('qb-inventory:client:useItem')
    AddEventHandler('qb-inventory:client:useItem', function(item)
        print('[MapBuilder] QBCore Inventory Item Use: ' .. tostring(item and item.name))
        if item and item.name and Config.Items[item.name] then
            TriggerEvent('mapbuilder:openMapper', item.name)
        end
    end)
    
    print('[MapBuilder] QBCore Item Hooks registriert')
end

-- Hook für ox_inventory
if GetResourceState('ox_inventory') == 'started' then
    RegisterNetEvent('ox_inventory:useItem')
    AddEventHandler('ox_inventory:useItem', function(itemName)
        print('[MapBuilder] ox_inventory Item Use: ' .. tostring(itemName))
        if Config.Items[itemName] then
            TriggerEvent('mapbuilder:openMapper', itemName)
        end
    end)
    
    print('[MapBuilder] ox_inventory Item Hooks registriert')
end

-- Universelle Hooks (für unbekannte Systeme)
RegisterNetEvent('inventory:useItem')
AddEventHandler('inventory:useItem', function(itemName)
    print('[MapBuilder] Universal inventory:useItem: ' .. tostring(itemName))
    if Config.Items[itemName] then
        TriggerEvent('mapbuilder:openMapper', itemName)
    end
end)

RegisterNetEvent('inventory:client:useItem')
AddEventHandler('inventory:client:useItem', function(item)
    print('[MapBuilder] Universal inventory:client:useItem: ' .. tostring(item and item.name))
    if item and item.name and Config.Items[item.name] then
        TriggerEvent('mapbuilder:openMapper', item.name)
    end
end)

-- Universeller Item-Use Hook (fängt alle Events ab)
local function universalItemUse(itemName)
    print('[MapBuilder] Universal Item Use: ' .. tostring(itemName))
    if Config.Items[itemName] then
        print('[MapBuilder] Item gefunden, öffne Mapper')
        -- Direkt den Mapper öffnen
        TriggerEvent('mapbuilder:openMapper', itemName)
        return true
    else
        print('[MapBuilder] Item nicht in Config: ' .. tostring(itemName))
        return false
    end
end

-- Alle möglichen Item-Use Events abfangen
local itemUseEvents = {
    'esx:useItem',
    'esx_inventory:useItem',
    'QBCore:Client:UseItem',
    'qb-inventory:client:useItem',
    'ox_inventory:useItem',
    'inventory:useItem',
    'inventory:client:useItem',
    'item:use',
    'item:client:use',
    'useItem',
    'client:useItem'
}

for _, eventName in ipairs(itemUseEvents) do
    RegisterNetEvent(eventName)
    AddEventHandler(eventName, function(itemNameOrData)
        local itemName = itemNameOrData
        if type(itemNameOrData) == 'table' and itemNameOrData.name then
            itemName = itemNameOrData.name
        end
        print('[MapBuilder] Event gefeuert: ' .. eventName .. ' mit Item: ' .. tostring(itemName))
        universalItemUse(itemName)
    end)
end

-- Debug: Alle Events loggen
CreateThread(function()
    Wait(5000) -- Warte 5 Sekunden nach dem Start
    print('[MapBuilder] Item Hooks geladen. Verfügbare Items:')
    for itemName, itemData in pairs(Config.Items) do
        print('[MapBuilder] - ' .. itemName .. ' (' .. itemData.name .. ')')
    end
    print('[MapBuilder] Registrierte Events: ' .. table.concat(itemUseEvents, ', '))
end)
