-- ════════════════════════════════════════════════════════════════════════════════════
-- OX_INVENTORY AUTOMATIC BRIDGE
-- ════════════════════════════════════════════════════════════════════════════════════

if GetResourceState('ox_inventory') ~= 'started' then
    DebugPrint("^3[MapBuilder Bridge]^0 ox_inventory not detected, skipping bridge")
    return
end

DebugPrint("^2[MapBuilder Bridge]^0 Loading ox_inventory integration...")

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

-- Registriere Items mit ox_inventory
for _, itemName in ipairs(mapBuilderItems) do
    exports.ox_inventory:registerUsableItem(itemName, function(playerId, slotId, metadata)
        DebugPrint(string.format("^2[MapBuilder Bridge]^0 Player %s used MapBuilder item: %s", 
            playerId, itemName))
        TriggerClientEvent('glitch-mapbuilder:useItem', playerId, itemName)
    end)
end

DebugPrint(string.format("^2[MapBuilder Bridge]^0 ox_inventory integration loaded! (%d items registered)", #mapBuilderItems))

if Config.Debug then
    local itemList = table.concat(mapBuilderItems, ", ")
    DebugPrint(string.format("^2[MapBuilder Bridge]^0 Registered items: %s", itemList))
end

