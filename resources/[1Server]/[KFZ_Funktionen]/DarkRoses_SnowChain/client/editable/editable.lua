local snowWeathers = Config.snowWeathers or {
    'XMAS',
    'SNOW',
    'SNOWLIGHT',
    'BLIZZARD',
}

function IsSnowy()
    return UseCache('isSnowy', function()
        return ContainsHashKey(snowWeathers, GetNextWeatherTypeHashName()) or GetSnowLevel() > 0.1
    end, 5000)
end

function IsVehicleBlacklisted(vehicle)
    if table.contains(Config.blacklist.classes or {}, GetVehicleClass(vehicle)) then
        return true
    end

    for k, model in pairs(Config.blacklist.models) do
        if GetEntityModel(vehicle) == GetHashKey(model) then
            return true
        end
    end

    return false
end

function IsPlayerUnreachable()
    return UseCache('IsPlayerUnreachable', function()
        local playerPed = PlayerPedId()
        return IsPedInAnyVehicle(playerPed) or IsPedRagdoll(playerPed) or IsEntityDead(playerPed)
    end, 250)
end

function HasVehicleAccess(vehicle)
    if Config.denyOnLockedCars then
        return not IsVehicleLocked(vehicle)
    end

    return true
end

function IsVehicleLocked(vehicle)
    return table.contains({2, 3, 10}, GetVehicleDoorLockStatus(vehicle))
end

function InstallMinigame(coords)
    if not Config.installMinigame.enabled then
        return exports.kq_link:ProgressBar(coords, Config.installMinigame.duration * 1000, 1)
    end
    return exports.kq_link:HoldSequenceMinigame(
        coords,
        1,
        Config.installMinigame.length,
        Config.installMinigame.duration * 1000 / Config.installMinigame.length,
        false,
        L('install.minigame.label'),
        L('install.minigame.info'),
        true
    )
end

function CanInstallChains()
    if not Config.jobsWhitelist.enabled or table.length(Config.jobsWhitelist.jobs) == 0 then
        return true
    end

    local job = exports.kq_link:GetPlayerJob()
    return table.contains(Config.jobsWhitelist.jobs, job)
end


function CanRemoveChains()
    if not Config.jobsWhitelist.enabled or not Config.jobsWhitelist.whitelistToRemove or table.length(Config.jobsWhitelist.jobs) == 0 then
        return true
    end

    local job = exports.kq_link:GetPlayerJob()
    return table.contains(Config.jobsWhitelist.jobs, job)
end
