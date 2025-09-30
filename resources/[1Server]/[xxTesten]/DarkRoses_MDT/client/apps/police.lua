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
