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
    -- Create a unique ID based on item properties and current time for extra uniqueness
    local baseString = item.name .. item.slot .. os.time() .. math.random(1000, 9999)
    
    -- Simple hash function to create a shorter ID
    local hash = 0
    for i = 1, #baseString do
        hash = ((hash << 5) - hash) + string.byte(baseString, i)
        hash = hash & hash -- Convert to 32bit integer
    end
    
    return "item_" .. hash
end

-- Function to ensure the tracking table exists
local function EnsureTrackingTableExists()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS muellverbrennung_tracking (
            id VARCHAR(255) PRIMARY KEY,
            stash_name VARCHAR(255) NOT NULL,
            item_data TEXT NOT NULL,
            slot INT NOT NULL,
            timestamp INT NOT NULL,
            INDEX (stash_name, timestamp)
        )
    ]], {})
end

-- Function to get items from stash
local function GetStashItems(stashName)
    local result = MySQL.Sync.fetchAll('SELECT items FROM tgiann_inventory_stashitems WHERE stash = ?', {stashName})
    if result and result[1] and result[1].items then
        return json.decode(result[1].items)
    end
    return {}
end

-- Function to update items in stash
local function UpdateStashItems(stashName, items)
    MySQL.Async.execute('UPDATE tgiann_inventory_stashitems SET items = ? WHERE stash = ?', {json.encode(items), stashName})
end

-- Function to track new items in the stash
local function TrackNewItems()
    DebugLog("Scanning for new items in " .. StashName)
    
    -- Get current items in stash
    local stashItems = GetStashItems(StashName)
    local currentTime = GetCurrentTimestamp()
    local trackedCount = 0
    
    -- Process each item in the stash
    for slot, item in pairs(stashItems) do
        if item ~= nil then
            -- Check if this item is already tracked
            local existingItem = MySQL.Sync.fetchAll(
                'SELECT id FROM muellverbrennung_tracking WHERE stash_name = ? AND slot = ? AND item_data LIKE ?', 
                {StashName, slot, '%"name":"' .. item.name .. '"%'}
            )
            
            if #existingItem == 0 then
                -- This is a new item that needs tracking
                local uniqueID = GenerateUniqueItemID(item)
                
                -- Insert into tracking table
                MySQL.Async.execute(
                    'INSERT INTO muellverbrennung_tracking (id, stash_name, item_data, slot, timestamp) VALUES (?, ?, ?, ?, ?)',
                    {uniqueID, StashName, json.encode(item), slot, currentTime}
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

-- Function to clean up old items
local function CleanupOldItems()
    DebugLog("Starting cleanup of old items")
    
    -- Get current timestamp
    local currentTime = GetCurrentTimestamp()
    local expirationTime = currentTime - ItemDuration
    
    -- Find items that need to be removed (older than 7 days)
    local itemsToRemove = MySQL.Sync.fetchAll(
        'SELECT id, stash_name, item_data, slot FROM muellverbrennung_tracking WHERE timestamp < ? AND stash_name = ?',
        {expirationTime, StashName}
    )
    
    if #itemsToRemove == 0 then
        DebugLog("No items to remove")
        return
    end
    
    DebugLog("Found " .. #itemsToRemove .. " items to potentially remove")
    
    -- Get current stash items
    local stashItems = GetStashItems(StashName)
    local removedItems = {}
    
    -- Check each expired item to see if it's still in the same slot
    for _, item in ipairs(itemsToRemove) do
        local slot = item.slot
        local itemData = json.decode(item.item_data)
        
        if stashItems[slot] and stashItems[slot].name == itemData.name then
            -- Item is still in the same slot, mark for removal
            DebugLog("Removing item: " .. itemData.name .. " from slot " .. slot)
            stashItems[slot] = nil
            table.insert(removedItems, item.id)
        end
    end
    
    -- If items were removed, update the stash
    if #removedItems > 0 then
        UpdateStashItems(StashName, stashItems)
        DebugLog("Removed " .. #removedItems .. " items from stash")
        
        -- Delete the tracking records for removed items
        for _, id in ipairs(removedItems) do
            MySQL.Async.execute('DELETE FROM muellverbrennung_tracking WHERE id = ?', {id})
        end
        
        print("[DarkRoses_Mulleimer] " .. #removedItems .. " items have been automatically removed from the muellverbrennungsanlage after 7 days")
    end
end

-- Function to clean up tracking for items no longer in the stash
local function CleanupTrackingTable()
    DebugLog("Starting cleanup of tracking table")
    
    -- Get current stash items
    local stashItems = GetStashItems(StashName)
    
    -- Get all tracked items
    local trackedItems = MySQL.Sync.fetchAll(
        'SELECT id, slot FROM muellverbrennung_tracking WHERE stash_name = ?',
        {StashName}
    )
    
    local removedCount = 0
    
    -- Check if tracked items are still in the stash
    for _, item in ipairs(trackedItems) do
        local slot = item.slot
        
        if not stashItems[slot] then
            -- This slot is empty or has different item, remove tracking
            MySQL.Async.execute('DELETE FROM muellverbrennung_tracking WHERE id = ?', {item.id})
            removedCount = removedCount + 1
        end
    end
    
    if removedCount > 0 then
        DebugLog("Removed tracking for " .. removedCount .. " items no longer in stash")
    end
end

-- Main function to process all stash operations
local function ProcessStash()
    DebugLog("Starting stash processing")
    
    -- Ensure the tracking table exists
    EnsureTrackingTableExists()
    
    -- Track any new items
    TrackNewItems()
    
    -- Remove old items
    CleanupOldItems()
    
    -- Clean up tracking table for items no longer in stash
    CleanupTrackingTable()
    
    DebugLog("Stash processing complete")
end

-- Main thread that runs periodically
CreateThread(function()
    DebugLog("Clear muellverbrennungsanlage script started")
    
    -- Wait for server to fully initialize
    Wait(10000)
    
    -- Ensure the tracking table exists at startup
    EnsureTrackingTableExists()
    
    while true do
        ProcessStash()
        
        -- Run the check every 10 minutes
        Wait(CheckInterval)
    end
end)

-- Register a server command to force process (for admin use)
RegisterCommand('forceprocessmuell', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    -- Check if player has admin permissions
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        ProcessStash()
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Stash wurde erfolgreich verarbeitet", "success", 5000)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Du hast keine Berechtigung dafür", "error", 5000)
    end
end, false)

-- Process stash items on resource start
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end
    
    -- Wait for the database to be ready
    Wait(5000)
    ProcessStash()
end)

-- Command to check how many days an item has left (for admin use)
RegisterCommand('checkmuellitem', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    -- Check if player has admin permissions
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        -- Get a slot number from args
        local slot = tonumber(args[1])
        
        if not slot then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Bitte gib einen Slot an: /checkmuellitem [Slot]", "error", 5000)
            return
        end
        
        -- Check if there's an item in this slot
        local stashItems = GetStashItems(StashName)
        
        if not stashItems[slot] then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Kein Item in Slot " .. slot, "error", 5000)
            return
        end
        
        -- Get tracking info for this item
        local trackingInfo = MySQL.Sync.fetchAll(
            'SELECT timestamp FROM muellverbrennung_tracking WHERE stash_name = ? AND slot = ?',
            {StashName, slot}
        )
        
        if #trackingInfo == 0 then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Keine Tracking-Info für Item in Slot " .. slot, "warning", 5000)
            return
        end
        
        -- Calculate days left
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

-- Command to force remove all items from the stash (for admin use)
RegisterCommand('clearmuellstash', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    -- Check if player has admin permissions
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        -- Clear stash and tracking
        UpdateStashItems(StashName, {})
        MySQL.Async.execute('DELETE FROM muellverbrennung_tracking WHERE stash_name = ?', {StashName})
        
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", 
            "Stash wurde komplett geleert und Tracking zurückgesetzt", 
            "success", 5000)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Müllverbrennungsanlage", "Du hast keine Berechtigung dafür", "error", 5000)
    end
end, false)