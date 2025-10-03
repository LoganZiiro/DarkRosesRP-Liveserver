-- Register App Client Module
local RegisterApp = {}

-- Register App Konfiguration
RegisterApp.config = {
    appName = 'register',
    appTitle = 'Registrieren',
    appIcon = '📝',
    requiredFields = {'firstname', 'lastname', 'username', 'password', 'confirmPassword', 'adminCode'},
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
        app = 'register'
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
    local firstname = registerData.firstname
    local lastname = registerData.lastname
    local username = registerData.username
    local password = registerData.password
    local confirmPassword = registerData.confirmPassword
    local adminCode = registerData.adminCode
    
    -- Validierung
    if not firstname or not lastname or not username or not password or not confirmPassword or not adminCode then
        RegisterApp.showError('Alle Pflichtfelder müssen ausgefüllt werden')
        return false
    end
    
    -- Vorname validieren
    if string.len(firstname) < 2 then
        RegisterApp.showError('Vorname muss mindestens 2 Zeichen lang sein')
        return false
    end
    
    if not string.match(firstname, '^[a-zA-ZäöüÄÖÜß%s%-]+$') then
        RegisterApp.showError('Vorname darf nur Buchstaben, Leerzeichen und Bindestriche enthalten')
        return false
    end
    
    -- Nachname validieren
    if string.len(lastname) < 2 then
        RegisterApp.showError('Nachname muss mindestens 2 Zeichen lang sein')
        return false
    end
    
    if not string.match(lastname, '^[a-zA-ZäöüÄÖÜß%s%-]+$') then
        RegisterApp.showError('Nachname darf nur Buchstaben, Leerzeichen und Bindestriche enthalten')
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
    
    -- An Server senden
    TriggerServerEvent('tablet:registerUser', {
        firstname = firstname,
        lastname = lastname,
        username = username,
        password = password,
        confirmPassword = confirmPassword,
        adminCode = adminCode
    })

    return true
end

-- Registrierung Erfolg
function RegisterApp.onRegisterSuccess(userData)
    -- UI aktualisieren
    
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
    -- Fehleranzeige erfolgt über UI-Logik außerhalb dieses Moduls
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

-- NUI Message Handler für Registrierung
RegisterNUICallback('registerUser', function(data, cb)
    if not data then
        cb({ success = false, message = 'Ungültige Daten' })
        return
    end

    -- Validierung
    if not data.firstname or not data.lastname or not data.username or not data.password or not data.confirmPassword or not data.adminCode then
        cb({ success = false, message = 'Alle Pflichtfelder müssen ausgefüllt werden' })
        return
    end

    -- An Server senden
    TriggerServerEvent('tablet:registerUser', data)
    cb({ success = true })
end)

-- Export
exports('RegisterApp', RegisterApp)

return RegisterApp
