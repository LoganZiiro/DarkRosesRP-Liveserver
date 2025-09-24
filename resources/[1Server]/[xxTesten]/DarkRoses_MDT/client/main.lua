local tabletOpen = false
local isUserAuthenticated = false
local currentUser = nil
local tabletData = {
    transparency = 0.8,
    darkMode = false,
    currentPage = 'home'
}

-- Export Funktionen
exports('openTablet', function()
    if not tabletOpen then
        tabletOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            type = 'openTablet',
            data = tabletData
        })
    end
end)

-- Tablet nur über Command öffnen - KEIN automatisches Öffnen
exports('openTabletCommand', function()
    if not tabletOpen then
        tabletOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            type = 'openTablet',
            data = tabletData
        })
    end
end)

-- Tablet nur öffnen wenn Benutzer authentifiziert ist
exports('openTabletIfAuthenticated', function()
    local isAuthenticated = exports['DarkRoses_MDT']:isUserAuthenticated()
    if isAuthenticated then
        exports['DarkRoses_MDT']:openTablet()
    else
        -- Zeige Login-Seite
        exports['DarkRoses_MDT']:showLoginRequired()
    end
end)

exports('closeTablet', function()
    if tabletOpen then
        tabletOpen = false
        SetNuiFocus(false, false)
        SendNUIMessage({
            type = 'closeTablet'
        })
    end
end)

-- NUI Callbacks
RegisterNUICallback('closeTablet', function(data, cb)
    exports['DarkRoses_MDT']:closeTablet()
    cb('ok')
end)

RegisterNUICallback('updateTransparency', function(data, cb)
    tabletData.transparency = data.transparency
    SendNUIMessage({
        type = 'updateTransparency',
        data = { transparency = tabletData.transparency }
    })
    cb('ok')
end)

RegisterNUICallback('toggleDarkMode', function(data, cb)
    tabletData.darkMode = not tabletData.darkMode
    SendNUIMessage({
        type = 'toggleDarkMode',
        data = { darkMode = tabletData.darkMode }
    })
    cb('ok')
end)

RegisterNUICallback('navigateToHome', function(data, cb)
    tabletData.currentPage = 'home'
    SendNUIMessage({
        type = 'navigateToHome',
        data = { currentPage = tabletData.currentPage }
    })
    cb('ok')
end)

RegisterNUICallback('loginUser', function(data, cb)
    local username = data.username
    local password = data.password
    local remember = data.remember or false

    if not username or username == '' or not password or password == '' then
        cb({
            success = false,
            message = 'Benutzername und Passwort sind erforderlich'
        })
        return
    end

    TriggerServerEvent('tablet:loginUser', username, password, remember)
    cb({ success = true })
end)

RegisterNUICallback('registerUser', function(data, cb)
    TriggerServerEvent('tablet:registerUser', data)
    cb({ success = true })
end)

-- Authentifizierung Funktionen
exports('isUserAuthenticated', function()
    return isUserAuthenticated
end)

exports('getCurrentUser', function()
    return currentUser
end)

exports('setUserAuthenticated', function(user, authenticated)
    isUserAuthenticated = authenticated
    currentUser = user
end)

exports('showLoginRequired', function()
    if not tabletOpen then
        tabletOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            type = 'showLoginRequired',
            data = {
                message = 'Sie müssen sich anmelden, um das Tablet zu verwenden',
                showRegister = true
            }
        })
    end
end)

-- Login Success Handler
RegisterNetEvent('tablet:loginSuccess')
AddEventHandler('tablet:loginSuccess', function(userData)
    isUserAuthenticated = true
    currentUser = userData
    exports['DarkRoses_MDT']:setUserAuthenticated(userData, true)
    
    -- Tablet mit Hauptseite öffnen
    SendNUIMessage({
        type = 'loginSuccess',
        data = {
            user = userData,
            currentPage = 'home'
        }
    })
end)

-- Logout Handler
RegisterNetEvent('tablet:logoutSuccess')
AddEventHandler('tablet:logoutSuccess', function()
    isUserAuthenticated = false
    currentUser = nil
    exports['DarkRoses_MDT']:setUserAuthenticated(nil, false)
    
    -- Tablet schließen
    exports['DarkRoses_MDT']:closeTablet()
end)

-- Test Command (kann später entfernt werden)
RegisterCommand('tablet', function()
    if not tabletOpen then
        -- Tablet öffnen und Login Required Seite anzeigen
        tabletOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            type = 'openTablet',
            data = {
                transparency = tabletData.transparency,
                darkMode = tabletData.darkMode,
                currentPage = 'login-required'
            }
        })
    end
end, false)
