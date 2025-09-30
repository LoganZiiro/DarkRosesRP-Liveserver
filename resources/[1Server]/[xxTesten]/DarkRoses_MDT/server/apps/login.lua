-- Login App Server Module
local LoginApp = {}

-- Login App Konfiguration
LoginApp.config = {
    appName = 'login',
    maxLoginAttempts = 5,
    lockoutTime = 300, -- 5 Minuten
    sessionTimeout = 3600 -- 1 Stunde
}

-- Login Versuche Tracking
local loginAttempts = {}
local lockedAccounts = {}

-- Login App initialisieren
function LoginApp.init()
    print('Login App Server initialisiert')
end

-- Benutzer authentifizieren
function LoginApp.authenticateUser(identifier, username, password)
    -- Account gesperrt prüfen
    if lockedAccounts[identifier] and os.time() < lockedAccounts[identifier] then
        return false, 'Account ist gesperrt. Versuchen Sie es später erneut.'
    end
    
    -- Login Versuche prüfen
    if loginAttempts[identifier] and loginAttempts[identifier].count >= LoginApp.config.maxLoginAttempts then
        lockedAccounts[identifier] = os.time() + LoginApp.config.lockoutTime
        return false, 'Zu viele fehlgeschlagene Anmeldeversuche. Account gesperrt.'
    end
    
    -- Benutzerdaten laden
    local userData = LoginApp.loadUserData(username)
    if not userData then
        LoginApp.recordFailedAttempt(identifier)
        return false, 'Benutzername oder Passwort falsch'
    end
    
    -- Passwort prüfen
    if userData.password ~= password then
        LoginApp.recordFailedAttempt(identifier)
        return false, 'Benutzername oder Passwort falsch'
    end
    
    -- Erfolgreiche Anmeldung
    LoginApp.clearFailedAttempts(identifier)
    
    -- Session erstellen
    local sessionData = {
        username = username,
        identifier = identifier,
        loginTime = os.time(),
        lastActivity = os.time()
    }
    
    LoginApp.createSession(identifier, sessionData)
    
    return true, sessionData
end

-- Benutzerdaten laden
function LoginApp.loadUserData(username)
    local users = LoadResourceFile(GetCurrentResourceName(), 'database/users.json')
    if users then
        local userArray = json.decode(users)
        if userArray and type(userArray) == 'table' then
            for _, userData in ipairs(userArray) do
                if userData.username == username then
                    return userData
                end
            end
        end
    end
    return nil
end

-- Fehlgeschlagene Anmeldung aufzeichnen
function LoginApp.recordFailedAttempt(identifier)
    if not loginAttempts[identifier] then
        loginAttempts[identifier] = {
            count = 0,
            lastAttempt = 0
        }
    end
    
    loginAttempts[identifier].count = loginAttempts[identifier].count + 1
    loginAttempts[identifier].lastAttempt = os.time()
end

-- Fehlgeschlagene Anmeldungen löschen
function LoginApp.clearFailedAttempts(identifier)
    loginAttempts[identifier] = nil
end

-- Session erstellen
function LoginApp.createSession(identifier, sessionData)
    local sessions = LoginApp.loadSessions()
    sessions[identifier] = sessionData
    LoginApp.saveSessions(sessions)
end

-- Session laden
function LoginApp.loadSessions()
    local sessions = LoadResourceFile(GetCurrentResourceName(), 'database/tablet_sessions.json')
    if sessions then
        return json.decode(sessions) or {}
    end
    return {}
end

-- Session speichern
function LoginApp.saveSessions(sessions)
    local jsonData = json.encode(sessions)
    SaveResourceFile(GetCurrentResourceName(), 'database/tablet_sessions.json', jsonData, -1)
end

-- Session prüfen
function LoginApp.validateSession(identifier)
    local sessions = LoginApp.loadSessions()
    local session = sessions[identifier]
    
    if not session then
        return false
    end
    
    -- Session Timeout prüfen
    if os.time() - session.lastActivity > LoginApp.config.sessionTimeout then
        LoginApp.destroySession(identifier)
        return false
    end
    
    -- Last Activity aktualisieren
    session.lastActivity = os.time()
    LoginApp.createSession(identifier, session)
    
    return true, session
end

-- Session zerstören
function LoginApp.destroySession(identifier)
    local sessions = LoginApp.loadSessions()
    sessions[identifier] = nil
    LoginApp.saveSessions(sessions)
end

-- Benutzer abmelden
function LoginApp.logoutUser(identifier)
    LoginApp.destroySession(identifier)
end

-- Events
RegisterServerEvent('tablet:loginUser')
AddEventHandler('tablet:loginUser', function(username, password, remember)
    local source = source
    local identifier = GetPlayerIdentifiers(source)[1]
    
    local success, result = LoginApp.authenticateUser(identifier, username, password)
    
    if success then
        TriggerClientEvent('tablet:loginSuccess', source, result)
    else
        TriggerClientEvent('tablet:loginError', source, result)
    end
end)

RegisterServerEvent('tablet:logoutUser')
AddEventHandler('tablet:logoutUser', function()
    local source = source
    local identifier = GetPlayerIdentifiers(source)[1]
    
    LoginApp.logoutUser(identifier)
    TriggerClientEvent('tablet:logoutSuccess', source)
end)

-- Session Cleanup (alle 5 Minuten)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(300000) -- 5 Minuten
        
        local sessions = LoginApp.loadSessions()
        local currentTime = os.time()
        local cleaned = false
        
        for identifier, session in pairs(sessions) do
            if currentTime - session.lastActivity > LoginApp.config.sessionTimeout then
                sessions[identifier] = nil
                cleaned = true
            end
        end
        
        if cleaned then
            LoginApp.saveSessions(sessions)
        end
    end
end)

-- Export
exports('LoginApp', LoginApp)

return LoginApp
