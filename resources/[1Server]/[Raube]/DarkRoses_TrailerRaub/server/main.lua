local ESX = exports['es_extended']:getSharedObject()

local activeRobberies = {}
local locationState = {}

local Inventory = {}

local function debugPrint(...)
    if Config.Debug then
        print(('[DarkRoses_TrailerRaub] %s'):format(table.concat(table.pack(...), ' ')))
    end
end

local function isTgiannInventoryAvailable()
    return GetResourceState('tgiann-inventory') == 'started'
end

function Inventory.getItemCount(src, item)
    if isTgiannInventoryAvailable() then
        local inventoryExports = exports['tgiann-inventory']
        if inventoryExports.GetItemByName then
            local ok, itemData = pcall(inventoryExports.GetItemByName, src, item, nil)
            if ok then
                if type(itemData) == 'table' then
                    if itemData.amount then
                        return itemData.amount
                    elseif itemData.count then
                        return itemData.count
                    elseif itemData.quantity then
                        return itemData.quantity
                    end
                elseif type(itemData) == 'number' then
                    return itemData
                end
            else
                debugPrint('GetItemByName Fehler:', itemData)
            end
        end

        if inventoryExports.HasItem then
            local ok, value = pcall(inventoryExports.HasItem, src, item, 1)
            if ok then
                if type(value) == 'boolean' then
                    return value and 1 or 0
                elseif type(value) == 'table' then
                    if value.success ~= nil then
                        return value.success and 1 or 0
                    elseif value.value ~= nil then
                        return value.value and 1 or 0
                    end
                end
            else
                debugPrint('HasItem Fehler:', value)
            end
        end
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        local itemData = xPlayer.getInventoryItem(item)
        if itemData then
            return itemData.count or 0
        end
    end

    return 0
end

function Inventory.hasItem(src, item, amount, metadata)
    amount = math.max(1, amount or 1)
    metadata = metadata or nil
    if isTgiannInventoryAvailable() then
        local inventoryExports = exports['tgiann-inventory']
        if inventoryExports.HasItem then
            local ok, result = pcall(inventoryExports.HasItem, src, item, amount, metadata)
            if ok then
                if type(result) == 'boolean' then
                    return result
                elseif type(result) == 'table' then
                    if result.success ~= nil then
                        return result.success
                    elseif result.value ~= nil then
                        return result.value
                    end
                end
            else
                debugPrint('HasItem Fehler:', result)
            end
        end

        local currentCount = Inventory.getItemCount(src, item)
        return currentCount >= amount
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        local itemData = xPlayer.getInventoryItem(item)
        if itemData and (itemData.count or 0) >= amount then
            return true
        end
    end

    return false
end

function Inventory.canAddItem(src, item, amount)
    amount = math.max(1, amount or 1)
    if isTgiannInventoryAvailable() then
        local inventoryExports = exports['tgiann-inventory']
        local function parseResult(result)
            if type(result) == 'boolean' then
                return result
            elseif type(result) == 'table' then
                if result.success ~= nil then
                    return result.success
                elseif result.value ~= nil then
                    return result.value
                end
            end
            return false
        end

        if inventoryExports.CanCarryItem then
            local ok, result = pcall(inventoryExports.CanCarryItem, src, item, amount)
            if ok then
                local parsed = parseResult(result)
                if parsed ~= nil then
                    return parsed
                end
            else
                debugPrint('CanCarryItem Fehler:', result)
            end
        end

        if inventoryExports.CanAddItem then
            local ok, result = pcall(inventoryExports.CanAddItem, src, item, amount)
            if ok then
                return parseResult(result)
            else
                debugPrint('CanAddItem Fehler:', result)
            end
        else
            debugPrint('CanAddItem Export nicht gefunden.')
        end
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.canCarryItem then
        return xPlayer.canCarryItem(item, amount)
    end

    if xPlayer then
        local itemData = xPlayer.getInventoryItem(item)
        if itemData and itemData.limit and itemData.limit ~= -1 then
            return (itemData.count or 0) + amount <= itemData.limit
        end
        return true
    end

    return false
end

function Inventory.addItem(src, item, amount)
    amount = math.max(1, amount or 1)
    if isTgiannInventoryAvailable() then
        local inventoryExports = exports['tgiann-inventory']
        if inventoryExports.AddItem then
            local ok, err = pcall(inventoryExports.AddItem, src, item, amount)
            if not ok then
                debugPrint('AddItem Fehler:', err)
                return false
            end
            return true
        else
            debugPrint('AddItem Export nicht gefunden.')
            return false
        end
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        xPlayer.addInventoryItem(item, amount)
        return true
    end

    return false
end

function Inventory.removeItem(src, item, amount)
    amount = math.max(1, amount or 1)
    if isTgiannInventoryAvailable() then
        local inventoryExports = exports['tgiann-inventory']
        if inventoryExports.RemoveItem then
            local ok, err = pcall(inventoryExports.RemoveItem, src, item, amount)
            if not ok then
                debugPrint('RemoveItem Fehler:', err)
                return false
            end
            return true
        else
            debugPrint('RemoveItem Export nicht gefunden, Item wird nicht entfernt.')
            return false
        end
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        xPlayer.removeInventoryItem(item, amount)
        return true
    end

    return false
end

local function getLocationById(locationId)
    for _, location in ipairs(Config.RobberyLocations or {}) do
        if location.id == locationId then
            return location
        end
    end
    return nil
end

local function sendNotification(src, title, message, nType, duration)
    TriggerClientEvent('showNotification', src, title, message, nType or 'info', duration or 5000)
end

local function canStartRobbery(locationId)
    local state = locationState[locationId]
    if not state then
        return true
    end

    if state.isActive then
        return false
    end

    if state.cooldownEnd and state.cooldownEnd > os.time() then
        return false
    end

    return true
end

local function setLocationBusy(locationId, busy)
    locationState[locationId] = locationState[locationId] or {}
    locationState[locationId].isActive = busy or false
end

local function applyCooldown(location, locationId)
    local cd = location.cooldown or Config.DefaultCooldown or 600
    if cd <= 0 then
        locationState[locationId] = locationState[locationId] or {}
        locationState[locationId].cooldownEnd = nil
        return
    end
    locationState[locationId] = locationState[locationId] or {}
    locationState[locationId].cooldownEnd = os.time() + cd
end

local function refundRequirements(xPlayer, removedItems, removedWeapons)
    if not xPlayer then return end
    local src = xPlayer.source
    if removedItems then
        for _, entry in ipairs(removedItems) do
            Inventory.addItem(src, entry.name, entry.count)
        end
    end
    if removedWeapons then
        for _, weapon in ipairs(removedWeapons) do
            if weapon.name then
                Inventory.addItem(src, weapon.name, weapon.count or 1)
            end
        end
    end
end

local function buildWeaponNameCandidates(weaponReq)
    local collected = {}

    local function collect(name)
        if type(name) ~= 'string' then return end
        if name == '' then return end
        collected[#collected + 1] = name
    end

    if type(weaponReq) == 'table' then
        if type(weaponReq.names) == 'table' then
            for _, alias in ipairs(weaponReq.names) do
                collect(alias)
            end
        end
        collect(weaponReq.name)
        collect(weaponReq.weapon)
        collect(weaponReq.item)
    elseif type(weaponReq) == 'string' then
        collect(weaponReq)
    end

    if #collected == 0 and type(weaponReq) == 'table' and weaponReq.label then
        collect(weaponReq.label)
    end

    local actualNames = {}
    local seen = {}

    local function addVariant(name)
        if type(name) ~= 'string' or name == '' then return end
        if not seen[name] then
            seen[name] = true
            actualNames[#actualNames + 1] = name
        end
    end

    for _, original in ipairs(collected) do
        addVariant(original)
        local lowerName = string.lower(original)
        local upperName = string.upper(original)
        addVariant(lowerName)
        addVariant(upperName)
        if not lowerName:find('weapon_', 1, true) then
            addVariant('weapon_' .. lowerName)
            addVariant('WEAPON_' .. upperName)
        end
    end

    local lowerToActual = {}
    for _, name in ipairs(actualNames) do
        local lowerName = string.lower(name)
        if lowerToActual[lowerName] == nil then
            lowerToActual[lowerName] = name
        end
    end

    return actualNames, lowerToActual
end

local function handleRequirements(xPlayer, location, clientData)
    local removedItems = {}
    local removedWeapons = {}
    local src = xPlayer.source
    clientData = clientData or {}

    if location.requirements then
        local req = location.requirements
        if req.items then
            for _, itemReq in ipairs(req.items) do
                if itemReq.name then
                    local needed = itemReq.count or 1
                    if not Inventory.hasItem(src, itemReq.name, needed, itemReq.metadata) then
                        return false, removedItems, removedWeapons, 'item_missing'
                    end
                end
            end
        end

        if req.weapons then
            for _, weaponReq in ipairs(req.weapons) do
                local entry = weaponReq
                if type(entry) == 'string' then
                    entry = { name = entry, requireEquipped = true }
                end

                local amount = entry.count or 1
                if amount < 1 then amount = 1 end
                local metadata = entry.metadata
                local requireEquipped = entry.requireEquipped == true

                local candidates, lowerMap = buildWeaponNameCandidates(entry)
                if #candidates == 0 and entry.name then
                    candidates[#candidates + 1] = entry.name
                    lowerMap[string.lower(entry.name)] = entry.name
                end

                local inventoryMatchName
                for _, candidate in ipairs(candidates) do
                    if Inventory.hasItem(src, candidate, amount, metadata) then
                        inventoryMatchName = candidate
                        break
                    end
                end

                local equippedMatches = false
                if requireEquipped then
                    local equippedLower
                    if type(clientData.equippedWeapon) == 'string' then
                        equippedLower = string.lower(clientData.equippedWeapon)
                    end

                    if equippedLower and lowerMap[equippedLower] then
                        equippedMatches = true
                        inventoryMatchName = inventoryMatchName or lowerMap[equippedLower]
                    end

                    if not equippedMatches then
                        return false, removedItems, removedWeapons, 'weapon_equipped'
                    end
                end

                if not inventoryMatchName and not requireEquipped then
                    return false, removedItems, removedWeapons, 'weapon_missing'
                end

                if entry.removeOnUse then
                    local removalName = inventoryMatchName or candidates[1]
                    if not removalName or not Inventory.removeItem(src, removalName, amount) then
                        refundRequirements(xPlayer, removedItems, removedWeapons)
                        return false, removedItems, removedWeapons, 'weapon_remove_failed'
                    end

                    table.insert(removedWeapons, {
                        name = removalName,
                        count = amount,
                        metadata = metadata
                    })
                end
            end
        end
    end

    return true, removedItems, removedWeapons, nil
end

local function callDispatch(sourceId, location)
    if not Config.Dispatch or not Config.Dispatch.enabled then
        return
    end

    local resource = Config.Dispatch.resource
    local exportName = Config.Dispatch.export
    if not resource or not exportName then
        return
    end

    if GetResourceState(resource) ~= 'started' then
        debugPrint(('Dispatch-Resource %s nicht gestartet'):format(resource))
        return
    end

    local payload = Config.Dispatch.args or {}
    if type(Config.Dispatch.payloadBuilder) == 'function' then
        local ok, result = pcall(Config.Dispatch.payloadBuilder, sourceId, location)
        if ok and result ~= nil then
            payload = result
        elseif not ok then
            debugPrint('Dispatch payloadBuilder Fehler:', result)
        end
    end

    if type(payload) ~= 'table' then
        payload = { payload }
    end

    local export = exports[resource]
    if not export or not export[exportName] then
        debugPrint(('Dispatch-Export %s:%s nicht gefunden'):format(resource, exportName))
        return
    end

    local ok, err = pcall(function()
        export[exportName](table.unpack(payload))
    end)

    if not ok then
        debugPrint(('Dispatch-Export Fehler: %s'):format(err))
    end
end

local function getStarCount()
    if GetResourceState('DarkRoses_Sternenanzeigen') ~= 'started' then
        return 0
    end

    local ok, stars = pcall(function()
        return exports['DarkRoses_Sternenanzeigen']:currentStars()
    end)

    if not ok or type(stars) ~= 'number' then
        return 0
    end

    return math.max(0, math.floor(stars))
end

local function getRewardEntry(pool, stars)
    if not pool then
        return nil
    end

    if pool[stars] then
        return pool[stars]
    end

    local fallback = nil
    local highestStar = -1
    for starLevel, entries in pairs(pool) do
        if starLevel <= stars and starLevel > highestStar then
            highestStar = starLevel
            fallback = entries
        end
    end

    return fallback
end

local function applyReward(xPlayer, location)
    local stars = getStarCount()

    local function getNoRewardChance()
        local cfg = location.noRewardChance or Config.NoRewardChance
        if not cfg then return 0 end
        local chance = cfg.default or 0
        if cfg.perStars and cfg.perStars[stars] ~= nil then
            chance = cfg.perStars[stars]
        end
        return math.max(0, math.min(100, chance))
    end

    local noRewardChance = getNoRewardChance()
    if noRewardChance > 0 and math.random(1, 100) <= noRewardChance then
        return {}, {}
    end

    local entries

    if location.rewards then
        entries = getRewardEntry(location.rewards, stars)
    else
        local poolName = location.rewardPool or 'default'
        local pool = Config.Rewards and Config.Rewards[poolName]
        entries = getRewardEntry(pool, stars)
    end

    local granted = {}
    local skipped = {}
    local src = xPlayer.source

    if entries and #entries > 0 then
        for _, entry in ipairs(entries) do
            local chance = entry.chance or 100
            if math.random(1, 100) <= chance then
                if entry.type == 'item' then
                    local count = entry.min and entry.max and math.random(entry.min, entry.max) or (entry.count or 1)
                    if Inventory.canAddItem(src, entry.name, count) then
                        if Inventory.addItem(src, entry.name, count) then
                            table.insert(granted, ('%dx %s'):format(count, entry.label or entry.name))
                        else
                            table.insert(skipped, entry.label or entry.name or entry.type)
                        end
                    else
                        table.insert(skipped, entry.label or entry.name or entry.type)
                    end
                elseif entry.type == 'money' then
                    local amount = entry.min and entry.max and math.random(entry.min, entry.max) or (entry.amount or 0)
                    local account = entry.account or 'cash'
                    xPlayer.addAccountMoney(account, amount)
                    table.insert(granted, ('%s $%s'):format(account, amount))
                elseif entry.type == 'weapon' then
                    local weaponName = entry.name
                    local label = entry.label or weaponName or 'Waffe'
                    local amount = entry.count or 1
                    if weaponName then
                        local canCarry = true
                        if isTgiannInventoryAvailable() then
                            canCarry = Inventory.canAddItem(src, weaponName, amount)
                        end

                        if canCarry then
                            local added = Inventory.addItem(src, weaponName, amount)
                            if not added and not isTgiannInventoryAvailable() then
                                xPlayer.addWeapon(weaponName, entry.ammo or 0)
                                added = true
                            end

                            if added then
                                table.insert(granted, label)
                            else
                                table.insert(skipped, label)
                            end
                        else
                            table.insert(skipped, label)
                        end
                    end
                elseif entry.type == 'custom' and type(entry.handler) == 'function' then
                    local ok, result = pcall(entry.handler, xPlayer, entry, location, stars)
                    if ok and result then
                        table.insert(granted, result)
                    elseif not ok then
                        debugPrint('Custom Reward Fehler:', result)
                    end
                end
            end
        end
    end

    local fallbackConfig = location.rewardFallback or Config.RewardFallback

    if #granted == 0 and fallbackConfig then
        local fallback = fallbackConfig
        local chance = fallback.chance or 100
        if math.random(1, 100) <= chance then
            if fallback.type == 'item' then
                local count = fallback.min and fallback.max and math.random(fallback.min, fallback.max) or (fallback.count or 1)
                if Inventory.canAddItem(src, fallback.name, count) then
                    if Inventory.addItem(src, fallback.name, count) then
                        table.insert(granted, ('%dx %s'):format(count, fallback.label or fallback.name))
                    else
                        table.insert(skipped, fallback.label or fallback.name or 'Item')
                    end
                else
                    table.insert(skipped, fallback.label or fallback.name or 'Item')
                end
            elseif fallback.type == 'money' then
                local amount = fallback.min and fallback.max and math.random(fallback.min, fallback.max) or (fallback.amount or 0)
                local account = fallback.account or 'cash'
                xPlayer.addAccountMoney(account, amount)
                table.insert(granted, ('%s $%s'):format(account, amount))
            end
        end
    end

    return granted, skipped
end

local function clearActiveRobbery(sourceId, locationId)
    activeRobberies[sourceId] = nil
    setLocationBusy(locationId, false)
end

local function updateStateForClients()
    TriggerClientEvent('darkroses_trailerraub:client:stateUpdate', -1, locationState)
end

RegisterNetEvent('darkroses_trailerraub:requestState', function()
    local src = source
    TriggerClientEvent('darkroses_trailerraub:client:stateUpdate', src, locationState)
end)

RegisterNetEvent('darkroses_trailerraub:start', function(locationId, clientData)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
        return
    end

    clientData = type(clientData) == 'table' and clientData or {}

    local location = getLocationById(locationId)
    local notifCfg = Config.Notifications

    if not location then
        sendNotification(src, notifCfg.cooldownTitle, 'Dieser Standort ist nicht korrekt konfiguriert.', 'error', 5000)
        return
    end

    if not canStartRobbery(locationId) then
        sendNotification(src, notifCfg.cooldownTitle, notifCfg.cooldownMessage, notifCfg.cooldownType, 5000)
        return
    end

    if activeRobberies[src] then
        sendNotification(src, notifCfg.cooldownTitle, 'Du führst bereits einen Raub durch.', 'warning', 5000)
        return
    end

    local ok, removedItems, removedWeapons, failureReason = handleRequirements(xPlayer, location, clientData)
    if not ok then
        local message = notifCfg.requirementsMessage
        if failureReason == 'weapon_equipped' then
            message = location.weaponMissingMessage or notifCfg.weaponMissingMessage or notifCfg.requirementsMessage
        elseif failureReason == 'weapon_missing' then
            message = notifCfg.requirementsMessage
        elseif failureReason == 'item_missing' then
            message = notifCfg.requirementsMessage
        elseif failureReason == 'item_remove_failed' or failureReason == 'weapon_remove_failed' then
            message = notifCfg.requirementsMessage
        end

        sendNotification(src, notifCfg.requirementsTitle, message, notifCfg.requirementsType, 6000)
        return
    end

    setLocationBusy(locationId, true)
    activeRobberies[src] = {
        locationId = locationId,
        removedItems = removedItems,
        removedWeapons = removedWeapons,
        startedAt = os.time(),
        duration = location.duration or 30,
        clientData = clientData
    }

    callDispatch(src, location)

    TriggerClientEvent('darkroses_trailerraub:client:begin', src, locationId)
    updateStateForClients()
end)

RegisterNetEvent('darkroses_trailerraub:complete', function(locationId)
    local src = source
    local data = activeRobberies[src]
    local notifCfg = Config.Notifications

    if not data or data.locationId ~= locationId then
        debugPrint(('Spieler %s versucht unbekannten Abschluss'):format(src))
        return
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
        clearActiveRobbery(src, locationId)
        return
    end

    local location = getLocationById(locationId) or {}

    applyCooldown(location, locationId)
    local rewards, skippedRewards = applyReward(xPlayer, location)

    if rewards and #rewards > 0 then
        local message = table.concat(rewards, ', ')
        sendNotification(src, notifCfg.rewardTitle, ('Du hast erhalten: %s'):format(message), notifCfg.rewardType, 7000)
    elseif not (skippedRewards and #skippedRewards > 0) then
        sendNotification(src, notifCfg.rewardTitle, notifCfg.noRewardMessage, 'info', 5000)
    end

    if skippedRewards and #skippedRewards > 0 then
        local skippedMessage = ('Dein Inventar war voll für: %s'):format(table.concat(skippedRewards, ', '))
        sendNotification(src, notifCfg.rewardTitle, skippedMessage, 'warning', 6000)
    end

    clearActiveRobbery(src, locationId)
    updateStateForClients()
end)

RegisterNetEvent('darkroses_trailerraub:cancel', function(locationId, reason)
    local src = source
    local data = activeRobberies[src]
    if not data or data.locationId ~= locationId then
        return
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        refundRequirements(xPlayer, data.removedItems, data.removedWeapons)
    end

    TriggerClientEvent('darkroses_trailerraub:client:cancelled', src, locationId, reason)

    clearActiveRobbery(src, locationId)
    updateStateForClients()
end)

AddEventHandler('playerDropped', function()
    local src = source
    local data = activeRobberies[src]
    if not data then
        return
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        refundRequirements(xPlayer, data.removedItems, data.removedWeapons)
    end

    clearActiveRobbery(src, data.locationId)
    updateStateForClients()
end)

