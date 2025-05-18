ESX = exports[cfg.es_extended]:getSharedObject()
local currentStars = 0

CreateThread(function()
    ::finish::
        local count = 0
        -- if GetResourceMetadata(cfg.es_extended, 'version') >= '1.7.5' then
        --     local xPlayers = ESX.GetExtendedPlayers('job', 'police')

        --     for i = 1, #xPlayers, 1 do
        --         count += 1
        --     end
        -- else
        local xPlayers = ESX.GetPlayers()
        for i = 1, #xPlayers, 1 do
            local xPlayer = ESX.GetPlayerFromId(xPlayers[i])

            for k, jobname in pairs(cfg.jobs) do
                if xPlayer ~= nil and xPlayer.job.name == jobname then
                    count += 1
                end
            end
        end
        -- end

        if ESX.GetConfig().Debug then
            for i = 0, 5, 1 do
                TriggerClientEvent('stars:updateStars', -1, i)
                Wait(5000)
            end
        end

        TriggerClientEvent('stars:updateStars', -1, count)
        currentStars = count
        Wait(cfg.Wait)
    goto finish
end)

exports('currentStars', function()
    return currentStars
end)