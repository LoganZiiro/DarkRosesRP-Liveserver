handcuffTimerActive, handcuffTimerTask = false, false
activeAnkletrackers, ankleTrackerBlips, dragStatus = {}, {}, {}
dragStatus.status, dragAnimation = false, false

----------------------------------------------------------------
-- Regular Events
----------------------------------------------------------------
AddEventHandler('esx:onPlayerDeath', function(data)
    Uncuff()
end)

RegisterNetEvent('msk_handcuffs:setCuffStatus', function(data)
    logging('debug', 'Event -> setCuffStatus')
    
    if not data then
        data = MSK.Trigger('msk_handcuffs:setCuffStatus')
    end

    if Config.checkOnPlayerLoaded.cuff and data.isCuffed then 
        logging('debug', 'Set Handcuffs on Event -> setCuffStatus')
        setHandcuffState(true)
        local playerPed = MSK.Player.ped

        SetEnableHandcuffs(playerPed, true)
        DisablePlayerFiring(playerPed, true)
        SetCurrentPedWeapon(playerPed, `WEAPON_UNARMED`, true)
        SetPedCanPlayGestureAnims(playerPed, false)

        toggleHandcuffTimer(data.cuffItem)
    end

    if Config.checkOnPlayerLoaded.hardcuff and data.isHardcuffed then 
        logging('debug', 'Set Hardcuffs on Event -> setCuffStatus')
        setHardcuffState(true)
    end

    if Config.checkOnPlayerLoaded.ankleTracker and data.hasAnkleTracker then 
        logging('debug', 'Set AnkleTracker on Event -> setCuffStatus')
        setAnkletrackerState(true)
        TriggerServerEvent('msk_handcuffs:setAnkletracker', MSK.Player.serverId)
    end

    if Config.checkOnPlayerLoaded.headbag and data.hasHeadbag then
        logging('debug', 'Set Headbag on Event -> setCuffStatus')
        TriggerServerEvent('msk_handcuffs:setHeadbag', MSK.Player.serverId)
    end

    if Config.checkOnPlayerLoaded.tape and data.hasTape then
        logging('debug', 'Set Tape on Event -> setCuffStatus')
        TriggerServerEvent('msk_handcuffs:setTape', MSK.Player.serverId)
    end
end)

RegisterNetEvent('msk_handcuffs:handcuff', function(itemName, action, cufferId)
    local playerPed = MSK.Player.ped

    if action ~= 'uncuff' then 
        setPlayerPosition(playerPed, cufferId) 
    end

    if action == 'cuff' then
        ClearPedTasks(playerPed)
        SetPedCanPlayAmbientBaseAnims(playerPed, true)
        SetEnableHandcuffs(playerPed, true)
        DisablePlayerFiring(playerPed, true)
        SetCurrentPedWeapon(playerPed, `WEAPON_UNARMED`, true)
        SetPedCanPlayGestureAnims(playerPed, false)
        SetPedPathCanUseLadders(playerPed, false)
        
        FreezeEntityPosition(playerPed, true)
        MSK.Request.AnimDict('mp_arrest_paired')
        TaskPlayAnim(playerPed, "mp_arrest_paired", "crook_p2_back_right", 8.0, -8, -1, 32, 0, 0, 0, 0)
        RemoveAnimDict('mp_arrest_paired')

        Wait(4300)

        MSK.Request.AnimDict('mp_arresting')
        TaskPlayAnim(playerPed, 'mp_arresting', 'idle', 8.0, -8, -1, 49, 0, 0, 0, 0)
        RemoveAnimDict('mp_arresting')
        FreezeEntityPosition(playerPed, false)

        setHandcuffState(true)
        toggleHandcuffTimer(itemName)
        Config.SetRadioChannel()
    elseif action == 'hardcuff' then
        setHandcuffState(true)
        FreezeEntityPosition(playerPed, true)
        Wait(2700)
        setHardcuffState(true)
        FreezeEntityPosition(playerPed, false)
    elseif action == 'uncuff' then
        setHandcuffState(false)
        setHardcuffState(false)

        ClearPedTasks(playerPed)
        ClearPedSecondaryTask(playerPed)
        SetEnableHandcuffs(playerPed, false)
        DisablePlayerFiring(playerPed, false)
        SetPedCanPlayGestureAnims(playerPed, true)
        SetPedPathCanUseLadders(playerPed, true)

        stopHandcuffTimer()
    elseif action == 'ankleTracker' then
        setAnkletrackerState(not getHasAnkletracker())

        if getHasAnkletracker() then
            setAnkleTrackerObject()
        else
            deleteAnkleTrackerObject()
        end
    end
end)

RegisterNetEvent('msk_handcuffs:drag', function(targetId)
    dragStatus.status = not dragStatus.status
    dragStatus.targetId = targetId
    if dragStatus.status then CreateThread(dragThread) end
end)

RegisterNetEvent('msk_handcuffs:dragAnimation', function(stop)
    dragAnimation = not dragAnimation
    if stop then dragAnimation = false end
    if dragAnimation then CreateThread(dragThreadAnimation) end
end)

RegisterNetEvent('msk_handcuffs:putInCar', function(playerId)
    if not getIsHandcuffed() then return end 
    local playerPed = MSK.Player.ped
	local vehicle, distance = MSK.GetClosestVehicle()

	if vehicle and distance < 5 then
		local maxSeats, freeSeat = GetVehicleMaxNumberOfPassengers(vehicle)

		for i=maxSeats - 1, 0, -1 do
			if IsVehicleSeatFree(vehicle, i) then
				freeSeat = i
				break
			end
		end

		if freeSeat then
			dragStatus.status = false
            TriggerServerEvent('msk_handcuffs:stopDragAnimation', playerId)
			-- TaskWarpPedIntoVehicle(playerPed, vehicle, freeSeat)
            TaskEnterVehicle(playerPed, vehicle, -1, freeSeat, 1.5, 1, 0)
		end
	end
end)

RegisterNetEvent('msk_handcuffs:outOfCar', function()
    local playerPed = MSK.Player.ped

    if IsPedSittingInAnyVehicle(playerPed) then
		local vehicle = GetVehiclePedIsIn(playerPed, false)
		TaskLeaveVehicle(playerPed, vehicle, 64)
	end
end)