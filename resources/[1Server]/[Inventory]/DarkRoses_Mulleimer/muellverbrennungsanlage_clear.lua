-- clear_muellverbrennungsanlage.lua
-- This script processes items in the "muellverbrennungsanlage" stash
-- It removes items older than 7 days using a separate tracking table

ESX = exports.es_extended:getSharedObject()
local Debug = true -- Set to true to enable debug messages
local CheckInterval = 10 * 60 * 1000 -- 10 minutes in milliseconds
local StashName = "muellverbrennungsanlage"
local ItemDuration = 7 * 24 * 60 * 60 -- 7 days in seconds

-- Function to log debug messages
local function DebugLog(message)
    if Debug then
        print("[DarkRoses_Mulleimer] DEBUG: " .. message)
    end
end

-- Function to get current Unix timestamp
local function GetCurrentTimestamp()
    return os.time()
end

-- Function to generate a unique item ID
local function GenerateUniqueItemID(item)
    local baseString = item.name .. item.slot .. os.time() .. math.random(1000, 9999)
    local hash = 0
    for i = 1, #baseString do
        hash = ((hash << 5) - hash) + string.byte(baseString, i)
        hash = hash & hash
    end
    return "item_" .. hash
end

local function EnsureTrackingTableExists()
    MySQL.Async.execute([[CREATE TABLE IF NOT EXISTS muellverbrennung_tracking (
        id VARCHAR(255) PRIMARY KEY,
        stash_name VARCHAR(255) NOT NULL,
        item_data TEXT NOT NULL,
        slot INT NOT NULL,
        timestamp INT NOT NULL,
        INDEX (stash_name, timestamp)
    )]], {})
end

local function GetStashItems(stashName)
    local result = MySQL.Sync.fetchAll('SELECT items FROM tgiann_inventory_stashitems WHERE stash = ?', {stashName})
    if result and result[1] and result[1].items then
        return json.decode(result[1].items)
    end
    return {}
end

local function UpdateStashItems(stashName, items)
    MySQL.Async.execute('UPDATE tgiann_inventory_stashitems SET items = ? WHERE stash = ?', {json.encode(items), stashName})
end

local function TrackNewItems()
    DebugLog("Scanning for new items in " .. StashName)
    local stashItems = GetStashItems(StashName)
    local currentTime = GetCurrentTimestamp()
    local trackedCount = 0

    for slot, item in pairs(stashItems) do
        local numericSlot = tonumber(slot)
        if item ~= nil then
            local existingItem = MySQL.Sync.fetchAll(
                'SELECT id FROM muellverbrennung_tracking WHERE stash_name = ? AND slot = ? AND item_data LIKE ?',
                {StashName, numericSlot, '%"name":"' .. item.name .. '"%'}
            )
            if #existingItem == 0 then
                local uniqueID = GenerateUniqueItemID(item)
                MySQL.Async.execute(
                    'INSERT INTO muellverbrennung_tracking (id, stash_name, item_data, slot, timestamp) VALUES (?, ?, ?, ?, ?)',
                    {uniqueID, StashName, json.encode(item), numericSlot, currentTime}
                )
                trackedCount = trackedCount + 1
                DebugLog("Added tracking for item: " .. item.name .. " in slot " .. slot .. " with ID " .. uniqueID)
            end
        end
    end

    if trackedCount > 0 then
        DebugLog("Added tracking for " .. trackedCount .. " new items")
    end
end

local function CleanupOldItems()
    DebugLog("Starting cleanup of old items")
    local currentTime = GetCurrentTimestamp()
    local expirationTime = currentTime - ItemDuration

    local itemsToRemove = MySQL.Sync.fetchAll(
        'SELECT id, stash_name, item_data, slot FROM muellverbrennung_tracking WHERE timestamp < ? AND stash_name = ?',
        {expirationTime, StashName}
    )

    if #itemsToRemove == 0 then
        DebugLog("No items to remove")
        return
    end

    DebugLog("Found " .. #itemsToRemove .. " items to potentially remove")
    local stashItems = GetStashItems(StashName)
    local removedItems = {}

    for _, item in ipairs(itemsToRemove) do
        local slotStr = tostring(item.slot)
        local itemData = json.decode(item.item_data)

        if stashItems[slotStr] and stashItems[slotStr].name == itemData.name then
            DebugLog("Removing item: " .. itemData.name .. " from slot " .. slotStr)
            stashItems[slotStr] = nil
            table.insert(removedItems, item.id)
        end
    end

    if #removedItems > 0 then
        UpdateStashItems(StashName, stashItems)
        DebugLog("Removed " .. #removedItems .. " items from stash")
        for _, id in ipairs(removedItems) do
            MySQL.Async.execute('DELETE FROM muellverbrennung_tracking WHERE id = ?', {id})
        end
        print("[DarkRoses_Mulleimer] " .. #removedItems .. " items have been automatically removed from the muellverbrennungsanlage after 7 days")
    end
end

local function CleanupTrackingTable()
    DebugLog("Starting cleanup of tracking table")
    local stashItems = GetStashItems(StashName)
    local trackedItems = MySQL.Sync.fetchAll(
        'SELECT id, slot FROM muellverbrennung_tracking WHERE stash_name = ?', {StashName}
    )

    local removedCount = 0
    for _, item in ipairs(trackedItems) do
        local slotStr = tostring(item.slot)
        if not stashItems[slotStr] then
            MySQL.Async.execute('DELETE FROM muellverbrennung_tracking WHERE id = ?', {item.id})
            removedCount = removedCount + 1
        end
    end

    if removedCount > 0 then
        DebugLog("Removed tracking for " .. removedCount .. " items no longer in stash")
    end
end

local function ProcessStash()
    DebugLog("Starting stash processing")
    EnsureTrackingTableExists()
    TrackNewItems()
    CleanupOldItems()
    CleanupTrackingTable()
    DebugLog("Stash processing complete")
end

CreateThread(function()
    DebugLog("Clear muellverbrennungsanlage script started")
    Wait(10000)
    EnsureTrackingTableExists()
    while true do
        ProcessStash()
        Wait(CheckInterval)
    end
end)

RegisterCommand('forceprocessmuell', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        ProcessStash()
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Stash wurde erfolgreich verarbeitet", "success", 5000)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Du hast keine Berechtigung dafür", "error", 5000)
    end
end, false)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    Wait(5000)
    ProcessStash()
end)

RegisterCommand('checkmuellitem', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        local slot = tonumber(args[1])
        if not slot then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Bitte gib einen Slot an: /checkmuellitem [Slot]", "error", 5000)
            return
        end

        local stashItems = GetStashItems(StashName)
        local slotStr = tostring(slot)

        if not stashItems[slotStr] then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Kein Item in Slot " .. slot, "error", 5000)
            return
        end

        local trackingInfo = MySQL.Sync.fetchAll(
            'SELECT timestamp FROM muellverbrennung_tracking WHERE stash_name = ? AND slot = ?',
            {StashName, slot}
        )

        if #trackingInfo == 0 then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Keine Tracking-Info für Item in Slot " .. slot, "warning", 5000)
            return
        end

        local currentTime = GetCurrentTimestamp()
        local itemTime = trackingInfo[1].timestamp
        local timeElapsed = currentTime - itemTime
        local timeLeft = ItemDuration - timeElapsed
        local daysLeft = math.ceil(timeLeft / (24 * 60 * 60))

        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage",
            "Item in Slot " .. slot .. " wird in " .. daysLeft .. " Tagen gelöscht",
            "primary", 5000)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Du hast keine Berechtigung dafür", "error", 5000)
    end
end, false)

RegisterCommand('clearmuellstash', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        UpdateStashItems(StashName, {})
        MySQL.Async.execute('DELETE FROM muellverbrennung_tracking WHERE stash_name = ?', {StashName})
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage",
            "Stash wurde komplett geleert und Tracking zurückgesetzt",
            "success", 5000)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Du hast keine Berechtigung dafür", "error", 5000)
    end
end, false)
