local tabletOpen = false
local isUserAuthenticated = false
local currentUser = nil
local sessionIdentifier = nil
local tabletData = {
    transparency = 100,
    darkMode = true,
    currentPage = 'home'
}

local function toPercent(value)
    local numericValue = tonumber(value)
    if not numericValue then
        return tabletData.transparency or 100
    end

    if numericValue <= 1 then
        numericValue = numericValue * 100
    end

    numericValue = math.max(10, math.min(numericValue, 100))

    return math.floor(numericValue + 0.5)
end

local function getActiveSessionIdentifier()
    if sessionIdentifier and sessionIdentifier ~= '' then
        return sessionIdentifier
    end

    if currentUser and type(currentUser) == 'table' and currentUser.username and currentUser.username ~= '' then
        sessionIdentifier = currentUser.username
        return sessionIdentifier
    end

    return nil
end

local function persistTabletData()
    local identifier = getActiveSessionIdentifier()
    if not identifier then
        print('[Tablet][Persist] Kein Benutzer bekannt, Abbruch')
        return
    end

    tabletData.transparency = toPercent(tabletData.transparency)

    print(('[Tablet][Persist] Speichere für %s → %d%%, DarkMode=%s'):format(identifier, tabletData.transparency, tostring(tabletData.darkMode)))

    TriggerServerEvent('tablet:settings:update', {
        transparency = tabletData.transparency,
        darkMode = tabletData.darkMode,
        sessionId = identifier,
        username = identifier
    })
end

RegisterNetEvent('tablet:settings:sync')
AddEventHandler('tablet:settings:sync', function(payload)
    if type(payload) ~= 'table' then return end

    print('[Tablet][Sync] Serverwerte erhalten:', json.encode(payload))

    if payload.transparency then
        updateTabletTransparency(payload.transparency, true)
    end
    if payload.darkMode ~= nil then
        updateTabletDarkMode(payload.darkMode, true)
    end

    local identifier = getActiveSessionIdentifier()
    if not identifier and payload.username then
        sessionIdentifier = payload.username
        print('[Tablet][Sync] SessionIdentifier gesetzt auf', sessionIdentifier)
    end

    SendNUIMessage({
        type = 'loadSettings',
        data = payload
    })
end)

function updateTabletTransparency(value, suppressPersist)
    tabletData.transparency = toPercent(value)
    if not suppressPersist then
        persistTabletData()
    end
end

function updateTabletDarkMode(value, suppressPersist)
    tabletData.darkMode = value
    if not suppressPersist then
        persistTabletData()
    end
end

-- Export Funktionen
exports('openTablet', function()
    if not tabletOpen then
        tabletOpen = true
        SetNuiFocus(true, true)
        TriggerServerEvent('tablet:settings:request', getActiveSessionIdentifier())
        SendNUIMessage({
            type = 'openTablet',
            data = {
                transparency = tabletData.transparency / 100,
                darkMode = tabletData.darkMode,
                currentPage = tabletData.currentPage
            }
        })
    end
end)

-- Tablet nur über Command öffnen - KEIN automatisches Öffnen
exports('openTabletCommand', function()
    if not tabletOpen then
        tabletOpen = true
        SetNuiFocus(true, true)
        TriggerServerEvent('tablet:settings:request', getActiveSessionIdentifier())
        SendNUIMessage({
            type = 'openTablet',
            data = {
                transparency = tabletData.transparency / 100,
                darkMode = tabletData.darkMode,
                currentPage = tabletData.currentPage
            }
        })
    end
end)

-- Tablet nur öffnen wenn Benutzer authentifiziert ist
exports('openTabletIfAuthenticated', function()
    local isAuthenticated = exports['DarkRoses_MDT']:isUserAuthenticated()
    if isAuthenticated then
        TriggerServerEvent('tablet:settings:request', getActiveSessionIdentifier())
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
        SendNUIMessage({ type = 'closeTablet' })
    end
end)

-- NUI Callbacks
RegisterNUICallback('closeTablet', function(data, cb)
    exports['DarkRoses_MDT']:closeTablet()
    cb('ok')
end)

RegisterNUICallback('updateTransparency', function(data, cb)
    updateTabletTransparency(data and data.transparency, false)
    SendNUIMessage({
        type = 'updateTransparency',
        data = { transparency = tabletData.transparency / 100 }
    })
    cb('ok')
end)

RegisterNUICallback('toggleDarkMode', function(data, cb)
    tabletData.darkMode = not tabletData.darkMode
    SendNUIMessage({
        type = 'toggleDarkMode',
        data = { darkMode = tabletData.darkMode }
    })
    persistTabletData()
    cb('ok')
end)

RegisterNUICallback('tabletSettingsUpdate', function(data, cb)
    if type(data) ~= 'table' then
        cb({ success = false })
        return
    end

    local identifier = getActiveSessionIdentifier()
    if not identifier then
        print('[Tablet][Save] Kein Benutzer aktiv, verwerfe Speichern')
        cb({ success = false, message = 'Kein Benutzer aktiv' })
        return
    end

    local payload = {
        sessionId = identifier,
        username = identifier
    }

    if data.transparency ~= nil then
        payload.transparency = toPercent(data.transparency)
        updateTabletTransparency(payload.transparency, true)
        SendNUIMessage({
            type = 'updateTransparency',
            data = { transparency = tabletData.transparency / 100 }
        })
    end

    if data.darkMode ~= nil then
        payload.darkMode = data.darkMode
        updateTabletDarkMode(payload.darkMode, true)
        SendNUIMessage({
            type = 'toggleDarkMode',
            data = { darkMode = tabletData.darkMode }
        })
    end

    print('[Tablet][Save] Sende an Server:', json.encode(payload))
    TriggerServerEvent('tablet:settings:update', payload)

    cb({ success = true })
end)

RegisterNUICallback('navigateToHome', function(data, cb)
    tabletData.currentPage = 'home'
    cb('ok')
end)

RegisterNUICallback('loginUser', function(data, cb)
    cb({ success = true })
end)

RegisterNUICallback('registerUser', function(data, cb)
    if not data then
        cb({ success = false, message = 'Ungültige Daten' })
        return
    end

    TriggerServerEvent('tablet:registerUser', data)
    cb({ success = true })
end)

RegisterNUICallback('adminCodes:listRequest', function(_, cb)
    TriggerServerEvent('adminCodes:listRequest')
    cb({ success = true })
end)

RegisterNUICallback('adminCodes:generateRequest', function(_, cb)
    TriggerServerEvent('adminCodes:generateRequest')
    cb({ success = true })
end)

RegisterNUICallback('adminCodes:deleteRequest', function(data, cb)
    if not data or not data.code then
        cb({ success = false, message = 'Code fehlt' })
        return
    end

    TriggerServerEvent('adminCodes:deleteRequest', data.code)
    cb({ success = true })
end)

RegisterNUICallback('adminApps:statusListRequest', function(_, cb)
    TriggerServerEvent('adminApps:statusListRequest')
    cb({ success = true })
end)

RegisterNUICallback('adminApps:updateStatusRequest', function(data, cb)
    if type(data) ~= 'table' or type(data.app) ~= 'string' or type(data.status) ~= 'string' then
        cb({ success = false, message = 'Ungültige Daten' })
        return
    end

    TriggerServerEvent('adminApps:updateStatusRequest', data)
    cb({ success = true })
end)

-- Admin Code Events
RegisterNetEvent('tablet:adminCodes:list')
AddEventHandler('tablet:adminCodes:list', function(codes)
end)

RegisterNetEvent('tablet:adminCodes:new')
AddEventHandler('tablet:adminCodes:new', function(codeData)
end)

RegisterNetEvent('tablet:adminCodes:deleted')
AddEventHandler('tablet:adminCodes:deleted', function(payload)
end)

RegisterNetEvent('tablet:adminCodes:error')
AddEventHandler('tablet:adminCodes:error', function(message)
end)

RegisterNetEvent('tablet:adminApps:statusList')
AddEventHandler('tablet:adminApps:statusList', function(payload)
    SendNUIMessage({
        type = 'adminApps:statusList',
        data = payload
    })
end)

RegisterNetEvent('tablet:adminApps:statusUpdated')
AddEventHandler('tablet:adminApps:statusUpdated', function(payload)
    SendNUIMessage({
        type = 'adminApps:statusUpdated',
        data = payload
    })
end)

RegisterNetEvent('tablet:adminApps:statusBroadcast')
AddEventHandler('tablet:adminApps:statusBroadcast', function(payload)
    SendNUIMessage({
        type = 'adminApps:statusBroadcast',
        data = payload
    })
end)

RegisterNetEvent('tablet:adminApps:statusError')
AddEventHandler('tablet:adminApps:statusError', function(payload)
    SendNUIMessage({
        type = 'adminApps:statusError',
        data = payload
    })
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
    else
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
    sessionIdentifier = userData.username
    exports['DarkRoses_MDT']:setUserAuthenticated(userData, true)
    
    -- Tablet mit Hauptseite öffnen
    TriggerServerEvent('tablet:settings:request')
end)

-- Logout Handler
RegisterNetEvent('tablet:logoutSuccess')
AddEventHandler('tablet:logoutSuccess', function()
    isUserAuthenticated = false
    currentUser = nil
    sessionIdentifier = nil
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
        TriggerServerEvent('tablet:settings:request')
        SendNUIMessage({
            type = 'openTablet',
            data = {
                transparency = tabletData.transparency,
                darkMode = tabletData.darkMode,
                currentPage = 'login-required'
            }
        })
    else
        SendNUIMessage({
            type = 'openTablet',
            data = {
                transparency = tabletData.transparency,
                darkMode = tabletData.darkMode,
                currentPage = tabletData.currentPage or 'home'
            }
        })
    end
end, false)
