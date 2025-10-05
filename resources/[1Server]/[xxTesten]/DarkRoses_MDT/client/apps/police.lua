-- Polizeisystem Client Logic
local policeSystemActive = false

-- Initialize police system
local function initPoliceSystem()
    -- Register NUI callbacks for police system
    RegisterNUICallback('policeNotes:load', function(data, cb)
        TriggerServerEvent('policeNotes:load')
        cb('ok')
    end)

    RegisterNUICallback('policeNotes:create', function(data, cb)
        TriggerServerEvent('policeNotes:create', data)
        cb('ok')
    end)

    RegisterNUICallback('policeNotes:update', function(data, cb)
        TriggerServerEvent('policeNotes:update', data)
        cb('ok')
    end)

    RegisterNUICallback('policeNotes:delete', function(data, cb)
        TriggerServerEvent('policeNotes:delete', data)
        cb('ok')
    end)

    RegisterNUICallback('policeNotes:stats', function(data, cb)
        TriggerServerEvent('policeNotes:stats')
        cb('ok')
    end)

    -- Dispatch/Leitstelle callbacks
    RegisterNUICallback('dispatchCalls:load', function(data, cb)
        TriggerServerEvent('dispatchCalls:load')
        cb('ok')
    end)

    RegisterNUICallback('dispatchCalls:create', function(data, cb)
        TriggerServerEvent('dispatchCalls:create', data)
        cb('ok')
    end)

    RegisterNUICallback('dispatchCalls:close', function(data, cb)
        TriggerServerEvent('dispatchCalls:close', data)
        cb('ok')
    end)

    RegisterNUICallback('vehiclePositions:load', function(data, cb)
        TriggerServerEvent('vehiclePositions:load')
        cb('ok')
    end)

    RegisterNUICallback('vehicleTracking:start', function(data, cb)
        exports['DarkRoses_MDT']:startVehicleTracking()
        cb('ok')
    end)

    RegisterNUICallback('vehicleTracking:stop', function(data, cb)
        exports['DarkRoses_MDT']:stopVehicleTracking()
        cb('ok')
    end)

    -- Patrol/Streifeneinteilung callbacks
    RegisterNUICallback('patrolUnits:load', function(data, cb)
        TriggerServerEvent('patrolUnits:load')
        cb('ok')
    end)

    RegisterNUICallback('patrolUnits:create', function(data, cb)
        TriggerServerEvent('patrolUnits:create', data)
        cb('ok')
    end)

    RegisterNUICallback('patrolUnits:join', function(data, cb)
        TriggerServerEvent('patrolUnits:join', data)
        cb('ok')
    end)

    RegisterNUICallback('patrolUnits:leave', function(data, cb)
        TriggerServerEvent('patrolUnits:leave', data)
        cb('ok')
    end)

    RegisterNUICallback('patrolOfficers:load', function(data, cb)
        TriggerServerEvent('patrolOfficers:load')
        cb('ok')
    end)

    RegisterNUICallback('patrolUser:load', function(data, cb)
        TriggerServerEvent('patrolUser:load')
        cb('ok')
    end)

    -- Server event handlers
    RegisterNetEvent('policeNotes:loaded')
    AddEventHandler('policeNotes:loaded', function(notes)
        -- Send notes to NUI
        SendNUIMessage({
            type = 'policeNotes:loaded',
            data = notes
        })
    end)

    RegisterNetEvent('policeNotes:created')
    AddEventHandler('policeNotes:created', function(note)
        -- Send new note to NUI
        SendNUIMessage({
            type = 'policeNotes:created',
            data = note
        })
    end)

    RegisterNetEvent('policeNotes:updated')
    AddEventHandler('policeNotes:updated', function(note)
        -- Send updated note to NUI
        SendNUIMessage({
            type = 'policeNotes:updated',
            data = note
        })
    end)

    RegisterNetEvent('policeNotes:deleted')
    AddEventHandler('policeNotes:deleted', function(noteId)
        -- Send deleted note ID to NUI
        SendNUIMessage({
            type = 'policeNotes:deleted',
            data = { id = noteId }
        })
    end)

    RegisterNetEvent('policeNotes:error')
    AddEventHandler('policeNotes:error', function(message)
        -- Send error to NUI
        SendNUIMessage({
            type = 'policeNotes:error',
            data = { message = message }
        })
    end)

    -- Dispatch/Leitstelle event handlers
    RegisterNetEvent('dispatchCalls:loaded')
    AddEventHandler('dispatchCalls:loaded', function(calls)
        SendNUIMessage({
            type = 'dispatchCalls:loaded',
            data = calls
        })
    end)

    RegisterNetEvent('dispatchCalls:created')
    AddEventHandler('dispatchCalls:created', function(call)
        SendNUIMessage({
            type = 'dispatchCalls:created',
            data = call
        })
    end)

    RegisterNetEvent('dispatchCalls:updated')
    AddEventHandler('dispatchCalls:updated', function(call)
        SendNUIMessage({
            type = 'dispatchCalls:updated',
            data = call
        })
    end)

    RegisterNetEvent('dispatchCalls:closed')
    AddEventHandler('dispatchCalls:closed', function(callId)
        SendNUIMessage({
            type = 'dispatchCalls:closed',
            data = { id = callId }
        })
    end)

    RegisterNetEvent('vehiclePositions:updated')
    AddEventHandler('vehiclePositions:updated', function(positions)
        SendNUIMessage({
            type = 'vehiclePositions:updated',
            data = positions
        })
    end)

    -- Patrol/Streifeneinteilung event handlers
    RegisterNetEvent('patrolUnits:loaded')
    AddEventHandler('patrolUnits:loaded', function(units)
        SendNUIMessage({
            type = 'patrolUnits:loaded',
            data = units
        })
    end)

    RegisterNetEvent('patrolUnits:created')
    AddEventHandler('patrolUnits:created', function(unit)
        SendNUIMessage({
            type = 'patrolUnits:created',
            data = unit
        })
    end)

    RegisterNetEvent('patrolUnits:updated')
    AddEventHandler('patrolUnits:updated', function(unit)
        SendNUIMessage({
            type = 'patrolUnits:updated',
            data = unit
        })
    end)

    RegisterNetEvent('patrolUnits:deleted')
    AddEventHandler('patrolUnits:deleted', function(unitId)
        SendNUIMessage({
            type = 'patrolUnits:deleted',
            data = { id = unitId }
        })
    end)

    RegisterNetEvent('patrolUnits:joined')
    AddEventHandler('patrolUnits:joined', function(unit)
        SendNUIMessage({
            type = 'patrolUnits:joined',
            data = unit
        })
    end)

    RegisterNetEvent('patrolUnits:left')
    AddEventHandler('patrolUnits:left', function(unit)
        SendNUIMessage({
            type = 'patrolUnits:left',
            data = unit
        })
    end)

    RegisterNetEvent('patrolOfficers:updated')
    AddEventHandler('patrolOfficers:updated', function(officers)
        SendNUIMessage({
            type = 'patrolOfficers:updated',
            data = officers
        })
    end)

    -- Error event handlers
    RegisterNetEvent('dispatchCalls:error')
    AddEventHandler('dispatchCalls:error', function(message)
        SendNUIMessage({
            type = 'dispatchCalls:error',
            data = { message = message }
        })
    end)

    RegisterNetEvent('patrolUnits:error')
    AddEventHandler('patrolUnits:error', function(message)
        SendNUIMessage({
            type = 'patrolUnits:error',
            data = { message = message }
        })
    end)

    policeSystemActive = true
    print('[Polizeisystem] Client initialized')
end

-- Check if user is police
local function isPoliceUser()
    -- This is a placeholder - implement your own police role check
    -- You might want to check player job, group, or other identifiers
    return true -- For now, allow all users
end

-- Open police system
local function openPoliceSystem()
    if not isPoliceUser() then
        -- Show error message
        TriggerEvent('chat:addMessage', {
            color = { 255, 0, 0 },
            multiline = true,
            args = { "[Polizeisystem]", "Sie haben keine Berechtigung, das Polizeisystem zu verwenden." }
        })
        return
    end

    if not policeSystemActive then
        initPoliceSystem()
    end

    -- Open the police app in the tablet
    if exports['DarkRoses_MDT'] then
        exports['DarkRoses_MDT']:openTablet()
        -- Send message to switch to police app
        SendNUIMessage({
            type = 'switchApp',
            app = 'police'
        })
    else
        print('[Polizeisystem] DarkRoses_MDT resource not found')
    end
end

-- Register command to open police system
RegisterCommand('police', function()
    openPoliceSystem()
end, false)

-- Register keybind (F6 as example)
RegisterKeyMapping('police', 'Polizeisystem öffnen', 'keyboard', 'F6')

-- Export functions
exports('openPoliceSystem', openPoliceSystem)
exports('isPoliceUser', isPoliceUser)

-- Initialize on resource start
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        print('[Polizeisystem] Client resource started')
    end
end)
