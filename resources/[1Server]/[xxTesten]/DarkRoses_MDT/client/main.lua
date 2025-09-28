local tabletOpen = false
local isUserAuthenticated = false
local currentUser = nil
local tabletData = {
    transparency = 1.0,
    darkMode = true,
    currentPage = 'home'
}

local function persistTabletData()
    TriggerServerEvent('tablet:settings:update', {
        transparency = tabletData.transparency,
        darkMode = tabletData.darkMode
    })
end

RegisterNetEvent('tablet:settings:sync')
AddEventHandler('tablet:settings:sync', function(payload)
    if type(payload) ~= 'table' then return end

    if payload.transparency then
        updateTabletTransparency(payload.transparency, true)
    end
    if payload.darkMode ~= nil then
        updateTabletDarkMode(payload.darkMode, true)
    end

    SendNUIMessage({
        type = 'loadSettings',
        data = payload
    })
end)

function updateTabletTransparency(value, suppressPersist)
    tabletData.transparency = value
    if not suppressPersist then
        persistTabletData()
    end
    SendNUIMessage({
        type = 'updateTransparency',
        data = { transparency = tabletData.transparency }
    })
end

function updateTabletDarkMode(value, suppressPersist)
    tabletData.darkMode = value
    if not suppressPersist then
        persistTabletData()
    end
    SendNUIMessage({
        type = 'toggleDarkMode',
        data = { darkMode = tabletData.darkMode }
    })
end

-- Export Funktionen
exports('openTablet', function()
    if not tabletOpen then
        tabletOpen = true
        SetNuiFocus(true, true)
        TriggerServerEvent('tablet:settings:request')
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
        TriggerServerEvent('tablet:settings:request')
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
        TriggerServerEvent('tablet:settings:request')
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
    persistTabletData()
    TriggerServerEvent('tablet:settings:update', {
        transparency = tabletData.transparency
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
    TriggerServerEvent('tablet:settings:update', {
        darkMode = tabletData.darkMode
    })
    cb('ok')
end)

RegisterNUICallback('tabletSettingsUpdate', function(data, cb)
    if type(data) ~= 'table' then
        cb({ success = false })
        return
    end

    if data.transparency then
        updateTabletTransparency(data.transparency, true)
    end
    if data.darkMode ~= nil then
        updateTabletDarkMode(data.darkMode, true)
    end

    persistTabletData()
    cb({ success = true })
end)

RegisterNUICallback('navigateToHome', function(data, cb)
    tabletData.currentPage = 'home'
    SendNUIMessage({
        type = 'navigateToHome',
        data = { currentPage = tabletData.currentPage }
    })
    cb('ok')
end)

RegisterNUICallback('closeTablet', function(data, cb)
    tabletOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'closeTablet' })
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

-- Admin Code Events
RegisterNetEvent('tablet:adminCodes:list')
AddEventHandler('tablet:adminCodes:list', function(codes)
    SendNUIMessage({
        type = 'adminCodes:listResponse',
        data = { codes = codes }
    })
end)

RegisterNetEvent('tablet:adminCodes:new')
AddEventHandler('tablet:adminCodes:new', function(codeData)
    SendNUIMessage({
        type = 'adminCodes:newResponse',
        data = { code = codeData }
    })
end)

RegisterNetEvent('tablet:adminCodes:deleted')
AddEventHandler('tablet:adminCodes:deleted', function(payload)
    SendNUIMessage({
        type = 'adminCodes:deletedResponse',
        data = payload
    })
end)

RegisterNetEvent('tablet:adminCodes:error')
AddEventHandler('tablet:adminCodes:error', function(message)
    SendNUIMessage({
        type = 'adminCodes:errorResponse',
        data = { message = message }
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
    end
end)

-- Login Success Handler
RegisterNetEvent('tablet:loginSuccess')
AddEventHandler('tablet:loginSuccess', function(userData)
    isUserAuthenticated = true
    currentUser = userData
    exports['DarkRoses_MDT']:setUserAuthenticated(userData, true)
    
    -- Tablet mit Hauptseite öffnen
    TriggerServerEvent('tablet:settings:request')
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
