local ZoneFactory = PolyZone
local OxTarget = exports and exports.ox_target

local DEFAULT_HARVEST_WEAPON = Config.DefaultHarvestWeapon and joaat(Config.DefaultHarvestWeapon) or nil

local ActiveZones = {}
local PlayerInside = {}

local function debugPrint(msg, ...)
    if not Config.Debug then
        return
    end
    local formatted = msg
    if select('#', ...) > 0 then
        formatted = string.format(msg, ...)
    end
    print(('[darkroses_npc_zones] [CLIENT] %s'):format(formatted))
end

local function notifyPlayer(message)
    if not message or message == '' then
        return
    end

    TriggerEvent('chat:addMessage', {
        args = {
            '^2[Wildlife]^7',
            message
        }
    })
end

local function computeBoundingBox(points)
    local minX, maxX = math.huge, -math.huge
    local minY, maxY = math.huge, -math.huge
    for _, vec in ipairs(points) do
        if vec.x < minX then minX = vec.x end
        if vec.x > maxX then maxX = vec.x end
        if vec.y < minY then minY = vec.y end
        if vec.y > maxY then maxY = vec.y end
    end
    return {
        minX = minX,
        maxX = maxX,
        minY = minY,
        maxY = maxY
    }
end

local function getZoneData(zoneName)
    return ActiveZones[zoneName]
end

local function forceDeleteNetEntity(netId)
    if not netId or netId == 0 then return end

    CreateThread(function()
        if not NetworkDoesNetworkIdExist(netId) then
            return
        end

        local entity = NetworkGetEntityFromNetworkId(netId)
        if entity == 0 then
            return
        end

        local attempts = 0
        while attempts < 20 and (not NetworkHasControlOfEntity(entity) or not DoesEntityExist(entity)) do
            NetworkRequestControlOfEntity(entity)
            Wait(0)
            entity = NetworkGetEntityFromNetworkId(netId)
            attempts = attempts + 1
        end

        if entity ~= 0 and DoesEntityExist(entity) then
            if NetworkHasControlOfEntity(entity) then
                DeleteEntity(entity)
            end
        end
    end)
end

local function getAnimalConfig(model)
    if not Config.Animals then return nil end
    return Config.Animals[model]
end

local function getRequiredWeaponHash(cfg)
    if not cfg or not cfg.requiredWeapon then return nil end
    if cfg._requiredWeaponHash then return cfg._requiredWeaponHash end
    local hash = joaat(cfg.requiredWeapon)
    cfg._requiredWeaponHash = hash
    return hash
end

local function isRequiredWeaponEquipped(model)
    local cfg = getAnimalConfig(model)
    local requiredHash = getRequiredWeaponHash(cfg) or DEFAULT_HARVEST_WEAPON
    if not requiredHash or requiredHash == 0 then
        return true
    end

    local playerPed = PlayerPedId()
    if playerPed == 0 then
        return false
    end

    return GetSelectedPedWeapon(playerPed) == requiredHash
end

local function removeCorpseTarget(zoneData, pedId)
    if not OxTarget then return end
    local pedEntry = zoneData.pedEntities[pedId]
    if not pedEntry or not pedEntry.targetId then return end

    local entity = pedEntry.entity
    if entity and entity ~= 0 and DoesEntityExist(entity) then
        OxTarget:removeLocalEntity(entity)
    end

    pedEntry.targetId = nil
end

local function ensureCorpseTarget(zoneName, zoneData, pedId)
    if not OxTarget then return end
    local pedEntry = zoneData.pedEntities[pedId]
    if not pedEntry or not pedEntry.dead or pedEntry.targetId then
        return
    end

    local entity = pedEntry.entity
    if not entity or entity == 0 or not DoesEntityExist(entity) then
        return
    end

    local model = pedEntry.model
    local animalCfg = getAnimalConfig(model)
    local inspectLabel = (animalCfg and animalCfg.inspectLabel) or (Config.Messages.inspectLabel or 'Tier untersuchen')
    local harvestLabel = (animalCfg and animalCfg.harvestLabel) or (Config.Messages.harvestLabel or 'Ausweiden')
    local inspectIcon = (animalCfg and animalCfg.inspectIcon) or 'fa-solid fa-eye'
    local harvestIcon = (animalCfg and animalCfg.harvestIcon) or 'fa-solid fa-knife'

    pedEntry.targetId = OxTarget:addLocalEntity(entity, {
        {
            icon = inspectIcon,
            label = inspectLabel,
            distance = 3.0,
            canInteract = function(_, distance)
                local data = zoneData.pedEntities[pedId]
                return data and data.dead
            end,
            onSelect = function()
                TriggerEvent('darkroses_npc_zones:inspectCorpse', zoneName, pedId, model)
            end
        },
        {
            icon = harvestIcon,
            label = harvestLabel,
            distance = 2.0,
            canInteract = function(_, distance)
                local data = zoneData.pedEntities[pedId]
                if not data or not data.dead then
                    return false
                end
                return isRequiredWeaponEquipped(model)
            end,
            onSelect = function()
                TriggerServerEvent('darkroses_npc_zones:harvestPed', zoneName, pedId)
            end
        }
    })
end

local function ensureModelLoaded(modelHash)
    if HasModelLoaded(modelHash) then return true end

    RequestModel(modelHash)
    local timeout = 0
    while not HasModelLoaded(modelHash) and timeout < 5000 do
        Wait(50)
        timeout = timeout + 50
    end

    if not HasModelLoaded(modelHash) then
        debugPrint('Model %s konnte nicht geladen werden.', modelHash)
        return false
    end

    return true
end

local function findSpawnLocation(zoneData, preferredCoords)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local zone = zoneData.zone
    local bbox = zoneData.bbox

    if not zone or not bbox then
        return nil
    end

    local baseZ = playerCoords.z
    if preferredCoords and preferredCoords.z then
        baseZ = preferredCoords.z
    end

    local minZ = zoneData.config.poly.minZ or (baseZ - 5.0)
    local maxZ = zoneData.config.poly.maxZ or (baseZ + 5.0)

    if preferredCoords and preferredCoords.x and preferredCoords.y then
        local px, py = preferredCoords.x, preferredCoords.y
        local tempTop = vector3(px, py, maxZ)
        if zone:isPointInside(tempTop) then
            local z = preferredCoords.z or maxZ
            local foundGround, groundZ = GetGroundZFor_3dCoord(px, py, tempTop.z, false)
            if foundGround then
                z = groundZ
            end

            local candidate = vector3(px, py, z)
            if zone:isPointInside(candidate) then
                return candidate
            end
        end
    end

    local minDistance = Config.SpawnMinDistanceFromPlayer or 0.0

    for _ = 1, Config.SpawnAttemptLimit do
        local x = bbox.minX + math.random() * (bbox.maxX - bbox.minX)
        local y = bbox.minY + math.random() * (bbox.maxY - bbox.minY)
        local z = maxZ

        local pointTop = vector3(x, y, z)
        if zone:isPointInside(pointTop) then
            local foundGround, groundZ = GetGroundZFor_3dCoord(x, y, z, false)
            if foundGround then
                z = groundZ
            else
                z = minZ
            end

            local candidate = vector3(x, y, z)

            if minDistance > 0.0 then
                local distance = #(playerCoords - candidate)
                if distance < minDistance then
                    goto continue
                end
            end

            if zone:isPointInside(candidate) then
                return candidate
            end
        end

        ::continue::
    end

    return nil
end

local function assignPedToZone(zoneData, zoneName, pedId, netId, entity, dead, model)
    local existing = zoneData.pedEntities[pedId] or {}

    if existing.netId and zoneData.pedNetLookup[existing.netId] == pedId then
        zoneData.pedNetLookup[existing.netId] = nil
    end

    existing.entity = entity
    existing.netId = netId
    existing.model = model or existing.model
    existing.dead = dead or false
    existing.deathNotified = dead and true or false

    if not existing.dead then
        removeCorpseTarget(zoneData, pedId)
    end

    zoneData.pedEntities[pedId] = existing

    if netId and netId ~= 0 then
        zoneData.pedNetLookup[netId] = pedId
    end

    if existing.dead then
        ensureCorpseTarget(zoneName, zoneData, pedId)
    end
end

local function resolvePedEntity(netId)
    if not NetworkDoesNetworkIdExist(netId) then
        return 0
    end
    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity == 0 then
        return 0
    end
    return entity
end

local function cleanupZonePeds(zoneData)
    for pedId, entry in pairs(zoneData.pedEntities) do
        removeCorpseTarget(zoneData, pedId)
        local entity = entry.entity
        if entity and entity ~= 0 and DoesEntityExist(entity) then
            if NetworkHasControlOfEntity(entity) then
                DeleteEntity(entity)
            end
        end
        zoneData.pedEntities[pedId] = nil
    end

    zoneData.pedNetLookup = {}
end

local function createZones()
    for _, zoneConfig in ipairs(Config.Zones) do
        local zone = ZoneFactory:Create(zoneConfig.poly.points, {
            name = zoneConfig.name,
            minZ = zoneConfig.poly.minZ,
            maxZ = zoneConfig.poly.maxZ,
            debugPoly = Config.Debug
        })

        ActiveZones[zoneConfig.name] = {
            config = zoneConfig,
            zone = zone,
            name = zoneConfig.name,
            pedEntities = {}, -- pedId -> { entity, netId }
            pedNetLookup = {}, -- netId -> pedId
            bbox = computeBoundingBox(zoneConfig.poly.points)
        }

        zone:onPlayerInOut(function(isInside)
            local stateChanged = PlayerInside[zoneConfig.name] ~= isInside
            PlayerInside[zoneConfig.name] = isInside

            if not stateChanged then
                return
            end

            if isInside then
                debugPrint('Spieler betritt Zone %s', zoneConfig.name)
                TriggerServerEvent('darkroses_npc_zones:enterZone', zoneConfig.name)
            else
                debugPrint('Spieler verlässt Zone %s', zoneConfig.name)
                TriggerServerEvent('darkroses_npc_zones:exitZone', zoneConfig.name)
            end
        end)
    end
end

local function handleZonePedRegistration(zoneName, pedId, netId, model, dead)
    local zoneData = getZoneData(zoneName)
    if not zoneData then return end

    local entity = resolvePedEntity(netId)
    if entity ~= 0 then
        assignPedToZone(zoneData, zoneName, pedId, netId, entity, dead, model)
    else
        -- Platzhalter, wird später aufgelöst
        assignPedToZone(zoneData, zoneName, pedId, netId, 0, dead, model)
    end
    debugPrint('Sync Ped %s (%s) in Zone %s (Modell %s)', pedId, netId, zoneName, model)
end

RegisterNetEvent('darkroses_npc_zones:spawnPed', function(zoneName, pedId, modelName, targetCoords, targetHeading)
    local zoneData = getZoneData(zoneName)
    if not zoneData then
        debugPrint(Config.Messages.missingZone or 'Zone %s nicht gefunden (Spawn).', zoneName)
        return
    end

    if not PlayerInside[zoneName] then
        debugPrint('Spawn-Anfrage für Zone %s erhalten, Spieler aber nicht in Zone.', zoneName)
        TriggerServerEvent('darkroses_npc_zones:pedSpawnFailed', zoneName, pedId, modelName)
        return
    end

    local modelHash = joaat(modelName)
    if not ensureModelLoaded(modelHash) then
        TriggerServerEvent('darkroses_npc_zones:pedSpawnFailed', zoneName, pedId, modelName)
        return
    end

    if targetCoords == false then targetCoords = nil end
    if targetHeading == false then targetHeading = nil end

    local spawnCoords = findSpawnLocation(zoneData, targetCoords)
    if not spawnCoords then
        debugPrint('Keine Spawnposition für Zone %s gefunden.', zoneName)
        TriggerServerEvent('darkroses_npc_zones:pedSpawnFailed', zoneName, pedId, modelName)
        return
    end

    local heading = targetHeading or (math.random(0, 360) + 0.0)
    local ped = CreatePed(28, modelHash, spawnCoords.x, spawnCoords.y, spawnCoords.z, heading, true, true)

    if not DoesEntityExist(ped) then
        debugPrint('Ped konnte nicht erstellt werden (Zone %s, Modell %s).', zoneName, modelName)
        TriggerServerEvent('darkroses_npc_zones:pedSpawnFailed', zoneName, pedId, modelName)
        return
    end

    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 46, true)
    SetPedCombatAttributes(ped, 1424, false)
    SetPedDiesInWater(ped, false)

    local spawnCfg = zoneData.config.spawn
    if spawnCfg.taskScenario and spawnCfg.taskScenario ~= '' then
        TaskStartScenarioInPlace(ped, spawnCfg.taskScenario, 0, true)
    elseif spawnCfg.wander then
        TaskWanderStandard(ped, 10.0, 10)
    end

    local netId = NetworkGetNetworkIdFromEntity(ped)
    if netId == 0 then
        debugPrint('NetID konnte nicht ermittelt werden (Zone %s).', zoneName)
        DeleteEntity(ped)
        TriggerServerEvent('darkroses_npc_zones:pedSpawnFailed', zoneName, pedId, modelName)
        return
    end

    SetNetworkIdCanMigrate(netId, true)
    assignPedToZone(zoneData, zoneName, pedId, netId, ped, false, modelName)

    TriggerServerEvent('darkroses_npc_zones:pedSpawned', zoneName, pedId, modelName, netId, {
        x = spawnCoords.x,
        y = spawnCoords.y,
        z = spawnCoords.z
    }, heading)
    debugPrint('Ped gespawnt %s (%s) in Zone %s', pedId, netId, zoneName)
end)

RegisterNetEvent('darkroses_npc_zones:syncZonePeds', function(zoneName, pedList)
    local zoneData = getZoneData(zoneName)
    if not zoneData then return end

    zoneData.pedEntities = {}
    zoneData.pedNetLookup = {}

    for _, pedInfo in ipairs(pedList or {}) do
        handleZonePedRegistration(zoneName, pedInfo.pedId, pedInfo.netId, pedInfo.model, pedInfo.dead)
    end
end)

RegisterNetEvent('darkroses_npc_zones:pedRegistered', function(zoneName, pedId, netId, model, dead)
    handleZonePedRegistration(zoneName, pedId, netId, model, dead)
end)

RegisterNetEvent('darkroses_npc_zones:pedRemoved', function(zoneName, pedId)
    local zoneData = getZoneData(zoneName)
    if not zoneData then return end
    local pedEntry = zoneData.pedEntities[pedId]
    if pedEntry then
        removeCorpseTarget(zoneData, pedId)
        local entity = pedEntry.entity
        if entity and entity ~= 0 and DoesEntityExist(entity) and NetworkHasControlOfEntity(entity) then
            DeleteEntity(entity)
        end
    end
    if pedEntry and pedEntry.netId then
        zoneData.pedNetLookup[pedEntry.netId] = nil
    end
    zoneData.pedEntities[pedId] = nil
end)

RegisterNetEvent('darkroses_npc_zones:pedDied', function(zoneName, pedId, model, coords)
    local zoneData = getZoneData(zoneName)
    if not zoneData then return end

    local pedEntry = zoneData.pedEntities[pedId]
    if pedEntry then
        pedEntry.dead = true
        pedEntry.deathNotified = true
        if coords and coords.x then
            pedEntry.corpseCoords = coords
        end

        if pedEntry.entity and pedEntry.entity ~= 0 and DoesEntityExist(pedEntry.entity) then
            FreezeEntityPosition(pedEntry.entity, true)
        end
    else
        zoneData.pedEntities[pedId] = {
            entity = 0,
            netId = nil,
            model = model,
            dead = true,
            deathNotified = true
        }
    end

    ensureCorpseTarget(zoneName, zoneData, pedId)
end)

RegisterNetEvent('darkroses_npc_zones:pedHarvested', function(zoneName, pedId, netId)
    local zoneData = getZoneData(zoneName)
    if not zoneData then return end

    local pedEntry = zoneData.pedEntities[pedId]
    if pedEntry then
        removeCorpseTarget(zoneData, pedId)
        if pedEntry.netId then
            zoneData.pedNetLookup[pedEntry.netId] = nil
        end

        local entity = pedEntry.entity
        if entity and entity ~= 0 and DoesEntityExist(entity) and NetworkHasControlOfEntity(entity) then
            DeleteEntity(entity)
        end
    end

    if netId and netId ~= 0 then
        forceDeleteNetEntity(netId)
    end

    zoneData.pedEntities[pedId] = nil
end)

RegisterNetEvent('darkroses_npc_zones:harvestResult', function(success, message, loot, model)
    if message and message ~= '' then
        notifyPlayer(message)
    end

    if success and type(loot) == 'table' then
        for _, reward in ipairs(loot) do
            if reward.item and reward.count then
                notifyPlayer(('Erhalten: %sx %s'):format(reward.count, reward.item))
            end
        end
    end
end)

AddEventHandler('darkroses_npc_zones:inspectCorpse', function(zoneName, pedId, model)
    local cfg = getAnimalConfig(model)
    local message = (cfg and cfg.inspectText) or (Config.Messages.inspectDefault or 'Ein Tierkadaver.')
    notifyPlayer(message)
end)

AddEventHandler('onClientResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for _, zoneData in pairs(ActiveZones) do
        cleanupZonePeds(zoneData)
    end
end)

CreateThread(function()
    math.randomseed(GetGameTimer())
    createZones()
end)

CreateThread(function()
    while true do
        local anyInside = false
        for _, isInside in pairs(PlayerInside) do
            if isInside then
                anyInside = true
                break
            end
        end

        if anyInside then
            for zoneName, zoneData in pairs(ActiveZones) do
                if PlayerInside[zoneName] then
                    for pedId, pedEntry in pairs(zoneData.pedEntities) do
                        local netId = pedEntry.netId or 0
                        local entity = pedEntry.entity or 0

                        if (entity == 0 or not DoesEntityExist(entity)) and netId ~= 0 then
                            local resolved = resolvePedEntity(netId)
                            if resolved ~= 0 and DoesEntityExist(resolved) then
                                pedEntry.entity = resolved
                                entity = resolved

                                if pedEntry.dead then
                                    FreezeEntityPosition(entity, true)
                                    ensureCorpseTarget(zoneName, zoneData, pedId)
                                end
                            end
                        end

                        if entity ~= 0 and DoesEntityExist(entity) then
                            local coords = GetEntityCoords(entity)

                            if IsPedDeadOrDying(entity, true) then
                                if not pedEntry.deathNotified then
                                    pedEntry.dead = true
                                    pedEntry.deathNotified = true
                                    pedEntry.corpseCoords = {
                                        x = coords.x,
                                        y = coords.y,
                                        z = coords.z
                                    }
                                    FreezeEntityPosition(entity, true)
                                    TriggerServerEvent('darkroses_npc_zones:pedDied', zoneName, pedId, pedEntry.corpseCoords)
                                    ensureCorpseTarget(zoneName, zoneData, pedId)
                                end
                            else
                                if pedEntry.dead then
                                    pedEntry.dead = false
                                    pedEntry.deathNotified = false
                                    pedEntry.corpseCoords = nil
                                    FreezeEntityPosition(entity, false)
                                    removeCorpseTarget(zoneData, pedId)
                                end

                                if not zoneData.zone:isPointInside(coords) then
                                    TriggerServerEvent('darkroses_npc_zones:pedRemoved', zoneName, pedId, {
                                        x = coords.x,
                                        y = coords.y,
                                        z = coords.z
                                    }, false)
                                    if netId ~= 0 then
                                        zoneData.pedNetLookup[netId] = nil
                                    end
                                    removeCorpseTarget(zoneData, pedId)
                                    zoneData.pedEntities[pedId] = nil
                                end
                            end
                        else
                            if not pedEntry.dead then
                                TriggerServerEvent('darkroses_npc_zones:pedRemoved', zoneName, pedId, pedEntry.corpseCoords or false, false)
                                if netId ~= 0 then
                                    zoneData.pedNetLookup[netId] = nil
                                end
                                zoneData.pedEntities[pedId] = nil
                            end
                        end
                    end
                end
            end
        end

        Wait(Config.ClientCheckIntervalMs or 5000)
    end
end)

