-- ===================================
-- ADMIN MENÜ - SERVER
-- ===================================

-- Debug-Funktion
local function DebugPrint(...)
    if Config and Config.Debug then
        print(...)
    end
end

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

local function serializeBlipConfig(blipConfig)
    if not blipConfig then
        return nil
    end
    return json.encode(blipConfig)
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
ESX.RegisterServerCallback('homelands_garage:admin:getGarages', function(source, cb)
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
            blip = MergeGarageBlipConfig(blipOverrides[name] or data.blip),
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
            blip = data.blip,
            isCustom = true
        })
    end
    
    cb(allGarages)
end)

-- Erstelle neue Garage
RegisterNetEvent('homelands_garage:admin:createGarage')
AddEventHandler('homelands_garage:admin:createGarage', function(garageData)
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
    local blipConfig = serializeBlipConfig(garageData.blip) or json.encode(MergeGarageBlipConfig(nil))
    
    MySQL.Async.execute('INSERT INTO homelands_garages (name, label, coords, heading, radius, parking_timeout, allowed_jobs, allowed_vehicles, spawn_points, npc_config, blip_config) VALUES (@name, @label, @coords, @heading, @radius, @parkingTimeout, @allowedJobs, @allowedVehicles, @spawnPoints, @npcConfig, @blipConfig)', {
        ['@name'] = garageData.name,
        ['@label'] = garageData.label,
        ['@coords'] = coords,
        ['@heading'] = garageData.heading,
        ['@radius'] = garageData.radius,
        ['@parkingTimeout'] = garageData.parkingTimeout,
        ['@allowedJobs'] = allowedJobs,
        ['@allowedVehicles'] = allowedVehicles,
        ['@spawnPoints'] = spawnPoints,
        ['@npcConfig'] = npcConfig,
        ['@blipConfig'] = blipConfig
    }, function(affectedRows)
        if affectedRows > 0 then
            LoadCustomGarages()
            SendNotification(_source, _('garage_created'), 'success')
            TriggerClientEvent('homelands_garage:client:refreshGarages', -1)
        end
    end)
end)

-- Update Garage
RegisterNetEvent('homelands_garage:admin:updateGarage')
AddEventHandler('homelands_garage:admin:updateGarage', function(garageName, garageData)
    local _source = source
    if not IsAdmin(_source) then
        return
    end
    
    local coords = json.encode({x = garageData.coords.x, y = garageData.coords.y, z = garageData.coords.z})
    local spawnPoints = json.encode(garageData.spawnPoints)
    local allowedJobs = json.encode(garageData.allowedJobs)
    local allowedVehicles = json.encode(garageData.allowedVehicles)
    local npcConfig = serializeNPCConfig(garageData.npc)
    local blipConfig = serializeBlipConfig(garageData.blip) or json.encode(MergeGarageBlipConfig(nil))
    
    MySQL.Async.execute('UPDATE homelands_garages SET label = @label, coords = @coords, heading = @heading, radius = @radius, parking_timeout = @parkingTimeout, allowed_jobs = @allowedJobs, allowed_vehicles = @allowedVehicles, spawn_points = @spawnPoints, npc_config = @npcConfig, blip_config = @blipConfig WHERE name = @name', {
        ['@name'] = garageName,
        ['@label'] = garageData.label,
        ['@coords'] = coords,
        ['@heading'] = garageData.heading,
        ['@radius'] = garageData.radius,
        ['@parkingTimeout'] = garageData.parkingTimeout,
        ['@allowedJobs'] = allowedJobs,
        ['@allowedVehicles'] = allowedVehicles,
        ['@spawnPoints'] = spawnPoints,
        ['@npcConfig'] = npcConfig,
        ['@blipConfig'] = blipConfig
    }, function(affectedRows)
        LoadCustomGarages()
        SendNotification(_source, _('garage_updated'), 'success')
        TriggerClientEvent('homelands_garage:client:refreshGarages', -1)
    end)
end)

-- Lösche Garage
RegisterNetEvent('homelands_garage:admin:deleteGarage')
AddEventHandler('homelands_garage:admin:deleteGarage', function(garageName)
    local _source = source
    if not IsAdmin(_source) then
        return
    end
    
    MySQL.Async.execute('DELETE FROM homelands_garages WHERE name = @name', {
        ['@name'] = garageName
    }, function(affectedRows)
        if affectedRows > 0 then
            garageCache[garageName] = nil
            MySQL.Async.execute('DELETE FROM homelands_garage_blip_overrides WHERE garage_name = @name', {
                ['@name'] = garageName
            })
            SendNotification(_source, _('garage_deleted'), 'success')
            TriggerClientEvent('homelands_garage:client:refreshGarages', -1)
        end
    end)
end)

-- Blip nur speichern (Admin-Menü) – Custom: Spalte blip_config, Config-Garagen: Override-Tabelle
RegisterNetEvent('homelands_garage:admin:setGarageBlip')
AddEventHandler('homelands_garage:admin:setGarageBlip', function(garageName, blipData)
    local _source = source
    if not IsAdmin(_source) or type(blipData) ~= 'table' then
        return
    end
    
    local jsonStr = json.encode(blipData)
    
    if garageCache[garageName] then
        MySQL.Async.execute('UPDATE homelands_garages SET blip_config = @blip WHERE name = @name', {
            ['@blip'] = jsonStr,
            ['@name'] = garageName
        }, function()
            garageCache[garageName].blip = MergeGarageBlipConfig(blipData)
            SendNotification(_source, _('garage_updated'), 'success')
            TriggerClientEvent('homelands_garage:client:refreshGarages', -1)
        end)
    elseif Config.Garages[garageName] then
        MySQL.Async.execute('INSERT INTO homelands_garage_blip_overrides (garage_name, blip_config) VALUES (@name, @blip) ON DUPLICATE KEY UPDATE blip_config = @blip', {
            ['@name'] = garageName,
            ['@blip'] = jsonStr
        }, function()
            blipOverrides[garageName] = blipData
            SendNotification(_source, _('garage_updated'), 'success')
            TriggerClientEvent('homelands_garage:client:refreshGarages', -1)
        end)
    end
end)

DebugPrint('[Homelands Garage] Admin-Server-Script erfolgreich geladen')

