local users = {}
local codes = {}
local settings = {}
local userSettings = {}
local appStatuses = {}

local USERS_FILE = 'database/users.json'
local CODES_FILE = 'database/admin_codes.json'
local SETTINGS_FILE = 'database/tablet_settings.json'
local USER_SETTINGS_FILE = 'database/user_settings.json'
local EMAIL_ACCOUNTS_FILE = 'database/email_accounts.json'
local APP_STATUSES_FILE = 'database/app_statuses.json'

local ALLOWED_APP_STATUSES = {
    available = true,
    maintenance = true,
    soon = true
}

local KNOWN_APPS = {
    settings = true,
    email = true,
    profile = true,
    admin = true,
    login = true,
    register = true,
    police = true,
    twitter = true
}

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
    appStatuses = loadJson(APP_STATUSES_FILE)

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
    if type(appStatuses) ~= 'table' then
        appStatuses = {}
    end

    for appName, _ in pairs(KNOWN_APPS) do
        if not appStatuses[appName] then
            appStatuses[appName] = {
                status = 'available',
                updatedAt = os.time() * 1000,
                updatedBy = 'system'
            }
        end
    end

    -- normalize existing statuses without forcing save unless needed
    local changedStatuses = false
    for app, data in pairs(appStatuses) do
        if type(data) == 'string' then
            appStatuses[app] = {
                status = data,
                updatedAt = os.time() * 1000,
                updatedBy = 'system'
            }
            changedStatuses = true
        elseif type(data) ~= 'table' then
            appStatuses[app] = nil
            changedStatuses = true
        else
            if not appStatuses[app].status or not ALLOWED_APP_STATUSES[appStatuses[app].status] then
                appStatuses[app].status = 'available'
                changedStatuses = true
            end
            if not appStatuses[app].updatedAt then
                appStatuses[app].updatedAt = os.time() * 1000
                changedStatuses = true
            end
            if not appStatuses[app].updatedBy then
                appStatuses[app].updatedBy = 'system'
                changedStatuses = true
            end
        end
    end

    local emailAccounts = loadJson(EMAIL_ACCOUNTS_FILE)
    if type(emailAccounts) ~= 'table' then
        emailAccounts = {}
    end

    local changedUsers = false
    for index, entry in ipairs(users) do
        if entry.username then
            if not entry.identifier then
                entry.identifier = entry.username
                changedUsers = true
            end

            if not entry.firstname and entry.username then
                entry.firstname = entry.username
                changedUsers = true
            end

            if not entry.lastname then
                entry.lastname = entry.lastname or 'user'
                changedUsers = true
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
                    changedUsers = true
                end
            end
        end
    end

    if changedUsers then
        saveJson(USERS_FILE, users)
        saveJson(EMAIL_ACCOUNTS_FILE, emailAccounts)
    end
end

local function saveState()
    saveJson(USERS_FILE, users)
    saveJson(CODES_FILE, codes)
    saveJson(SETTINGS_FILE, settings)
    saveJson(USER_SETTINGS_FILE, userSettings)
    saveJson(APP_STATUSES_FILE, appStatuses)
end
RegisterNetEvent('tablet:settings:update')
AddEventHandler('tablet:settings:update', function(payload)
    local src = source
    if type(payload) ~= 'table' then return end

    local identifier = payload.sessionId or getSessionUser(src)
    if not identifier and payload.username then
        identifier = payload.username
    end
    if not identifier then return end

    if type(payload.transparency) == 'number' then
        if payload.transparency <= 1 then
            payload.transparency = payload.transparency * 100
        end
        payload.transparency = math.max(10, math.min(math.floor(payload.transparency + 0.5), 100))
    end

    userSettings[identifier] = userSettings[identifier] or {}
    userSettings[identifier].username = identifier

    for key, value in pairs(payload) do
        if key ~= 'sessionId' then
            userSettings[identifier][key] = value
        end
    end

    saveJson(USER_SETTINGS_FILE, userSettings)

    print(('[Tablet][Server] Einstellungen gespeichert für %s: %s'):format(identifier, json.encode(userSettings[identifier])))
    TriggerClientEvent('tablet:settings:sync', src, userSettings[identifier])
end)

RegisterNetEvent('tablet:settings:request')
AddEventHandler('tablet:settings:request', function(explicitIdentifier)
    local src = source
    local identifier = explicitIdentifier or getSessionUser(src)
    if not identifier then
        print('[Tablet][Settings] Keine Identifier für src', src)
        return
    end

    if userSettings[identifier] then
        userSettings[identifier].username = userSettings[identifier].username or identifier
        TriggerClientEvent('tablet:settings:sync', src, userSettings[identifier])
        return
    end

    local defaults = {
        transparency = (settings.defaultTransparency or 1.0) * 100,
        darkMode = settings.defaultDarkMode ~= false,
        username = identifier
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

local function getAppStatusList()
    local list = {}
    for appName, info in pairs(appStatuses) do
        if KNOWN_APPS[appName] then
            table.insert(list, {
                app = appName,
                status = info.status or 'available',
                updatedAt = info.updatedAt,
                updatedBy = info.updatedBy
            })
        end
    end

    table.sort(list, function(a, b)
        return (a.app or '') < (b.app or '')
    end)

    return list
end

local function sendAppStatuses(src)
    TriggerClientEvent('tablet:adminApps:statusList', src, getAppStatusList())
end

local function updateAppStatus(appName, status, identifier)
    if not KNOWN_APPS[appName] then
        return false, 'App nicht gefunden'
    end

    if not ALLOWED_APP_STATUSES[status] then
        return false, 'Ungültiger Status'
    end

    appStatuses[appName] = {
        status = status,
        updatedAt = os.time() * 1000,
        updatedBy = identifier or 'system'
    }

    saveJson(APP_STATUSES_FILE, appStatuses)
    return true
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
    print(('[Tablet][Login] %s eingeloggt (src=%s)'):format(user.username, tostring(src)))

    local settingsPayload = userSettings[user.username] or {
        transparency = (settings.defaultTransparency or 1.0) * 100,
        darkMode = settings.defaultDarkMode ~= false
    }
    settingsPayload.username = user.username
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

RegisterServerEvent('adminApps:statusListRequest')
AddEventHandler('adminApps:statusListRequest', function()
    local src = source
    sendAppStatuses(src)
end)

RegisterServerEvent('adminApps:updateStatusRequest')
AddEventHandler('adminApps:updateStatusRequest', function(data)
    local src = source
    if type(data) ~= 'table' then
        TriggerClientEvent('tablet:adminApps:statusError', src, {
            message = 'Ungültige Daten'
        })
        return
    end

    local appName = data.app
    local status = data.status
    if type(appName) ~= 'string' or type(status) ~= 'string' then
        TriggerClientEvent('tablet:adminApps:statusError', src, {
            message = 'Ungültige Daten'
        })
        return
    end

    appName = appName:lower()
    status = status:lower()

    local identifier = getIdentifier(src)
    local success, message = updateAppStatus(appName, status, identifier)
    if not success then
        TriggerClientEvent('tablet:adminApps:statusError', src, {
            message = message or 'Status konnte nicht aktualisiert werden'
        })
        return
    end

    local payload = {
        app = appName,
        status = status,
        updatedAt = appStatuses[appName].updatedAt,
        updatedBy = appStatuses[appName].updatedBy
    }

    TriggerClientEvent('tablet:adminApps:statusUpdated', src, payload)
    TriggerClientEvent('tablet:adminApps:statusBroadcast', -1, payload)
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
