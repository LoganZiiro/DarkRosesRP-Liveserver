local Config = Config
local cache = lib.cache

local function getCache()
    if type(cache) == 'table' then
        return cache
    elseif type(cache) == 'function' then
        local ok, value = pcall(cache)
        if ok and type(value) == 'table' then
            return value
        end
    end
end

local function getPlayerPed()
    local cacheData = getCache()
    if cacheData and cacheData.ped and cacheData.ped ~= 0 then
        return cacheData.ped
    end
    return PlayerPedId()
end

local localeData = {}
local currentLocale

local function loadLocaleFile(localeCode)
    local resource = GetCurrentResourceName()
    local path = ('locales/%s.json'):format(localeCode)
    local content = LoadResourceFile(resource, path)
    if not content then return false end

    local ok, parsed = pcall(json.decode, content)
    if not ok or type(parsed) ~= 'table' then
        print(('[DarkRoses_Dealer] Failed to decode locale %s: %s'):format(localeCode, tostring(parsed)))
        return false
    end

    localeData = parsed
    currentLocale = localeCode
    return true
end

local function ensureLocale()
    if currentLocale then return true end

    local preferred = (Config.Locale or GetConvar('ox:locale', 'en')):lower()
    if not loadLocaleFile(preferred) and preferred ~= 'en' then
        loadLocaleFile('en')
    end

    return currentLocale ~= nil
end

local function locale(key, replacements)
    ensureLocale()
    local value = (localeData and localeData[key]) or key or ''

    if replacements and type(value) == 'string' then
        for placeholder, replacement in pairs(replacements) do
            value = value:gsub('{{' .. placeholder .. '}}', tostring(replacement))
        end
    end

    return value
end

local entryPed
local entryPoint
local entryBlip
local buyerPed
local buyerPoint
local buyerBlip
local activeTextId
local activeTextMessage
local currentAssignment
local currentReputation = 0
local isSignedIn = false
local openEntryMenu

local function notifier(title, message, notifType, duration)
    exports['Notifier']:ShowNotification(
        title or '',
        message or '',
        notifType or 'info',
        duration or Config.NotificationDuration
    )
end

local function showText(id, text)
    if activeTextId ~= id or activeTextMessage ~= text then
        lib.showTextUI(text)
        activeTextId = id
        activeTextMessage = text
    end
end

local function hideText(id)
    if not id or activeTextId == id then
        lib.hideTextUI()
        activeTextId = nil
        activeTextMessage = nil
    end
end

local function loadModel(modelName)
    local model = type(modelName) == 'number' and modelName or joaat(modelName)
    if not IsModelInCdimage(model) then
        return nil
    end

    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(5)
    end

    return model
end

local function spawnEntryPed()
    if entryPed and DoesEntityExist(entryPed) then return end

    local coords = Config.EntryPed.coords
    local model = loadModel(Config.EntryPed.model)
    if not model then return end

    entryPed = CreatePed(4, model, coords.x, coords.y, coords.z - 1.0, coords.w or 0.0, false, true)
    SetEntityInvincible(entryPed, true)
    SetBlockingOfNonTemporaryEvents(entryPed, true)
    FreezeEntityPosition(entryPed, true)

    if Config.EntryPed.scenario then
        TaskStartScenarioInPlace(entryPed, Config.EntryPed.scenario, 0, true)
    end

    if Config.EntryPed.blip and Config.EntryPed.blip.enabled then
        entryBlip = entryBlip or AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(entryBlip, Config.EntryPed.blip.sprite or 501)
        SetBlipColour(entryBlip, Config.EntryPed.blip.colour or 25)
        SetBlipScale(entryBlip, Config.EntryPed.blip.scale or 0.8)
        SetBlipAsShortRange(entryBlip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(locale('menu_title'))
        EndTextCommandSetBlipName(entryBlip)
    end

    if model then
        SetModelAsNoLongerNeeded(model)
    end
end

local function createEntryPoint()
    if entryPoint then return end

    local coords = vec3(Config.EntryPed.coords.x, Config.EntryPed.coords.y, Config.EntryPed.coords.z)
    entryPoint = lib.points.new({
        coords = coords,
        distance = 10.0,
        onExit = function()
            hideText('entry')
        end,
        nearby = function(self)
            if self.currentDistance <= 2.0 then
                showText('entry', isSignedIn and locale('entry_text_signedin') or locale('entry_text_signedout'))
                if IsControlJustReleased(0, 38) then
                    openEntryMenu()
                    lib.showContext('darkroses_dealer:entryMenu')
                end
            else
                hideText('entry')
            end
        end
    })
end

local function showStatus()
    local lines = {
        ('%s: %s'):format(locale('status_label_reputation'), currentReputation or 0)
    }

    if currentAssignment then
        lines[#lines + 1] = ('%s: %s'):format(
            locale('status_label_assignment'),
            locale('assignment_current', { label = currentAssignment.location.label })
        )
        lines[#lines + 1] = locale('status_assignment_amount', {
            amount = currentAssignment.amount,
            product = currentAssignment.product.label
        })
        if currentAssignment.deadline then
            local remaining = math.max(0, math.floor((currentAssignment.deadline - os.time()) / 60))
            lines[#lines + 1] = locale('status_assignment_deadline', { minutes = remaining })
        end
    else
        lines[#lines + 1] = ('%s: %s'):format(locale('status_label_assignment'), locale('status_assignment_none'))
    end

    lib.alertDialog({
        header = locale('menu_title'),
        centered = true,
        content = table.concat(lines, '\n'),
        cancel = false
    })
end

local function openSignupPrompt()
    exports['Notifier']:ShowInteractiveNotification(
        locale('signup_prompt_message'),
        locale('signup_prompt_title'),
        'info',
        {
            { text = locale('signup_prompt_accept'), value = 'accept', style = 'confirm', key = 'Y' },
            { text = locale('signup_prompt_decline'), value = 'decline', style = 'primary', key = 'N' },
            { text = locale('signup_prompt_later'), value = 'later', style = 'secondary', key = 'L' }
        },
        function(_, value)
            if value == 'accept' then
                TriggerServerEvent('darkroses_dealer:signup')
            elseif value == 'decline' then
                TriggerServerEvent('darkroses_dealer:signoff')
            end
        end
    )
end

openEntryMenu = function()
    local options = {}

    if not isSignedIn then
        options[#options + 1] = {
            title = locale('menu_option_signin'),
            description = locale('assignment_waiting'),
            icon = 'user-plus',
            onSelect = openSignupPrompt
        }
    else
        options[#options + 1] = {
            title = locale('menu_option_status'),
            icon = 'circle-info',
            onSelect = showStatus
        }
        options[#options + 1] = {
            title = locale('menu_option_signoff'),
            icon = 'user-xmark',
            onSelect = function()
                TriggerServerEvent('darkroses_dealer:signoff')
            end
        }
    end

    lib.registerContext({
        id = 'darkroses_dealer:entryMenu',
        title = locale('menu_title'),
        description = locale('menu_desc'),
        options = options
    })
end

local function removeBuyerEntities(deletePed)
    if buyerPoint then
        buyerPoint:remove()
        buyerPoint = nil
    end

    hideText('buyer')

    if buyerBlip then
        RemoveBlip(buyerBlip)
        buyerBlip = nil
    end

    if deletePed and buyerPed and DoesEntityExist(buyerPed) then
        DeleteEntity(buyerPed)
    end

    buyerPed = nil
end

local function handleRunner(ped)
    if not DoesEntityExist(ped) then return end

    ClearPedTasks(ped)
    local playerPed = getPlayerPed()
    TaskSmartFleePed(ped, playerPed, Config.Customer.fleeRadius or 25.0, Config.Customer.despawnDelay / 1000, true, true)
    SetPedKeepTask(ped, Config.Customer.keepTask)

    SetTimeout(Config.Customer.despawnDelay, function()
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end)
end

local function setupBuyerInteraction(assignment)
    removeBuyerEntities(true)

    local coords = assignment.location.coords
    buyerBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(buyerBlip, Config.Assignment.gpsBlip.sprite or 496)
    SetBlipColour(buyerBlip, Config.Assignment.gpsBlip.colour or 46)
    SetBlipScale(buyerBlip, Config.Assignment.gpsBlip.scale or 0.85)
    SetBlipRoute(buyerBlip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(locale('assignment_current', { label = assignment.location.label }))
    EndTextCommandSetBlipName(buyerBlip)

    local model = loadModel(assignment.location.pedModel or Config.Customer.defaultModel)
    if model then
        buyerPed = CreatePed(4, model, coords.x, coords.y, coords.z - 1.0, assignment.location.heading or 0.0, false, true)
        SetEntityAsMissionEntity(buyerPed, true, true)
        SetBlockingOfNonTemporaryEvents(buyerPed, true)
        SetEntityInvincible(buyerPed, false)
        TaskStartScenarioInPlace(buyerPed, 'WORLD_HUMAN_STAND_IMPATIENT', 0, true)
        SetModelAsNoLongerNeeded(model)
    end

    buyerPoint = lib.points.new({
        coords = vec3(coords.x, coords.y, coords.z),
        distance = 12.0,
        onExit = function()
            hideText('buyer')
        end,
        nearby = function(self)
            if self.currentDistance <= 2.0 then
                showText('buyer', locale('delivery_interact', {
                    product = assignment.product.label,
                    amount = assignment.amount
                }))
                if IsControlJustReleased(0, 38) then
                    TriggerServerEvent('darkroses_dealer:deliver', assignment.id)
                end
            else
                hideText('buyer')
            end
        end
    })
end

local function requestInitialState()
    local state = lib.callback.await('darkroses_dealer:getState', false)
    if not state then return end

    isSignedIn = state.signedIn or false
    currentReputation = state.reputation or 0

    if state.assignment then
        currentAssignment = state.assignment
        setupBuyerInteraction(state.assignment)
    end
end

CreateThread(function()
    spawnEntryPed()
    createEntryPoint()
    openEntryMenu()
    requestInitialState()
end)

if Config.Admin and Config.Admin.command and Config.Admin.command ~= '' then
    RegisterCommand(Config.Admin.command, function()
        TriggerEvent('darkroses_dealer:openAdminMenu')
    end, false)
end

AddEventHandler('darkroses_dealer:openAdminMenu', function()
    local isAllowed = lib.callback.await('darkroses_dealer:adminAuth', false)
    if not isAllowed then
        notifier(locale('sms_fail_title'), locale('admin_auth_failed'), 'error')
        return
    end

    lib.registerContext({
        id = 'darkroses_dealer:adminMain',
        title = locale('admin_menu_title'),
        description = locale('admin_menu_desc'),
        options = {
            {
                title = locale('admin_option_create'),
                icon = 'plus',
                onSelect = function()
                    local input = lib.inputDialog(locale('admin_option_create'), {
                        { type = 'input', label = locale('admin_input_label'), required = true, min = Config.Admin.minLabelLength },
                        { type = 'input', label = locale('admin_input_model'), required = false }
                    })

                    if not input then return end

                    local playerPed = getPlayerPed()
                    local coords = GetEntityCoords(playerPed)
                    local heading = GetEntityHeading(playerPed)
                    TriggerServerEvent('darkroses_dealer:adminCreateLocation', {
                        label = input[1],
                        pedModel = input[2] or '',
                        coords = { x = coords.x, y = coords.y, z = coords.z },
                        heading = heading
                    })
                end
            },
            {
                title = locale('admin_option_remove'),
                icon = 'trash',
                onSelect = function()
                    local locations = lib.callback.await('darkroses_dealer:getLocations', false) or {}
                    if #locations == 0 then
                        notifier(locale('sms_fail_title'), locale('assignment_none_locations'), 'warning')
                        return
                    end

                    local opts = {}
                    for _, loc in ipairs(locations) do
                        opts[#opts + 1] = {
                            title = ('#%s %s'):format(loc.id, loc.label),
                            onSelect = function()
                                local confirm = lib.alertDialog({
                                    header = locale('admin_option_remove'),
                                    content = locale('admin_remove_confirm', { label = loc.label }),
                                    centered = true,
                                    cancel = true
                                })

                                if confirm == 'confirm' then
                                    TriggerServerEvent('darkroses_dealer:adminRemoveLocation', loc.id)
                                end
                            end
                        }
                    end

                    lib.registerContext({
                        id = 'darkroses_dealer:adminRemoveList',
                        title = locale('admin_list_title', { count = #locations }),
                        options = opts
                    })
                    lib.showContext('darkroses_dealer:adminRemoveList')
                end
            }
        }
    })

    lib.showContext('darkroses_dealer:adminMain')
end)

RegisterNetEvent('darkroses_dealer:stateSync', function(state)
    if not state then return end
    isSignedIn = state.signedIn or false
    currentReputation = state.reputation or currentReputation
end)

RegisterNetEvent('darkroses_dealer:receiveSms', function(payload)
    if not payload or not payload.location then return end
    notifier(
        locale('sms_new_title'),
        locale('sms_new_body', {
            label = payload.location.label,
            amount = payload.amount,
            product = payload.product.label
        }),
        'info'
    )
end)

RegisterNetEvent('darkroses_dealer:newAssignment', function(payload)
    if not payload or not payload.location then return end
    currentAssignment = payload
    setupBuyerInteraction(payload)
end)

RegisterNetEvent('darkroses_dealer:assignmentRemoved', function(payload)
    currentAssignment = nil
    if payload and payload.reason ~= 'completed' then
        removeBuyerEntities(true)
    end
end)

RegisterNetEvent('darkroses_dealer:deliverySuccess', function(payload)
    local ped = buyerPed
    removeBuyerEntities(false)
    currentAssignment = nil

    if ped then
        handleRunner(ped)
    end
end)

RegisterNetEvent('darkroses_dealer:deliveryDenied', function(data)
    notifier(locale('sms_fail_title'), locale('delivery_missing_items', { product = data and data.product or '?' }), 'warning')
end)

RegisterNetEvent('darkroses_dealer:reputationChanged', function(current, delta)
    currentReputation = current or currentReputation
    local key = delta and delta > 0 and 'reputation_up' or 'reputation_down'
    notifier(locale('menu_title'), locale(key, { amount = math.abs(delta or 0), total = currentReputation }), delta and delta > 0 and 'success' or 'warning')
end)

RegisterNetEvent('darkroses_dealer:adminLocationSaved', function(data)
    notifier(locale('admin_menu_title'), locale('admin_location_saved', data), 'success')
end)

RegisterNetEvent('darkroses_dealer:adminLocationRemoved', function(id)
    notifier(locale('admin_menu_title'), locale('admin_location_removed'), 'info')
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    hideText()
    if entryPoint then
        entryPoint:remove()
    end
    removeBuyerEntities(true)
    if entryPed and DoesEntityExist(entryPed) then
        DeleteEntity(entryPed)
    end
    if entryBlip then
        RemoveBlip(entryBlip)
    end
end)

openEntryMenu()

