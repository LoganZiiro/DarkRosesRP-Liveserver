local Zones = {}
local RESOURCE_NAME = GetCurrentResourceName()
local CACHE_FILE = 'data/ped_cache.json'
local cacheDirty = false

local function debugPrint(msg, ...)
    if not Config.Debug then
        return
    end
    local formatted = msg
    if select('#', ...) > 0 then
        formatted = string.format(msg, ...)
    end
    print(('[darkroses_npc_zones] [SERVER] %s'):format(formatted))
end

local function markCacheDirty()
    cacheDirty = true
end

local function deleteNetworkEntity(netId)
    if not netId or netId == 0 then
        return
    end

    CreateThread(function()
        if not NetworkDoesNetworkIdExist(netId) then
            return
        end

        local entity = NetworkGetEntityFromNetworkId(netId)
        if entity == 0 or not DoesEntityExist(entity) then
            return
        end

        local attempts = 0
        while attempts < 20 and not NetworkHasControlOfEntity(entity) do
            NetworkRequestControlOfEntity(entity)
            Wait(0)
            attempts = attempts + 1
        end

        if NetworkHasControlOfEntity(entity) then
            DeleteEntity(entity)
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

local function giveLootToPlayer(playerId, lootCfg)
    local awarded = {}
    if not lootCfg then
        return awarded
    end

    local inventory = exports['tgiann-inventory']

    for _, entry in ipairs(lootCfg) do
        local itemName = entry.item
        if itemName then
            local min = entry.min or entry.count or 1
            local max = entry.max or entry.count or min
            if max < min then max = min end
            local amount = math.random(min, max)

            if amount > 0 then
                local result
                if inventory and inventory.AddItem then
                    result = inventory:AddItem(playerId, itemName, amount)
                else
                    debugPrint('Loot %s x%s konnte nicht vergeben werden (tgiann-inventory nicht verfügbar).', itemName, amount)
                end

                local success = false
                if result == nil then
                    success = true
                elseif type(result) == 'table' then
                    success = result.success ~= false
                elseif type(result) == 'boolean' then
                    success = result
                end

                if success then
                    awarded[#awarded + 1] = {
                        item = itemName,
                        count = amount
                    }
                else
                    debugPrint('Loot %s x%s konnte nicht vergeben werden (AddItem fehlgeschlagen).', itemName, amount)
                end
            end
        end
    end

    return awarded
end

local function serializeZones()
    local data = {}

    for zoneName, zone in pairs(Zones) do
        local zoneData = {
            nextPedIndex = zone.nextPedIndex or 0,
            peds = {}
        }

        for _, entry in pairs(zone.peds) do
            zoneData.peds[#zoneData.peds + 1] = {
                id = entry.id,
                model = entry.model,
                coords = entry.coords,
                heading = entry.heading,
                lastSeen = entry.lastSeen,
                dead = entry.dead or false
            }
        end

        data[zoneName] = zoneData
    end

    return data
end

local function saveCache()
    if not cacheDirty then
        return
    end

    if not json or not json.encode then
        return
    end

    local payload = json.encode(serializeZones())
    if not payload then
        return
    end

    SaveResourceFile(RESOURCE_NAME, CACHE_FILE, payload, #payload)
    cacheDirty = false
    debugPrint('Ped-Cache gespeichert (%s Bytes).', #payload)
end

local function loadCache()
    if not json or not json.decode then
        return {}
    end

    local raw = LoadResourceFile(RESOURCE_NAME, CACHE_FILE)
    if not raw or raw == '' then
        return {}
    end

    local ok, data = pcall(json.decode, raw)
    if not ok or type(data) ~= 'table' then
        debugPrint('Ped-Cache konnte nicht geladen werden: %s', data)
        return {}
    end

    debugPrint('Ped-Cache geladen (%s Bytes).', #raw)
    return data
end

local function buildSnapshot(zone)
    local snapshot = {}
    for pedId, entry in pairs(zone.peds) do
        if entry.netId then
            snapshot[#snapshot + 1] = {
                pedId = pedId,
                netId = entry.netId,
                model = entry.model,
                dead = entry.dead or false
            }
        end
    end
    return snapshot
end

local function selectRandomPlayer(playerSet)
    local list = {}
    for playerId, active in pairs(playerSet) do
        if active then
            list[#list + 1] = playerId
        end
    end

    if #list == 0 then
        return nil
    end

    return list[math.random(#list)]
end

local function getZone(zoneName)
    return Zones[zoneName]
end

local function computeCounts(zone)
    local living = 0
    local occupied = 0
    local perModelLiving = {}

    for _, entry in pairs(zone.peds) do
        occupied = occupied + 1
        if not entry.dead then
            living = living + 1
            perModelLiving[entry.model] = (perModelLiving[entry.model] or 0) + 1
        end
    end

    return living, perModelLiving, occupied
end

local function pickModel(zone, perModel)
    local spawnCfg = zone.config.spawn
    if not spawnCfg or not spawnCfg.models then
        return nil
    end

    local candidates = {}

    for _, entry in ipairs(spawnCfg.models) do
        local modelName = entry.model
        local maxCount = entry.max or 0
        local current = perModel[modelName] or 0

        if maxCount == 0 or current < maxCount then
            candidates[#candidates + 1] = modelName
        end
    end

    if #candidates == 0 then
        return nil
    end

    return candidates[math.random(#candidates)]
end

local function requestSpawn(zoneName, zone, pedId, entry)
    if entry.dead then
        return false
    end

    local targetPlayer = selectRandomPlayer(zone.players)
    if not targetPlayer then
        return false
    end

    zone.pendingSpawn[pedId] = true

    local coords = entry.coords or false
    local heading = entry.heading or false

    TriggerClientEvent('darkroses_npc_zones:spawnPed', targetPlayer, zoneName, pedId, entry.model, coords, heading)
    debugPrint('Spawn angefordert: Zone %s, Ped %s, Modell %s', zoneName, pedId, entry.model)

    return true
end

local function ensureZoneCapacity(zoneName, zone)
    local spawnCfg = zone.config.spawn
    if not spawnCfg then
        return
    end

    local zoneMax = spawnCfg.zoneMax or 0
    if zoneMax <= 0 then
        return
    end

    -- respawn bestehende Einträge ohne Ped
    for pedId, entry in pairs(zone.peds) do
        if not entry.dead and not entry.netId and not zone.pendingSpawn[pedId] then
            requestSpawn(zoneName, zone, pedId, entry)
        end
    end

    local living, perModel, occupied = computeCounts(zone)

    while living < zoneMax and occupied < zoneMax do
        local modelName = pickModel(zone, perModel)
        if not modelName then
            debugPrint(Config.Messages.noModelAvailable or 'Keine Modelle für Zone %s verfügbar.', zoneName)
            break
        end

        zone.nextPedIndex = (zone.nextPedIndex or 0) + 1
        local pedId = string.format('%s_%d', zoneName, zone.nextPedIndex)
        local entry = {
            id = pedId,
            model = modelName,
            coords = nil,
            heading = nil,
            netId = nil,
            lastSeen = os.time(),
            dead = false
        }

        zone.peds[pedId] = entry
        living = living + 1
        occupied = occupied + 1
        perModel[modelName] = (perModel[modelName] or 0) + 1

        requestSpawn(zoneName, zone, pedId, entry)
        markCacheDirty()
    end
end

local function initZones(cache)
    Zones = {}

    for _, zoneConfig in ipairs(Config.Zones) do
        Zones[zoneConfig.name] = {
            config = zoneConfig,
            players = {},
            peds = {},
            netLookup = {},
            pendingSpawn = {},
            nextPedIndex = 0
        }
    end

    if not cache then
        return
    end

    for zoneName, zoneCache in pairs(cache) do
        local zone = Zones[zoneName]
        if zone and type(zoneCache.peds) == 'table' then
            zone.nextPedIndex = zoneCache.nextPedIndex or 0
            for _, entry in ipairs(zoneCache.peds) do
                if entry.id and entry.model then
                    zone.peds[entry.id] = {
                        id = entry.id,
                        model = entry.model,
                        coords = entry.coords,
                        heading = entry.heading,
                        netId = nil,
                        lastSeen = entry.lastSeen or 0,
                        dead = entry.dead or false
                    }
                end
            end
        end
    end

    cacheDirty = false
end

local function removePlayerFromZones(playerId)
    for _, zone in pairs(Zones) do
        zone.players[playerId] = nil
    end
end

RegisterNetEvent('darkroses_npc_zones:enterZone', function(zoneName)
    local src = source
    local zone = getZone(zoneName)
    if not zone then
        debugPrint(Config.Messages.missingZone or 'Zone %s nicht gefunden.', zoneName)
        return
    end

    zone.players[src] = true

    TriggerClientEvent('darkroses_npc_zones:syncZonePeds', src, zoneName, buildSnapshot(zone))
    ensureZoneCapacity(zoneName, zone)
end)

RegisterNetEvent('darkroses_npc_zones:exitZone', function(zoneName)
    local src = source
    local zone = getZone(zoneName)
    if not zone then
        return
    end

    zone.players[src] = nil
end)

RegisterNetEvent('darkroses_npc_zones:pedSpawned', function(zoneName, pedId, modelName, netId, coords, heading)
    local zone = getZone(zoneName)
    if not zone then
        return
    end

    zone.pendingSpawn[pedId] = nil

    local entry = zone.peds[pedId]
    if not entry then
        entry = {
            id = pedId,
            model = modelName
        }
        zone.peds[pedId] = entry
    end

    entry.model = modelName
    entry.netId = netId
    entry.coords = coords or entry.coords
    entry.heading = heading or entry.heading
    entry.lastSeen = os.time()
    entry.dead = false

    if netId then
        zone.netLookup[netId] = pedId
    end

    TriggerClientEvent('darkroses_npc_zones:pedRegistered', -1, zoneName, pedId, netId, modelName, entry.dead or false)
    markCacheDirty()
end)

RegisterNetEvent('darkroses_npc_zones:pedSpawnFailed', function(zoneName, pedId, modelName)
    local zone = getZone(zoneName)
    if not zone then
        return
    end

    zone.pendingSpawn[pedId] = nil

    debugPrint(Config.Messages.spawnFailed or 'Spawn in Zone %s für Modell %s fehlgeschlagen (Ped %s).', zoneName, modelName or 'unbekannt', pedId or 'n/a')
end)

RegisterNetEvent('darkroses_npc_zones:pedDied', function(zoneName, pedId, coords)
    local zone = getZone(zoneName)
    if not zone then
        return
    end

    local entry = zone.peds[pedId]
    if not entry or entry.dead then
        return
    end

    entry.dead = true
    entry.lastSeen = os.time()
    if coords and coords.x then
        entry.coords = coords
    end

    TriggerClientEvent('darkroses_npc_zones:pedDied', -1, zoneName, pedId, entry.model, coords)
    markCacheDirty()
end)

RegisterNetEvent('darkroses_npc_zones:harvestPed', function(zoneName, pedId)
    local src = source
    local zone = getZone(zoneName)
    if not zone then
        return
    end

    local entry = zone.peds[pedId]
    if not entry or not entry.dead then
        TriggerClientEvent('darkroses_npc_zones:harvestResult', src, false, Config.Messages.harvestUnavailable or 'Dieses Tier kann nicht geerntet werden.')
        return
    end

    if entry.harvested then
        TriggerClientEvent('darkroses_npc_zones:harvestResult', src, false, Config.Messages.harvestFinished or 'Dieses Tier wurde bereits ausgeweidet.')
        return
    end

    local animalCfg = getAnimalConfig(entry.model)
    if not animalCfg then
        TriggerClientEvent('darkroses_npc_zones:harvestResult', src, false, Config.Messages.noHarvestData or 'Für dieses Tier ist keine Beute hinterlegt.')
        return
    end

    local playerPed = GetPlayerPed(src)
    if playerPed == 0 then
        TriggerClientEvent('darkroses_npc_zones:harvestResult', src, false, Config.Messages.harvestInvalid or 'Unbekannter Spielerzustand.')
        return
    end

    local currentWeapon = GetSelectedPedWeapon(playerPed)
    local requiredWeapon = getRequiredWeaponHash(animalCfg)
    if not requiredWeapon and Config.DefaultHarvestWeapon then
        requiredWeapon = joaat(Config.DefaultHarvestWeapon)
    end

    if requiredWeapon and requiredWeapon ~= 0 and currentWeapon ~= requiredWeapon then
        TriggerClientEvent('darkroses_npc_zones:harvestResult', src, false, Config.Messages.harvestNoTool or 'Du benötigst ein Messer, um das Tier auszunehmen.')
        return
    end

    entry.harvested = true

    local lootAwarded = giveLootToPlayer(src, animalCfg.loot)

    local netId = entry.netId
    if netId then
        zone.netLookup[netId] = nil
        deleteNetworkEntity(netId)
    end

    zone.peds[pedId] = nil
    zone.pendingSpawn[pedId] = nil

    TriggerClientEvent('darkroses_npc_zones:pedHarvested', -1, zoneName, pedId, netId)
    TriggerClientEvent('darkroses_npc_zones:harvestResult', src, true, Config.Messages.harvestSuccess or 'Du hast das Tier erfolgreich ausgeweidet.', lootAwarded, entry.model)

    markCacheDirty()
    ensureZoneCapacity(zoneName, zone)
end)

RegisterNetEvent('darkroses_npc_zones:pedRemoved', function(zoneName, pedId, coords, wasDead)
    local zone = getZone(zoneName)
    if not zone then
        return
    end

    local entry = zone.peds[pedId]
    if not entry then
        return
    end

    if entry.netId then
        zone.netLookup[entry.netId] = nil
    end

    entry.netId = nil
    entry.lastSeen = os.time()

    if wasDead and coords and coords.x then
        entry.coords = coords
    else
        entry.coords = nil
    end

    entry.dead = wasDead and true or false
    entry.harvested = false

    zone.pendingSpawn[pedId] = nil

    TriggerClientEvent('darkroses_npc_zones:pedRemoved', -1, zoneName, pedId)
    markCacheDirty()
    ensureZoneCapacity(zoneName, zone)
end)

AddEventHandler('playerDropped', function()
    local src = source
    removePlayerFromZones(src)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= RESOURCE_NAME then
        return
    end

    math.randomseed(os.time())
    initZones(loadCache())
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= RESOURCE_NAME then
        return
    end

    saveCache()
    Zones = {}
end)

CreateThread(function()
    math.randomseed(os.time())
    initZones(loadCache())

    while true do
        for zoneName, zone in pairs(Zones) do
            if next(zone.players) ~= nil then
                ensureZoneCapacity(zoneName, zone)
            end
        end

        Wait(Config.ServerTickMs or 10000)
    end
end)

CreateThread(function()
    while true do
        Wait(Config.CacheSaveIntervalMs or 30000)
        saveCache()
    end
end)
