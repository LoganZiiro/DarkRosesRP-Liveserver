-- Item-Use Funktionen für DarkRoses MapBuilder
-- Diese Funktionen werden direkt von ESX/QBCore aufgerufen

-- ESX Item-Use Funktionen
if GetResourceState('es_extended') == 'started' then
    print('[MapBuilder] ESX Item-Use Funktionen werden registriert')
    
    -- Rampen Item
    RegisterNetEvent('esx:useItem')
    AddEventHandler('esx:useItem', function(itemName)
        if itemName == 'ramp' then
            TriggerEvent('mapbuilder:openMapper', 'ramp')
        elseif itemName == 'barrier' then
            TriggerEvent('mapbuilder:openMapper', 'barrier')
        elseif itemName == 'cone' then
            TriggerEvent('mapbuilder:openMapper', 'cone')
        elseif itemName == 'single_ramp' then
            TriggerEvent('mapbuilder:openMapper', 'single_ramp')
        elseif itemName == 'single_barrier' then
            TriggerEvent('mapbuilder:openMapper', 'single_barrier')
        elseif itemName == 'single_cone' then
            TriggerEvent('mapbuilder:openMapper', 'single_cone')
        end
    end)
end

-- QBCore Item-Use Funktionen
if GetResourceState('qb-core') == 'started' then
    print('[MapBuilder] QBCore Item-Use Funktionen werden registriert')
    
    -- QBCore Item-Use Events
    RegisterNetEvent('QBCore:Client:UseItem')
    AddEventHandler('QBCore:Client:UseItem', function(item)
        if item.name == 'ramp' then
            TriggerEvent('mapbuilder:openMapper', 'ramp')
        elseif item.name == 'barrier' then
            TriggerEvent('mapbuilder:openMapper', 'barrier')
        elseif item.name == 'cone' then
            TriggerEvent('mapbuilder:openMapper', 'cone')
        elseif item.name == 'single_ramp' then
            TriggerEvent('mapbuilder:openMapper', 'single_ramp')
        elseif item.name == 'single_barrier' then
            TriggerEvent('mapbuilder:openMapper', 'single_barrier')
        elseif item.name == 'single_cone' then
            TriggerEvent('mapbuilder:openMapper', 'single_cone')
        end
    end)
end

-- Alternative: Direkte Item-Use Funktionen (falls die Events nicht funktionieren)
local function useMapBuilderItem(itemName)
    if Config.Items[itemName] then
        print('[MapBuilder] Item verwendet: ' .. itemName)
        TriggerEvent('mapbuilder:openMapper', itemName)
        return true
    end
    return false
end

-- Export für andere Scripts
exports('useMapBuilderItem', useMapBuilderItem)
