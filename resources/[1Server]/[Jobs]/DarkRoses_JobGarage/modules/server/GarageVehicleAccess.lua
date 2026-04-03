--- Zentrale Prüfungen: Garage-Job, Kennzeichen, Schlüssel + ESX owned_vehicles.
--- Schlüsselsystem: if / elseif pro Resource, ESX owned_vehicles immer als Fallback.
---
--- Eigenes Schlüsselsystem eintragen: neues elseif-Block kopieren und anpassen.

local function normalizePlate(plate)
    if not plate or type(plate) ~= 'string' then return '' end
    return string.gsub(plate, '%s+', '')
end

function PlatesMatch(a, b)
    return normalizePlate(a) == normalizePlate(b) and normalizePlate(a) ~= ''
end

function GetGarageDefinition(garageName)
    if not garageName then return nil end
    local cached = rawget(_G, 'garageCache')
    if cached and cached[garageName] then return cached[garageName] end
    if Config and Config.Garages and Config.Garages[garageName] then
        return Config.Garages[garageName]
    end
    return nil
end

--- Job-Zugriff auf die Garage (allowedJobs leer = alle).
function PlayerHasGarageJobAccess(playerId, garageName)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer or not xPlayer.job then return false end
    local garageData = GetGarageDefinition(garageName)
    if not garageData then return false end
    local jobs = garageData.allowedJobs
    if not jobs or #jobs == 0 then return true end
    for i = 1, #jobs do
        if xPlayer.job.name == jobs[i] then return true end
    end
    return false
end

local function vehicleDisplayNameLower(modelHash)
    if not modelHash then return '' end
    local label = GetDisplayNameFromVehicleModel(modelHash)
    if not label or label == 'CARNOTFOUND' then return '' end
    return string.lower(label)
end

function VehicleModelAllowedInGarage(garageData, modelHash)
    if not garageData then return false end
    local allowed = garageData.allowedVehicles
    if not allowed or #allowed == 0 then return true end
    local display = vehicleDisplayNameLower(modelHash)
    if display == '' then return false end
    for i = 1, #allowed do
        if display == string.lower(allowed[i]) then return true end
    end
    return false
end

--- ESX owned_vehicles: immer als Fallback, unabhängig vom Schlüsselsystem.
local function esxOwnedVehiclesIsOwner(identifier, plate)
    if not identifier or normalizePlate(plate) == '' then return false end
    local compact = normalizePlate(plate)
    local sql = 'SELECT 1 FROM `owned_vehicles` WHERE `owner` = ? AND (`plate` = ? OR REPLACE(`plate`, \' \', \'\') = ?) LIMIT 1'
    local ok, row = pcall(function()
        if MySQL and MySQL.scalar and MySQL.scalar.await then
            return MySQL.scalar.await(sql, { identifier, plate, compact })
        end
        if MySQL and MySQL.Sync and MySQL.Sync.fetchScalar then
            return MySQL.Sync.fetchScalar(sql, { identifier, plate, compact })
        end
        return nil
    end)
    return ok and row ~= nil and row ~= false and row ~= 0
end

--- Darf der Spieler dieses Fahrzeug ein- bzw. ausparken?
--- Kette: Schlüsselsystem (erste gestartete Resource) → ESX owned_vehicles (Fallback).
---
--- Eigenes System eintragen: neues elseif kopieren und Export-Aufrufe anpassen.
function PlayerCanParkOrUnparkVehicle(playerId, plate, vehicleModel)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return false end
    if normalizePlate(plate) == '' then return false end

    local compact = normalizePlate(plate)

    if GetResourceState('VehicleKeyChain') == 'started' then
        -- Besitzer ODER Schlüsselinhaber darf ein-/ausparken.
        -- hasKey(source, plate) → true wenn Spieler Schlüssel besitzt (inkl. Besitzer-Schlüssel)
        -- isVehicleOwner(source, plate) → true wenn Spieler der eingetragene Besitzer ist
        local ok, res = pcall(function()
            local vkc = exports['VehicleKeyChain']
            if vkc:hasKey(xPlayer.source, plate) then return true end
            if compact ~= plate and vkc:hasKey(xPlayer.source, compact) then return true end
            if vkc:isVehicleOwner(xPlayer.source, plate) then return true end
            if compact ~= plate and vkc:isVehicleOwner(xPlayer.source, compact) then return true end
            return false
        end)
        if ok and res then return true end

    elseif GetResourceState('Renewed-Vehiclekeys') == 'started' then
        local ok, res = pcall(function()
            local ex = exports['Renewed-Vehiclekeys']
            for _, method in ipairs({ 'hasKey', 'HasKey', 'HasKeys', 'GetServerKey' }) do
                local fn = ex[method]
                if type(fn) == 'function' then
                    local cOk, cRes = pcall(function() return fn(xPlayer.source, plate) end)
                    if cOk and (cRes == true or (type(cRes) == 'table' and next(cRes) ~= nil)) then return true end
                    cOk, cRes = pcall(function() return fn(plate, xPlayer.source) end)
                    if cOk and (cRes == true or (type(cRes) == 'table' and next(cRes) ~= nil)) then return true end
                end
            end
            return false
        end)
        if ok and res then return true end

    -- elseif GetResourceState('DeinSchlüsselSystem') == 'started' then
    --     local ok, res = pcall(function()
    --         return exports['DeinSchlüsselSystem']:hasKey(xPlayer.source, plate)
    --     end)
    --     if ok and res then return true end

    end

    -- ESX owned_vehicles: immer als Fallback, auch wenn ein Schlüsselsystem aktiv ist.
    return esxOwnedVehiclesIsOwner(xPlayer.identifier, plate)
end
