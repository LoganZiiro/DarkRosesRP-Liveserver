-- ===================================
-- ADMIN MENÜ - SERVER
-- ===================================

-- Stelle sicher, dass garageCache existiert
if not garageCache then
    garageCache = {}
end

-- Hilfsfunktion: Konvertiere vector3 zu Table für JSON-Serialisierung
local function vector3ToTable(vec)
    if type(vec) == 'vector3' or (type(vec) == 'table' and vec.x and vec.y and vec.z) then
        return {x = vec.x, y = vec.y, z = vec.z}
    end
    return vec
end

-- Hilfsfunktion: Konvertiere NPC-Config für JSON-Serialisierung
local function serializeNPCConfig(npcConfig)
    if not npcConfig then
        return nil
    end
    
    local serialized = {}
    for k, v in pairs(npcConfig) do
        if type(v) == 'vector3' or (type(v) == 'table' and v.x and v.y and v.z) then
            serialized[k] = vector3ToTable(v)
        else
            serialized[k] = v
        end
    end
    
    return json.encode(serialized)
end

-- Prüfe Admin-Berechtigung
function IsAdmin(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    
    for _, group in ipairs(Config.AdminGroups) do
        if xPlayer.getGroup() == group then
            return true
        end
    end
    return false
end

-- Hole alle Garagen für Admin-Menü
ESX.RegisterServerCallback('darkroses_garage:admin:getGarages', function(source, cb)
    if not IsAdmin(source) then
        cb(false)
        return
    end
    
    local allGarages = {}
    
    -- Config-Garagen
    for name, data in pairs(Config.Garages) do
        table.insert(allGarages, {
            name = name,
            label = data.label,
            coords = data.coords,
            heading = data.heading,
            radius = data.radius,
            parkingTimeout = data.parkingTimeout,
            allowedJobs = data.allowedJobs,
            allowedVehicles = data.allowedVehicles,
            spawnPoints = data.spawnPoints,
            npc = data.npc,
            isCustom = false
        })
    end
    
    -- Custom-Garagen
    for name, data in pairs(garageCache) do
        table.insert(allGarages, {
            name = name,
            label = data.label,
            coords = data.coords,
            heading = data.heading,
            radius = data.radius,
            parkingTimeout = data.parkingTimeout,
            allowedJobs = data.allowedJobs,
            allowedVehicles = data.allowedVehicles,
            spawnPoints = data.spawnPoints,
            npc = data.npc,
            isCustom = true
        })
    end
    
    cb(allGarages)
end)

-- Erstelle neue Garage
RegisterNetEvent('darkroses_garage:admin:createGarage')
AddEventHandler('darkroses_garage:admin:createGarage', function(garageData)
    local _source = source
    if not IsAdmin(_source) then
        return
    end
    
    local xPlayer = ESX.GetPlayerFromId(_source)
    local coords = json.encode({x = garageData.coords.x, y = garageData.coords.y, z = garageData.coords.z})
    local spawnPoints = json.encode(garageData.spawnPoints)
    local allowedJobs = json.encode(garageData.allowedJobs)
    local allowedVehicles = json.encode(garageData.allowedVehicles)
    local npcConfig = serializeNPCConfig(garageData.npc)
    
    MySQL.Async.execute('INSERT INTO darkroses_garages (name, label, coords, heading, radius, parking_timeout, allowed_jobs, allowed_vehicles, spawn_points, npc_config) VALUES (@name, @label, @coords, @heading, @radius, @parkingTimeout, @allowedJobs, @allowedVehicles, @spawnPoints, @npcConfig)', {
        ['@name'] = garageData.name,
        ['@label'] = garageData.label,
        ['@coords'] = coords,
        ['@heading'] = garageData.heading,
        ['@radius'] = garageData.radius,
        ['@parkingTimeout'] = garageData.parkingTimeout,
        ['@allowedJobs'] = allowedJobs,
        ['@allowedVehicles'] = allowedVehicles,
        ['@spawnPoints'] = spawnPoints,
        ['@npcConfig'] = npcConfig
    }, function(affectedRows)
        if affectedRows > 0 then
            LoadCustomGarages()
            TriggerClientEvent('darkroses_garage:client:notify', _source, _('garage_created'), 'success')
            TriggerClientEvent('darkroses_garage:client:refreshGarages', -1)
        end
    end)
end)

-- Update Garage
RegisterNetEvent('darkroses_garage:admin:updateGarage')
AddEventHandler('darkroses_garage:admin:updateGarage', function(garageName, garageData)
    local _source = source
    if not IsAdmin(_source) then
        return
    end
    
    local coords = json.encode({x = garageData.coords.x, y = garageData.coords.y, z = garageData.coords.z})
    local spawnPoints = json.encode(garageData.spawnPoints)
    local allowedJobs = json.encode(garageData.allowedJobs)
    local allowedVehicles = json.encode(garageData.allowedVehicles)
    local npcConfig = serializeNPCConfig(garageData.npc)
    
    MySQL.Async.execute('UPDATE darkroses_garages SET label = @label, coords = @coords, heading = @heading, radius = @radius, parking_timeout = @parkingTimeout, allowed_jobs = @allowedJobs, allowed_vehicles = @allowedVehicles, spawn_points = @spawnPoints, npc_config = @npcConfig WHERE name = @name', {
        ['@name'] = garageName,
        ['@label'] = garageData.label,
        ['@coords'] = coords,
        ['@heading'] = garageData.heading,
        ['@radius'] = garageData.radius,
        ['@parkingTimeout'] = garageData.parkingTimeout,
        ['@allowedJobs'] = allowedJobs,
        ['@allowedVehicles'] = allowedVehicles,
        ['@spawnPoints'] = spawnPoints,
        ['@npcConfig'] = npcConfig
    }, function(affectedRows)
        LoadCustomGarages()
        TriggerClientEvent('darkroses_garage:client:notify', _source, _('garage_updated'), 'success')
        TriggerClientEvent('darkroses_garage:client:refreshGarages', -1)
    end)
end)

-- Lösche Garage
RegisterNetEvent('darkroses_garage:admin:deleteGarage')
AddEventHandler('darkroses_garage:admin:deleteGarage', function(garageName)
    local _source = source
    if not IsAdmin(_source) then
        return
    end
    
    MySQL.Async.execute('DELETE FROM darkroses_garages WHERE name = @name', {
        ['@name'] = garageName
    }, function(affectedRows)
        if affectedRows > 0 then
            garageCache[garageName] = nil
            TriggerClientEvent('darkroses_garage:client:notify', _source, _('garage_deleted'), 'success')
            TriggerClientEvent('darkroses_garage:client:refreshGarages', -1)
        end
    end)
end)

print('[DarkRoses Garage] Admin-Server-Script erfolgreich geladen')

