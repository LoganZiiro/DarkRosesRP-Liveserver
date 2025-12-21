local Config = Config

local localeData = {}
local currentLocale

local function loadLocaleFile(localeCode)
    local resource = GetCurrentResourceName()
    local path = ('locales/%s.json'):format(localeCode)
    local content = LoadResourceFile(resource, path)
    if not content then return false end

    local ok, parsed = pcall(json.decode, content)
    if not ok or type(parsed) ~= 'table' then
        print(('[DarkRoses_Dealer] Failed to decode locale %s: %s'):format(localeCode, tostring(parsed)))
        return false
    end

    localeData = parsed
    currentLocale = localeCode
    return true
end

local function ensureLocale()
    if currentLocale then return true end

    local preferred = (Config.Locale or GetConvar('ox:locale', 'en')):lower()
    if not loadLocaleFile(preferred) and preferred ~= 'en' then
        loadLocaleFile('en')
    end
    return currentLocale ~= nil
end

local function locale(key, replacements)
    ensureLocale()
    local value = (localeData and localeData[key]) or key or ''

    if replacements and type(value) == 'string' then
        for placeholder, replacement in pairs(replacements) do
            value = value:gsub('{{' .. placeholder .. '}}', tostring(replacement))
        end
    end

    return value
end

local ESX
local function ensureESX()
    if ESX then return ESX end
    local ok, obj = pcall(function()
        return exports['es_extended']:getSharedObject()
    end)

    if ok and obj then
        ESX = obj
        return ESX
    end

    TriggerEvent('esx:getSharedObject', function(shared)
        ESX = shared
    end)

    return ESX
end

CreateThread(function()
    while not ensureESX() do
        Wait(100)
    end
end)

local DealerLocations = {}
local DealerPlayers = {}
local assignmentCounter = 0

local function debugPrint(msg, ...)
    if Config.Debug then
        print(('[DarkRoses_Dealer] ' .. msg):format(...))
    end
end

local function sendNotification(src, title, message, notifType, duration)
    TriggerClientEvent('showNotification', src, title or '', message or '', notifType or 'info', duration or Config.NotificationDuration)
end

local function sendLocaleNotification(src, titleKey, bodyKey, notifType, replacements)
    sendNotification(
        src,
        locale(titleKey or '', replacements),
        locale(bodyKey or '', replacements),
        notifType
    )
end

local function sendPhoneAssignment(PlayerData, assignment)
    if not PlayerData or not assignment or not assignment.location then return end

    local coords = assignment.location.coords
    local gps = coords and { x = coords.x, y = coords.y, z = coords.z } or nil
    local message = locale('sms_new_body', {
        label = assignment.location.label,
        amount = assignment.amount,
        product = assignment.product.label
    })
    local sender = locale('sms_new_title')

    local ok, result = pcall(function()
        return exports['phone']:sendSMS(PlayerData.source, sender, message, gps, nil)
    end)

    if not ok then
        debugPrint('phone SMS export error: %s', result)
    elseif result == false then
        debugPrint('phone SMS export returned false for %s', tostring(PlayerData.source))
    end
end

local function loadLocations()
    local rows = MySQL.query.await('SELECT id, label, x, y, z, heading, ped_model FROM darkroses_dealer_locations ORDER BY id ASC', {})
    DealerLocations = {}

    for _, row in ipairs(rows or {}) do
        DealerLocations[row.id] = {
            id = row.id,
            label = row.label,
            coords = vec3(row.x, row.y, row.z),
            heading = row.heading or 0.0,
            pedModel = row.ped_model or Config.Customer.defaultModel
        }
    end

    debugPrint('Loaded %s dealer locations', tostring(#rows))
end

MySQL.ready(function()
    loadLocations()
end)

local function getRandomLocation()
    local entries = {}
    for _, data in pairs(DealerLocations) do
        entries[#entries + 1] = data
    end

    if #entries == 0 then
        return nil
    end

    return entries[math.random(1, #entries)]
end

local function getIdentifier(xPlayer)
    if xPlayer.getIdentifier then
        return xPlayer.getIdentifier()
    end

    return xPlayer.identifier
end

local function computeInterval(rep)
    local interval = Config.Assignment.baseInterval
    if rep and rep > 0 then
        interval = interval - (rep * Config.Assignment.positiveStep)
        interval = math.max(Config.Assignment.minInterval, interval)
    elseif rep and rep < 0 then
        interval = interval + (math.abs(rep) * Config.Assignment.negativeStep)
        interval = math.min(Config.Assignment.maxInterval, interval)
    end

    return interval
end

local function persistReputation(identifier, value)
    MySQL.update.await('UPDATE darkroses_dealer_reputation SET reputation = ?, updated_at = NOW() WHERE identifier = ?', {
        value,
        identifier
    })
end

local function ensurePlayerRow(identifier, reputation)
    MySQL.update.await('INSERT INTO darkroses_dealer_reputation (identifier, reputation) VALUES (?, ?) ON DUPLICATE KEY UPDATE identifier = identifier', {
        identifier,
        reputation
    })
end

local function ensurePlayerData(source)
    if DealerPlayers[source] then
        return DealerPlayers[source]
    end

    local esx = ensureESX()
    if not esx then return nil end

    local xPlayer = esx.GetPlayerFromId(source)
    if not xPlayer then return nil end

    local identifier = getIdentifier(xPlayer)
    local row = MySQL.single.await('SELECT reputation FROM darkroses_dealer_reputation WHERE identifier = ?', {
        identifier
    })

    local reputation = row and row.reputation or Config.Reputation.default

    if not row then
        ensurePlayerRow(identifier, reputation)
    end

    DealerPlayers[source] = {
        source = source,
        identifier = identifier,
        signedIn = false,
        reputation = reputation,
        assignment = nil,
        nextAssignmentAt = os.time()
    }

    debugPrint('Registered dealer data for %s (%s)', source, identifier)
    return DealerPlayers[source]
end

local function pushState(source)
    local data = DealerPlayers[source]
    if not data then return end

    TriggerClientEvent('darkroses_dealer:stateSync', source, {
        signedIn = data.signedIn,
        reputation = data.reputation,
        assignment = data.assignment and data.assignment.id or nil
    })
end

local function updateReputation(PlayerData, delta, reason)
    if not PlayerData or not delta or delta == 0 then
        return
    end

    local newValue = math.max(Config.Reputation.min, math.min(Config.Reputation.max, PlayerData.reputation + delta))
    if newValue == PlayerData.reputation then return end

    PlayerData.reputation = newValue
    persistReputation(PlayerData.identifier, newValue)

    TriggerClientEvent('darkroses_dealer:reputationChanged', PlayerData.source, newValue, delta, reason or '')
end

local function buildAssignmentPayload(assignment)
    local loc = assignment.location
    local coords = loc.coords

    return {
        id = assignment.id,
        amount = assignment.amount,
        payout = assignment.payout,
        deadline = assignment.deadline,
        product = assignment.product,
        location = {
            id = loc.id,
            label = loc.label,
            coords = { x = coords.x, y = coords.y, z = coords.z },
            heading = loc.heading,
            pedModel = loc.pedModel
        }
    }
end

local function clearAssignment(PlayerData, reason)
    if not PlayerData.assignment then return nil end

    local assignment = PlayerData.assignment
    PlayerData.assignment = nil
    PlayerData.nextAssignmentAt = os.time() + computeInterval(PlayerData.reputation)

    TriggerClientEvent('darkroses_dealer:assignmentRemoved', PlayerData.source, {
        reason = reason or 'cleared',
        assignment = assignment.id,
        product = assignment.product,
        amount = assignment.amount,
        location = assignment.location.label
    })

    return assignment
end

local function failAssignment(PlayerData, reason)
    if not PlayerData or not PlayerData.assignment then return end

    local penalty = Config.Reputation.failPenalty
    if reason == 'abandon' then
        penalty = Config.Reputation.abandonPenalty
    end

    local assignment = clearAssignment(PlayerData, reason or 'failed')
    updateReputation(PlayerData, -penalty, reason or 'failed')

    if assignment then
        local bodyKey = 'sms_fail_body_missing'
        if reason == 'timeout' then
            bodyKey = 'sms_fail_body_timeout'
        elseif reason == 'abandon' then
            bodyKey = 'sms_fail_body_abandon'
        end

        sendLocaleNotification(PlayerData.source, 'sms_fail_title', bodyKey, 'error', {
            label = assignment.location.label,
            product = assignment.product.label
        })
    end
end

local function assignDelivery(PlayerData)
    if not PlayerData or PlayerData.assignment then
        return
    end

    local location = getRandomLocation()
    if not location then
        sendLocaleNotification(PlayerData.source, 'sms_fail_title', 'assignment_none_locations', 'error')
        return
    end

    local product = Config.Products[math.random(1, #Config.Products)]
    local amount = math.random(product.min, product.max)

    assignmentCounter = assignmentCounter + 1

    local assignment = {
        id = ('DR-%s-%s'):format(PlayerData.identifier, assignmentCounter),
        product = {
            item = product.item,
            label = product.label
        },
        amount = amount,
        payout = amount * product.price,
        location = location,
        deadline = os.time() + Config.Assignment.deadline,
        assignedAt = os.time()
    }

    PlayerData.assignment = assignment

    local payload = buildAssignmentPayload(assignment)
    TriggerClientEvent('darkroses_dealer:receiveSms', PlayerData.source, payload)
    TriggerClientEvent('darkroses_dealer:newAssignment', PlayerData.source, payload)
    sendLocaleNotification(PlayerData.source, 'sms_new_title', 'notify_assignment_created', 'info', {
        label = assignment.location.label
    })
    sendPhoneAssignment(PlayerData, assignment)
end

local function handleSignup(source)
    local data = ensurePlayerData(source)
    if not data then return end

    if data.signedIn then
        sendLocaleNotification(source, 'sms_new_title', 'signup_notify_already', 'info')
        return
    end

    data.signedIn = true
    data.nextAssignmentAt = os.time()
    pushState(source)
    sendLocaleNotification(source, 'sms_new_title', 'signup_notify_signed', 'success')
end

local function handleSignoff(source)
    local data = DealerPlayers[source]
    if not data or not data.signedIn then
        sendLocaleNotification(source, 'sms_fail_title', 'signoff_notify_none', 'info')
        return
    end

    if data.assignment then
        failAssignment(data, 'abandon')
    end

    data.signedIn = false
    pushState(source)
    sendLocaleNotification(source, 'sms_new_title', 'signoff_notify_done', 'info')
end

local function payout(xPlayer, amount)
    if not amount or amount <= 0 then return end

    if Config.PayoutAccount == 'cash' then
        xPlayer.addMoney(amount)
    elseif Config.PayoutAccount == 'black_money' then
        xPlayer.addAccountMoney('black_money', amount)
    else
        xPlayer.addAccountMoney(Config.PayoutAccount, amount)
    end
end

RegisterNetEvent('darkroses_dealer:signup', function()
    local src = source
    handleSignup(src)
end)

RegisterNetEvent('darkroses_dealer:signoff', function()
    local src = source
    handleSignoff(src)
end)

RegisterNetEvent('darkroses_dealer:deliver', function(assignmentId)
    local src = source
    local PlayerData = DealerPlayers[src]
    if not PlayerData or not PlayerData.assignment then return end

    local assignment = PlayerData.assignment
    if assignment.id ~= assignmentId then
        debugPrint('Player %s tried to deliver invalid assignment %s', src, assignmentId)
        return
    end

    if os.time() > assignment.deadline then
        failAssignment(PlayerData, 'timeout')
        return
    end

    local esx = ensureESX()
    if not esx then return end

    local xPlayer = esx.GetPlayerFromId(src)
    if not xPlayer then return end

    local inventoryItem = xPlayer.getInventoryItem(assignment.product.item)
    if not inventoryItem or inventoryItem.count < assignment.amount then
        TriggerClientEvent('darkroses_dealer:deliveryDenied', src, {
            reason = 'items',
            product = assignment.product.label
        })
        sendLocaleNotification(src, 'sms_fail_title', 'delivery_missing_items', 'error', {
            product = assignment.product.label
        })
        return
    end

    xPlayer.removeInventoryItem(assignment.product.item, assignment.amount)
    payout(xPlayer, assignment.payout)

    TriggerClientEvent('darkroses_dealer:deliverySuccess', src, buildAssignmentPayload(assignment))
    clearAssignment(PlayerData, 'completed')
    updateReputation(PlayerData, Config.Reputation.successGain, 'success')
    sendLocaleNotification(src, 'sms_new_title', 'delivery_success', 'success', {
        amount = assignment.amount,
        product = assignment.product.label
    })
end)

local function isAdmin(source)
    local esx = ensureESX()
    if not esx then return false end

    local xPlayer = esx.GetPlayerFromId(source)
    if not xPlayer then return false end

    local group = xPlayer.getGroup and xPlayer.getGroup() or xPlayer.group
    if not group then return false end

    for _, allowed in ipairs(Config.Admin.groups or {}) do
        if allowed == group then
            return true
        end
    end

    return false
end

lib.callback.register('darkroses_dealer:getState', function(source)
    local data = ensurePlayerData(source)
    if not data then
        return nil
    end

    return {
        signedIn = data.signedIn,
        reputation = data.reputation,
        assignment = data.assignment and buildAssignmentPayload(data.assignment) or nil
    }
end)

lib.callback.register('darkroses_dealer:adminAuth', function(source)
    return isAdmin(source)
end)

lib.callback.register('darkroses_dealer:getLocations', function(source)
    if not isAdmin(source) then return {} end

    local list = {}
    for _, location in pairs(DealerLocations) do
        list[#list + 1] = {
            id = location.id,
            label = location.label
        }
    end

    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end)

RegisterNetEvent('darkroses_dealer:adminCreateLocation', function(payload)
    local src = source
    if not isAdmin(src) then
        sendLocaleNotification(src, 'sms_fail_title', 'admin_auth_failed', 'error')
        return
    end

    if type(payload) ~= 'table' then return end

    local label = payload.label and payload.label:sub(1, 80) or nil
    if not label or #label < Config.Admin.minLabelLength then
        sendLocaleNotification(src, 'sms_fail_title', 'admin_location_invalid', 'error')
        return
    end

    local coords = payload.coords or {}
    if type(coords.x) ~= 'number' or type(coords.y) ~= 'number' or type(coords.z) ~= 'number' then
        sendLocaleNotification(src, 'sms_fail_title', 'admin_location_invalid', 'error')
        return
    end

    local heading = type(payload.heading) == 'number' and payload.heading or 0.0
    local pedModel = payload.pedModel and payload.pedModel ~= '' and payload.pedModel or Config.Customer.defaultModel
    local adminData = ensurePlayerData(src)

    local insertId = MySQL.insert.await('INSERT INTO darkroses_dealer_locations (label, x, y, z, heading, ped_model, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)', {
        label,
        coords.x,
        coords.y,
        coords.z,
        heading,
        pedModel,
        adminData and adminData.identifier or 'unknown'
    })

    DealerLocations[insertId] = {
        id = insertId,
        label = label,
        coords = vec3(coords.x, coords.y, coords.z),
        heading = heading,
        pedModel = pedModel
    }

    TriggerClientEvent('darkroses_dealer:adminLocationSaved', src, {
        id = insertId,
        label = label
    })
end)

RegisterNetEvent('darkroses_dealer:adminRemoveLocation', function(locationId)
    local src = source
    if not isAdmin(src) then
        sendLocaleNotification(src, 'sms_fail_title', 'admin_auth_failed', 'error')
        return
    end

    if type(locationId) ~= 'number' then return end

    if not DealerLocations[locationId] then
        return
    end

    MySQL.update.await('DELETE FROM darkroses_dealer_locations WHERE id = ?', {
        locationId
    })

    DealerLocations[locationId] = nil
    TriggerClientEvent('darkroses_dealer:adminLocationRemoved', src, locationId)
end)

CreateThread(function()
    while true do
        local now = os.time()
        for src, data in pairs(DealerPlayers) do
            if data.signedIn then
                if data.assignment and now > data.assignment.deadline then
                    failAssignment(data, 'timeout')
                elseif not data.assignment and now >= (data.nextAssignmentAt or 0) then
                    assignDelivery(data)
                end
            end
        end
        Wait(5000)
    end
end)

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    ensurePlayerData(playerId)
end)

AddEventHandler('playerDropped', function()
    DealerPlayers[source] = nil
end)

