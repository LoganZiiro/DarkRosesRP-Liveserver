local users = {}
local codes = {}
local settings = {}
local userSettings = {}

local USERS_FILE = 'database/users.json'
local CODES_FILE = 'database/admin_codes.json'
local SETTINGS_FILE = 'database/tablet_settings.json'
local USER_SETTINGS_FILE = 'database/user_settings.json'
local EMAIL_ACCOUNTS_FILE = 'database/email_accounts.json'

local function loadJson(path)
    local data = LoadResourceFile(GetCurrentResourceName(), path)
    if data then
        local decoded = json.decode(data)
        if decoded then return decoded end
    end
    return {}
end

local function saveJson(path, data)
    SaveResourceFile(GetCurrentResourceName(), path, json.encode(data, { indent = true }), -1)
end

local function getIdentifier(src)
    local identifiers = GetPlayerIdentifiers(src)
    return identifiers and identifiers[1] or ('player:' .. tostring(src))
end

local function getSessionUser(src)
    return sessionUsers and sessionUsers[src]
end

local function loadState()
    users = loadJson(USERS_FILE)
    codes = loadJson(CODES_FILE)
    settings = loadJson(SETTINGS_FILE)
    userSettings = loadJson(USER_SETTINGS_FILE)

    if type(users) ~= 'table' then
        users = {}
    end

    if type(codes) ~= 'table' then
        codes = {}
    else
        -- Falls Codes als Array gespeichert wurden, in Map umwandeln
        local normalized = {}
        for key, value in pairs(codes) do
            if type(key) == 'number' and type(value) == 'table' and value.code then
                normalized[value.code] = value
            else
                normalized[key] = value
            end
        end
        codes = normalized
    end
    if type(settings) ~= 'table' then
        settings = {}
    end
    if type(userSettings) ~= 'table' then
        userSettings = {}
    end

    local emailAccounts = loadJson(EMAIL_ACCOUNTS_FILE)
    if type(emailAccounts) ~= 'table' then
        emailAccounts = {}
    end

    local changed = false
    for index, entry in ipairs(users) do
        if entry.username then
            if not entry.identifier then
                entry.identifier = entry.username
                changed = true
            end

            if not entry.firstname and entry.username then
                entry.firstname = entry.username
                changed = true
            end

            if not entry.lastname then
                entry.lastname = entry.lastname or 'user'
                changed = true
            end

            local identifierAccounts = emailAccounts[entry.identifier]
            if identifierAccounts and #identifierAccounts > 0 then
                local primaryExists = false
                for _, account in ipairs(identifierAccounts) do
                    if account.isPrimary then
                        primaryExists = true
                        break
                    end
                end
                if not primaryExists then
                    identifierAccounts[1].isPrimary = true
                    changed = true
                end
            end
        end
    end

    if changed then
        saveJson(USERS_FILE, users)
        saveJson(EMAIL_ACCOUNTS_FILE, emailAccounts)
    end
end

local function saveState()
    saveJson(USERS_FILE, users)
    saveJson(CODES_FILE, codes)
    saveJson(SETTINGS_FILE, settings)
    saveJson(USER_SETTINGS_FILE, userSettings)
end
RegisterNetEvent('tablet:settings:update')
AddEventHandler('tablet:settings:update', function(payload)
    local src = source
    if type(payload) ~= 'table' then return end

    local identifier = getSessionUser(src)
    if not identifier then return end

    userSettings[identifier] = userSettings[identifier] or {}

    for key, value in pairs(payload) do
        userSettings[identifier][key] = value
    end

    saveJson(USER_SETTINGS_FILE, userSettings)

    TriggerClientEvent('tablet:settings:sync', src, userSettings[identifier])
end)

RegisterNetEvent('tablet:settings:request')
AddEventHandler('tablet:settings:request', function()
    local src = source
    local identifier = getSessionUser(src)
    if not identifier then return end

    if userSettings[identifier] then
        TriggerClientEvent('tablet:settings:sync', src, userSettings[identifier])
        return
    end

    local defaults = {
        transparency = settings.defaultTransparency or 1.0,
        darkMode = settings.defaultDarkMode ~= false
    }
    TriggerClientEvent('tablet:settings:sync', src, defaults)
end)

local function findUserByUsername(username)
    for _, entry in pairs(users) do
        if entry.username == username then
            return entry
        end
    end
    return nil
end

local function generateCode()
    local code
    repeat
        code = string.format('%06d', math.random(0, 999999))
    until not codes[code]
    return code
end

local function formatCodeEntry(code, data)
    return {
        code = code,
        role = data.role or 'user',
        createdAt = data.createdAt or os.time() * 1000,
        createdBy = data.createdBy or 'system'
    }
end

local function sendAdminCodes(src)
    local list = {}
    for code, data in pairs(codes) do
        table.insert(list, formatCodeEntry(code, data))
    end

    table.sort(list, function(a, b)
        return (a.createdAt or 0) > (b.createdAt or 0)
    end)

    TriggerClientEvent('tablet:adminCodes:list', src, list)
end

RegisterServerEvent('tablet:registerUser')
AddEventHandler('tablet:registerUser', function(payload)
    local src = source
    local username = (payload.username or ''):lower()
    local password = payload.password or ''
    local adminCode = payload.adminCode or ''
    local firstname = payload.firstname or payload.firstName or 'User'
    local lastname = payload.lastname or payload.lastName or username

    if #username < 3 then
        TriggerClientEvent('tablet:registrationError', src, 'Benutzername zu kurz')
        return
    end

    if #password < 6 then
        TriggerClientEvent('tablet:registrationError', src, 'Passwort zu kurz')
        return
    end

    if findUserByUsername(username) then
        TriggerClientEvent('tablet:registrationError', src, 'Benutzer existiert bereits')
        return
    end

    local codeEntry = codes[adminCode]
    if not codeEntry then
        TriggerClientEvent('tablet:registrationError', src, 'Ungültiger Admin Code')
        return
    end

    users[#users + 1] = {
        username = username,
        password = password,
        role = codeEntry.role or 'user',
        firstname = firstname,
        lastname = lastname,
        identifier = username,
        createdAt = os.time()
    }

    codes[adminCode] = nil
    saveState()

    TriggerClientEvent('tablet:registrationSuccess', src, {
        username = username,
        role = codeEntry.role or 'user',
        firstname = firstname,
        lastname = lastname
    })
end)

RegisterServerEvent('tablet:loginUser')
AddEventHandler('tablet:loginUser', function(username, password, remember)
    local src = source
    username = (username or ''):lower()
    password = password or ''

    local user = findUserByUsername(username)
    if not user or user.password ~= password then
        TriggerClientEvent('tablet:loginError', src, 'Falsche Anmeldedaten')
        return
    end

    sessionUsers = sessionUsers or {}
    sessionUsers[src] = user.username

    local settingsPayload = userSettings[user.username] or {
        transparency = settings.defaultTransparency or 1.0,
        darkMode = settings.defaultDarkMode ~= false
    }
    TriggerClientEvent('tablet:settings:sync', src, settingsPayload)

    TriggerClientEvent('tablet:loginSuccess', src, {
        username = user.username,
        role = user.role,
        email = user.email,
        remember = remember
    })
end)

RegisterServerEvent('adminCodes:listRequest')
AddEventHandler('adminCodes:listRequest', function()
    local src = source
    sendAdminCodes(src)
end)

RegisterServerEvent('adminCodes:generateRequest')
AddEventHandler('adminCodes:generateRequest', function()
    local src = source
    local identifier = getIdentifier(src)

    local code = generateCode()
    codes[code] = {
        role = 'user',
        createdAt = os.time() * 1000,
        createdBy = identifier
    }

    saveJson(CODES_FILE, codes)

    local entry = formatCodeEntry(code, codes[code])

    TriggerClientEvent('tablet:adminCodes:new', src, entry)
end)

RegisterServerEvent('adminCodes:deleteRequest')
AddEventHandler('adminCodes:deleteRequest', function(code)
    local src = source
    if not code or not codes[code] then
        TriggerClientEvent('tablet:adminCodes:error', src, 'Code nicht gefunden')
        return
    end

    codes[code] = nil
    saveJson(CODES_FILE, codes)

    TriggerClientEvent('tablet:adminCodes:deleted', src, { code = code })
end)

RegisterServerEvent('tablet:createAdminCode')
AddEventHandler('tablet:createAdminCode', function(code, role)
    local src = source
    code = code or ('ADM-' .. math.random(100000, 999999))
    role = role or 'user'

    codes[code] = {
        role = role,
        createdAt = os.time(),
        createdBy = getIdentifier(src)
    }

    saveJson(CODES_FILE, codes)
    TriggerClientEvent('tablet:adminCodeCreated', src, code)
end)

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    loadState()
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    saveState()
end)
