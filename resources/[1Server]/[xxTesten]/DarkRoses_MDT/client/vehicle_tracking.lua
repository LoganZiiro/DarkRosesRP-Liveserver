-- Fahrzeug-Tracking Client Script
local isTracking = false
local trackingInterval = nil
local trackedVehicles = {}

-- Initialize vehicle tracking
local function initVehicleTracking()
    print('[Fahrzeug-Tracking] Initializing...')
    
    -- Register command to start/stop tracking
    RegisterCommand('toggle_tracking', function()
        if isTracking then
            stopVehicleTracking()
        else
            startVehicleTracking()
        end
    end, false)
    
    -- Register keybind (F7 as example)
    RegisterKeyMapping('toggle_tracking', 'Fahrzeug-Tracking ein/aus', 'keyboard', 'F7')
    
    print('[Fahrzeug-Tracking] Initialized')
end

-- Start vehicle tracking
local function startVehicleTracking()
    if isTracking then return end
    
    isTracking = true
    print('[Fahrzeug-Tracking] Started tracking')
    
    -- Start position update loop every 5 seconds
    trackingInterval = SetInterval(function()
        updateVehiclePositions()
    end, 5000)
    
    -- Initial update
    updateVehiclePositions()
    
    TriggerEvent('chat:addMessage', {
        color = { 0, 255, 0 },
        multiline = true,
        args = { "[Fahrzeug-Tracking]", "Tracking gestartet - Positionen werden alle 5 Sekunden aktualisiert" }
    })
end

-- Stop vehicle tracking
local function stopVehicleTracking()
    if not isTracking then return end
    
    isTracking = false
    
    if trackingInterval then
        ClearInterval(trackingInterval)
        trackingInterval = nil
    end
    
    print('[Fahrzeug-Tracking] Stopped tracking')
    
    TriggerEvent('chat:addMessage', {
        color = { 255, 0, 0 },
        multiline = true,
        args = { "[Fahrzeug-Tracking]", "Tracking gestoppt" }
    })
end

-- Update vehicle positions
function updateVehiclePositions()
    local playerPed = PlayerPedId()
    local playerVehicle = GetVehiclePedIsIn(playerPed, false)
    
    if playerVehicle == 0 then
        -- Player is not in a vehicle, clear tracking
        if trackedVehicles[GetPlayerServerId(PlayerId())] then
            trackedVehicles[GetPlayerServerId(PlayerId())] = nil
            TriggerServerEvent('vehiclePositions:update', GetPlayerServerId(PlayerId()), nil, 'offline', nil)
        end
        return
    end
    
    -- Get vehicle position and heading
    local coords = GetEntityCoords(playerVehicle)
    local heading = GetEntityHeading(playerVehicle)
    
    -- Create position data with both GTA and percentage coordinates
    local positionData = {
        gta = {
            x = coords.x,
            y = coords.y,
            z = coords.z
        },
        heading = heading
    }
    
    -- Get player name
    local playerName = GetPlayerName(PlayerId())
    
    -- Update tracked vehicle
    trackedVehicles[GetPlayerServerId(PlayerId())] = {
        coords = coords,
        heading = heading,
        positionData = positionData,
        playerName = playerName
    }
    
    -- Send to server with GTA coordinates
    TriggerServerEvent('vehiclePositions:update', GetPlayerServerId(PlayerId()), positionData, 'available', playerName)
end

-- Convert world coordinates to map percentage coordinates
function convertToMapCoords(coords)
    -- Los Santos map bounds (approximate)
    local minX, maxX = -4000.0, 4000.0
    local minY, maxY = -4000.0, 4000.0
    
    -- Convert to percentage (0-100)
    local x = math.max(0, math.min(100, ((coords.x - minX) / (maxX - minX)) * 100))
    local y = math.max(0, math.min(100, ((coords.y - minY) / (maxY - minY)) * 100))
    
    return { x = x, y = y }
end

-- Check if player is in a police vehicle
local function isPoliceVehicle(vehicle)
    if vehicle == 0 then return false end
    
    local model = GetEntityModel(vehicle)
    local modelName = GetDisplayNameFromVehicleModel(model)
    
    -- List of police vehicle models
    local policeModels = {
        'POLICE', 'POLICE2', 'POLICE3', 'POLICE4', 'POLMAV', 'POLICEB',
        'SHERIFF', 'SHERIFF2', 'FBI', 'FBI2', 'POLICEOLD1', 'POLICEOLD2'
    }
    
    for _, policeModel in ipairs(policeModels) do
        if modelName == policeModel then
            return true
        end
    end
    
    return false
end

-- Enhanced tracking with police vehicle check
local function updateVehiclePositionsEnhanced()
    local playerPed = PlayerPedId()
    local playerVehicle = GetVehiclePedIsIn(playerPed, false)
    
    if playerVehicle == 0 then
        -- Player is not in a vehicle
        if trackedVehicles[GetPlayerServerId(PlayerId())] then
            trackedVehicles[GetPlayerServerId(PlayerId())] = nil
            TriggerServerEvent('vehiclePositions:update', GetPlayerServerId(PlayerId()), nil, 'offline', nil)
        end
        return
    end
    
    -- Check if it's a police vehicle
    if not isPoliceVehicle(playerVehicle) then
        -- Not a police vehicle, clear tracking
        if trackedVehicles[GetPlayerServerId(PlayerId())] then
            trackedVehicles[GetPlayerServerId(PlayerId())] = nil
            TriggerServerEvent('vehiclePositions:update', GetPlayerServerId(PlayerId()), nil, 'offline', nil)
        end
        return
    end
    
    -- Get vehicle position and heading
    local coords = GetEntityCoords(playerVehicle)
    local heading = GetEntityHeading(playerVehicle)
    
    -- Create position data with both GTA and percentage coordinates
    local positionData = {
        gta = {
            x = coords.x,
            y = coords.y,
            z = coords.z
        },
        heading = heading
    }
    
    -- Get player name
    local playerName = GetPlayerName(PlayerId())
    
    -- Determine vehicle status
    local status = 'available'
    if IsPedInCombat(playerPed, 0) then
        status = 'busy'
    end
    
    -- Update tracked vehicle
    trackedVehicles[GetPlayerServerId(PlayerId())] = {
        coords = coords,
        heading = heading,
        positionData = positionData,
        playerName = playerName,
        status = status
    }
    
    -- Send to server with GTA coordinates
    TriggerServerEvent('vehiclePositions:update', GetPlayerServerId(PlayerId()), positionData, status, playerName)
end

-- Export functions for other resources
exports('startVehicleTracking', startVehicleTracking)
exports('stopVehicleTracking', stopVehicleTracking)
exports('isTrackingActive', function() return isTracking end)
exports('getTrackedVehicles', function() return trackedVehicles end)

-- Server event handlers
RegisterNetEvent('vehicleTracking:start')
AddEventHandler('vehicleTracking:start', function()
    startVehicleTracking()
end)

RegisterNetEvent('vehicleTracking:stop')
AddEventHandler('vehicleTracking:stop', function()
    stopVehicleTracking()
end)

-- Initialize on resource start
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        initVehicleTracking()
    end
end)

-- Clean up on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        stopVehicleTracking()
    end
end)
