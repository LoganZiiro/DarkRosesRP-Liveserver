local activeTargets = {}
local robberyStates = {}

local currentRobbery = nil

local hasRequiredWeaponEquipped
local validateClientRequirements
local endRobberySession
local cancelActiveRobbery
local dismissTimerNotification
local callNotifierFunction

local function debugPrint(...)
    if Config.Debug then
        print(('[DarkRoses_TrailerRaub] %s'):format(table.concat(table.pack(...), ' ')))
    end
end

local function showNotification(title, message, nType, duration)
    TriggerEvent('showNotification', title, message, nType or 'info', duration or 5000)
end

RegisterNetEvent('showNotification', function(title, message, nType, duration)
    exports['Notifier']:ShowNotification(title or 'Info', message or '', nType or 'info', duration or 5000)
end)

local function showInteractiveConfirm(location)
    local notifCfg = Config.Notifications
    local message = notifCfg.confirmMessage
    if location.confirmMessage then
        message = location.confirmMessage
    end

    local title = notifCfg.confirmTitle
    if location.confirmTitle then
        title = location.confirmTitle
    end

    local options = location.confirmOptions or notifCfg.confirmOptions
    local notifType = location.confirmType or notifCfg.confirmType

    exports['Notifier']:ShowInteractiveNotification(
        message,
        title,
        notifType,
        options,
        function(action, value)
            if value == 'accept' then
                local requirementsOk, requirementData = validateClientRequirements(location)
                if requirementsOk then
                    TriggerServerEvent('darkroses_trailerraub:start', location.id, requirementData)
                end
            else
                if value ~= 'decline' then
                    debugPrint('Interactive callback value:', value or 'nil')
                end
            end
        end
    )
end

local function playAnimation(duration)
    if not Config.Animation.enabled then
        return function() end
    end

    local dict = Config.Animation.dict
    local anim = Config.Animation.anim
    local flag = Config.Animation.flag or 49

    if not dict or not anim then
        return function() end
    end

    local ped = PlayerPedId()
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do
            Wait(10)
        end
    end

    TaskPlayAnim(ped, dict, anim, 1.0, 1.0, duration * 1000, flag, 0.0, false, false, false)

    return function()
        if DoesEntityExist(ped) then
            ClearPedTasksImmediately(ped)
            ClearPedSecondaryTask(ped)
        end
        if dict then
            RemoveAnimDict(dict)
        end
    end
end

local function handleProgress(location)
    local duration = location.duration or 30
    local seconds = math.max(1, math.floor(duration))
    local title = location.progressTitle or Config.Progress.title
    local message = location.progressMessage or Config.Progress.message
    local notifType = location.progressType or Config.Progress.type

    local session = {
        location = location,
        cleanup = playAnimation(seconds),
        timerHandleActive = true,
        cancelled = false,
        serverEventSent = false
    }

    currentRobbery = session

    local function timerCallback(status)
        if currentRobbery ~= session and not session.timerHandleActive then
            return
        end

        session.timerHandleActive = false
        endRobberySession(session)

        if session.serverEventSent then
            return
        end

        if status == false or status == 'cancelled' or session.cancelled then
            session.serverEventSent = true
            TriggerServerEvent('darkroses_trailerraub:cancel', location.id, session.cancelReason or 'notifier_cancel')
        else
            session.serverEventSent = true
            TriggerServerEvent('darkroses_trailerraub:complete', location.id)
        end
    end

    local ok, notifId = callNotifierFunction(
        'ShowTimerNotification',
        title,
        message,
        seconds,
        notifType,
        function(status)
            timerCallback(status)
            session.notificationId = nil
        end
    )

    if ok and notifId ~= nil then
        session.notificationId = notifId
    end

    CreateThread(function()
        Wait(seconds * 1000)
        if currentRobbery ~= session or not session.timerHandleActive then
            return
        end

        session.timerHandleActive = false
        endRobberySession(session)

        if session.serverEventSent then
            return
        end

        if session.cancelled then
            session.serverEventSent = true
            TriggerServerEvent('darkroses_trailerraub:cancel', location.id, session.cancelReason or 'player_cancel')
        else
            session.serverEventSent = true
            TriggerServerEvent('darkroses_trailerraub:complete', location.id)
        end
    end)
end

local function setupTargets()
    if not Config.RobberyLocations then return end

    for _, location in ipairs(Config.RobberyLocations) do
        if location.models and #location.models > 0 then
            local optionName = ('darkroses_trailerraub:%s'):format(location.id)

            exports.ox_target:addModel(location.models, {
                {
                    name = optionName,
                    icon = location.icon or 'fa-solid fa-sack-dollar',
                    label = location.label or 'Trailer ausrauben',
                    distance = location.targetDistance or 2.0,
                    canInteract = function(_, distance, _)
                        if distance > (location.targetDistance or 2.0) then
                            return false
                        end
                        local state = robberyStates[location.id]
                        if state then
                            if state.isActive then
                                return false
                            end
                            if state.cooldownEnd and state.cooldownEnd > os.time() then
                                return false
                            end
                        end
                        return true
                    end,
                    onSelect = function()
                        showInteractiveConfirm(location)
                    end
                }
            })

            activeTargets[#activeTargets + 1] = {
                type = 'model',
                models = location.models,
                name = optionName
            }
        end
    end
end

local function removeTargets()
    for _, target in ipairs(activeTargets) do
        if target.type == 'model' then
            exports.ox_target:removeModel(target.models, target.name)
        end
    end
    activeTargets = {}
end

local function normaliseWeaponName(data)
    if not data then return nil end

    if type(data) == 'string' then
        return string.lower(data)
    elseif type(data) == 'number' then
        return tostring(data)
    elseif type(data) == 'table' then
        local name = data.name or data.weapon or data.weaponName or data.item or data.itemName
        if type(name) == 'string' then
            return string.lower(name)
        end
        if data.hash then
            if type(data.hash) == 'string' then
                return string.lower(data.hash)
            elseif type(data.hash) == 'number' then
                return tostring(data.hash)
            end
        end
    end

    return nil
end

local function collectWeaponRequirementNames(weaponReq)
    local baseSet = {}
    local baseList = {}

    local function collect(value)
        if type(value) ~= 'string' or value == '' then return end
        local lower = string.lower(value)
        if not baseSet[lower] then
            baseSet[lower] = true
            baseList[#baseList + 1] = lower
        end
    end

    if type(weaponReq) == 'table' then
        if type(weaponReq.names) == 'table' then
            for _, alias in ipairs(weaponReq.names) do
                collect(alias)
            end
        end
        collect(weaponReq.name)
        collect(weaponReq.weapon)
        collect(weaponReq.item)
    elseif type(weaponReq) == 'string' then
        collect(weaponReq)
    end

    local resultSet = {}
    local result = {}

    local function add(lower)
        if not lower or lower == '' then return end
        if not resultSet[lower] then
            resultSet[lower] = true
            result[#result + 1] = lower
        end
    end

    for _, lower in ipairs(baseList) do
        add(lower)
        if not lower:find('weapon_', 1, true) then
            add('weapon_' .. lower)
        end
    end

    return result
end

hasRequiredWeaponEquipped = function(location)
    if not location or not location.requirements then
        return true, nil, nil
    end

    local reqWeapons = location.requirements.weapons
    if not reqWeapons or #reqWeapons == 0 then
        return true, nil, nil
    end

    local equipRequirements = {}
    for _, weaponReq in ipairs(reqWeapons) do
        if type(weaponReq) == 'table' then
            if weaponReq.requireEquipped then
                equipRequirements[#equipRequirements + 1] = weaponReq
            end
        elseif type(weaponReq) == 'string' then
            equipRequirements[#equipRequirements + 1] = { name = weaponReq, requireEquipped = true }
        end
    end

    if #equipRequirements == 0 then
        return true, nil, nil
    end

    local inventoryExports = exports['tgiann-inventory']
    if not inventoryExports or not inventoryExports.GetCurrentWeapon then
        debugPrint('GetCurrentWeapon Export nicht verfügbar, überspringe Waffenprüfung (Client).')
        return true, nil, nil
    end

    local ok, weaponData = pcall(function()
        return inventoryExports:GetCurrentWeapon()
    end)

    if not ok then
        debugPrint('GetCurrentWeapon Fehler: ' .. tostring(weaponData))
        return false, Config.Notifications.weaponMissingMessage, nil
    end

    local currentWeapon = normaliseWeaponName(weaponData)
    if not currentWeapon then
        return false, Config.Notifications.weaponMissingMessage, nil
    end

    for _, weaponReq in ipairs(equipRequirements) do
        local candidates = collectWeaponRequirementNames(weaponReq)
        if #candidates == 0 and weaponReq.name then
            candidates[#candidates + 1] = string.lower(weaponReq.name)
        end

        for _, candidate in ipairs(candidates) do
            if candidate == currentWeapon then
                return true, nil, currentWeapon
            end
        end
    end

    return false, Config.Notifications.weaponMissingMessage, currentWeapon
end

validateClientRequirements = function(location)
    local requirementData = {}

    if not location or not location.requirements then
        return true, requirementData
    end

    local hasWeapon, message, equippedWeapon = hasRequiredWeaponEquipped(location)
    if equippedWeapon then
        requirementData.equippedWeapon = equippedWeapon
    end

    if not hasWeapon then
        local notifCfg = Config.Notifications
        showNotification(
            notifCfg.requirementsTitle,
            message or location.weaponMissingMessage or notifCfg.weaponMissingMessage or notifCfg.requirementsMessage,
            notifCfg.requirementsType,
            6000
        )
        return false, requirementData
    end

    return true, requirementData
end

endRobberySession = function(session)
    if not session then return end
    if not session.cleaned then
        session.cleaned = true
        if session.cleanup then
            local ok, err = pcall(session.cleanup)
            if not ok then
                debugPrint('Cleanup Fehler:', err)
            end
        end
    end
    session.notificationId = nil
    if currentRobbery == session then
        currentRobbery = nil
    end
end

cancelActiveRobbery = function(reason)
    local session = currentRobbery
    if not session or session.cancelled then
        return
    end

    session.cancelled = true
    session.cancelReason = reason or 'player_cancel'
    session.timerHandleActive = false

    dismissTimerNotification(session)

    endRobberySession(session)

    if not session.serverEventSent then
        session.serverEventSent = true
        TriggerServerEvent('darkroses_trailerraub:cancel', session.location.id, session.cancelReason)
    end
end

callNotifierFunction = function(name, ...)
    local notifier = exports['Notifier']
    if not notifier then return false end
    local fn = notifier[name]
    if type(fn) ~= 'function' then
        return false
    end
    local ok, result = pcall(fn, notifier, ...)
    if not ok then
        debugPrint(('Notifier %s Fehler: %s'):format(name, tostring(result)))
        return false
    end
    return true, result
end

dismissTimerNotification = function(session)
    session = session or currentRobbery

    if session and session.notificationId then
        if callNotifierFunction('RemoveNotification', session.notificationId) then
            session.notificationId = nil
            return
        end
    end

    if callNotifierFunction('CancelTimerNotification') then return end
    if callNotifierFunction('CancelTimer') then return end
    if callNotifierFunction('StopTimerNotification') then return end
    if callNotifierFunction('HideTimerNotification') then return end
    callNotifierFunction('ShowTimerNotification', '', '', 0.01, 'info', function() end)
end

RegisterNetEvent('darkroses_trailerraub:client:stateUpdate', function(data)
    robberyStates = data or robberyStates
end)

RegisterNetEvent('darkroses_trailerraub:client:begin', function(locationId)
    local notifCfg = Config.Notifications
    local location
    for _, loc in ipairs(Config.RobberyLocations) do
        if loc.id == locationId then
            location = loc
            break
        end
    end

    if not location then
        debugPrint('Unbekannte Location:', locationId)
        return
    end

    TriggerEvent('showNotification', notifCfg.startTitle, notifCfg.startMessage, notifCfg.startType, 7000)
    handleProgress(location)
end)

RegisterNetEvent('darkroses_trailerraub:client:notify', function(title, message, nType, duration)
    TriggerEvent('showNotification', title, message, nType or 'info', duration or 5000)
end)

RegisterNetEvent('darkroses_trailerraub:client:cancelled', function(locationId, reason)
    if currentRobbery and currentRobbery.location and currentRobbery.location.id == locationId then
        local session = currentRobbery
        session.cancelled = true
        session.serverEventSent = true
        dismissTimerNotification(session)
        endRobberySession(session)
    end

    local notifCfg = Config.Notifications
    TriggerEvent('showNotification', notifCfg.cancelTitle, notifCfg.cancelMessage, notifCfg.cancelType, 5000)
end)

CreateThread(function()
    while true do
        if Config.Cancel and Config.Cancel.enabled and currentRobbery then
            if IsControlJustPressed(0, Config.Cancel.key or 73) then
                cancelActiveRobbery('player_cancel')
                Wait(300)
            else
                Wait(0)
            end
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    Wait(500)
    setupTargets()
    TriggerServerEvent('darkroses_trailerraub:requestState')
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    removeTargets()
end)

