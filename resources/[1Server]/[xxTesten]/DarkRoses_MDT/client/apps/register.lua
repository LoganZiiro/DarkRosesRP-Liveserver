-- Register App Client Module
local RegisterApp = {}

-- Register App Konfiguration
RegisterApp.config = {
    appName = 'register',
    appTitle = 'Registrieren',
    appIcon = '📝',
    requiredFields = {'username', 'password', 'confirmPassword', 'adminCode'},
    optionalFields = {'email'}
}

-- Register App initialisieren
function RegisterApp.init()
    print('Register App initialisiert')
end

-- Register App öffnen
function RegisterApp.open()
    SendNUIMessage({
        type = 'openApp',
        app = 'register',
        data = {
            title = RegisterApp.config.appTitle,
            icon = RegisterApp.config.appIcon
        }
    })
end

-- Register App schließen
function RegisterApp.close()
    SendNUIMessage({
        type = 'closeApp',
        app = 'register'
    })
end

-- Registrierungsdaten verarbeiten
function RegisterApp.handleRegister(registerData)
    local username = registerData.username
    local password = registerData.password
    local confirmPassword = registerData.confirmPassword
    local adminCode = registerData.adminCode
    local email = registerData.email or ''
    
    -- Validierung
    if not username or not password or not confirmPassword or not adminCode then
        RegisterApp.showError('Alle Pflichtfelder müssen ausgefüllt werden')
        return false
    end
    
    if string.len(username) < 3 then
        RegisterApp.showError('Benutzername muss mindestens 3 Zeichen lang sein')
        return false
    end
    
    if not string.match(username, '^[a-zA-Z0-9_]+$') then
        RegisterApp.showError('Benutzername darf nur Buchstaben, Zahlen und Unterstriche enthalten')
        return false
    end
    
    if string.len(password) < 6 then
        RegisterApp.showError('Passwort muss mindestens 6 Zeichen lang sein')
        return false
    end
    
    if password ~= confirmPassword then
        RegisterApp.showError('Passwörter stimmen nicht überein')
        return false
    end
    
    if string.len(adminCode) < 4 then
        RegisterApp.showError('Admin Code muss mindestens 4 Zeichen lang sein')
        return false
    end
    
    if email ~= '' and not RegisterApp.isValidEmail(email) then
        RegisterApp.showError('Bitte geben Sie eine gültige E-Mail-Adresse ein')
        return false
    end
    
    -- An Server senden
    TriggerServerEvent('tablet:registerUser', {
        username = username,
        password = password,
        adminCode = adminCode,
        email = email
    })
    
    return true
end

-- E-Mail Validierung
function RegisterApp.isValidEmail(email)
    local pattern = '^[%w._%+-]+@[%w._%+-]+%.%w+$'
    return string.match(email, pattern) ~= nil
end

-- Registrierung Erfolg
function RegisterApp.onRegisterSuccess(userData)
    -- UI aktualisieren
    SendNUIMessage({
        type = 'registerSuccess',
        data = userData
    })
    
    -- Nach 2 Sekunden zur Login-Seite wechseln
    Citizen.SetTimeout(2000, function()
        RegisterApp.close()
        TriggerEvent('tablet:showLoginPage')
    end)
end

-- Registrierung Fehler
function RegisterApp.onRegisterError(errorMessage)
    RegisterApp.showError(errorMessage)
end

-- Fehler anzeigen
function RegisterApp.showError(message)
    SendNUIMessage({
        type = 'showError',
        app = 'register',
        message = message
    })
end

-- Admin Code prüfen (Client-seitige Vorprüfung)
function RegisterApp.validateAdminCode(code)
    -- Hier könnte eine Client-seitige Validierung stattfinden
    -- Die eigentliche Prüfung erfolgt Server-seitig
    return string.len(code) >= 4
end

-- Events
RegisterNetEvent('tablet:registerSuccess')
AddEventHandler('tablet:registerSuccess', function(userData)
    RegisterApp.onRegisterSuccess(userData)
end)

RegisterNetEvent('tablet:registerError')
AddEventHandler('tablet:registerError', function(errorMessage)
    RegisterApp.onRegisterError(errorMessage)
end)

-- Export
exports('RegisterApp', RegisterApp)

return RegisterApp
