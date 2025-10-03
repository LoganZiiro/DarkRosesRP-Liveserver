-- ESX Item-Use Integration für DarkRoses MapBuilder
-- Diese Datei macht die Items direkt in ESX nutzbar

if GetResourceState('es_extended') == 'started' then
    print('[MapBuilder] ESX Item-Use Integration wird geladen')
    
    -- ESX Item-Use Event Handler
    RegisterNetEvent('esx:useItem')
    AddEventHandler('esx:useItem', function(itemName)
        print('[MapBuilder] ESX Item Use: ' .. tostring(itemName))
        
        -- Prüfe ob es ein MapBuilder Item ist
        if Config.Items[itemName] then
            print('[MapBuilder] MapBuilder Item erkannt, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', itemName)
        end
    end)
    
    -- ESX Inventory Item-Use Event Handler
    RegisterNetEvent('esx_inventory:useItem')
    AddEventHandler('esx_inventory:useItem', function(itemName)
        print('[MapBuilder] ESX Inventory Item Use: ' .. tostring(itemName))
        
        -- Prüfe ob es ein MapBuilder Item ist
        if Config.Items[itemName] then
            print('[MapBuilder] MapBuilder Item erkannt, öffne Mapper')
            TriggerEvent('mapbuilder:openMapper', itemName)
        end
    end)
    
    print('[MapBuilder] ESX Item-Use Integration geladen')
else
    print('[MapBuilder] ESX nicht gefunden - Item-Use Integration übersprungen')
end
