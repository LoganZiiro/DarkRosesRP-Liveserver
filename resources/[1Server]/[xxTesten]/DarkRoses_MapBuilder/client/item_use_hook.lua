-- Item-Use Hook System für DarkRoses MapBuilder
-- Fängt alle möglichen Item-Use Events ab und öffnet den Mapper

local itemUseHooks = {}

-- Hook für ESX
if GetResourceState('es_extended') == 'started' then
    print('[MapBuilder] ESX erkannt - Item-Use Hooks werden registriert')
    
    -- ESX Standard Item Use
    RegisterNetEvent('esx:useItem')
    AddEventHandler('esx:useItem', function(itemName)
        print('[MapBuilder] ESX Item Use Event: ' .. tostring(itemName))
        if Config.Items[itemName] then
            print('[MapBuilder] ESX Item gefunden, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', itemName)
        end
    end)
    
    -- ESX Inventory Item Use
    RegisterNetEvent('esx_inventory:useItem')
    AddEventHandler('esx_inventory:useItem', function(itemName)
        print('[MapBuilder] ESX Inventory Item Use Event: ' .. tostring(itemName))
        if Config.Items[itemName] then
            print('[MapBuilder] ESX Inventory Item gefunden, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', itemName)
        end
    end)
    
    -- ESX Legacy Support
    RegisterNetEvent('esx:useItem')
    AddEventHandler('esx:useItem', function(itemName)
        print('[MapBuilder] ESX Legacy Item Use Event: ' .. tostring(itemName))
        if Config.Items[itemName] then
            print('[MapBuilder] ESX Legacy Item gefunden, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', itemName)
        end
    end)
end

-- Hook für QBCore
if GetResourceState('qb-core') == 'started' then
    print('[MapBuilder] QBCore erkannt - Item-Use Hooks werden registriert')
    
    -- QBCore Standard Item Use
    RegisterNetEvent('QBCore:Client:UseItem')
    AddEventHandler('QBCore:Client:UseItem', function(item)
        print('[MapBuilder] QBCore Item Use Event: ' .. tostring(item and item.name))
        if item and item.name and Config.Items[item.name] then
            print('[MapBuilder] QBCore Item gefunden, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', item.name)
        end
    end)
    
    -- QBCore Inventory Item Use
    RegisterNetEvent('qb-inventory:client:useItem')
    AddEventHandler('qb-inventory:client:useItem', function(item)
        print('[MapBuilder] QBCore Inventory Item Use Event: ' .. tostring(item and item.name))
        if item and item.name and Config.Items[item.name] then
            print('[MapBuilder] QBCore Inventory Item gefunden, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', item.name)
        end
    end)
end

-- Universelle Hooks für alle möglichen Inventar-Systeme
local universalEvents = {
    'inventory:useItem',
    'inventory:client:useItem',
    'ox_inventory:useItem',
    'item:use',
    'item:client:use',
    'useItem',
    'client:useItem',
    'inventory:itemUsed',
    'inventory:client:itemUsed'
}

for _, eventName in ipairs(universalEvents) do
    RegisterNetEvent(eventName)
    AddEventHandler(eventName, function(itemNameOrData)
        local itemName = itemNameOrData
        if type(itemNameOrData) == 'table' and itemNameOrData.name then
            itemName = itemNameOrData.name
        end
        
        print('[MapBuilder] Universal Event: ' .. eventName .. ' mit Item: ' .. tostring(itemName))
        if Config.Items[itemName] then
            print('[MapBuilder] Universal Item gefunden, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', itemName)
        end
    end)
end

-- Debug: Alle Events loggen
CreateThread(function()
    Wait(2000) -- Warte 2 Sekunden nach dem Start
    print('[MapBuilder] Item-Use Hooks geladen')
    print('[MapBuilder] Verfügbare Items:')
    for itemName, itemData in pairs(Config.Items) do
        print('[MapBuilder] - ' .. itemName .. ' (' .. itemData.name .. ')')
    end
end)

-- Test Command für Item-Use
RegisterCommand('testitemuse', function(source, args)
    if args[1] then
        print('[MapBuilder] Test Item Use: ' .. args[1])
        TriggerEvent('mapbuilder:openMapper', args[1])
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"MapBuilder", "Verwendung: /testitemuse [itemname]"}
        })
    end
end)
