local users = {}
local codes = {}

local USERS_FILE = 'database/users.json'
local CODES_FILE = 'database/admin_codes.json'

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

local function loadState()
    users = loadJson(USERS_FILE)
    codes = loadJson(CODES_FILE)
end

local function saveState()
    saveJson(USERS_FILE, users)
    saveJson(CODES_FILE, codes)
end

local function getIdentifier(src)
    local identifiers = GetPlayerIdentifiers(src)
    return identifiers[1]
end

local function findUserByUsername(username)
    for _, entry in pairs(users) do
        if entry.username == username then
            return entry
        end
    end
    return nil
end

RegisterServerEvent('tablet:registerUser')
AddEventHandler('tablet:registerUser', function(payload)
    local src = source
    local username = (payload.username or ''):lower()
    local password = payload.password or ''
    local adminCode = payload.adminCode or ''
    local email = payload.email or ''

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
        email = email,
        role = codeEntry.role or 'user',
        createdAt = os.time()
    }

    codes[adminCode] = nil
    saveState()

    TriggerClientEvent('tablet:registrationSuccess', src, {
        username = username,
        role = codeEntry.role or 'user'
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

    TriggerClientEvent('tablet:loginSuccess', src, {
        username = user.username,
        role = user.role,
        email = user.email,
        remember = remember
    })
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
