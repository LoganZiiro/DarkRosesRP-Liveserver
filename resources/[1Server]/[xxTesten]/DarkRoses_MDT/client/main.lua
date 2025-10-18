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
    print('[Tablet][Debug] getActiveSessionIdentifier called')
    print('[Tablet][Debug] sessionIdentifier:', sessionIdentifier)
    print('[Tablet][Debug] currentUser:', json.encode(currentUser))
    print('[Tablet][Debug] isUserAuthenticated:', isUserAuthenticated)
    
    if sessionIdentifier and sessionIdentifier ~= '' then
        print('[Tablet][Debug] Using sessionIdentifier:', sessionIdentifier)
        return sessionIdentifier
    end

    if currentUser and type(currentUser) == 'table' and currentUser.username and currentUser.username ~= '' then
        sessionIdentifier = currentUser.username
        print('[Tablet][Debug] Set sessionIdentifier from currentUser:', sessionIdentifier)
        return sessionIdentifier
    end

    print('[Tablet][Debug] No valid identifier found')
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

    -- Sende Einstellungen an die HTML-Seite
    SendNUIMessage({
        type = 'loadSettings',
        data = payload
    })
    
    -- Sende auch eine spezielle Nachricht für die Einstellungen-App
    SendNUIMessage({
        type = 'settings:init',
        payload = payload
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
    
    -- Fallback: Verwende explizit übergebene Werte falls vorhanden
    if not identifier and data.sessionId and data.sessionId ~= '' then
        identifier = data.sessionId
        print('[Tablet][Save] Using fallback identifier from data:', identifier)
    end
    
    if not identifier then
        print('[Tablet][Save] Kein Benutzer aktiv, verwerfe Speichern')
        print('[Tablet][Save] data.sessionId:', data.sessionId)
        print('[Tablet][Save] data.username:', data.username)
        cb({ success = false, message = 'Kein Benutzer aktiv' })
        return
    end

    local payload = {
        sessionId = identifier,
        username = identifier
    }

    -- Verwende explizit übergebene Werte falls vorhanden
    if data.sessionId and data.sessionId ~= '' then
        payload.sessionId = data.sessionId
        payload.username = data.username or data.sessionId
    end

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
    if not data or not data.username or not data.password then
        cb({ success = false, message = 'Benutzername und Passwort erforderlich' })
        return
    end

    print('[Tablet][Client] Sending login request to server:', data.username)
    TriggerServerEvent('tablet:loginUser', data.username, data.password, data.remember or false)
    cb({ success = true })
end)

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

-- E-Mail App NUI Callbacks
RegisterNUICallback('email:init', function(data, cb)
    print('[EmailApp] NUI Callback: email:init')
    TriggerServerEvent('tablet:email:init')
    cb({ success = true })
end)

RegisterNUICallback('email:createAccount', function(data, cb)
    print('[EmailApp] NUI Callback: email:createAccount', json.encode(data))
    TriggerServerEvent('tablet:email:createAccount', data)
    cb({ success = true })
end)

RegisterNUICallback('email:removeAccount', function(data, cb)
    print('[EmailApp] NUI Callback: email:removeAccount', json.encode(data))
    TriggerServerEvent('tablet:email:removeAccount', data.accountId)
    cb({ success = true })
end)

RegisterNUICallback('email:fetchMessages', function(data, cb)
    print('[EmailApp] NUI Callback: email:fetchMessages', json.encode(data))
    TriggerServerEvent('tablet:email:fetchMessages', data.accountId, data.folder)
    cb({ success = true })
end)

RegisterNUICallback('email:refresh', function(data, cb)
    print('[EmailApp] NUI Callback: email:refresh')
    TriggerServerEvent('tablet:email:refresh')
    cb({ success = true })
end)

RegisterNUICallback('email:send', function(data, cb)
    print('[EmailApp] NUI Callback: email:send', json.encode(data))
    TriggerServerEvent('tablet:email:send', data)
    cb({ success = true })
end)

-- Polizei-Notizen NUI Callbacks
RegisterNUICallback('policeNotes:load', function(data, cb)
    print('[Polizeisystem] NUI Callback: policeNotes:load')
    TriggerServerEvent('policeNotes:load')
    cb({ success = true })
end)

RegisterNUICallback('policeNotes:create', function(data, cb)
    print('[Polizeisystem] NUI Callback: policeNotes:create', json.encode(data))
    TriggerServerEvent('policeNotes:create', data)
    cb({ success = true })
end)

RegisterNUICallback('policeNotes:update', function(data, cb)
    print('[Polizeisystem] NUI Callback: policeNotes:update', json.encode(data))
    TriggerServerEvent('policeNotes:update', data)
    cb({ success = true })
end)

RegisterNUICallback('policeNotes:delete', function(data, cb)
    print('[Polizeisystem] NUI Callback: policeNotes:delete', json.encode(data))
    TriggerServerEvent('policeNotes:delete', data)
    cb({ success = true })
end)

RegisterNUICallback('policeNotes:stats', function(data, cb)
    print('[Polizeisystem] NUI Callback: policeNotes:stats')
    TriggerServerEvent('policeNotes:stats')
    cb({ success = true })
end)

-- ============================================================================
-- DISPATCH/LEITSTELLE NUI CALLBACKS
-- ============================================================================

-- Dispatch Calls (Einsätze)
RegisterNUICallback('dispatchCalls:load', function(data, cb)
    print('[Leitstelle] NUI Callback: dispatchCalls:load')
    TriggerServerEvent('dispatchCalls:load')
    cb({ success = true })
end)

RegisterNUICallback('dispatchCalls:create', function(data, cb)
    print('[Leitstelle] NUI Callback: dispatchCalls:create', json.encode(data))
    TriggerServerEvent('dispatchCalls:create', data)
    cb({ success = true })
end)

RegisterNUICallback('dispatchCalls:close', function(data, cb)
    print('[Leitstelle] NUI Callback: dispatchCalls:close', json.encode(data))
    TriggerServerEvent('dispatchCalls:close', data)
    cb({ success = true })
end)

RegisterNUICallback('dispatchCalls:update', function(data, cb)
    print('[Leitstelle] NUI Callback: dispatchCalls:update', json.encode(data))
    TriggerServerEvent('dispatchCalls:update', data)
    cb({ success = true })
end)

-- Patrol Units (Streifeneinheiten)
RegisterNUICallback('patrolUnits:load', function(data, cb)
    print('[Leitstelle] NUI Callback: patrolUnits:load')
    TriggerServerEvent('patrolUnits:load')
    cb({ success = true })
end)

RegisterNUICallback('patrolUnits:create', function(data, cb)
    print('[Leitstelle] NUI Callback: patrolUnits:create', json.encode(data))
    TriggerServerEvent('patrolUnits:create', data)
    cb({ success = true })
end)

RegisterNUICallback('patrolUnits:join', function(data, cb)
    print('[Leitstelle] NUI Callback: patrolUnits:join', json.encode(data))
    TriggerServerEvent('patrolUnits:join', data)
    cb({ success = true })
end)

RegisterNUICallback('patrolUnits:leave', function(data, cb)
    print('[Leitstelle] NUI Callback: patrolUnits:leave', json.encode(data))
    TriggerServerEvent('patrolUnits:leave', data)
    cb({ success = true })
end)

RegisterNUICallback('patrolUnits:delete', function(data, cb)
    print('[Leitstelle] NUI Callback: patrolUnits:delete', json.encode(data))
    TriggerServerEvent('patrolUnits:delete', data)
    cb({ success = true })
end)

-- Vehicle Positions (Fahrzeug-Tracking)
RegisterNUICallback('vehiclePositions:load', function(data, cb)
    print('[Leitstelle] NUI Callback: vehiclePositions:load')
    TriggerServerEvent('vehiclePositions:load')
    cb({ success = true })
end)

-- ============================================================================
-- DISPATCH/LEITSTELLE SERVER EVENTS (für Updates vom Server)
-- ============================================================================

-- Dispatch Calls Events
RegisterNetEvent('dispatchCalls:loaded')
AddEventHandler('dispatchCalls:loaded', function(calls)
    print('[Leitstelle] Dispatch calls loaded:', #calls)
    SendNUIMessage({
        type = 'dispatchCalls:loaded',
        data = calls
    })
end)

RegisterNetEvent('dispatchCalls:created')
AddEventHandler('dispatchCalls:created', function(call)
    print('[Leitstelle] Dispatch call created:', call.id)
    SendNUIMessage({
        type = 'dispatchCalls:created',
        data = call
    })
end)

RegisterNetEvent('dispatchCalls:updated')
AddEventHandler('dispatchCalls:updated', function(call)
    print('[Leitstelle] Dispatch call updated:', call.id)
    SendNUIMessage({
        type = 'dispatchCalls:updated',
        data = call
    })
end)

RegisterNetEvent('dispatchCalls:closed')
AddEventHandler('dispatchCalls:closed', function(data)
    print('[Leitstelle] Dispatch call closed:', data.id)
    SendNUIMessage({
        type = 'dispatchCalls:closed',
        data = data
    })
end)

-- Patrol Units Events
RegisterNetEvent('patrolUnits:loaded')
AddEventHandler('patrolUnits:loaded', function(units)
    print('[Leitstelle] Patrol units loaded:', #units)
    SendNUIMessage({
        type = 'patrolUnits:loaded',
        data = units
    })
end)

RegisterNetEvent('patrolUnits:created')
AddEventHandler('patrolUnits:created', function(unit)
    print('[Leitstelle] Patrol unit created:', unit.id)
    SendNUIMessage({
        type = 'patrolUnits:created',
        data = unit
    })
end)

RegisterNetEvent('patrolUnits:updated')
AddEventHandler('patrolUnits:updated', function(units)
    print('[Leitstelle] Patrol units updated')
    SendNUIMessage({
        type = 'patrolUnits:updated',
        data = units
    })
end)

RegisterNetEvent('patrolUnits:deleted')
AddEventHandler('patrolUnits:deleted', function(data)
    print('[Leitstelle] Patrol unit deleted:', data.id)
    SendNUIMessage({
        type = 'patrolUnits:deleted',
        data = data
    })
end)

RegisterNetEvent('patrolUnits:joined')
AddEventHandler('patrolUnits:joined', function(result)
    print('[Leitstelle] Patrol unit join result:', json.encode(result))
    SendNUIMessage({
        type = 'patrolUnits:joined',
        data = result
    })
end)

RegisterNetEvent('patrolUnits:left')
AddEventHandler('patrolUnits:left', function(result)
    print('[Leitstelle] Patrol unit left:', json.encode(result))
    SendNUIMessage({
        type = 'patrolUnits:left',
        data = result
    })
end)

-- Vehicle Positions Events
RegisterNetEvent('vehiclePositions:loaded')
AddEventHandler('vehiclePositions:loaded', function(positions)
    print('[Leitstelle] Vehicle positions loaded:', #positions)
    SendNUIMessage({
        type = 'vehiclePositions:loaded',
        data = positions
    })
end)

RegisterNetEvent('vehiclePositions:updated')
AddEventHandler('vehiclePositions:updated', function(positions)
    print('[Leitstelle] Vehicle positions updated:', #positions)
    SendNUIMessage({
        type = 'vehiclePositions:updated',
        data = positions
    })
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
        data = { code = payload.code }
    })
end)

RegisterNetEvent('tablet:adminCodes:error')
AddEventHandler('tablet:adminCodes:error', function(message)
    SendNUIMessage({
        type = 'adminCodes:errorResponse',
        data = { message = message }
    })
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

-- Polizei-Notizen Events
RegisterNetEvent('policeNotes:loaded')
AddEventHandler('policeNotes:loaded', function(notes)
    print('[Polizeisystem] Received notes from server:', #notes, 'notes')
    SendNUIMessage({
        type = 'policeNotes:loaded',
        data = notes
    })
end)

RegisterNetEvent('policeNotes:created')
AddEventHandler('policeNotes:created', function(note)
    print('[Polizeisystem] Note created event received:', note.id, note.title)
    SendNUIMessage({
        type = 'policeNotes:created',
        data = note
    })
    print('[Polizeisystem] Sent policeNotes:created to NUI')
end)

RegisterNetEvent('policeNotes:updated')
AddEventHandler('policeNotes:updated', function(note)
    print('[Polizeisystem] Note updated:', note.title)
    SendNUIMessage({
        type = 'policeNotes:updated',
        data = note
    })
end)

RegisterNetEvent('policeNotes:deleted')
AddEventHandler('policeNotes:deleted', function(noteId)
    print('[Polizeisystem] Note deleted:', noteId)
    SendNUIMessage({
        type = 'policeNotes:deleted',
        data = { id = noteId }
    })
end)

RegisterNetEvent('policeNotes:error')
AddEventHandler('policeNotes:error', function(message)
    print('[Polizeisystem] Error:', message)
    SendNUIMessage({
        type = 'policeNotes:error',
        data = { message = message }
    })
end)

-- E-Mail App Events
RegisterNetEvent('tablet:email:initData')
AddEventHandler('tablet:email:initData', function(payload)
    print('[EmailApp] Received initData:', json.encode(payload))
    SendNUIMessage({
        type = 'email:initData',
        data = payload
    })
end)

RegisterNetEvent('tablet:email:accountCreated')
AddEventHandler('tablet:email:accountCreated', function(payload)
    print('[EmailApp] Account created:', json.encode(payload))
    SendNUIMessage({
        type = 'email:accountCreated',
        data = payload
    })
end)

RegisterNetEvent('tablet:email:accountError')
AddEventHandler('tablet:email:accountError', function(message)
    print('[EmailApp] Account error:', message)
    SendNUIMessage({
        type = 'email:accountError',
        data = { message = message }
    })
end)

RegisterNetEvent('tablet:email:accountRemoved')
AddEventHandler('tablet:email:accountRemoved', function(payload)
    print('[EmailApp] Account removed:', json.encode(payload))
    SendNUIMessage({
        type = 'email:accountRemoved',
        data = payload
    })
end)

RegisterNetEvent('tablet:email:messages')
AddEventHandler('tablet:email:messages', function(payload)
    print('[EmailApp] Messages received:', json.encode(payload))
    SendNUIMessage({
        type = 'email:messages',
        data = payload
    })
end)

RegisterNetEvent('tablet:email:sendResult')
AddEventHandler('tablet:email:sendResult', function(payload)
    print('[EmailApp] Send result:', json.encode(payload))
    SendNUIMessage({
        type = 'email:sendResult',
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
    print('[Tablet][Login] Login success received:', json.encode(userData))
    isUserAuthenticated = true
    currentUser = userData
    sessionIdentifier = userData.username
    exports['DarkRoses_MDT']:setUserAuthenticated(userData, true)
    
    print('[Tablet][Login] Set currentUser:', json.encode(currentUser))
    print('[Tablet][Login] Set sessionIdentifier:', sessionIdentifier)
    
    -- Sende NUI-Nachricht an die HTML-Seite
    SendNUIMessage({
        type = 'loginSuccess',
        data = userData
    })
    
    -- Tablet mit Hauptseite öffnen und Einstellungen für den angemeldeten Benutzer laden
    print('[Tablet][Login] Requesting settings for user:', userData.username)
    TriggerServerEvent('tablet:settings:request', userData.username)
end)

-- NUI Message Handler
RegisterNetEvent('tablet:sendNUIMessage')
AddEventHandler('tablet:sendNUIMessage', function(message)
    SendNUIMessage(message)
end)

-- Login Error Handler
RegisterNetEvent('tablet:loginError')
AddEventHandler('tablet:loginError', function(message)
    SendNUIMessage({
        type = 'loginError',
        data = { message = message }
    })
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

-- Register Success Handler
RegisterNetEvent('tablet:registerSuccess')
AddEventHandler('tablet:registerSuccess', function(userData)
    print('[Tablet][Register] Registration success received:', json.encode(userData))
    SendNUIMessage({
        type = 'registerUserResponse',
        success = true,
        message = 'Registrierung erfolgreich! Sie können sich jetzt anmelden.',
        data = userData
    })
end)

-- Register Error Handler
RegisterNetEvent('tablet:registerError')
AddEventHandler('tablet:registerError', function(errorMessage)
    print('[Tablet][Register] Registration error received:', errorMessage)
    SendNUIMessage({
        type = 'registerUserResponse',
        success = false,
        message = errorMessage
    })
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
