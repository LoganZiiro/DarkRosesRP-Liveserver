local ESX = nil
local ParkMeters = {}
local launched = false
local vehicleOwnershipCache = {}
local cacheTimeout = 5 * 60 -- 5 Minuten Cache-Gültigkeit (in Sekunden)

ESX = exports["es_extended"]:getSharedObject()

-- Einheitliche Funktion zum Laden der Parkuhr-Daten
local function LoadParkMeterData()
    if launched then return end
    
    launched = true
    local result = MySQL.Sync.fetchAll('SELECT * FROM user_parkmeter')
    
    if result then
        for i=1, #result, 1 do
            table.insert(ParkMeters, {
                identifier = result[i].identifier,
                coords     = json.decode(result[i].coords),
                vehcoords  = json.decode(result[i].vehcoords),
                vehicle    = json.decode(result[i].vehicle),
                heading    = result[i].heading,
                printed    = false
            })
        end
    end
end

-- Laden nach Ressourcenstart
Citizen.CreateThread(function()
    Citizen.Wait(2000)
    LoadParkMeterData()
end)

RegisterServerEvent('DarkRoses_ParkMeter:pay')
AddEventHandler('DarkRoses_ParkMeter:pay', function(price)
    local xPlayer = ESX.GetPlayerFromId(source)
    local amount = ESX.Math.Round(price)
    if price > 0 then
        xPlayer.removeMoney(amount)
    end
end)

ESX.RegisterServerCallback('DarkRoses_ParkMeter:getParkmeters', function(source, cb)
    cb(ParkMeters)
end)

RegisterServerEvent('DarkRoses_ParkMeter:modifystate')
AddEventHandler('DarkRoses_ParkMeter:modifystate', function(plate, state)
    MySQL.Sync.execute("UPDATE owned_vehicles SET state =@state WHERE plate=@plate",{['@state'] = state , ['@plate'] = plate})
end)

RegisterServerEvent('DarkRoses_ParkMeter:DelVehicle')
AddEventHandler('DarkRoses_ParkMeter:DelVehicle', function(plate)
    for i = 1, #ParkMeters, 1 do
        if ParkMeters[i] ~= nil and ParkMeters[i].vehicle ~= nil then
            if ParkMeters[i].vehicle.plate == plate then
                table.remove(ParkMeters, i)
                break
            end
        end
    end
    TriggerClientEvent("DarkRoses_ParkMeter:DelVehicleClient", -1, plate)
    MySQL.Sync.execute("DELETE FROM `user_parkmeter` WHERE plate=@plate",{['@plate'] = plate})
end)

ESX.RegisterServerCallback('DarkRoses_ParkMeter:StockVehicle', function(source, cb, vehicleProps)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local plate = trim(vehicleProps.plate):upper()  -- Leerzeichen trimmen und in Großbuchstaben umwandeln
    
    -- Cache-Check für bessere Performance
    local vehicles = getPlayerVehicles(xPlayer.identifier)
    local isFound = false
    
    for _, v in pairs(vehicles) do
        local dbPlate = trim(v.plate):upper()
        
        if plate == dbPlate then
            -- Nur bei Übereinstimmung das Fahrzeug aktualisieren
            local vehprop = json.encode(vehicleProps)
            MySQL.Sync.execute("UPDATE owned_vehicles SET vehicle=@vehprop WHERE plate=@plate", {
                ['@vehprop'] = vehprop,
                ['@plate'] = dbPlate
            })
            
            isFound = true
            break
        end
    end
    
    cb(isFound)
end)

-- Optimierte Funktion zum Abrufen der Fahrzeuge eines Spielers mit Caching
function getPlayerVehicles(identifier)
    -- Prüfen, ob wir einen gültigen Cache-Eintrag haben
    if vehicleOwnershipCache[identifier] and 
       (os.time() - vehicleOwnershipCache[identifier].timestamp) < cacheTimeout then
        return vehicleOwnershipCache[identifier].vehicles
    end
    
    -- Andernfalls Datenbankabfrage durchführen
    local vehicles = {}
    local result = MySQL.Sync.fetchAll("SELECT plate FROM owned_vehicles WHERE owner=@identifier", {['@identifier'] = identifier})
    
    for _, row in ipairs(result) do
        table.insert(vehicles, {
            plate = row.plate,
        })
    end
    
    -- Cache aktualisieren
    vehicleOwnershipCache[identifier] = {
        vehicles = vehicles,
        timestamp = os.time()
    }
    
    return vehicles
end

-- Funktion zum Trimmen von Leerzeichen am Anfang und Ende des Strings
function trim(s)
    return (s:gsub("^%s*(.-)%s*$", "%1"))
end

ESX.RegisterServerCallback('DarkRoses_ParkMeter:GiveMyID', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    cb(xPlayer.identifier)
end)

RegisterServerEvent('DarkRoses_ParkMeter:SaveVehicle')
AddEventHandler('DarkRoses_ParkMeter:SaveVehicle', function(Coords, VehCoords, vehicleProps, heading)
    local coords = {}
    coords.x, coords.y, coords.z = table.unpack(Coords)
    local vehcoords = {}
    vehcoords.x, vehcoords.y, vehcoords.z = table.unpack(VehCoords)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local identifier = xPlayer.identifier
    
    MySQL.Async.execute('INSERT INTO user_parkmeter (identifier, coords, plate, vehcoords, vehicle, heading) VALUES (@identifier, @coords, @plate, @vehcoords, @vehicle, @heading)',
    {
        ['@identifier']  = identifier,
        ['@coords']      = json.encode(coords),
        ['@plate']       = vehicleProps.plate,
        ['@vehcoords']   = json.encode(vehcoords),
        ['@vehicle']     = json.encode(vehicleProps),
        ['@heading']     = heading
    },
    function (rowsChanged)
        TriggerClientEvent('DarkRoses_Notify:Notify', _source, 'Parksystem', 'Du hast das Fahrzeug mit dem Kennzeichen: ' ..vehicleProps.plate .. ' eingeparkt', 'success', 8000, 'fa-solid fa-car')
    end)
    
    local newParkMeter = {
        identifier = identifier,
        coords     = coords,
        vehcoords  = vehcoords,
        vehicle    = vehicleProps,
        heading    = heading,
        printed    = false
    }
    
    table.insert(ParkMeters, newParkMeter)
    
    TriggerClientEvent('DarkRoses_ParkMeter:getNewParkmeter', -1, newParkMeter)
end)

RegisterServerEvent('DarkRoses_ParkMeter:deleteVehForAll')
AddEventHandler('DarkRoses_ParkMeter:deleteVehForAll', function(netID)
    TriggerClientEvent('DarkRoses_ParkMeter:deleteVehForAll', -1, netID)
end)

ESX.RegisterServerCallback('DarkRoses_Parkmeter:getMoney', function(src, cb)
    local xPlayer = ESX.GetPlayerFromId(src)
    cb(xPlayer.getMoney())
end)