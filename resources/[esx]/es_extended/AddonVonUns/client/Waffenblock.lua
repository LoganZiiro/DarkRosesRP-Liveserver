--[[------------------------------------------------------------------------
    Kein Crosshair
------------------------------------------------------------------------]]--
local scopedWeapons = 
{
    100416529,  -- WEAPON_SNIPERRIFLE
    205991906,  -- WEAPON_HEAVYSNIPER
    3342088282  -- WEAPON_MARKSMANRIFLE
}

function HashInTable( hash )
    for k, v in pairs( scopedWeapons ) do 
        if ( hash == v ) then 
            return true 
        end 
    end 

    return false 
end 

function ManageReticle()
    local ped = GetPlayerPed( -1 )

    if ( DoesEntityExist( ped ) and not IsEntityDead( ped ) ) then
        local _, hash = GetCurrentPedWeapon( ped, true )

        if ( GetFollowPedCamViewMode() ~= 4 and IsPlayerFreeAiming() and not HashInTable( hash ) ) then 
            HideHudComponentThisFrame( 14 )
        end 
    end 
end 

Citizen.CreateThread( function()
    while true do 
	
		HideHudComponentThisFrame( 14 )		
		Citizen.Wait( 0 )

    end 
end )

Citizen.CreateThread(function()
    while true do
        Wait(0)

        local sleep = true
        local ped = PlayerPedId()
        local pedArmed = IsPedArmed(ped, 4)

        if pedArmed ~= false then
            sleep = false

            if IsPedArmed(ped, 6) then
                DisableControlAction(1, 140, true)
                DisableControlAction(1, 141, true)
                DisableControlAction(1, 142, true)
            end
        end

        if sleep then
            Wait(500)
        end
    end
end)


--[[------------------------------------------------------------------------
    Kein Deckung in Interior
------------------------------------------------------------------------]]--
CreateThread(function()
    --LAZY LOADING
    local GetRoomKeyFromEntity = GetRoomKeyFromEntity
    local PlayerPedId = PlayerPedId
    local SetPlayerCanUseCover = SetPlayerCanUseCover
    local PlayerId = PlayerId

    while true do
        if GetRoomKeyFromEntity(PlayerPedId()) ~= 0 then
            SetPlayerCanUseCover(PlayerId(), false) -- Disable cover when ped are inside an interior
        else
            SetPlayerCanUseCover(PlayerId(), false) -- Enable cover when ped are outside an interior.
        end
        Wait(4000) -- 2 seconds is a fine delay for preserve user/pc performance.
    end
end)


--[[------------------------------------------------------------------------
    Keine Combatroll
------------------------------------------------------------------------]]--
Citizen.CreateThread(function()
	while true do
		Citizen.Wait(5)
		if IsControlPressed(0, 25)
			then DisableControlAction(0, 22, true)
		end
	end
end)


--[[------------------------------------------------------------------------
    Kein Bug Schuss um Ecke
------------------------------------------------------------------------]]--
function RotationToDirection(rotation)
	local adjustedRotation = 
	{ 
		x = (math.pi / 180) * rotation.x, 
		y = (math.pi / 180) * rotation.y, 
		z = (math.pi / 180) * rotation.z 
	}
	local direction = 
	{
		x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), 
		y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), 
		z = math.sin(adjustedRotation.x)
	}
	return direction
end

function RayCastGamePlayWeapon(weapon,distance,flag)
    local cameraRotation = GetGameplayCamRot()
    
    local weapCoord = GetEntityCoords(weapon)

    local cameraCoord = GetGameplayCamCoord()
	local direction = RotationToDirection(cameraRotation)
	local destination =  vector3(cameraCoord.x + direction.x * distance, 
		cameraCoord.y + direction.y * distance, 
		cameraCoord.z + direction.z * distance 
    )
    if not flag then
        flag = 1
    end
   
	local a, b, c, d, e = GetShapeTestResult(StartShapeTestRay(weapCoord.x, weapCoord.y, weapCoord.z, destination.x, destination.y, destination.z, flag, -1, 1))
	return b, c, e, destination
end

function RayCastGamePlayCamera(weapon,distance,flag)
    local cameraRotation = GetGameplayCamRot()
    
    local weapCoord = GetEntityCoords(weapon)

    local cameraCoord = GetGameplayCamCoord()
	local direction = RotationToDirection(cameraRotation)
	local destination =  vector3(cameraCoord.x + direction.x * distance, 
		cameraCoord.y + direction.y * distance, 
		cameraCoord.z + direction.z * distance 
    )
    if not flag then
        flag = 1
    end

	local a, b, c, d, e = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, flag, -1, 1))
	return b, c, e, destination
end

Citizen.CreateThread(function()
    local ped, weapon, pedid, sleep, shoot
    while true do
         sleep = 500 
         pedid = PlayerId()
         ped = PlayerPedId()
         weapon = GetCurrentPedWeaponEntityIndex(ped)
        
        if weapon > 0 and IsPlayerFreeAiming(pedid) then
            local hitW, coordsW, entityW = RayCastGamePlayWeapon(weapon, 15.0,1)
            local hitC, coordsC, entityC = RayCastGamePlayCamera(weapon, 1000.0,1)
            if hitW > 0 and entityW > 0 and math.abs(#coordsW-#coordsC) > 1 then
                sleep = 0
                if ConfigWall.All['displaytext'] then 
                Draw3DText(coordsW.x, coordsW.y, coordsW.z, ConfigWall.All['text'])
                end
                DisablePlayerFiring(ped,true) 
                DisableControlAction(0, 106, true) 
            end
        else
            Citizen.Wait(1000)
        end    
        Citizen.Wait(sleep)
    end
end)

function Draw3DText(x, y, z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    if onScreen then
        SetTextScale(0.3, 0.3)
        SetTextFont(0)
        SetTextColour(255, 255, 255, 255)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x,_y)
    end
end