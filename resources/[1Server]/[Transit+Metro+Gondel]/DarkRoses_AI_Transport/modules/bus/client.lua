local ESX = exports["es_extended"]:getSharedObject()

-- Local Variables
local busStopBlips = {}
local busStopMarkers = {}
local currentlyInBus = false
local currentBusNetId = nil
local busDrivers = {}
local busList = {}
local stopRouteBlips = {}
local isBusMoving = false
local ticketChecked = false
local busesCreated = false -- Flag to track if this client has already created buses

-- Function to create bus stop blips on the map
local function CreateBusStopBlips()
    -- Remove existing blips first
    for _, blip in pairs(busStopBlips) do
        RemoveBlip(blip)
    end
    busStopBlips = {}
    
    -- Create new blips for each bus stop (only for actual stops, not waypoints)
    for routeId, route in pairs(Config.BusRoutes) do
        for stopId, stop in pairs(route.Stops) do
            -- Only create blips for actual stops
            if stop.IsStop ~= false then -- Default to true if not specified
                local blip = AddBlipForCoord(stop.Coords.x, stop.Coords.y, stop.Coords.z)
                SetBlipSprite(blip, Config.BusSystem.BusStopBlip.Sprite)
                SetBlipDisplay(blip, Config.BusSystem.BusStopBlip.Display)
                SetBlipScale(blip, Config.BusSystem.BusStopBlip.Scale)
                SetBlipColour(blip, Config.BusSystem.RouteColors[route.Id] or 0)
                SetBlipAsShortRange(blip, true)
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(route.Name .. " - " .. stop.Name)
                EndTextCommandSetBlipName(blip)
                
                table.insert(busStopBlips, blip)
            end
        end
        
        -- Create route between all points (stops and waypoints) if ShowRoutesOnMap is enabled
        if Config.BusSystem.ShowRoutesOnMap then
            local routeBlip = {}
            
            for i = 1, #route.Stops do
                local current = route.Stops[i]
                local next = route.Stops[i % #route.Stops + 1] -- Loop back to first stop
                
                local blip = AddBlipForCoord(current.Coords.x, current.Coords.y, current.Coords.z)
                SetBlipColour(blip, Config.BusSystem.RouteColors[route.Id] or 0)
                SetBlipScale(blip, 0.4)
                SetBlipDisplay(blip, 2)
                SetBlipAsShortRange(blip, true)
                
                -- Add the blip to our route tracking table
                table.insert(routeBlip, blip)
            end
            
            -- Add all points to the GPS route
            if #routeBlip > 0 then
                SetGpsMultiRouteRender(true, Config.BusSystem.RouteColors[route.Id] or 0, 0.7)
            end
            
            table.insert(stopRouteBlips, routeBlip)
        end
    end
end

-- Function to create bus stop markers with updated functionality
local function CreateBusStopMarkers()
    Citizen.CreateThread(function()
        while true do
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local sleep = 1000
            
            for routeId, route in pairs(Config.BusRoutes) do
                for stopId, stop in pairs(route.Stops) do
                    -- Only create markers and interaction for actual stops
                    if stop.IsStop ~= false then -- Default to true if not specified
                        local distance = #(playerCoords - stop.Coords)
                        
                        if distance < 50 then
                            sleep = 0
                            DrawMarker(
                                Config.BusSystem.BusMarker.Type,
                                stop.Coords.x, stop.Coords.y, stop.Coords.z - 0.95,
                                0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                                Config.BusSystem.BusMarker.Size.x, Config.BusSystem.BusMarker.Size.y, Config.BusSystem.BusMarker.Size.z,
                                Config.BusSystem.BusMarker.Color.r, Config.BusSystem.BusMarker.Color.g, Config.BusSystem.BusMarker.Color.b, Config.BusSystem.BusMarker.Color.a,
                                false, Config.BusSystem.BusMarker.BobUpAndDown, 2, nil, nil, false
                            )
                            
                            -- Show prompt to use bus stop when close
                            if distance < 2.0 and not currentlyInBus then
                                ESX.ShowHelpNotification(Config.Locales[Config.Locale]['press_to_use'])
                                
                                if IsControlJustPressed(0, 38) then -- E key
                                    -- Changed: Now we just try to board without paying first
                                    TryBoardNearbyBus(route.Id, stopId)
                                end
                            end
                        end
                    end
                end
            end
            
            Citizen.Wait(sleep)
        end
    end)
end

-- New function to try to board a nearby bus
function TryBoardNearbyBus(routeId, stopIndex)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local route = Config.BusRoutes[routeId]
    
    if not route then
        return
    end
    
    local stop = route.Stops[stopIndex]
    
    -- Find the closest bus for this route
    local closestBus = nil
    local closestDistance = 100.0 -- Within 100 units
    
    for _, busData in pairs(busList) do
        if busData.routeId == routeId then
            local busVehicle = busData.vehicle
            if DoesEntityExist(busVehicle) then
                local busCoords = GetEntityCoords(busVehicle)
                local distance = #(playerCoords - busCoords)
                
                if distance < closestDistance then
                    closestBus = busData
                    closestDistance = distance
                end
            end
        end
    end
    
    if closestBus then
        BoardBus(closestBus.netId)
    else
        exports['DarkRoses_Notify']:Notify(
            'Bus',
            Config.Locales[Config.Locale]['no_buses'],
            'error',
            5000,
            'fas fa-bus',
            'error.ogg'
        )
    end
end

-- Function to create a bus blip
local function CreateBusBlip(busVehicle, routeId)
    local route = Config.BusRoutes[routeId]
    if not route or not Config.BusSystem.BusBlip.Enabled then return nil end
    
    local blip = AddBlipForEntity(busVehicle)
    SetBlipSprite(blip, Config.BusSystem.BusBlip.Sprite)
    SetBlipDisplay(blip, Config.BusSystem.BusBlip.Display)
    SetBlipScale(blip, Config.BusSystem.BusBlip.Scale)
    SetBlipColour(blip, Config.BusSystem.RouteColors[route.Id] or 0)
    SetBlipAsShortRange(blip, false) -- Weitreichende Anzeige, damit man die Busse auf der ganzen Karte sehen kann
    
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(route.Name)
    EndTextCommandSetBlipName(blip)
    
    return blip
end

-- Function to create a bus driver NPC
local function CreateBusDriver(routeId, busVehicle)
    local route = Config.BusRoutes[routeId]
    if not route then return nil end
    
    -- Load the driver model
    local driverModel = Config.BusSystem.DriverModel
    RequestModel(GetHashKey(driverModel))
    while not HasModelLoaded(GetHashKey(driverModel)) do
        Citizen.Wait(1)
    end
    
    -- Create the driver ped
    local driver = CreatePedInsideVehicle(busVehicle, 26, GetHashKey(driverModel), -1, true, false)
    
    -- Set driver attributes
    SetBlockingOfNonTemporaryEvents(driver, true)
    SetEntityAsMissionEntity(driver, true, true)
    SetEntityInvincible(driver, true)
    SetDriverAbility(driver, 1.0)
    SetDriverAggressiveness(driver, 0.0)
    
    -- Store the driver
    table.insert(busDrivers, driver)
    
    return driver
end

-- Function to detect if the bus is currently moving
local function IsBusCurrentlyMoving(busVehicle)
    if not DoesEntityExist(busVehicle) then
        return false
    end
    local speed = GetEntitySpeed(busVehicle)
    return speed > 0.5 -- Consider the bus moving if speed is greater than 0.5 units
end

-- Function to create a bus and set up its route
local function CreateBus(routeId, startStopIndex)
    local route = Config.BusRoutes[routeId]
    if not route then return end
    
    local startStop = route.Stops[startStopIndex]
    if not startStop then 
        if Config.Debug then
            print('[DarkRoses_Transport] Invalid start stop index')
        end
        return 
    end
    
    local vehicleModel = route.VehicleModel or Config.BusSystem.BusList[1]
    
    -- Load the vehicle model
    RequestModel(GetHashKey(vehicleModel))
    local modelLoadTime = 0
    while not HasModelLoaded(GetHashKey(vehicleModel)) and modelLoadTime < 10000 do
        Citizen.Wait(100)
        modelLoadTime = modelLoadTime + 100
    end
    
    if not HasModelLoaded(GetHashKey(vehicleModel)) then
        if Config.Debug then
            print('[DarkRoses_Transport] Failed to load vehicle model ' .. vehicleModel)
        end
        return
    end
    
    -- Create the bus vehicle
    local busVehicle = CreateVehicle(
        GetHashKey(vehicleModel),
        startStop.Coords.x, startStop.Coords.y, startStop.Coords.z,
        startStop.Heading or 0.0,
        true, false
    )
    
    if not DoesEntityExist(busVehicle) then
        if Config.Debug then
            print('[DarkRoses_Transport] Failed to create bus vehicle')
        end
        SetModelAsNoLongerNeeded(GetHashKey(vehicleModel))
        return
    end
    
    -- Set up the vehicle
    SetEntityAsMissionEntity(busVehicle, true, true)
    SetVehicleOnGroundProperly(busVehicle)
    SetVehicleNumberPlateText(busVehicle, "BUS" .. routeId)
    SetVehicleLivery(busVehicle, routeId)
    SetVehicleColours(busVehicle, route.RouteColor or 0, route.RouteColor or 0)
    
    -- Fix to prevent entity deletion when players move away
    NetworkRegisterEntityAsNetworked(busVehicle)
    local busNetId = NetworkGetNetworkIdFromEntity(busVehicle)
    SetNetworkIdCanMigrate(busNetId, true)
    SetNetworkIdExistsOnAllMachines(busNetId, true)
    
    -- Make the bus undrivable by players
    SetVehicleDoorsLocked(busVehicle, 2)
    
    -- Create bus blip
    local busBlip = CreateBusBlip(busVehicle, routeId)
    
    -- Create the bus driver
    local driver = CreateBusDriver(routeId, busVehicle)
    
    if not DoesEntityExist(driver) then
        if Config.Debug then
            print('[DarkRoses_Transport] Failed to create bus driver')
        end
        -- Clean up if driver creation fails
        if DoesEntityExist(busVehicle) then
            DeleteVehicle(busVehicle)
        end
        if busBlip ~= nil then
            RemoveBlip(busBlip)
        end
        return
    end
    
    -- Register the bus with server
    TriggerServerEvent('DarkRoses_Transport:registerBus', busNetId, routeId)
    
    -- Make the driver navigate to all stops in sequence
    Citizen.CreateThread(function()
        local currentStopIndex = startStopIndex
        local nextStopIndex = (currentStopIndex % #route.Stops) + 1
        local failureCount = 0
        local maxFailures = 5 -- Maximum number of failures before respawning
        
        while DoesEntityExist(busVehicle) and DoesEntityExist(driver) do
            local currentStop = route.Stops[currentStopIndex]
            local nextStop = route.Stops[nextStopIndex]
            
            if not nextStop then
                if Config.Debug then
                    print('[DarkRoses_Transport] Invalid next stop index')
                end
                break
            end
            
            -- Check if the next stop is actually a stop or just a waypoint
            local isActualStop = nextStop.IsStop ~= false -- Default to true if not specified
            
            -- Only announce if it's an actual stop
            if isActualStop then
                TriggerServerEvent('DarkRoses_Transport:announceNextStop', busNetId, nextStop.Name)
            end
            
            -- Start driving - bus is now moving
            isBusMoving = true
            
            -- Drive to next waypoint/stop with enhanced error handling
            if DoesEntityExist(driver) and DoesEntityExist(busVehicle) then
                TaskVehicleDriveToCoordLongrange(
                    driver, busVehicle,
                    nextStop.Coords.x, nextStop.Coords.y, nextStop.Coords.z,
                    20.0, 447, 2.0
                )
            else
                break
            end
            
            -- Wait until we're close to the next waypoint/stop
            local arrived = false
            local waitTime = 0
            local maxWaitTime = 180000 -- 3 minutes max wait time to prevent stuck buses
            
            while not arrived and waitTime < maxWaitTime do
                if not DoesEntityExist(busVehicle) or not DoesEntityExist(driver) then
                    if Config.Debug then
                        print('[DarkRoses_Transport] Bus or driver entity no longer exists')
                    end
                    break
                end
                
                local busCoords = GetEntityCoords(busVehicle)
                local distance = #(busCoords - nextStop.Coords)
                
                -- Check if the bus is moving at all
                local currentSpeed = GetEntitySpeed(busVehicle)
                
                if distance < 10.0 then
                    arrived = true
                elseif currentSpeed < 0.1 and waitTime > 90000 then
                    -- Bus might be stuck, increment failure count (Wartezeit erhöht auf 90 Sekunden)
                    failureCount = failureCount + 1
                    if Config.Debug then
                        print('[DarkRoses_Transport] Bus appears to be stuck, failure count: ' .. failureCount)
                    end
                    
                    if failureCount >= maxFailures then
                        if Config.Debug then
                            print('[DarkRoses_Transport] Bus reached max failures, will respawn')
                        end
                        break
                    end
                    
                    -- Try to unstuck by teleporting a small distance
                    local forward = GetEntityForwardVector(busVehicle)
                    local newPos = vector3(
                        busCoords.x + forward.x * 5.0,
                        busCoords.y + forward.y * 5.0,
                        busCoords.z
                    )
                    
                    SetEntityCoords(busVehicle, newPos.x, newPos.y, newPos.z, false, false, false, true)
                    Citizen.Wait(1000)
                    -- Reset the task
                    TaskVehicleDriveToCoordLongrange(
                        driver, busVehicle,
                        nextStop.Coords.x, nextStop.Coords.y, nextStop.Coords.z,
                        20.0, 447, 2.0
                    )
                    
                    arrived = false
                    waitTime = 0
                end
                
                waitTime = waitTime + 1000
                Citizen.Wait(1000)
            end
            
            -- If we timed out, consider it a failure
            if not arrived then
                failureCount = failureCount + 1
                if Config.Debug then
                    print('[DarkRoses_Transport] Bus failed to reach destination, failure count: ' .. failureCount)
                end
                
                if failureCount >= maxFailures then
                    if Config.Debug then
                        print('[DarkRoses_Transport] Bus reached max failures, will respawn')
                    end
                    break
                end
            else
                -- Reset failure count on successful arrival
                failureCount = 0
            end
            
            -- Only announce arrival and wait at the stop if it's an actual stop and we actually arrived
            if isActualStop and arrived then
                -- Announce arrival
                TriggerServerEvent('DarkRoses_Transport:announceArrival', busNetId, nextStop.Name)
                
                -- Stop the bus
                if DoesEntityExist(driver) and DoesEntityExist(busVehicle) then
                    TaskVehicleTempAction(driver, busVehicle, 27, 1000)
                    ClearPedTasks(driver)
                    SetVehicleBrake(busVehicle, true)
                    
                    -- Bus is now stopped
                    isBusMoving = false
                    
                    -- Wait at the stop
                    Citizen.Wait(Config.BusSystem.WaitTimeAtStop)
                    
                    -- Continue to next stop
                    SetVehicleBrake(busVehicle, false)
                else
                    break
                end
            elseif arrived then
                -- For waypoints, just slow down slightly without stopping
                if DoesEntityExist(driver) and DoesEntityExist(busVehicle) then
                    TaskVehicleTempAction(driver, busVehicle, 7, 500) -- Slow down temporarily
                else
                    break
                end
            end
            
            -- Bus is moving again
            isBusMoving = true
            
            -- Move to the next stop/waypoint
            currentStopIndex = nextStopIndex
            nextStopIndex = (currentStopIndex % #route.Stops) + 1
        end
        
        -- Bus or driver is missing or max failures reached - clean up
        if DoesEntityExist(busVehicle) then
            TriggerServerEvent('DarkRoses_Transport:unregisterBus', busNetId)
            DeleteVehicle(busVehicle)
        end
        
        if DoesEntityExist(driver) then
            DeletePed(driver)
        end
        
        -- Remove from the bus list
        for i, busData in ipairs(busList) do
            if busData.netId == busNetId then
                if busData.blip ~= nil then
                    RemoveBlip(busData.blip)
                end
                table.remove(busList, i)
                break
            end
        end
        
        -- If respawn on fail is enabled, create a new bus
        if Config.BusSystem.NpcRespawnOnFail then
            Citizen.Wait(10000) -- Wait 10 seconds before respawning
            CreateBus(routeId, 1) -- Start from the first stop
        end
    end)
    
    -- Add bus to list
    table.insert(busList, {
        vehicle = busVehicle,
        driver = driver,
        netId = busNetId,
        routeId = routeId,
        blip = busBlip
    })
    
    return busVehicle
end

-- Function to check ticket during the bus ride after a delay
local function CheckTicketDuringRide()
    Citizen.CreateThread(function()
        -- Wait for a short while after boarding before checking ticket
        Citizen.Wait(10000)
        
        if currentlyInBus and not ticketChecked then
            ticketChecked = true
            
            -- Get the bus and player location for fare evasion check
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            
            -- Trigger ticket verification
            if Config.TicketSystem and Config.TicketSystem.Enabled then
                TriggerEvent('DarkRoses_Transport:verifyTicketOnBoarding', 'bus', playerCoords)
            end
        end
    end)
end

-- Function to board a bus without immediate ticket verification
function BoardBus(busNetId)
    local playerPed = PlayerPedId()
    
    -- Find the bus vehicle
    local busVehicle = NetworkGetEntityFromNetworkId(busNetId)
    if not DoesEntityExist(busVehicle) then
        return false
    end
    
    -- Get a free seat
    local seatIndex = nil
    for i = 0, GetVehicleModelNumberOfSeats(GetEntityModel(busVehicle)) - 2 do
        if IsVehicleSeatFree(busVehicle, i) then
            seatIndex = i
            break
        end
    end
    
    if not seatIndex then
        exports['DarkRoses_Notify']:Notify(
            'Bus',
            Config.Locales[Config.Locale]['bus_full'],
            'warning',
            5000,
            'fas fa-bus',
            'warning.ogg'
        )
        return false
    end
    
    -- Board the bus
    TaskEnterVehicle(playerPed, busVehicle, 10000, seatIndex, 1.0, 1, 0)
    
    -- Wait until player is in vehicle
    Citizen.CreateThread(function()
        local timeout = 0
        while timeout < 100 do
            if IsPedInVehicle(playerPed, busVehicle, false) then
                currentlyInBus = true
                currentBusNetId = busNetId
                ticketChecked = false
                
                -- Register as passenger with server
                TriggerServerEvent('DarkRoses_Transport:addPassengerToBus', busNetId)
                
                -- Start ticket check after a short delay
                CheckTicketDuringRide()
                
                -- Set up exit control
                Citizen.CreateThread(function()
                    while currentlyInBus do
                        local busEntity = NetworkGetEntityFromNetworkId(currentBusNetId)
                        
                        -- Check if bus still exists
                        if not DoesEntityExist(busEntity) then
                            currentlyInBus = false
                            TriggerServerEvent('DarkRoses_Transport:removePassengerFromBus', currentBusNetId)
                            currentBusNetId = nil
                            break
                        end
                        
                        -- Update isBusMoving status for this specific bus
                        isBusMoving = IsBusCurrentlyMoving(busEntity)
                        
                        Citizen.Wait(0)
                        
                        if IsControlJustPressed(0, 23) then -- F key to exit vehicle
                            -- Check if bus is moving
                            if isBusMoving then
                                -- Display message that exit is not allowed while bus is moving
                                exports['DarkRoses_Notify']:Notify(
                                    'Bus',
                                    Config.Locales[Config.Locale]['cannot_exit_moving_bus'],
                                    'warning',
                                    3000,
                                    'fas fa-exclamation-triangle',
                                    'warning.ogg'
                                )
                            else
                                -- Allow exit if bus is stopped
                                TaskLeaveVehicle(playerPed, busEntity, 0)
                                
                                -- Wait until player has left the vehicle
                                local exitTimeout = 0
                                while IsPedInVehicle(playerPed, busEntity, false) and exitTimeout < 30 do
                                    exitTimeout = exitTimeout + 1
                                    Citizen.Wait(100)
                                end
                                
                                -- Unregister as passenger
                                TriggerServerEvent('DarkRoses_Transport:removePassengerFromBus', currentBusNetId)
                                currentlyInBus = false
                                currentBusNetId = nil
                            end
                        end
                    end
                end)
                
                break
            end
            
            timeout = timeout + 1
            Citizen.Wait(100)
        end
    end)
    
    return true
end

-- Function to handle bus creation only once per server session
local function CreateBusesOnce()
    -- Check if buses have already been created by this client
    if busesCreated then 
        if Config.Debug then
            print('[DarkRoses_Transport] Buses already created by this client, skipping creation')
        end
        return 
    end
    
    -- Get server instance ID to determine if this client should create buses
    local serverId = GetPlayerServerId(PlayerId())
    
    -- Only let the first connected player (usually with lowest server ID) create buses
    if serverId <= 1 then
        busesCreated = true
        
        if Config.Debug then
            print('[DarkRoses_Transport] This client will create buses (serverID: ' .. serverId .. ')')
        end
        
        -- Initialize each route with specified number of buses
        for routeId, route in pairs(Config.BusRoutes) do
            if route.ActiveBuses and route.ActiveBuses > 0 then
                for i = 1, route.ActiveBuses do
                    -- Stagger bus start positions along the route
                    local startStopIndex = ((i - 1) % #route.Stops) + 1
                    Citizen.Wait(2000) -- Stagger creation times
                    CreateBus(routeId, startStopIndex)
                end
            end
        end
        
        if Config.Debug then
            print('[DarkRoses_Transport] All buses created successfully')
        end
    else
        if Config.Debug then
            print('[DarkRoses_Transport] This client will NOT create buses (serverID: ' .. serverId .. ')')
        end
    end
end

-- Initialize bus system on resource start
Citizen.CreateThread(function()
    if Config.BusSystem.Enabled then
        Citizen.Wait(5000) -- Wait longer for everything to initialize properly
        
        -- Create map blips
        CreateBusStopBlips()
        
        -- Create bus stop markers
        CreateBusStopMarkers()
        
        -- Initialize bus routes with NPCs - only once per server session
        CreateBusesOnce()
        
        if Config.Debug then
            print('[DarkRoses_Transport] Bus system initialized')
        end
    end
end)

-- Event to sync active buses from server (this event should be triggered periodically by server)
RegisterNetEvent('DarkRoses_Transport:syncActiveBuses')
AddEventHandler('DarkRoses_Transport:syncActiveBuses', function(serverBusList)
    -- Update local busList with server data
    -- This ensures even clients who didn't create buses can see them
    
    -- First, check which buses we already have locally
    local existingBusNetIds = {}
    for _, busData in pairs(busList) do
        existingBusNetIds[busData.netId] = true
    end
    
    -- Then, add any missing buses from the server list
    for netId, busInfo in pairs(serverBusList) do
        if not existingBusNetIds[netId] then
            local busEntity = NetworkGetEntityFromNetworkId(netId)
            
            -- If we can see this entity, add it to our local list
            if DoesEntityExist(busEntity) then
                local busBlip = CreateBusBlip(busEntity, busInfo.routeId)
                
                table.insert(busList, {
                    vehicle = busEntity,
                    driver = nil, -- We don't need driver reference for non-creator clients
                    netId = netId,
                    routeId = busInfo.routeId,
                    blip = busBlip
                })
                
                if Config.Debug then
                    print('[DarkRoses_Transport] Added synced bus with netId: ' .. netId)
                end
            end
        end
    end
end)

-- Event triggered when bus arrives at stop
RegisterNetEvent('DarkRoses_Transport:busArrivedAtStop')
AddEventHandler('DarkRoses_Transport:busArrivedAtStop', function()
    -- Add any client-side logic for when bus arrives at stop
    -- E.g., show notification that players can exit now
    if currentlyInBus then
        ESX.ShowHelpNotification(Config.Locales[Config.Locale]['press_to_leave'] or 'Press F to exit the bus')
    end
end)

-- Event for force exiting a bus (e.g., when bus is despawned)
RegisterNetEvent('DarkRoses_Transport:forceBusExit')
AddEventHandler('DarkRoses_Transport:forceBusExit', function()
    local playerPed = PlayerPedId()
    
    if currentlyInBus and currentBusNetId then
        local busVehicle = NetworkGetEntityFromNetworkId(currentBusNetId)
        
        if DoesEntityExist(busVehicle) and IsPedInVehicle(playerPed, busVehicle, false) then
            TaskLeaveVehicle(playerPed, busVehicle, 0)
        end
        
        currentlyInBus = false
        currentBusNetId = nil
        
        exports['DarkRoses_Notify']:Notify(
            'Bus',
            Config.Locales[Config.Locale]['leave_bus'],
            'primary',
            3000,
            'fas fa-bus',
            'click.ogg'
        )
    end
end)

-- Thread to check if player left bus without using the exit function
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        
        if currentlyInBus and currentBusNetId then
            local playerPed = PlayerPedId()
            local busVehicle = NetworkGetEntityFromNetworkId(currentBusNetId)
            
            if not DoesEntityExist(busVehicle) or not IsPedInVehicle(playerPed, busVehicle, false) then
                -- Player has exited the bus
                TriggerServerEvent('DarkRoses_Transport:removePassengerFromBus', currentBusNetId)
                currentlyInBus = false
                currentBusNetId = nil
            end
        end
    end
end)

-- Function to clean up all bus system resources
local function CleanupBusSystem()
    -- Remove all blips
    for _, blip in pairs(busStopBlips) do
        RemoveBlip(blip)
    end
    busStopBlips = {}
    
    for _, routeBlips in pairs(stopRouteBlips) do
        for _, blip in pairs(routeBlips) do
            RemoveBlip(blip)
        end
    end
    stopRouteBlips = {}
    
    -- Delete all buses, drivers and their blips
    for _, busData in pairs(busList) do
        if busData.blip ~= nil then
            RemoveBlip(busData.blip)
        end
        
        if DoesEntityExist(busData.vehicle) then
            DeleteVehicle(busData.vehicle)
        end
        
        if DoesEntityExist(busData.driver) then
            DeletePed(busData.driver)
        end
        
        TriggerServerEvent('DarkRoses_Transport:unregisterBus', busData.netId)
    end
    busList = {}
    
    -- Clear other drivers that might have been created
    for _, driver in pairs(busDrivers) do
        if DoesEntityExist(driver) then
            DeletePed(driver)
        end
    end
    busDrivers = {}
end

-- Cleanup when resource stops
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        CleanupBusSystem()
    end
end)