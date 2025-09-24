-- Login App Client Module
local LoginApp = {}

-- Login App Konfiguration
LoginApp.config = {
    appName = 'login',
    appTitle = 'Anmelden',
    appIcon = '🔐',
    requiredFields = {'username', 'password'},
    optionalFields = {'remember'}
}

-- Login App initialisieren
function LoginApp.init()
    print('Login App initialisiert')
end

-- Login App öffnen
function LoginApp.open()
    SendNUIMessage({
        type = 'openApp',
        app = 'login',
        data = {
            title = LoginApp.config.appTitle,
            icon = LoginApp.config.appIcon
        }
    })
end

-- Login App schließen
function LoginApp.close()
    SendNUIMessage({
        type = 'closeApp',
        app = 'login'
    })
end

-- Login Daten verarbeiten
function LoginApp.handleLogin(loginData)
    local username = loginData.username
    local password = loginData.password
    local remember = loginData.remember or false
    
    -- Validierung
    if not username or not password then
        LoginApp.showError('Benutzername und Passwort sind erforderlich')
        return false
    end
    
    if string.len(username) < 3 then
        LoginApp.showError('Benutzername muss mindestens 3 Zeichen lang sein')
        return false
    end
    
    if string.len(password) < 6 then
        LoginApp.showError('Passwort muss mindestens 6 Zeichen lang sein')
        return false
    end
    
    -- An Server senden
    TriggerServerEvent('tablet:loginUser', username, password, remember)
    
    return true
end

-- Login Erfolg
function LoginApp.onLoginSuccess(userData)
    -- Benutzerdaten speichern
    if userData.remember then
        LoginApp.saveUserData(userData)
    end
    
    -- UI aktualisieren
    SendNUIMessage({
        type = 'loginSuccess',
        data = userData
    })
    
    -- Zur Hauptseite wechseln
    LoginApp.close()
    TriggerEvent('tablet:showMainPage')
end

-- Login Fehler
function LoginApp.onLoginError(errorMessage)
    LoginApp.showError(errorMessage)
end

-- Fehler anzeigen
function LoginApp.showError(message)
    SendNUIMessage({
        type = 'showError',
        app = 'login',
        message = message
    })
end

-- Benutzerdaten speichern
function LoginApp.saveUserData(userData)
    local data = {
        username = userData.username,
        remember = true,
        timestamp = os.time()
    }
    
    -- In lokaler Datei speichern
    local jsonData = json.encode(data)
    -- Hier würde normalerweise eine Datei gespeichert werden
    print('Benutzerdaten gespeichert:', jsonData)
end

-- Gespeicherte Benutzerdaten laden
function LoginApp.loadUserData()
    -- Hier würde normalerweise eine Datei geladen werden
    -- Für jetzt return nil
    return nil
end

-- Auto-Login prüfen
function LoginApp.checkAutoLogin()
    local userData = LoginApp.loadUserData()
    if userData and userData.remember then
        -- Auto-Login durchführen
        LoginApp.handleLogin({
            username = userData.username,
            password = '', -- Passwort muss erneut eingegeben werden
            remember = true
        })
    end
end

-- Events
RegisterNetEvent('tablet:loginSuccess')
AddEventHandler('tablet:loginSuccess', function(userData)
    LoginApp.onLoginSuccess(userData)
end)

RegisterNetEvent('tablet:loginError')
AddEventHandler('tablet:loginError', function(errorMessage)
    LoginApp.onLoginError(errorMessage)
end)

-- Export
exports('LoginApp', LoginApp)

return LoginApp
