ESX = exports["es_extended"]:getSharedObject()

local bicycle = nil
local status = false
local attachedBikes = {}
local anim = {}
anim.animDict = 'amb@prop_human_seat_chair_mp@male@generic@base';
anim.animName = 'base';
anim.speed = 2;
anim.flag = 1;

function LoadAnimation(dict)
	RequestAnimDict(dict)
	while not HasAnimDictLoaded(dict) do
		Citizen.Wait(1)
	end
end

local firstSpawn = true
AddEventHandler('playerSpawned', function()
    if not firstSpawn then
        TriggerServerEvent("DarkRoses_2PersonnenFahrrad:server:RequestData")
        firstSpawn = true
    end
end)

-- Funktion zum Absteigen vom Fahrrad
local function DetachFromBike()
    if not status then return end
    
    DetachEntity(PlayerPedId(), false, true)
    local coords = GetEntityCoords(PlayerPedId())
    SetEntityCoords(PlayerPedId(), coords.x+1.0, coords.y+1.0, coords.z-1.0)
    ClearPedTasks(PlayerPedId())
    if bicycle then
        TriggerServerEvent("DarkRoses_2PersonnenFahrrad:server:SetBikeData", NetworkGetNetworkIdFromEntity(bicycle), false)
    end
    status = false
    bicycle = nil
    
    -- KeyBind entfernen
    lib.removeKeybind('fahrrad_absteigen')
end

-- Funktion zum Aufsteigen auf das Fahrrad
local function AttachToBike(vehicle)
    if GetVehiclePedIsIn(PlayerPedId(), false) ~= 0 then
        return
    end
    if GetVehiclePedIsTryingToEnter(PlayerPedId()) ~= 0 then
        return
    end

    bicycle = nil
    
    local vehClass = GetVehicleClass(vehicle)
    if vehClass ~= 13 then 
        return  
    end

    if attachedBikes[NetworkGetNetworkIdFromEntity(vehicle)] then
        exports['DarkRoses_Notify']:Notify('Fahrrad', 'Auf diesem Fahrrad sitzt bereits jemand!', 'error', 3000, 'fa-solid fa-bicycle', 'error.ogg')
        return
    end 
    
    if GetEntityModel(vehicle) == GetHashKey("cruiser") then
        bicycle = vehicle
       AttachEntityToEntity(PlayerPedId(), bicycle,   0, 0, -0.7, 0.2, -10, 0, 0, true, false, false, false, 0, true)
    end 
    if GetEntityModel(vehicle) == GetHashKey("cruiser2") then
        bicycle = vehicle
       AttachEntityToEntity(PlayerPedId(), bicycle,   0, 0, -0.7, 0.2, -10, 0, 0, true, false, false, false, 0, true)
    end 
    if GetEntityModel(vehicle) == GetHashKey("bmx") then
        bicycle = vehicle
       AttachEntityToEntity(PlayerPedId(), bicycle,   0, 0, 0.2, 0.6, 0, 0, 0, true, false, false, false, 0, true) 
    end 
    if GetEntityModel(vehicle) == GetHashKey("lowriderb") then
        bicycle = vehicle
       AttachEntityToEntity(PlayerPedId(), bicycle,   0, 0, 0.2, 0.6, 0, 0, 0, true, false, false, false, 0, true) 
    end 
    if GetEntityModel(vehicle) == GetHashKey("scorcher") then
        bicycle = vehicle
        AttachEntityToEntity(PlayerPedId(), bicycle,  0, 0, 0.35, 0.45, 0, 0, 0, true, false, false, false, 0, true)
    end
    if bicycle ~= nil then
        LoadAnimation(anim.animDict)
        TaskPlayAnim(PlayerPedId(), anim.animDict, anim.animName, 3.0, 3.0, -1, 1, 0, false, false, false)
        status = true
        TriggerServerEvent("DarkRoses_2PersonnenFahrrad:server:SetBikeData", NetworkGetNetworkIdFromEntity(vehicle), true)
        
        -- Info-Notify anzeigen
        exports['DarkRoses_Notify']:Notify('Fahrrad', 'Drücke G um vom Fahrrad zu steigen', 'primary', 4000, 'fa-solid fa-bicycle', 'chime.ogg')
        
        -- KeyBind registrieren für G-Taste
        lib.registerKeybind({
            name = 'fahrrad_absteigen',
            description = 'Vom Fahrrad steigen',
            defaultKey = 'G',
            onPressed = function()
                DetachFromBike()
            end
        })
    end
end

-- ox_target für Fahrräder
Citizen.CreateThread(function()
    exports.ox_target:addGlobalVehicle({
        {
            name = 'fahrrad_aufsteigen',
            icon = 'fa-solid fa-bicycle',
            label = 'Hinten aufsteigen',
            distance = 2.5,
            canInteract = function(entity, distance, coords, name)
                local vehClass = GetVehicleClass(entity)
                if vehClass ~= 13 then
                    return false
                end
                
                if status then
                    return false
                end
                
                local model = GetEntityModel(entity)
                if model == GetHashKey("cruiser") or model == GetHashKey("cruiser2") or model == GetHashKey("bmx") or 
                   model == GetHashKey("lowriderb") or model == GetHashKey("scorcher") then
                    return true
                end
                return false
            end,
            onSelect = function(data)
                AttachToBike(data.entity)
            end
        }
    })
end)


RegisterNetEvent("DarkRoses_2PersonnenFahrrad:client:SyncData")
AddEventHandler("DarkRoses_2PersonnenFahrrad:client:SyncData", function(data)
    attachedBikes = data
end)

-- Cleanup Thread (läuft selten, nur für Sicherheit)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(2000)
        if status and bicycle ~= nil then
            if not DoesEntityExist(bicycle) then
                DetachFromBike()
            end
        end
    end
end)

function GetNearestVehicle()
    local vehicles = GetGamePool("CVehicle")
    local closestDist = -1
    local closestEntity = nil
    local Player = PlayerPedId()
    for _,vehicle in pairs(vehicles) do
        local dist = #(GetEntityCoords(Player) - GetEntityCoords(vehicle))
        if closestDist == -1 or dist < closestDist then
            closestEntity = vehicle
            closestDist = dist
        end
    end
    return closestEntity, closestDist
end




