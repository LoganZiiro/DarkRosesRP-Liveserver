--- Job-Zugriff auf eine Garage (allowedJobs leer = öffentlich).

function HasAccessToGarage(garageData)
    if not garageData then
        return false
    end
    local jobs = garageData.allowedJobs
    if not jobs or #jobs == 0 then
        return true
    end
    local data = ESX.GetPlayerData()
    if not data or not data.job then
        return false
    end
    for i = 1, #jobs do
        if data.job.name == jobs[i] then
            return true
        end
    end
    return false
end
