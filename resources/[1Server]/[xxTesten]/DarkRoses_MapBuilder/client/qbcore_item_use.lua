-- QBCore Item-Use Integration für DarkRoses MapBuilder
-- Diese Datei macht die Items direkt in QBCore nutzbar

if GetResourceState('qb-core') == 'started' then
    print('[MapBuilder] QBCore Item-Use Integration wird geladen')
    
    -- QBCore Item-Use Event Handler
    RegisterNetEvent('QBCore:Client:UseItem')
    AddEventHandler('QBCore:Client:UseItem', function(item)
        print('[MapBuilder] QBCore Item Use: ' .. tostring(item and item.name))
        
        -- Prüfe ob es ein MapBuilder Item ist
        if item and item.name and Config.Items[item.name] then
            print('[MapBuilder] MapBuilder Item erkannt, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', item.name)
        end
    end)
    
    -- QBCore Inventory Item-Use Event Handler
    RegisterNetEvent('qb-inventory:client:useItem')
    AddEventHandler('qb-inventory:client:useItem', function(item)
        print('[MapBuilder] QBCore Inventory Item Use: ' .. tostring(item and item.name))
        
        -- Prüfe ob es ein MapBuilder Item ist
        if item and item.name and Config.Items[item.name] then
            print('[MapBuilder] MapBuilder Item erkannt, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', item.name)
        end
    end)
    
    print('[MapBuilder] QBCore Item-Use Integration geladen')
else
    print('[MapBuilder] QBCore nicht gefunden - Item-Use Integration übersprungen')
end
