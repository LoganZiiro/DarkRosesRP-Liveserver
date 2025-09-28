local ESX = nil
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

local MESSAGE_TABLE = 'phone_messages'
local THREAD_TABLE = 'phone_message_threads'

local function getPlayerIdentifier(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    return xPlayer and xPlayer.getIdentifier() or nil
end

local function getPlayerByIdentifier(identifier)
    if not identifier then return nil end
    return ESX.GetPlayerFromIdentifier(identifier)
end

local function getIdentifierByPhoneNumber(number)
    if not number then return nil end

    return MySQL.Sync.fetchScalar('SELECT identifier FROM users WHERE phone_number = @number LIMIT 1', {
        ['@number'] = number
    })
end

local function getPhoneNumberByIdentifier(identifier)
    if not identifier then return nil end

    return MySQL.Sync.fetchScalar('SELECT phone_number FROM users WHERE identifier = @identifier LIMIT 1', {
        ['@identifier'] = identifier
    })
end

local function normalizeNumber(number)
    if not number then return nil end
    local normalized = number:gsub("%D", "")
    if #normalized < 5 or #normalized > 12 then
        return nil
    end
    return normalized
end

local function ensureTables()
    MySQL.ready(function()
        MySQL.Async.execute([[CREATE TABLE IF NOT EXISTS `]] .. THREAD_TABLE .. [[` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `owner` varchar(50) NOT NULL,
            `number` varchar(12) NOT NULL,
            `name` varchar(64) DEFAULT NULL,
            `avatar` varchar(255) DEFAULT NULL,
            `last_message` text,
            `last_timestamp` int(11) NOT NULL,
            `unread` int(11) DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `owner_idx` (`owner`),
            KEY `owner_number_idx` (`owner`, `number`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]])

        MySQL.Async.execute([[CREATE TABLE IF NOT EXISTS `]] .. MESSAGE_TABLE .. [[` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `thread_id` int(11) NOT NULL,
            `owner` varchar(50) NOT NULL,
            `number` varchar(12) NOT NULL,
            `direction` varchar(16) NOT NULL,
            `message` text NOT NULL,
            `timestamp` int(11) NOT NULL,
            PRIMARY KEY (`id`),
            KEY `thread_idx` (`thread_id`),
            KEY `owner_idx` (`owner`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]])
    end)
end

ensureTables()

local function tryChargeSms(source)
    if not Config.MessengerApp or not Config.MessengerApp.EnableSmsCost then
        return true, 0
    end

    local smsCost = Config.MessengerApp.SmsCost or 0
    if smsCost <= 0 then return true, 0 end

    local balance = exports.DarkRoses_Phone:getPhoneBalance(source)
    if balance < smsCost then
        TriggerClientEvent('esx:showNotification', source, 'Nicht genug Telefonguthaben für eine SMS!')
        return false, smsCost
    end

    exports.DarkRoses_Phone:addPhoneBalance(source, -smsCost)
    TriggerClientEvent('esx:showNotification', source, ('SMS Kosten: -%.2f$'):format(smsCost))
    return true, smsCost
end

local function getContactInfo(ownerIdentifier, number)
    local contact = MySQL.Sync.fetchAll('SELECT name, avatar FROM phone_contacts WHERE owner = @owner AND number = @number LIMIT 1', {
        ['@owner'] = ownerIdentifier,
        ['@number'] = number
    })

    if contact and contact[1] then
        return contact[1].name, contact[1].avatar
    end

    return nil, nil
end

local function upsertThread(identifier, number, lastMessage, timestamp, isIncoming)
    local existing = MySQL.Sync.fetchAll('SELECT id FROM ' .. THREAD_TABLE .. ' WHERE owner = @owner AND number = @number LIMIT 1', {
        ['@owner'] = identifier,
        ['@number'] = number
    })

    local name, avatar = getContactInfo(identifier, number)

    if existing and existing[1] then
        local unreadClause = isIncoming and ', unread = unread + 1 ' or ', unread = 0 '

        MySQL.Async.execute('UPDATE ' .. THREAD_TABLE .. ' SET last_message = @message, last_timestamp = @timestamp, name = @name, avatar = @avatar' .. unreadClause .. ' WHERE id = @id', {
            ['@id'] = existing[1].id,
            ['@message'] = lastMessage,
            ['@timestamp'] = timestamp,
            ['@name'] = name,
            ['@avatar'] = avatar
        })

        return existing[1].id, name, avatar
    else
        local unread = isIncoming and 1 or 0
        local result = MySQL.Sync.insert('INSERT INTO ' .. THREAD_TABLE .. ' (owner, number, name, avatar, last_message, last_timestamp, unread) VALUES (@owner, @number, @name, @avatar, @message, @timestamp, @unread)', {
            ['@owner'] = identifier,
            ['@number'] = number,
            ['@name'] = name,
            ['@avatar'] = avatar,
            ['@message'] = lastMessage,
            ['@timestamp'] = timestamp,
            ['@unread'] = unread
        })

        return result, name, avatar
    end
end

local function insertMessage(threadId, identifier, number, direction, message, timestamp)
    MySQL.Async.execute('INSERT INTO ' .. MESSAGE_TABLE .. ' (thread_id, owner, number, direction, message, timestamp) VALUES (@thread_id, @owner, @number, @direction, @message, @timestamp)', {
        ['@thread_id'] = threadId,
        ['@owner'] = identifier,
        ['@number'] = number,
        ['@direction'] = direction,
        ['@message'] = message,
        ['@timestamp'] = timestamp
    })
end

local function sendMessengerEvent(target, payload)
    if target then
        TriggerClientEvent('phone:messengerReceive', target, payload)
    end
end

local function synchronizeRecipientThread(recipientIdentifier, senderNumber, message, timestamp)
    local threadId = upsertThread(recipientIdentifier, senderNumber, message, timestamp, true)
    insertMessage(threadId, recipientIdentifier, senderNumber, 'incoming', message, timestamp)
    return threadId
end

ESX.RegisterServerCallback('phone:getMessageThreads', function(source, cb)
    local identifier = getPlayerIdentifier(source)

    if not identifier then
        cb({})
        return
    end

    MySQL.Async.fetchAll('SELECT * FROM ' .. THREAD_TABLE .. ' WHERE owner = @owner ORDER BY last_timestamp DESC LIMIT @limit', {
        ['@owner'] = identifier,
        ['@limit'] = Config.MessengerApp and (Config.MessengerApp.HistoryLimit or 120) or 120
    }, function(result)
        cb(result or {})
    end)
end)

ESX.RegisterServerCallback('phone:getMessageThread', function(source, cb, threadId)
    local identifier = getPlayerIdentifier(source)

    if not identifier then
        cb({ success = false, message = 'Spieler nicht gefunden.' })
        return
    end

    local thread = MySQL.Sync.fetchAll('SELECT * FROM ' .. THREAD_TABLE .. ' WHERE id = @id AND owner = @owner LIMIT 1', {
        ['@id'] = threadId,
        ['@owner'] = identifier
    })

    if not thread or not thread[1] then
        cb({ success = false, message = 'Unterhaltung nicht gefunden.' })
        return
    end

    MySQL.Async.execute('UPDATE ' .. THREAD_TABLE .. ' SET unread = 0 WHERE id = @id', { ['@id'] = threadId })

    MySQL.Async.fetchAll('SELECT * FROM ' .. MESSAGE_TABLE .. ' WHERE thread_id = @thread_id AND owner = @owner ORDER BY timestamp ASC LIMIT @limit', {
        ['@thread_id'] = threadId,
        ['@owner'] = identifier,
        ['@limit'] = Config.MessengerApp and (Config.MessengerApp.HistoryLimit or 120) or 120
    }, function(messages)
        cb({
            success = true,
            thread = thread[1],
            messages = messages or {}
        })
    end)
end)

ESX.RegisterServerCallback('phone:createMessageThread', function(source, cb, number, message)
    local identifier = getPlayerIdentifier(source)

    if not identifier then
        cb({ success = false, message = 'Spieler nicht gefunden.' })
        return
    end

    local normalizedNumber = normalizeNumber(number)
    if not normalizedNumber then
        cb({ success = false, message = 'Ungültige Telefonnummer.' })
        return
    end

    if not message or message == '' then
        cb({ success = false, message = 'Nachricht leer.' })
        return
    end

    if Config.MessengerApp and #message > Config.MessengerApp.MaxMessageLength then
        cb({ success = false, message = 'Nachricht zu lang.' })
        return
    end

    local charged = tryChargeSms(source)
    if not charged then
        cb({ success = false, message = 'Nicht genug Guthaben.' })
        return
    end

    local ownerNumber = getPhoneNumberByIdentifier(identifier)
    if not ownerNumber then
        cb({ success = false, message = 'Keine Telefonnummer gefunden.' })
        return
    end

    local timestamp = os.time()
    local threadId, name, avatar = upsertThread(identifier, normalizedNumber, message, timestamp, false)
    insertMessage(threadId, identifier, normalizedNumber, 'outgoing', message, timestamp)

    local targetIdentifier = getIdentifierByPhoneNumber(normalizedNumber)
    if targetIdentifier then
        local targetThreadId = synchronizeRecipientThread(targetIdentifier, ownerNumber, message, timestamp)

        local targetPlayer = getPlayerByIdentifier(targetIdentifier)
        if targetPlayer then
            sendMessengerEvent(targetPlayer.source, {
                action = 'messengerIncomingMessage',
                threadId = targetThreadId,
                from = ownerNumber,
                preview = message,
                notify = 'Neue SMS erhalten!'
            })
        end
    end

    cb({
        success = true,
        thread = {
            id = threadId,
            number = normalizedNumber,
            name = name,
            avatar = avatar,
            last_message = message,
            last_timestamp = timestamp
        }
    })
end)

ESX.RegisterServerCallback('phone:sendMessage', function(source, cb, threadId, message)
    local identifier = getPlayerIdentifier(source)

    if not identifier then
        cb({ success = false, message = 'Spieler nicht gefunden.' })
        return
    end

    if not threadId or not message or message == '' then
        cb({ success = false, message = 'Fehlende Parameter.' })
        return
    end

    if Config.MessengerApp and #message > Config.MessengerApp.MaxMessageLength then
        cb({ success = false, message = 'Nachricht zu lang.' })
        return
    end

    local thread = MySQL.Sync.fetchAll('SELECT * FROM ' .. THREAD_TABLE .. ' WHERE id = @id AND owner = @owner LIMIT 1', {
        ['@id'] = threadId,
        ['@owner'] = identifier
    })

    if not thread or not thread[1] then
        cb({ success = false, message = 'Unterhaltung nicht gefunden.' })
        return
    end

    local charged = tryChargeSms(source)
    if not charged then
        cb({ success = false, message = 'Nicht genug Guthaben.' })
        return
    end

    local ownerNumber = getPhoneNumberByIdentifier(identifier)
    if not ownerNumber then
        cb({ success = false, message = 'Keine Telefonnummer gefunden.' })
        return
    end

    local timestamp = os.time()
    insertMessage(threadId, identifier, thread[1].number, 'outgoing', message, timestamp)

    MySQL.Async.execute('UPDATE ' .. THREAD_TABLE .. ' SET last_message = @message, last_timestamp = @timestamp WHERE id = @id', {
        ['@message'] = message,
        ['@timestamp'] = timestamp,
        ['@id'] = threadId
    })

    local targetIdentifier = getIdentifierByPhoneNumber(thread[1].number)
    if targetIdentifier then
        local targetThreadId = synchronizeRecipientThread(targetIdentifier, ownerNumber, message, timestamp)

        local targetPlayer = getPlayerByIdentifier(targetIdentifier)
        if targetPlayer then
            sendMessengerEvent(targetPlayer.source, {
                action = 'messengerIncomingMessage',
                threadId = targetThreadId,
                from = ownerNumber,
                preview = message,
                notify = 'Neue SMS erhalten!'
            })
        end
    end

    cb({ success = true })
end)

ESX.RegisterServerCallback('phone:deleteMessageThread', function(source, cb, threadId)
    local identifier = getPlayerIdentifier(source)

    if not identifier then
        cb(false)
        return
    end

    MySQL.Async.execute('DELETE FROM ' .. MESSAGE_TABLE .. ' WHERE thread_id = @thread_id AND owner = @owner', {
        ['@thread_id'] = threadId,
        ['@owner'] = identifier
    })

    MySQL.Async.execute('DELETE FROM ' .. THREAD_TABLE .. ' WHERE id = @id AND owner = @owner', {
        ['@id'] = threadId,
        ['@owner'] = identifier
    }, function()
        cb(true)
    end)
end)

ESX.RegisterServerCallback('phone:getSmsBalance', function(source, cb)
    local balance = exports.DarkRoses_Phone:getPhoneBalance(source)
    cb({
        balance = balance,
        smsCost = Config.MessengerApp and Config.MessengerApp.SmsCost or 0,
        costEnabled = not Config.MessengerApp or Config.MessengerApp.EnableSmsCost,
        maxLength = Config.MessengerApp and Config.MessengerApp.MaxMessageLength or 160
    })
end)

ESX.RegisterServerCallback('phone:getMessengerContacts', function(source, cb)
    local identifier = getPlayerIdentifier(source)

    if not identifier then
        cb({})
        return
    end

    MySQL.Async.fetchAll('SELECT id, name, number FROM phone_contacts WHERE owner = @owner ORDER BY name ASC', {
        ['@owner'] = identifier
    }, function(results)
        cb(results or {})
    end)
end)

RegisterNetEvent('phone:messengerMarkRead')
AddEventHandler('phone:messengerMarkRead', function(threadId)
    local source = source
    local identifier = getPlayerIdentifier(source)

    if not identifier then return end

    MySQL.Async.execute('UPDATE ' .. THREAD_TABLE .. ' SET unread = 0 WHERE id = @id AND owner = @owner', {
        ['@id'] = threadId,
        ['@owner'] = identifier
    })
end)

-- veraltet: Nutzung über getIdentifierByPhoneNumber
