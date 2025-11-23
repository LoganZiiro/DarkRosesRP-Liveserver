-- ESX	= nil

-- Citizen.CreateThread(function()
--     while ESX == nil do
--         TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
--         Citizen.Wait(0)
-- 	end
-- end)

ESX = exports["es_extended"]:getSharedObject()

_menuPool = NativeUI.CreatePool()

local PlayerData = {}

local isPedLoaded = false
local npcs = {}
local targetParkZones = {}
local targetEntities = {} 

local ImpoundMenu
local parkMenu

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	PlayerData = xPlayer
	PlayerData.job = xPlayer.job
	PlayerLoaded = true
end)


RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
  PlayerData.job = job
end)

-- NPC Spawning Thread
Citizen.CreateThread(function()
    for k, v in pairs(Config.Impounder) do
        local blip = AddBlipForCoord(v.loc.x, v.loc.y, v.loc.z)
        SetBlipSprite (blip, v.blipSprite)
        SetBlipScale  (blip, 0.7)
        SetBlipDisplay(blip, 4)
        SetBlipColour (blip, v.blipColor)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(v.name)
        EndTextCommandSetBlipName(blip)
    end
    
    while true do
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed, true)
        local isNearImpounder = false
        local nearestDistance = math.huge

        -- Finde die nächste Distanz zu einem Impounder
        for k, v in pairs(Config.Impounder) do
            local distance = Vdist(playerCoords, v.loc.x, v.loc.y, v.loc.z)
            if distance < nearestDistance then
                nearestDistance = distance
            end
            if distance < 25.0 then
                isNearImpounder = true
                if npcs[k] == nil then
                    local ped = v.pedModel
					RequestModel(GetHashKey(ped))
					while not HasModelLoaded(GetHashKey(ped)) do
						Wait(1)
					end
					local npc = CreatePed(4, GetHashKey(ped), v.loc.x, v.loc.y, v.loc.z - 1.0, v.loc.rot, false, true)
					FreezeEntityPosition(npc, true)	
					SetEntityHeading(npc, v.loc.rot)
					SetEntityInvincible(npc, true)
					SetBlockingOfNonTemporaryEvents(npc, true)
					npcs[k] = npc
					
					-- OX_Target für NPC Entity hinzufügen
					Wait(100) -- Warte kurz, damit der NPC vollständig geladen ist
					exports.ox_target:addLocalEntity(npc, {
						{
							name = 'impound_npc_' .. k,
							label = Translation[Config.Locale]['target_open_impound'],
							icon = 'fas fa-car',
							onSelect = function()
								openImpoundMenu(v)
							end
						}
					})
					targetEntities[k] = npc -- Speichere NPC Entity statt Target-ID
				end
            else
                -- NPC entfernen wenn Spieler zu weit weg ist
                if npcs[k] ~= nil then
                    if DoesEntityExist(npcs[k]) then
                        exports.ox_target:removeLocalEntity(npcs[k])
                    end
                    DeleteEntity(npcs[k])
                    npcs[k] = nil
                    targetEntities[k] = nil
                end
            end
        end

        -- Dynamische Wartezeit: Je weiter weg, desto länger die Wartezeit
        if isNearImpounder then
            Citizen.Wait(300) -- In der Nähe: Normale Wartezeit
        elseif nearestDistance < 100.0 then
            Citizen.Wait(1000) -- Mittelweit: 1 Sekunde
        else
            Citizen.Wait(5000) -- Sehr weit weg: 5 Sekunden
        end
    end
end)

-- OX_Target Zones Setup
Citizen.CreateThread(function()
    Wait(1000) -- Warte kurz, bis alles geladen ist
    
    for k, impounder in pairs(Config.Impounder) do
        -- Zone für Park-Bereich (Fahrzeug beschlagnahmen - nur für bestimmte Jobs)
        local parkZoneId = exports.ox_target:addSphereZone({
            coords = vector3(impounder.park.x, impounder.park.y, impounder.park.z),
            radius = 3.0,
            debug = false,
            options = {
                {
                    name = 'impound_vehicle_area_' .. k,
                    label = Translation[Config.Locale]['target_impound_vehicle'],
                    icon = 'fas fa-truck-pickup',
                    canInteract = function()
                        if PlayerData == nil or PlayerData.job == nil then
                            return false
                        end
                        return PlayerData.job.name == Config.Jobname or PlayerData.job.name == Config.Jobname2 or PlayerData.job.name == Config.Jobname3
                    end,
                    onSelect = function()
                        openImpoundMenu(impounder)
                    end
                }
            }
        })
        targetParkZones[k] = parkZoneId
    end
end)



-- Menu Processing Thread (läuft nur wenn ein Menu offen ist)
Citizen.CreateThread(function()
    while true do
        if _menuPool:IsAnyMenuOpen() then 
            _menuPool:ProcessMenus()
            Citizen.Wait(0)
        else
            Citizen.Wait(500) -- Kein Menu: Längere Wartezeit für bessere Performance
        end
    end
end)

function openImpoundMenu(impounder)
    local currentImpounder = impounder
    
    -- Falls kein Impounder übergeben wurde, suche basierend auf Spielerposition
    if currentImpounder == nil then
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed, true)
        local minDistance = math.huge
        
        for k, v in pairs(Config.Impounder) do
            local distance = Vdist(playerCoords, v.loc.x, v.loc.y, v.loc.z)
            if distance < minDistance and distance < 10.0 then
                minDistance = distance
                currentImpounder = v
            end
            -- Prüfe auch Park-Position für Job-Bereiche
            local parkDistance = Vdist(playerCoords, v.park.x, v.park.y, v.park.z)
            if parkDistance < minDistance and parkDistance < 10.0 then
                minDistance = parkDistance
                currentImpounder = v
            end
        end
        
        if currentImpounder == nil then
            ShowNotification('~r~Kein Abschlepphof in der Nähe gefunden!')
            return
        end
    end
    
    if ImpoundMenu ~= nil and ImpoundMenu:Visible() then
        ImpoundMenu:Visible(false)
    end

    ImpoundMenu = NativeUI.CreateMenu(Translation[Config.Locale]['impound'], nil)
    _menuPool:Add(ImpoundMenu)

    local myImpoundedVehicles_sub = _menuPool:AddSubMenu(ImpoundMenu, Translation[Config.Locale]['my_impounded_vehicles'], '~b~')
    ESX.TriggerServerCallback('myImpound:retrieveOwnedImpoundedVehicles', function(impoundVehicles)
        if impoundVehicles ~= nil and #impoundVehicles > 0 then
            for k, v in pairs(impoundVehicles) do
                local vehicleSubmenu = _menuPool:AddSubMenu(myImpoundedVehicles_sub, GetLabelText(GetDisplayNameFromVehicleModel(tonumber(v.vehicleModel))), Translation[Config.Locale]['desc_impound_by'] .. v.officerCharname)
                myImpoundedVehicles_sub.Items[k]:RightLabel(v.vehiclePlate)

                local vehicleModel = NativeUI.CreateItem(Translation[Config.Locale]['vehicle_model'], '~b~')
                vehicleModel:RightLabel('~s~' .. GetLabelText(GetDisplayNameFromVehicleModel(tonumber(v.vehicleModel))))
                vehicleSubmenu:AddItem(vehicleModel)

                local vehiclePlate = NativeUI.CreateItem(Translation[Config.Locale]['plate'], '~b~')
                vehiclePlate:RightLabel('~s~' .. v.vehiclePlate)
                vehicleSubmenu:AddItem(vehiclePlate)

                local impoundedAt = NativeUI.CreateItem(Translation[Config.Locale]['impound_at'], '~b~')
                if v.timeStamp ~= nil then
                    impoundedAt:RightLabel('~o~' .. v.timeStamp)
                else
                    impoundedAt:RightLabel('~r~-')
                end
                vehicleSubmenu:AddItem(impoundedAt)

                local spacerItem = NativeUI.CreateItem('~b~', '~b~')
                vehicleSubmenu:AddItem(spacerItem)

                local impoundBy = NativeUI.CreateItem(Translation[Config.Locale]['impound_by'], '~b~')
                impoundBy:RightLabel('~b~' .. v.officerCharname)
                vehicleSubmenu:AddItem(impoundBy)

                local cautionAllowed = NativeUI.CreateItem(Translation[Config.Locale]['caution_allowed'], '~b~')
                vehicleSubmenu:AddItem(cautionAllowed)

                if v.cautionAllowed == 1 then
                    cautionAllowed:RightLabel(Translation[Config.Locale]['yes'])

                    local cautionAmount = NativeUI.CreateItem(Translation[Config.Locale]['caution'], '~b~')
                    cautionAmount:RightLabel('~r~' .. v.caution .. '$')
                    vehicleSubmenu:AddItem(cautionAmount)

                    local spacerItem2 = NativeUI.CreateItem('~b~', '~b~')
                    vehicleSubmenu:AddItem(spacerItem2)

                    local releaseVehicle = NativeUI.CreateItem(Translation[Config.Locale]['pay_caution'], '~b~')
                    releaseVehicle:RightLabel('~b~→→→')
                    vehicleSubmenu:AddItem(releaseVehicle)

                    releaseVehicle.Activated = function(sender, index)
                        -- pay the bill
                        ESX.TriggerServerCallback('myImpound:checkCanPayCaution', function(hasEnoughMoney)
                            if hasEnoughMoney then
                                _menuPool:CloseAllMenus()
                                TriggerServerEvent('myImpound:releaseVehicle', v.owner, v.vehiclePlate, v.vehicleProps, v.vehicleType, v.vehicleJob)
                                SpawnVehicle(v.vehicleModel, currentImpounder.spawn, currentImpounder.spawn.rot, v.vehicleProps)
                                showPictureNotification('CHAR_PROPERTY_TOWING_IMPOUND', Translation[Config.Locale]['caution_paid'] .. v.vehiclePlate .. Translation[Config.Locale]['caution_paid2'] .. v.caution .. Translation[Config.Locale]['caution_paid3'], Translation[Config.Locale]['impound'], '')
                            else
                                ShowNotification(Translation[Config.Locale]['not_enough_money'])
                            end
                        end, v.caution)
                    end

                else
                    cautionAllowed:RightLabel(Translation[Config.Locale]['no'])
                end


                _menuPool:MouseEdgeEnabled(false)
            end
        end
    end, currentImpounder.name)

    if Config.allowSpawnAllVehiclesNotInGarage then
        local notInGarage_sub = _menuPool:AddSubMenu(ImpoundMenu, Translation[Config.Locale]['not_in_garage'], '~b~')

        ESX.TriggerServerCallback('myImpound:fetchVehiclesFromPlayer', function(playerVehicles)
		
			local awaitingResult = true
			ESX.TriggerServerCallback('myImpound:getJobname', function(jobname)
				local jobSociety = 'society_' ..  jobname
				ESX.TriggerServerCallback('myImpound:fetchVehiclesFromSociety', function(socVehicles)
					
					if socVehicles ~= nil and #socVehicles > 0 then
						for k4, sv in pairs(socVehicles) do
							table.insert(playerVehicles, sv)
						end
					end
					awaitingResult = false
		
				end, jobSociety)
			end)
					
				

			while awaitingResult do
				Citizen.Wait(50)
			end
		
            for k, v in pairs(playerVehicles) do

                if v[Config.garageColumn] == nil or v[Config.garageColumn] == 0 then

                    local vehModel = v.vehicle.model
                    local vehClass = GetVehicleClassFromName(vehModel)
                    local vehLabel = getVehicleLabelFromModel(vehModel)
        
                    print(vehLabel .. ' : ' .. v.plate .. ' .. ' .. v.vehicle.plate)
                    local isVehicleClassAllowed = false
                    if Config.restrictedVehicleClassesImpound ~= nil and Config.restrictedVehicleClassesImpound[currentImpounder.name] ~= nil then
                        local allowedVehicleClasses = Config.restrictedVehicleClassesImpound[currentImpounder.name]
                        for j, class in pairs(allowedVehicleClasses) do
                            if class == vehClass then
                                isVehicleClassAllowed = false
                                break
                            elseif j == #allowedVehicleClasses then
                                isVehicleClassAllowed = true
                            end
                        end
                    else
                        isVehicleClassAllowed = true
                    end

                    if isVehicleClassAllowed then
                        local isOnMap = false
                        if GetResourceState("AdvancedParking") == "started" and Config.hideAdvancedParkingVehicles then
                            local currentVehiclePosition = exports["AdvancedParking"]:GetVehiclePosition(v.plate)
                            if currentVehiclePosition ~= nil then
                                isOnMap = true
                            else
                                isOnMap = false
                            end
                        else
                            isOnMap = false
                        end

                        local isInTimeOut = nil
                        ESX.TriggerServerCallback('myImpound:checkVehicleCooldown', function(minutesLeft)
                            if minutesLeft ~= nil then
                                isInTimeOut = true
                            else
                                isInTimeOut = false
                            end
                        end, v.plate)
                        while isInTimeOut == nil do
                            Citizen.Wait(10)
                        end

                        if not isOnMap and not isInTimeOut then

                            local vehicle_sub = _menuPool:AddSubMenu(notInGarage_sub, vehLabel .. ' ~c~(~s~' .. v.plate .. '~c~)', vehDescrip)
                            
                            if Config.useCarMileage then
                                local mileageItem = NativeUI.CreateItem(Translation[Config.Locale]['mileage'], '~b~')
                                vehicle_sub:AddItem(mileageItem)
                                ESX.TriggerServerCallback('DarkRosesMileage:getMileage', function(mileageResult)
        
                                    local mileageNumber = 0
                                    if mileageResult ~= nil and mileageResult ~= 0 then
        
                                        if Config.MileageUnit == 'mph' then
                                            mileageNumber = math.round(mileageResult, 2)
                                        else
                                            mileageNumber = math.round(mileageResult, 2)
                                        end
        
                                    else
                                        mileageNumber = 0
                                    end
        
                                    local milageString
                                    if Translation[Config.Locale][Config.MileageUnit] ~= nil then
                                        milageString = mileageNumber .. ' ' .. Translation[Config.Locale][Config.MileageUnit]
                                    else
                                        mileageItem:RightLabel('~r~Wrong Unit!')
                                    end
        
                                    mileageItem:RightLabel('~p~' .. milageString)
                                    
                                end, v.plate)
                            end
                        
        
                            local bodyHealthItem = NativeUI.CreateItem(Translation[Config.Locale]['body_health'], '~b~')
                            vehicle_sub:AddItem(bodyHealthItem)
                            if v.vehicle.bodyHealth ~= nil then
                                local color = '~g~'
                                local value = v.vehicle.bodyHealth / 10
                                if value >= 80 then
                                    color = '~g~'
                                elseif value < 80 and value >= 60 then
                                    color = '~y~'
                                elseif value < 60 and value >= 30 then
                                    color = '~o~'
                                elseif value < 30 and value >= 0 then
                                    color = '~r~'
                                end
                                bodyHealthItem:RightLabel(color .. value .. '%')
                            else
                                bodyHealthItem:RightLabel('~g~100%')
                            end
        
                            local engineHealthItem = NativeUI.CreateItem(Translation[Config.Locale]['engine_health'], '~b~')
                            vehicle_sub:AddItem(engineHealthItem)
                            if v.vehicle.engineHealth ~= nil then
                                local color = '~g~'
                                local value = v.vehicle.engineHealth / 10
                                if value >= 80 then
                                    color = '~g~'
                                elseif value < 80 and value >= 60 then
                                    color = '~y~'
                                elseif value < 60 and value >= 30 then
                                    color = '~o~'
                                elseif value < 30 and value >= 0 then
                                    color = '~r~'
                                end
                                engineHealthItem:RightLabel(color .. value .. '%')
                            else
                                engineHealthItem:RightLabel('~g~100%')
                            end
        
                            local vehicleFuelItem = NativeUI.CreateItem(Translation[Config.Locale]['fuel_tank'], '~b~')
                            vehicle_sub:AddItem(vehicleFuelItem)
                            if v.vehicle.fuelLevel ~= nil then
                                local color = '~g~'
                                local value = math.round(v.vehicle.fuelLevel, 2)
                                if value >= 60 then
                                    color = '~g~'
                                elseif value < 60 and value >= 40 then
                                    color = '~y~'
                                elseif value < 40 and value >= 20 then
                                    color = '~o~'
                                elseif value < 20 and value >= 0 then
                                    color = '~r~'
                                end
                                vehicleFuelItem:RightLabel(color .. value .. Translation[Config.Locale]['liter'])
                            else
                                vehicleFuelItem:RightLabel('~g~' .. Translation[Config.Locale]['full'])
                            end
        
                            local spacer = NativeUI.CreateItem('~b~', '~b~')
                            vehicle_sub:AddItem(spacer)
        
                            local impoundfee_item = NativeUI.CreateItem(Translation[Config.Locale]['impound_fee'], Translation[Config.Locale]['impound_fee_desc'])
                            vehicle_sub:AddItem(impoundfee_item)
                            impoundfee_item:RightLabel('~o~' .. Config.SpawnFee .. '$')
        
                            local spawnVehicleItem = NativeUI.CreateItem(Translation[Config.Locale]['impound_spawn'], '~b~')
                            vehicle_sub:AddItem(spawnVehicleItem)
                            spawnVehicleItem:RightLabel('~o~→→→')
        
                            spawnVehicleItem.Activated = function(sender, index) 
                                
                                ESX.TriggerServerCallback('myImpound:checkVehicleCooldown', function(minutesLeft)
                                    if minutesLeft == nil then
                                        ESX.TriggerServerCallback('myImpound:checkCanPayCaution', function(hasEnoughMoney)
                                            if hasEnoughMoney then
                                                _menuPool:CloseAllMenus()
                                                TriggerServerEvent('myImpound:releaseVehicleFromImpound', v.plate, Config.SpawnFee)
                                                SpawnVehicle2(v.vehicle, v.plate, v.vehicle.fuelLevel, currentImpounder.spawn, v.garageDeformation)
                                                --SpawnVehicle(v.vehicle.model, currentImpounder.spawn, currentImpounder.spawn.rot, v.vehicle)
                                                showPictureNotification('CHAR_PROPERTY_TOWING_IMPOUND', Translation[Config.Locale]['caution_paid'] .. v.plate .. Translation[Config.Locale]['caution_paid2'] .. Config.SpawnFee .. Translation[Config.Locale]['caution_paid3'], Translation[Config.Locale]['impound'], '')
                                            else
                                                ShowNotification(Translation[Config.Locale]['not_enough_money'])
                                            end
                                        end, Config.SpawnFee) 
                                    
                                    else
                                        ShowNotification(Translation[Config.Locale]['cooldown'] .. minutesLeft .. Translation[Config.Locale]['cooldown2'])
                                    end
                                    
                                end, v.plate)
        
                            end
                            _menuPool:MouseEdgeEnabled(false)
                        end
                    end
                    
                end
            end

        end)
    end

    -- POLICE OR JOB ONLY 
    if PlayerData ~= nil and PlayerData.job ~= nil and (PlayerData.job.name == Config.Jobname or PlayerData.job.name == Config.Jobname2 or PlayerData.job.name == Config.Jobname3) then

        local impoundVehicle_sub = _menuPool:AddSubMenu(ImpoundMenu, Translation[Config.Locale]['impound_vehicle'], '')
        local vehiclesInArea = ESX.Game.GetVehiclesInArea(currentImpounder.park, 6.0)

        for k, v in pairs(vehiclesInArea) do
            local vehInArea_sub = _menuPool:AddSubMenu(impoundVehicle_sub, GetDisplayNameFromVehicleModel(GetEntityModel(v)))
            impoundVehicle_sub.Items[k]:RightLabel(GetVehicleNumberPlateText(v))

            local cautionAllowed = false

            local cautionAllowedCheckbox = NativeUI.CreateCheckboxItem(Translation[Config.Locale]['check_caution_allowed'], cautionAllowed, '~b~')
            vehInArea_sub:AddItem(cautionAllowedCheckbox)

            vehInArea_sub.OnCheckboxChange = function(sender, item, checked_)
                if item == cautionAllowedCheckbox then
                    cautionAllowed = checked_
                    print('Caution allowed: ' .. tostring(cautionAllowed))
                end
            end

            local currentCaution = 0

            local setCaution = NativeUI.CreateItem(Translation[Config.Locale]['set_caution'], '~b~')
            setCaution:RightLabel('~b~→→→')
            vehInArea_sub:AddItem(setCaution)

            setCaution.Activated = function(sender, index)
                local caution_res = CreateDialog(Translation[Config.Locale]['set_caution'])
                if caution_res ~= nil and tonumber(caution_res) then
                    currentCaution = tonumber(caution_res)
                    setCaution:RightLabel('~r~' .. currentCaution .. '$')
                end
            end

            local spacerItem = NativeUI.CreateItem('~b~', '~b~')
            vehInArea_sub:AddItem(spacerItem)

            local veh_impound = NativeUI.CreateItem(Translation[Config.Locale]['impound_vehicle_final'], '~b~')
            veh_impound:SetRightBadge(BadgeStyle.Alert)
            vehInArea_sub:AddItem(veh_impound)

            veh_impound.Activated = function(sender, index)
                local vehicleProps = ESX.Game.GetVehicleProperties(v)
                ESX.TriggerServerCallback('myImpound:impoundVehicle', function(hasAnOwner)
                    if not hasAnOwner then
                        ShowNotification(Translation[Config.Locale]['vehicle_has_no_owner'])
                    else
                        ESX.Game.DeleteVehicle(v)
                    end
                end, currentImpounder.name, GetVehicleNumberPlateText(v), GetEntityModel(v), cautionAllowed, currentCaution, GetDisplayNameFromVehicleModel(GetEntityModel(v)), vehicleProps)
            end

        end

        local impoundedVehicles_sub = _menuPool:AddSubMenu(ImpoundMenu, Translation[Config.Locale]['impounded_vehicles'], nil)

        ESX.TriggerServerCallback('myImpound:retrieveImpoundVehicles', function(impoundVehicles)
            if impoundVehicles ~= nil and #impoundVehicles > 0 then
                for k, v in pairs(impoundVehicles) do
                    local vehicleSubmenu = _menuPool:AddSubMenu(impoundedVehicles_sub, Translation[Config.Locale]['vehicle_of'] .. v.ownerCharname, Translation[Config.Locale]['impounded_by'] .. v.officerCharname)
                    impoundedVehicles_sub.Items[k]:RightLabel(v.vehiclePlate)

                    local vehicleModel = NativeUI.CreateItem(Translation[Config.Locale]['vehicle_model'], '~b~')
                    vehicleModel:RightLabel('~s~' .. GetLabelText(GetDisplayNameFromVehicleModel(tonumber(v.vehicleModel))))
                    vehicleSubmenu:AddItem(vehicleModel)
    
                    local vehiclePlate = NativeUI.CreateItem(Translation[Config.Locale]['plate'], '~b~')
                    vehiclePlate:RightLabel('~s~' .. v.vehiclePlate)
                    vehicleSubmenu:AddItem(vehiclePlate)
    
                    local impoundedAt = NativeUI.CreateItem(Translation[Config.Locale]['impound_at'], '~b~')
                    if v.timeStamp ~= nil then
                        impoundedAt:RightLabel('~o~' .. v.timeStamp)
                    else
                        impoundedAt:RightLabel('~r~-')
                    end
                    vehicleSubmenu:AddItem(impoundedAt)
    
                    local spacerItem = NativeUI.CreateItem('~b~', '~b~')
                    vehicleSubmenu:AddItem(spacerItem)
    
                    local impoundBy = NativeUI.CreateItem(Translation[Config.Locale]['impound_by'], '~b~')
                    impoundBy:RightLabel('~b~' .. v.officerCharname)
                    vehicleSubmenu:AddItem(impoundBy)
    
                    local cautionAllowed = NativeUI.CreateItem(Translation[Config.Locale]['caution_allowed'], '~b~')
                    vehicleSubmenu:AddItem(cautionAllowed)

                    --print('curr caution allowed: ' ..  v.cautionAllowed)
                    local cautionAllowedCheckbox = NativeUI.CreateCheckboxItem(Translation[Config.Locale]['check_caution_allowed'], v.cautionAllowed, '~b~')
                    vehicleSubmenu:AddItem(cautionAllowedCheckbox)

                    vehicleSubmenu.OnCheckboxChange = function(sender, item, checked_)
                        if item == cautionAllowedCheckbox then
                            v.cautionAllowed = checked_
                            TriggerServerEvent('myImpound:changeCautionAllowed', v.owner, v.vehiclePlate, v.cautionAllowed)
                            if v.cautionAllowed then
                                ShowNotification(Translation[Config.Locale]['caution_changed_true'])
                            else
                                ShowNotification(Translation[Config.Locale]['caution_changed_false'])
                            end
                            --print('Caution change to: ' .. tostring(v.cautionAllowed))
                        end
                    end

                    if v.cautionAllowed == 1 then
                        cautionAllowed:RightLabel(Translation[Config.Locale]['yes'])

                        local cautionAmount = NativeUI.CreateItem(Translation[Config.Locale]['caution'], '~b~')
                        cautionAmount:RightLabel('~r~' .. v.caution .. '$')
                        vehicleSubmenu:AddItem(cautionAmount)

                        cautionAmount.Activated = function(sender, index)
                            local caution_res = CreateDialog(Translation[Config.Locale]['set_caution'])
                            if caution_res ~= nil and tonumber(caution_res) then
                                v.caution = tonumber(caution_res)
                                cautionAmount:RightLabel('~r~' .. v.caution .. '$')
                                TriggerServerEvent('myImpound:changeCaution', v.owner, v.vehiclePlate, v.caution)
                            end
                        end

                    else
                        cautionAllowed:RightLabel(Translation[Config.Locale]['no'])
                    end

                    local spacerItem2 = NativeUI.CreateItem('~b~', '~b~')
                    vehicleSubmenu:AddItem(spacerItem2)

                    local releaseVehicle = NativeUI.CreateItem(Translation[Config.Locale]['release_vehicle'], '~b~')
                    releaseVehicle:RightLabel('~b~→→→')
                    vehicleSubmenu:AddItem(releaseVehicle)

                    releaseVehicle.Activated = function(sender, index)
                        _menuPool:CloseAllMenus()
                        TriggerServerEvent('myImpound:releaseVehicle', v.owner, v.vehiclePlate, v.vehicleProps, v.vehicleType, v.vehicleJob)
                        SpawnVehicle(v.vehicleModel, currentImpounder.spawn, currentImpounder.spawn.rot, v.vehicleProps)
                        showPictureNotification('CHAR_PROPERTY_TOWING_IMPOUND', Translation[Config.Locale]['released_vehicle'] .. v.vehiclePlate .. Translation[Config.Locale]['released_vehicle2'], Translation[Config.Locale]['impound'], '')
                    
                    end


                    _menuPool:MouseEdgeEnabled(false)
                end
            end
        end, currentImpounder.name)
    end

    ImpoundMenu:Visible(true)
    _menuPool:MouseEdgeEnabled(false)

    
end



function SpawnVehicle(modelHash, pos, rot, vehProps)
    local model = GetDisplayNameFromVehicleModel(tonumber(modelHash))
	--local model = modelHash

    local newVehProps = {}
    ESX.TriggerServerCallback('myImpound:decodeProps', function(vehProps_res)

        newVehProps = vehProps_res

        RequestModel(vehProps_res.model)
        while not HasModelLoaded(vehProps_res.model) do
            Wait(1)
        end

        ESX.Game.SpawnVehicle(vehProps_res.model, pos, rot, function(vehicle)
            --print(newVehProps.plate)
            ESX.Game.SetVehicleProperties(vehicle, newVehProps)
            SetVehRadioStation(vehicle, "OFF")
            SetPedIntoVehicle(GetPlayerPed(-1), vehicle, - 1)
            return vehicle
        end)

    end, vehProps)
    
end

function SpawnVehicle2(vehicle, plate, fuel, spawnCoords, deformation)
	ESX.Game.SpawnVehicle(vehicle.model, spawnCoords, spawnCoords.rot, function(callback_vehicle)
		ESX.Game.SetVehicleProperties(callback_vehicle, vehicle)
		SetVehRadioStation(callback_vehicle, "OFF")
		--SetVehicleFixed(callback_vehicle)
		--SetVehicleDeformationFixed(callback_vehicle)
		--SetVehicleUndriveable(callback_vehicle, false)
		SetVehicleEngineOn(callback_vehicle, true, true)
        if vehicle ~= nil and vehicle.engineHealth ~= nil then
		    SetVehicleEngineHealth(callback_vehicle, vehicle.engineHealth) -- Might not be needed
        end
        if vehicle ~= nil and vehicle.bodyHealth ~= nil then
		    SetVehicleBodyHealth(callback_vehicle, vehicle.bodyHealth) -- Might not be needed
        end
		
        if Config.useMyGarageDeformation then
            if deformation ~= nil then
                exports["myGarage"]:SetVehicleDeformation(callback_vehicle, deformation)
            end
        end
		if Config.useLegacyFuel then
            if fuel ~= nil then
                exports['DarkRoses_Gasstation']:SetFuel(callback_vehicle, fuel)
                --print('set fuel to:' .. fuel)
            else
                exports['DarkRoses_Gasstation']:SetFuel(callback_vehicle, fuel)
            end
			
            --
		end

		TaskWarpPedIntoVehicle(GetPlayerPed(-1), callback_vehicle, -1)
	end)
end

function firstToUpper(str)
    return (str:gsub("^%l", string.upper))
end

function getVehicleLabelFromModel(modelname)

    local vehicleLabel = 'Unbekannt'
    if GetLabelText(GetDisplayNameFromVehicleModel(modelname)) == 'NULL' then
        vehicleLabel = GetDisplayNameFromVehicleModel(modelname)
        vehicleLabel = firstToUpper(vehicleLabel)
    else
        vehicleLabel = GetLabelText(GetDisplayNameFromVehicleModel(modelname))
    end

    return vehicleLabel

end

function CreateDialog(OnScreenDisplayTitle_shopmenu) --general OnScreenDisplay for KeyboardInput
	AddTextEntry(OnScreenDisplayTitle_shopmenu, OnScreenDisplayTitle_shopmenu)
	DisplayOnscreenKeyboard(1, OnScreenDisplayTitle_shopmenu, "", "", "", "", "", 32)
	while (UpdateOnscreenKeyboard() == 0) do
		DisableAllControlActions(0);
		Wait(0);
	end
	if (GetOnscreenKeyboardResult()) then
		local displayResult = GetOnscreenKeyboardResult()
		return displayResult
	end
end

RegisterNetEvent('myImpound:msg')
AddEventHandler('myImpound:msg', function(msg)
    ShowNotification(msg)
end)

function ShowNotification(text)
	SetNotificationTextEntry('STRING')
    AddTextComponentString(text)
	DrawNotification(false, true)
end


function showPictureNotification(icon, msg, title, subtitle)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(msg);
    SetNotificationMessage(icon, icon, true, 1, title, subtitle);
    DrawNotification(false, true);
end

RegisterNetEvent('myImpound:impoundVehicle')
AddEventHandler('myImpound:impoundVehicle', function(vehicle, impoundyard)
    if impoundyard == nil then
        impoundyard = Config.DefaultImpound
    end

    local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
    ESX.TriggerServerCallback('myImpound:impoundVehicle', function(hasAnOwner)
        if not hasAnOwner then
            ESX.Game.DeleteVehicle(vehicle)
        else
            ESX.Game.DeleteVehicle(vehicle)
        end
    end, impoundyard, GetVehicleNumberPlateText(vehicle), GetEntityModel(vehicle), true, Config.DefaultCaution, GetDisplayNameFromVehicleModel(GetEntityModel(v)), vehicleProps)
end)

RegisterNetEvent('myImpound:picturemsg')
AddEventHandler('myImpound:picturemsg', function(icon, msg, title, subtitle)
	showPictureNotification(icon, msg, title, subtitle)
end)

