-- Register App Server Module
local RegisterApp = {}

-- Register App Konfiguration
RegisterApp.config = {
    appName = 'register',
    minUsernameLength = 3,
    minPasswordLength = 6,
    maxUsernameLength = 20,
    maxPasswordLength = 50,
    allowedUsernameChars = '^[a-zA-Z0-9_]+$'
}

-- Admin Codes (können später in eine Datenbank)
local adminCodes = {
    'ADMIN2024',
    'DARKROSES123',
    'TABLET2024',
    'REGISTER2024'
}

-- Register App initialisieren
function RegisterApp.init()
    print('Register App Server initialisiert')
end

-- Admin Code validieren
function RegisterApp.validateAdminCode(code)
    for _, validCode in ipairs(adminCodes) do
        if code == validCode then
            return true
        end
    end
    return false
end

-- Benutzername prüfen
function RegisterApp.validateUsername(username)
    if not username then
        return false, 'Benutzername ist erforderlich'
    end
    
    if string.len(username) < RegisterApp.config.minUsernameLength then
        return false, 'Benutzername muss mindestens ' .. RegisterApp.config.minUsernameLength .. ' Zeichen lang sein'
    end
    
    if string.len(username) > RegisterApp.config.maxUsernameLength then
        return false, 'Benutzername darf maximal ' .. RegisterApp.config.maxUsernameLength .. ' Zeichen lang sein'
    end
    
    if not string.match(username, RegisterApp.config.allowedUsernameChars) then
        return false, 'Benutzername darf nur Buchstaben, Zahlen und Unterstriche enthalten'
    end
    
    -- Prüfen ob Benutzername bereits existiert
    if RegisterApp.usernameExists(username) then
        return false, 'Benutzername bereits vergeben'
    end
    
    return true
end

-- Passwort prüfen
function RegisterApp.validatePassword(password, confirmPassword)
    if not password then
        return false, 'Passwort ist erforderlich'
    end
    
    if string.len(password) < RegisterApp.config.minPasswordLength then
        return false, 'Passwort muss mindestens ' .. RegisterApp.config.minPasswordLength .. ' Zeichen lang sein'
    end
    
    if string.len(password) > RegisterApp.config.maxPasswordLength then
        return false, 'Passwort darf maximal ' .. RegisterApp.config.maxPasswordLength .. ' Zeichen lang sein'
    end
    
    if password ~= confirmPassword then
        return false, 'Passwörter stimmen nicht überein'
    end
    
    return true
end

-- E-Mail prüfen
function RegisterApp.validateEmail(email)
    if email and email ~= '' then
        local pattern = '^[%w._%+-]+@[%w._%+-]+%.%w+$'
        if not string.match(email, pattern) then
            return false, 'Ungültige E-Mail-Adresse'
        end
    end
    return true
end

-- Prüfen ob Benutzername bereits existiert
function RegisterApp.usernameExists(username)
    local users = RegisterApp.loadUsers()
    
    for identifier, userData in pairs(users) do
        if userData.username == username then
            return true
        end
    end
    
    return false
end

-- Benutzer registrieren
function RegisterApp.registerUser(identifier, userData)
    local username = userData.username
    local password = userData.password
    local confirmPassword = userData.confirmPassword
    local adminCode = userData.adminCode
    local email = userData.email or ''
    
    -- Admin Code prüfen
    if not RegisterApp.validateAdminCode(adminCode) then
        return false, 'Ungültiger Admin Code'
    end
    
    -- Benutzername prüfen
    local usernameValid, usernameError = RegisterApp.validateUsername(username)
    if not usernameValid then
        return false, usernameError
    end
    
    -- Passwort prüfen
    local passwordValid, passwordError = RegisterApp.validatePassword(password, confirmPassword)
    if not passwordValid then
        return false, passwordError
    end
    
    -- E-Mail prüfen
    local emailValid, emailError = RegisterApp.validateEmail(email)
    if not emailValid then
        return false, emailError
    end
    
    -- Benutzer erstellen
    local newUser = {
        username = username,
        password = password, -- In Produktion sollte das gehashed werden
        email = email,
        role = 'user',
        created = os.date('%Y-%m-%dT%H:%M:%SZ'),
        active = true,
        lastLogin = nil
    }
    
    -- Benutzer speichern
    local users = RegisterApp.loadUsers()
    users[identifier] = newUser
    RegisterApp.saveUsers(users)
    
    return true, newUser
end

-- Benutzer laden
function RegisterApp.loadUsers()
    local users = LoadResourceFile(GetCurrentResourceName(), 'database/tablet_users.json')
    if users then
        return json.decode(users) or {}
    end
    return {}
end

-- Benutzer speichern
function RegisterApp.saveUsers(users)
    local jsonData = json.encode(users)
    SaveResourceFile(GetCurrentResourceName(), 'database/tablet_users.json', jsonData, -1)
end

-- Admin Code hinzufügen
function RegisterApp.addAdminCode(code)
    table.insert(adminCodes, code)
    print('Admin Code hinzugefügt:', code)
end

-- Admin Code entfernen
function RegisterApp.removeAdminCode(code)
    for i, adminCode in ipairs(adminCodes) do
        if adminCode == code then
            table.remove(adminCodes, i)
            print('Admin Code entfernt:', code)
            return true
        end
    end
    return false
end

-- Alle Admin Codes anzeigen
function RegisterApp.getAdminCodes()
    return adminCodes
end

-- Events
RegisterServerEvent('tablet:registerUser')
AddEventHandler('tablet:registerUser', function(userData)
    local source = source
    local identifier = GetPlayerIdentifiers(source)[1]
    
    local success, result = RegisterApp.registerUser(identifier, userData)
    
    if success then
        TriggerClientEvent('tablet:registerSuccess', source, result)
    else
        TriggerClientEvent('tablet:registerError', source, result)
    end
end)

-- Admin Commands
RegisterCommand('addadmincode', function(source, args)
    if source == 0 then -- Console only
        if args[1] then
            RegisterApp.addAdminCode(args[1])
            print('Admin Code hinzugefügt:', args[1])
        else
            print('Verwendung: addadmincode <code>')
        end
    end
end, true)

RegisterCommand('removeadmincode', function(source, args)
    if source == 0 then -- Console only
        if args[1] then
            if RegisterApp.removeAdminCode(args[1]) then
                print('Admin Code entfernt:', args[1])
            else
                print('Admin Code nicht gefunden:', args[1])
            end
        else
            print('Verwendung: removeadmincode <code>')
        end
    end
end, true)

RegisterCommand('listadmincodes', function(source, args)
    if source == 0 then -- Console only
        local codes = RegisterApp.getAdminCodes()
        print('Verfügbare Admin Codes:')
        for i, code in ipairs(codes) do
            print(i .. ': ' .. code)
        end
    end
end, true)

-- Export
exports('RegisterApp', RegisterApp)

return RegisterApp
