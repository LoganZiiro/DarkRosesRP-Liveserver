-- ════════════════════════════════════════════════════════════════════════════════════
-- QB/PS-INVENTORY AUTOMATIC BRIDGE
-- ════════════════════════════════════════════════════════════════════════════════════

local QBCore = nil

-- Prüfe auf QBCore
if GetResourceState('qb-core') == 'started' then
    QBCore = exports['qb-core']:GetCoreObject()
elseif GetResourceState('qbx_core') == 'started' then
    -- QBOX Support
    DebugPrint("^3[MapBuilder Bridge]^0 QBOX detected, but using event-based method")
end

if not QBCore and GetResourceState('qb-inventory') ~= 'started' and GetResourceState('ps-inventory') ~= 'started' then
    DebugPrint("^3[MapBuilder Bridge]^0 QB/PS-Inventory not detected, skipping bridge")
    return
end

DebugPrint("^2[MapBuilder Bridge]^0 Loading QB/PS-Inventory integration...")

-- Sammle alle MapBuilder Items
local function getMapBuilderItems()
    local items = {}
    if Config.enableItemSystem and Config.itemGroups then
        for itemName, _ in pairs(Config.itemGroups) do
            table.insert(items, itemName)
        end
    end
    return items
end

local mapBuilderItems = getMapBuilderItems()

if #mapBuilderItems == 0 then
    DebugPrint("^3[MapBuilder Bridge]^0 No items configured in Config.itemGroups")
    return
end

-- Registriere Items
if QBCore then
    for _, itemName in ipairs(mapBuilderItems) do
        QBCore.Functions.CreateUseableItem(itemName, function(source, item)
            DebugPrint(string.format("^2[MapBuilder Bridge]^0 Player %s used MapBuilder item: %s", 
                source, itemName))
            TriggerClientEvent('glitch-mapbuilder:useItem', source, itemName)
        end)
    end
    
    DebugPrint(string.format("^2[MapBuilder Bridge]^0 QBCore inventory integration loaded! (%d items)", #mapBuilderItems))
else
    -- Fallback für Inventare ohne QBCore-Objekt
    DebugPrint("^3[MapBuilder Bridge]^0 Using event-based method for inventory")
end

if Config.Debug then
    local itemList = table.concat(mapBuilderItems, ", ")
    DebugPrint(string.format("^2[MapBuilder Bridge]^0 Registered items: %s", itemList))
end

