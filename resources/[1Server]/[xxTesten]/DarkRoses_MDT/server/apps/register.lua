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
    return true
end

-- Prüfen ob Benutzername bereits existiert
function RegisterApp.usernameExists(username)
    local users = RegisterApp.loadUsers()
    
    for _, userData in ipairs(users) do
        if userData.username == username then
            return true
        end
    end
    
    return false
end

-- Vor- und Nachname prüfen
function RegisterApp.validateName(name, fieldName)
    if not name or name == '' then
        return false, fieldName .. ' ist erforderlich'
    end
    
    if string.len(name) < 2 then
        return false, fieldName .. ' muss mindestens 2 Zeichen lang sein'
    end
    
    if string.len(name) > 50 then
        return false, fieldName .. ' darf maximal 50 Zeichen lang sein'
    end
    
    if not string.match(name, '^[a-zA-ZäöüÄÖÜß%s%-]+$') then
        return false, fieldName .. ' darf nur Buchstaben, Leerzeichen und Bindestriche enthalten'
    end
    
    return true
end

-- Benutzer registrieren
function RegisterApp.registerUser(identifier, userData)
    local firstname = userData.firstname
    local lastname = userData.lastname
    local username = userData.username
    local password = userData.password
    local confirmPassword = userData.confirmPassword
    local adminCode = userData.adminCode
    
    -- Admin Code prüfen
    if not RegisterApp.validateAdminCode(adminCode) then
        return false, 'Ungültiger Admin Code'
    end
    
    -- Vorname prüfen
    local firstnameValid, firstnameError = RegisterApp.validateName(firstname, 'Vorname')
    if not firstnameValid then
        return false, firstnameError
    end
    
    -- Nachname prüfen
    local lastnameValid, lastnameError = RegisterApp.validateName(lastname, 'Nachname')
    if not lastnameValid then
        return false, lastnameError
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
    
    -- Benutzer erstellen
    local newUser = {
        username = username,
        identifier = identifier,
        password = password, -- In Produktion sollte das gehashed werden
        role = 'user',
        createdAt = os.time(),
        firstname = firstname,
        lastname = lastname,
        lastLogin = nil
    }
    
    -- Benutzer speichern
    local users = RegisterApp.loadUsers()
    table.insert(users, newUser)
    RegisterApp.saveUsers(users)
    
    return true, newUser
end

-- Benutzer laden
function RegisterApp.loadUsers()
    local users = LoadResourceFile(GetCurrentResourceName(), 'database/users.json')
    if users then
        local userArray = json.decode(users)
        if userArray and type(userArray) == 'table' then
            return userArray
        end
    end
    return {}
end

-- Benutzer speichern
function RegisterApp.saveUsers(users)
    local jsonData = json.encode(users, { indent = true })
    SaveResourceFile(GetCurrentResourceName(), 'database/users.json', jsonData, -1)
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
