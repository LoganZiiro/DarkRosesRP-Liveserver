local isApplying = false
local function GetNearestWheel(vehicle, maxDistance)
    local playerPos = GetEntityCoords(PlayerPedId())

    -- Wheel bone names
    local wheelBones = {
        "wheel_lf", "wheel_rf",
        "wheel_lm", "wheel_rm",
        "wheel_lr", "wheel_rr",
    }

    local nearestWheel = nil
    local nearestDistance = maxDistance
    local nearestWheelIndex = nil

    for index, boneName in ipairs(wheelBones) do
        local boneIndex = GetEntityBoneIndexByName(vehicle, boneName)
        if boneIndex ~= -1 then
            local wheelPos = GetWorldPositionOfEntityBone(vehicle, boneIndex)
            local distance = #(playerPos - wheelPos)

            if distance < nearestDistance then
                nearestDistance = distance
                nearestWheel = wheelPos
                nearestWheelIndex = index - 1
            end
        end
    end

    return nearestWheel, nearestDistance, nearestWheelIndex
end

local function ApplyChain(useItem)
    if not CanInstallChains() then
        TriggerEvent('kq_link:client:notify', L('apply.not_allowed'), 'error')
        return false
    end

    local vehicle = GetNearestVehicle(10.0)

    if not vehicle then
        TriggerEvent('kq_link:client:notify', L('apply.no_vehicle'), 'error')
        return
    end

    if IsVehicleBlacklisted(vehicle) then
        TriggerEvent('kq_link:client:notify', L('apply.blacklisted_vehicle'), 'error')
        return
    end

    local nearestWheel, wheelDistance, wheelIndex = GetNearestWheel(vehicle, 1.5)

    if not nearestWheel then
        TriggerEvent('kq_link:client:notify', L('apply.not_near_wheel'), 'error')
        return
    end

    if not HasVehicleAccess(vehicle) then
        TriggerEvent('kq_link:client:notify', L('apply.no_access'), 'error')
        return
    end

    if Chains.hasChainOnWheel(PlayerVehicle.getByEntity(vehicle), wheelIndex) then
        TriggerEvent('kq_link:client:notify', L('apply.not_near_wheel'), 'error')
        return
    end

    if isApplying then
        return
    end

    isApplying = true
    FaceCoordinates(nearestWheel)

    local playerCoords = Data.coords()
    if nearestWheel.z > playerCoords.z then
        PlayAnim('anim@amb@clubhouse@tutorial@bkr_tut_ig3@', 'machinic_loop_mechandplayer', 17)
    else
        PlayAnim('anim@amb@clubhouse@tutorial@bkr_tut_ig3@', 'machinic_loop_mechandplayer')
    end

    local success = PerformInstallMinigame(nearestWheel)

    ClearPedTasks(PlayerPedId())

    isApplying = false

    if not success then
        return
    end

    Debug('Applied to', wheelIndex, useItem)
    TriggerServerEvent('kq_snowchains:server:applyChains', NetworkGetNetworkIdFromEntity(vehicle), wheelIndex, useItem)
end

if Config.command.enabled then
    RegisterCommand(Config.command.command or 'snowchain', function()
        ApplyChain(false)
    end)
end

RegisterNetEvent('kq_snowchains:client:useChain', function(useItem)
    ApplyChain(useItem)
end)

