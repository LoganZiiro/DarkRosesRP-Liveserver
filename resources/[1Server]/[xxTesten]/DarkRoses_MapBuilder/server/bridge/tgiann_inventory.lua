-- ════════════════════════════════════════════════════════════════════════════════════
-- TGIANN-INVENTORY AUTOMATIC BRIDGE
-- ════════════════════════════════════════════════════════════════════════════════════
-- Diese Datei integriert automatisch mit tgiann-inventory via ESX Standard-Exports
-- ════════════════════════════════════════════════════════════════════════════════════

-- Prüfen ob tgiann-inventory läuft
if GetResourceState('tgiann-inventory') ~= 'started' then
    print("^3[MapBuilder Bridge]^0 tgiann-inventory not detected, skipping bridge")
    return
end

print("^2[MapBuilder Bridge]^0 Loading tgiann-inventory integration...")

-- ESX laden
local ESX = nil
if GetResourceState('es_extended') == 'started' then
    ESX = exports['es_extended']:getSharedObject()
    print("^2[MapBuilder Bridge]^0 ESX detected, using ESX.RegisterUsableItem")
end

-- Sammle alle MapBuilder Items aus der Config
local function getMapBuilderItems()
    local items = {}
    if Config.enableItemSystem and Config.itemGroups then
        for itemName, _ in pairs(Config.itemGroups) do
            items[itemName] = true
        end
    end
    return items
end

local mapBuilderItems = getMapBuilderItems()
local itemCount = 0
for _ in pairs(mapBuilderItems) do itemCount = itemCount + 1 end

if itemCount == 0 then
    print("^3[MapBuilder Bridge]^0 No items configured in Config.itemGroups")
    return
end

-- HAUPT-METHODE: ESX Standard Export (funktioniert mit tgiann-inventory)
if ESX then
    for itemName, _ in pairs(mapBuilderItems) do
        ESX.RegisterUsableItem(itemName, function(source)
            print(string.format("^2[MapBuilder Bridge]^0 [ESX] Player %s (%s) used MapBuilder item: %s", 
                GetPlayerName(source), source, itemName))
            TriggerClientEvent('glitch-mapbuilder:useItem', source, itemName)
        end)
    end
    
    print(string.format("^2[MapBuilder Bridge]^0 Successfully registered %d items via ESX.RegisterUsableItem!", itemCount))
else
    print("^3[MapBuilder Bridge]^0 ESX not found, trying alternative methods...")
    
    -- FALLBACK 1: Event-basiert (für neuere tgiann-inventory Versionen ohne ESX)
    RegisterNetEvent("tgiann-inventory:server:UseItem", function(itemName)
        local src = source
        
        if mapBuilderItems[itemName] then
            print(string.format("^2[MapBuilder Bridge]^0 [Event] Player %s (%s) used MapBuilder item: %s", 
                GetPlayerName(src), src, itemName))
            TriggerClientEvent('glitch-mapbuilder:useItem', src, itemName)
        end
    end)
    
    -- FALLBACK 2: Direkter Callback
    for itemName, _ in pairs(mapBuilderItems) do
        RegisterNetEvent("inventory:useItem:" .. itemName, function()
            local src = source
            print(string.format("^2[MapBuilder Bridge]^0 [Direct] Player %s used MapBuilder item: %s", 
                src, itemName))
            TriggerClientEvent('glitch-mapbuilder:useItem', src, itemName)
        end)
    end
    
    print(string.format("^2[MapBuilder Bridge]^0 Registered %d items via fallback methods", itemCount))
end

-- Debug: Liste alle registrierten Items
if Config.Debug then
    local itemList = ""
    for itemName, _ in pairs(mapBuilderItems) do
        itemList = itemList .. itemName .. ", "
    end
    itemList = itemList:sub(1, -3)
    print(string.format("^2[MapBuilder Bridge]^0 Registered items: %s", itemList))
    print(string.format("^3[MapBuilder Bridge DEBUG]^0 Method: %s", ESX and "ESX.RegisterUsableItem" or "Event-based fallback"))
end

