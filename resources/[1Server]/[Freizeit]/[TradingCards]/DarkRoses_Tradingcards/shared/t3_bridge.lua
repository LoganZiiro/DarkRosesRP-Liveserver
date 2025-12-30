t3 = t3 or {}

Framework = Framework or (Config.Framework or 'ESX'):upper()
Inventory = Inventory or (Config.Inventory or 'tgiann'):lower()
FW = FW or nil
Config.Debug = Config.Debug or false

local Bridge = {
    core = Config.CoreResource or 'qb-core',
    esxEvent = Config.ESXSharedObjectEvent or 'esx:getSharedObject',
    inventory = Config.InventoryResource or 'tgiann-inventory'
}

local function ensureFrameworkObject()
    if FW or (Framework ~= 'QB' and Framework ~= 'ESX') then
        return
    end

    local function fetchQB()
        local ok, obj = pcall(function()
            return exports[Bridge.core]:GetCoreObject()
        end)
        if ok then
            FW = obj
        end
    end

    local function fetchESX()
        TriggerEvent(Bridge.esxEvent, function(obj)
            FW = obj
        end)
    end

    CreateThread(function()
        while not FW do
            if Framework == 'QB' then
                fetchQB()
            else
                fetchESX()
            end
            Wait(200)
        end
    end)
end

ensureFrameworkObject()

local function normalizeItemEntry(entry)
    if type(entry) ~= 'table' then
        return nil
    end

    entry.name = entry.name or entry.item or entry.itemName or entry.label or entry.description
    entry.slot = entry.slot or entry.itemSlot or entry.slotId or entry.hash

    if entry.metadata and not entry.info then
        entry.info = entry.metadata
    elseif entry.info and not entry.metadata then
        entry.metadata = entry.info
    elseif entry.meta then
        entry.metadata = entry.meta
        if not entry.info then
            entry.info = entry.meta
        end
    end

    return entry
end

local function normalizeItemsResult(result)
    if type(result) ~= 'table' then
        return {}
    end

    if result.slot or result.metadata or result.info or result.meta or result.name then
        local entry = normalizeItemEntry(result)
        return entry and { entry } or {}
    end

    local normalized = {}
    for _, entry in pairs(result) do
        entry = normalizeItemEntry(entry)
        if entry then
            normalized[#normalized + 1] = entry
        end
    end

    return normalized
end

if IsDuplicityVersion() then
    local callbacks = {}

    local function debugBridge(...)
        if Config.Debug then
            print('[t3_bridge]', ...)
        end
    end

    local function hasEntries(tbl)
        return type(tbl) == 'table' and next(tbl) ~= nil
    end

    local function buildFallbackInventory(inv, target)
        if not inv or not inv.GetPlayerItems then
            return nil
        end

        local ok, items = pcall(function()
            return inv:GetPlayerItems(target)
        end)
        if not ok then
            debugBridge(('GetPlayerItems pcall failed: %s'):format(items))
            return nil
        end

        if type(items) ~= 'table' then
            debugBridge(('GetPlayerItems returned %s'):format(type(items)))
            return nil
        end

        local normalized = {}
        for slot, entry in pairs(items) do
            entry = normalizeItemEntry(entry)
            if entry then
                entry.slot = entry.slot or slot
                normalized[#normalized + 1] = entry
            end
        end

        debugBridge(('fallback inventory for %s contains %s items'):format(target, #normalized))
        return normalized
    end

    local function fallbackItemsByName(inv, target, itemName)
        if not itemName then
            return {}
        end

        local items = buildFallbackInventory(inv, target)
        if not items then
            return {}
        end

        local filtered = {}
        for _, entry in ipairs(items) do
            if entry.name == itemName then
                filtered[#filtered + 1] = entry
            end
        end

        debugBridge(('fallback search for %s returned %s entries'):format(itemName, #filtered))
        return filtered
    end

    local function fallbackItemBySlot(inv, target, slot)
        if not slot then
            return nil
        end

        local items = buildFallbackInventory(inv, target)
        if not items then
            return nil
        end

        for _, entry in ipairs(items) do
            local entrySlot = entry.slot or entry.itemSlot or entry.slotId
            if entrySlot == slot then
                return entry
            end
        end

        return nil
    end

    RegisterNetEvent('t3_bridge:serverCallback', function(name, requestId, ...)
        local src = source
        local cb = callbacks[name]
        if not cb then
            return
        end

        cb(src, function(...)
            TriggerClientEvent('t3_bridge:clientCallback', src, requestId, ...)
        end, ...)
    end)

    function t3.createCallback(data)
        if not data or not data.cb or not data.func then
            return
        end
        callbacks[data.cb] = data.func
    end

    local function getPlayer(src)
        if not FW then
            ensureFrameworkObject()
        end

        if Framework == 'QB' then
            return FW and FW.Functions.GetPlayer(src) or nil
        elseif Framework == 'ESX' then
            return FW and FW.GetPlayerFromId(src) or nil
        end
    end

    function t3.registerUsableItem(data)
        if not data or not data.item or not data.func then
            return
        end

        local inv = exports[Bridge.inventory]
        if inv and inv.CreateUsableItem then
            inv:CreateUsableItem(data.item, data.func)
        else
            print('[t3_bridge] tgiann-inventory export missing, cannot register item: '..tostring(data.item))
        end
    end

    function t3.addItem(data)
        if not data or not data.target or not data.item then
            return false
        end

        local amount = data.qty or 1
        local inv = exports[Bridge.inventory]
        if not inv then
            return false
        end

        local ok, canCarry = pcall(function()
            return inv:CanCarryItem(data.target, data.item, amount)
        end)
        if not ok or not canCarry then
            return false
        end

        local okAdd = pcall(function()
            inv:AddItem(data.target, data.item, amount, data.slot, data.metadata)
        end)
        return okAdd
    end

    function t3.removeItem(data)
        if not data or not data.target or not data.item then
            return false
        end

        local amount = data.qty or 1
        local inv = exports[Bridge.inventory]
        if not inv then
            return false
        end
        local ok = pcall(function()
            inv:RemoveItem(data.target, data.item, amount, data.slot, data.metadata)
        end)
        return ok
    end

    function t3.getItemsByName(data)
        if not data or not data.target or not data.item then
            return {}
        end

        local inv = exports[Bridge.inventory]
        if not inv then
            return {}
        end
        local ok, result = pcall(function()
            return inv:Search(data.target, 'slots', data.item) or {}
        end)
        local normalized = {}
        if ok and hasEntries(result) then
            normalized = normalizeItemsResult(result)
            debugBridge(('Search returned %s entries for %s'):format(#normalized, data.item))
        else
            if not ok then
                debugBridge(('Search failed: %s'):format(result))
            else
                debugBridge(('Search returned empty for %s, falling back'):format(data.item))
            end
        end

        local fallback = fallbackItemsByName(inv, data.target, data.item)

        if Inventory == 'tgiann' then
            if hasEntries(fallback) then
                return fallback
            end
            return normalized
        end

        if hasEntries(normalized) then
            return normalized
        end

        return fallback
    end

    function t3.getItemBySlot(data)
        if not data or not data.target or not data.slot then
            return nil
        end

        local inv = exports[Bridge.inventory]
        if not inv then
            return nil
        end
        local ok, result = pcall(function()
            return inv:GetItemBySlot(data.target, data.slot)
        end)
        if ok and result then
            return result
        end

        local fallback = fallbackItemBySlot(inv, data.target, data.slot)
        if fallback then
            debugBridge(('fallback item by slot %s succeeded'):format(data.slot))
        end
        return fallback
    end

    function t3.setMetadata(data)
        if not data or not data.target or not data.slot or not data.metadata then
            return false
        end

        local inv = exports[Bridge.inventory]
        if not inv then
            return false
        end
        local ok = pcall(function()
            inv:UpdateItemMetadata(data.target, data.item or data.name or 'tradingcard', data.slot, data.metadata)
        end)
        return ok
    end

    local function normalizeESXAccount(account)
        if Framework ~= 'ESX' then
            return account
        end
        if account == nil or account == '' or account == 'cash' then
            return 'money'
        end
        return account
    end

    function t3.addMoney(data)
        if not data or not data.target or not data.money then
            return false
        end

        local Player = getPlayer(data.target)
        if not Player then
            return false
        end

        local account = normalizeESXAccount(data.account or 'cash')

        if Framework == 'QB' then
            return Player.Functions.AddMoney(account, data.money, data.reason or 't3_tradingcards')
        else
            Player.addAccountMoney(account, data.money)
            return true
        end
    end

    function t3.removeMoney(data)
        if not data or not data.target or not data.money then
            return false
        end

        local Player = getPlayer(data.target)
        if not Player then
            return false
        end

        local account = normalizeESXAccount(data.account or 'cash')

        if Framework == 'QB' then
            return Player.Functions.RemoveMoney(account, data.money, data.reason or 't3_tradingcards')
        else
            Player.removeAccountMoney(account, data.money)
            return true
        end
    end

    function t3.getMoney(data)
        if not data or not data.target then
            return 0
        end

        local Player = getPlayer(data.target)
        if not Player then
            return 0
        end

        local account = normalizeESXAccount(data.account or 'cash')

        if Framework == 'QB' then
            return Player.Functions.GetMoney(account) or 0
        else
            local acc = Player.getAccount(account)
            return acc and acc.money or 0
        end
    end

    local function normalizeNotifierType(typ)
        typ = type(typ) == 'string' and typ:lower() or 'info'
        if typ == 'success' then
            return 'succes'
        elseif typ == 'warning' or typ == 'warn' then
            return 'warning'
        elseif typ == 'error' or typ == 'danger' then
            return 'error'
        elseif typ == 'info' then
            return 'info'
        end
        return 'info'
    end

    local function buildNotifyPayload(payload)
        return {
            title = payload.title or 'Information',
            message = payload.msg or payload.description or '',
            type = normalizeNotifierType(payload.type),
            duration = payload.duration or 5000
        }
    end

    function t3.notify(target, data)
        local payload = data
        local recipient = target
        if type(target) == 'table' then
            payload = target
            recipient = target.target
        end

        if not recipient or not payload then
            return
        end

        local notifyData = buildNotifyPayload(payload)
        TriggerClientEvent('showNotification', recipient, notifyData.title, notifyData.message, notifyData.type, notifyData.duration)
    end

    function t3.getIdentifier(data)
        if not data or not data.target then
            return nil
        end

        local idType = data.type or 'license'
        local identifier = GetPlayerIdentifierByType(data.target, idType)
        if identifier then
            return identifier
        end

        local Player = getPlayer(data.target)
        if not Player then
            return nil
        end

        if Framework == 'QB' and Player.PlayerData then
            return Player.PlayerData.citizenid
        elseif Framework == 'ESX' then
            return Player.identifier
        end

        return nil
    end
else
    local pendingCallbacks = {}
    local pendingId = 0

    RegisterNetEvent('t3_bridge:clientCallback', function(id, ...)
        local cb = pendingCallbacks[id]
        if cb then
            cb(...)
            pendingCallbacks[id] = nil
        end
    end)

    function t3.triggerCallback(data, ...)
        if not data or not data.cb then
            return
        end

        pendingId = pendingId + 1
        if data.func then
            pendingCallbacks[pendingId] = data.func
        end

        TriggerServerEvent('t3_bridge:serverCallback', data.cb, pendingId, ...)
    end

    function t3.closeInv()
        local inv = exports[Bridge.inventory]
        if inv and inv.closeInventory then
            inv:closeInventory()
        end
    end

    function t3.showMetadata(data)
        if not data or not data.metadata then
            return
        end

        local inv = exports[Bridge.inventory]
        if not inv or not inv.displayMetadata then
            return
        end

        for _, entry in ipairs(data.metadata) do
            inv:displayMetadata(entry.name, entry.label)
        end
    end

    local function buildNotifyData(payload)
        return {
            title = payload.title or 'Information',
            description = payload.msg or payload.description or '',
            type = payload.type or 'inform',
            position = payload.position or 'top'
        }
    end

    local function normalizeNotifierTypeClient(typ)
        typ = type(typ) == 'string' and typ:lower() or 'info'
        if typ == 'success' then
            return 'succes'
        elseif typ == 'warning' or typ == 'warn' then
            return 'warning'
        elseif typ == 'error' or typ == 'danger' then
            return 'error'
        elseif typ == 'info' then
            return 'info'
        end
        return 'info'
    end

    local function showNotifier(title, message, notifType, duration)
        local ok = pcall(function()
            return exports['Notifier']:ShowNotification(title, message, notifType, duration or 5000)
        end)
        if not ok then
            print(('[TradingCards] %s: %s'):format(title or 'INFO', message or ''))
        end
    end

    function t3.notify(payload)
        if not payload then
            return
        end

        local title = payload.title or 'Information'
        local message = payload.msg or payload.description or ''
        local notifType = normalizeNotifierTypeClient(payload.type)
        showNotifier(title, message, notifType, payload.duration)
    end

    RegisterNetEvent('t3_bridge:notify', function(payload)
        t3.notify(payload)
    end)

    RegisterNetEvent('showNotification', function(title, message, notifType, duration)
        showNotifier(title or 'Information', message or '', normalizeNotifierTypeClient(notifType), duration)
    end)
end

