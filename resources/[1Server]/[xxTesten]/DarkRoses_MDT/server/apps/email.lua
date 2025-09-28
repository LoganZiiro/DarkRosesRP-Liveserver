local EmailApp = {}

local ACCOUNTS_FILE = 'database/email_accounts.json'
local MESSAGES_FILE = 'database/email_messages.json'
local USERS_FILE = 'database/users.json'

local MAX_ACCOUNTS = 3

local function loadJson(path)
    local raw = LoadResourceFile(GetCurrentResourceName(), path)
    if not raw or raw == '' then
        return {}
    end

    local ok, data = pcall(json.decode, raw)
    if not ok or type(data) ~= 'table' then
        print('[EmailApp] Warnung: Datei konnte nicht gelesen werden', path)
        return {}
    end

    return data
end

local function saveJson(path, data)
    local encoded = json.encode(data, { indent = true })
    SaveResourceFile(GetCurrentResourceName(), path, encoded, -1)
end

local function getIdentifier(src)
    if exports and exports['DarkRoses_MDT'] and exports['DarkRoses_MDT'].getIdentifier then
        return exports['DarkRoses_MDT']:getIdentifier(src)
    end

    local identifiers = GetPlayerIdentifiers(src)
    return identifiers and identifiers[1] or ('player:' .. tostring(src))
end

local function ensureTables()
    EmailApp.accounts = EmailApp.accounts or loadJson(ACCOUNTS_FILE)
    EmailApp.messages = EmailApp.messages or loadJson(MESSAGES_FILE)
    EmailApp.users = EmailApp.users or loadJson(USERS_FILE)

    if type(EmailApp.accounts) ~= 'table' then EmailApp.accounts = {} end
    if type(EmailApp.messages) ~= 'table' then EmailApp.messages = {} end
    if type(EmailApp.users) ~= 'table' then EmailApp.users = {} end
end

local function findUserByIdentifier(identifier)
    if type(EmailApp.users) ~= 'table' then return nil end

    for _, user in pairs(EmailApp.users) do
        if user.identifier == identifier or user.username == identifier then
            return user
        end
    end

    return nil
end

local function buildPrimaryEmail(user)
    local firstname = (user and user.firstname) or 'user'
    local lastname = (user and user.lastname) or 'account'

    local localPart = (firstname .. '.' .. lastname):gsub('%s+', '.'):lower()
    localPart = localPart:gsub('[^a-z0-9._]', '')
    localPart = localPart ~= '' and localPart or ('user' .. math.random(1000, 9999))

    return localPart .. '@los-santos.us', localPart
end

local function getPlayerAccounts(identifier)
    ensureTables()
    EmailApp.accounts[identifier] = EmailApp.accounts[identifier] or {}
    return EmailApp.accounts[identifier]
end

local function getMessages(identifier)
    ensureTables()
    EmailApp.messages[identifier] = EmailApp.messages[identifier] or {
        inbox = {},
        sent = {}
    }
    return EmailApp.messages[identifier]
end

local function serializeAccounts(accounts)
    local result = {}
    for _, account in ipairs(accounts) do
        table.insert(result, {
            id = account.id,
            email = account.email,
            label = account.label,
            isPrimary = account.isPrimary,
            createdAt = account.createdAt
        })
    end
    return result
end

local function ensurePrimaryAccount(identifier)
    local accounts = getPlayerAccounts(identifier)
    if #accounts > 0 then
        for _, account in ipairs(accounts) do
            if account.isPrimary then
                return account
            end
        end
    end

    local user = findUserByIdentifier(identifier)
    local emailAddress, localPart = buildPrimaryEmail(user)

    local account = {
        id = 'primary',
        email = emailAddress,
        localPart = localPart,
        isPrimary = true,
        createdAt = os.time(),
        label = 'Standard'
    }

    accounts[1] = account
    saveJson(ACCOUNTS_FILE, EmailApp.accounts)

    local messages = getMessages(identifier)
    messages.inbox['primary'] = messages.inbox['primary'] or {}
    messages.sent['primary'] = messages.sent['primary'] or {}
    saveJson(MESSAGES_FILE, EmailApp.messages)

    return account
end

local function createAccount(identifier, payload)
    local accounts = getPlayerAccounts(identifier)

    if #accounts >= MAX_ACCOUNTS then
        return false, 'Maximale Anzahl von drei Adressen erreicht.'
    end

    local localPart = (payload.localPart or ''):lower()
    local label = payload.label
    local password = payload.password or ''

    if not localPart:match('^[a-z0-9._]+$') then
        return false, 'Adresse enthält ungültige Zeichen.'
    end

    if #password < 6 then
        return false, 'Passwort zu kurz.'
    end

    for _, account in ipairs(accounts) do
        if account.localPart == localPart then
            return false, 'Adresse bereits vorhanden.'
        end
    end

    local accountId = ('a_%s_%s'):format(localPart, os.time())
    local emailAddress = localPart .. '@los-santos.us'

    local newAccount = {
        id = accountId,
        email = emailAddress,
        localPart = localPart,
        label = label,
        isPrimary = false,
        password = password,
        createdAt = os.time()
    }

    table.insert(accounts, newAccount)
    saveJson(ACCOUNTS_FILE, EmailApp.accounts)

    return true, newAccount
end

local function removeAccount(identifier, accountId)
    local accounts = getPlayerAccounts(identifier)

    for index, account in ipairs(accounts) do
        if account.id == accountId then
            if account.isPrimary then
                return false, 'Standardkonto kann nicht entfernt werden.'
            end

            table.remove(accounts, index)
            saveJson(ACCOUNTS_FILE, EmailApp.accounts)

            local messages = getMessages(identifier)
            messages.inbox[accountId] = nil
            messages.sent[accountId] = nil
            saveJson(MESSAGES_FILE, EmailApp.messages)

            return true
        end
    end

    return false, 'Konto nicht gefunden.'
end

local function addMessage(identifier, accountId, folder, message)
    local messages = getMessages(identifier)
    messages[folder] = messages[folder] or {}
    messages[folder][accountId] = messages[folder][accountId] or {}
    table.insert(messages[folder][accountId], 1, message)
    saveJson(MESSAGES_FILE, EmailApp.messages)
end

function EmailApp.init()
    ensureTables()
    print('[EmailApp] Server initialisiert')
end

local function sendInitData(src)
    local identifier = getIdentifier(src)
    local accounts = getPlayerAccounts(identifier)
    ensurePrimaryAccount(identifier)

    TriggerClientEvent('tablet:email:initData', src, {
        accounts = serializeAccounts(accounts),
        inbox = getMessages(identifier).inbox,
        sent = getMessages(identifier).sent,
        selectedAccountId = accounts[1] and accounts[1].id or nil
    })
end

RegisterServerEvent('tablet:email:init')
AddEventHandler('tablet:email:init', function()
    local src = source
    ensureTables()
    ensurePrimaryAccount(getIdentifier(src))
    sendInitData(src)
end)

RegisterServerEvent('tablet:email:createAccount')
AddEventHandler('tablet:email:createAccount', function(payload)
    local src = source
    ensureTables()

    local identifier = getIdentifier(src)
    local success, result = createAccount(identifier, payload or {})

    if success then
        TriggerClientEvent('tablet:email:accountCreated', src, {
            account = {
                id = result.id,
                email = result.email,
                label = result.label,
                isPrimary = result.isPrimary,
                createdAt = result.createdAt
            }
        })
    else
        TriggerClientEvent('tablet:email:accountError', src, result)
    end
end)

RegisterServerEvent('tablet:email:removeAccount')
AddEventHandler('tablet:email:removeAccount', function(accountId)
    local src = source
    ensureTables()

    local identifier = getIdentifier(src)
    local success, message = removeAccount(identifier, accountId)

    if success then
        TriggerClientEvent('tablet:email:accountRemoved', src, { accountId = accountId })
    else
        TriggerClientEvent('tablet:email:accountError', src, message)
    end
end)

RegisterServerEvent('tablet:email:fetchMessages')
AddEventHandler('tablet:email:fetchMessages', function(accountId, folder)
    local src = source
    ensureTables()

    local identifier = getIdentifier(src)
    local messages = getMessages(identifier)
    local result = messages[folder] and messages[folder][accountId] or {}

    TriggerClientEvent('tablet:email:messages', src, {
        accountId = accountId,
        folder = folder,
        messages = result
    })
end)

RegisterServerEvent('tablet:email:refresh')
AddEventHandler('tablet:email:refresh', function()
    local src = source
    ensureTables()
    sendInitData(src)
end)

RegisterServerEvent('tablet:email:send')
AddEventHandler('tablet:email:send', function(payload)
    local src = source
    ensureTables()

    if type(payload) ~= 'table' then
        TriggerClientEvent('tablet:email:sendResult', src, { success = false, message = 'Ungültige Daten.' })
        return
    end

    local identifier = getIdentifier(src)
    local accounts = getPlayerAccounts(identifier)

    local account
    for _, entry in ipairs(accounts) do
        if entry.id == payload.accountId then
            account = entry
            break
        end
    end

    if not account then
        TriggerClientEvent('tablet:email:sendResult', src, { success = false, message = 'Konto nicht gefunden.' })
        return
    end

    if not account.isPrimary then
        if not payload.accountPassword or payload.accountPassword ~= account.password then
            TriggerClientEvent('tablet:email:sendResult', src, { success = false, message = 'Falsches Kontopasswort.' })
            return
        end
    end

    if not payload.subject or payload.subject == '' then
        TriggerClientEvent('tablet:email:sendResult', src, { success = false, message = 'Betreff darf nicht leer sein.' })
        return
    end

    if not payload.to or not payload.to:match('.+@.+') then
        TriggerClientEvent('tablet:email:sendResult', src, { success = false, message = 'Empfänger ungültig.' })
        return
    end

    local message = {
        id = 'msg_' .. os.time(),
        from = account.email,
        to = payload.to,
        subject = payload.subject,
        body = payload.body or '',
        timestamp = os.date('%d.%m.%Y %H:%M'),
        folder = 'sent',
        preview = string.sub(payload.body or '', 1, 140)
    }

    addMessage(identifier, account.id, 'sent', message)

    TriggerClientEvent('tablet:email:sendResult', src, {
        success = true
    })
end)

return EmailApp

