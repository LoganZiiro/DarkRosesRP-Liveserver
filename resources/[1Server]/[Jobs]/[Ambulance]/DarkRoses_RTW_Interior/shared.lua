if not IsDuplicityVersion() then --client
else                             --server
    local function isPlayerInAnyAmbulance(src)
        for vehNetId, players in pairs(ambulances) do
            Wait(0)
            for _, playerId in pairs(players) do
                if playerId == src then return true end
                Wait(0)
            end
        end
        return false
    end

    exports('isPlayerInAnyAmbulance', isPlayerInAnyAmbulance)

    sh.removeStretcherItem = function(src)
        if framework == 'esx' then
            local player = ESX.GetPlayerFromId(src)
            if not player then return end
            player.removeInventoryItem(cfg.stretcherItem, 1)
        elseif framework == 'qb' then
            local player = QBCore.Functions.GetPlayer(src);
            if not player then return end
            player.Functions.RemoveItem(cfg.stretcherItem, 1)
        end
    end

    sh.addStretcherItem = function(src)
        if framework == 'esx' then
            local player = ESX.GetPlayerFromId(src)
            if not player then return end
            player.addInventoryItem(cfg.stretcherItem, 1)
        elseif framework == 'qb' then
            local player = QBCore.Functions.GetPlayer(src);
            if not player then return end
            player.Functions.AddItem(cfg.stretcherItem, 1)
        end
    end

    if cfg.requiredJobsToUseItem then
        local jobs = {}
        for i = 1, #cfg.requiredJobsToUseItem do
            jobs[cfg.requiredJobsToUseItem[i]] = true
        end
        cfg.requiredJobsToUseItem = jobs
    end
    if framework == 'esx' then
        CreateThread(function()
            while not ESX do
                Wait(0)
            end

            ESX.RegisterUsableItem(cfg.stretcherItem, function(src)
                if cfg.requiredJobsToUseItem then
                    local player = ESX.GetPlayerFromId(src)
                    if not player then return end
                    if cfg.requiredJobsToUseItem[player.job.name] then
                        TriggerClientEvent('sh-ambulanceint:client:spawnStretcher', src)
                    else
                        sh.notification(src, 'error', sh._t('accessError'))
                    end
                else
                    TriggerClientEvent('sh-ambulanceint:client:spawnStretcher', src)
                end
                if cfg.removeStretcherItemOnUse then
                    sh.removeStretcherItem(src)
                end
            end)
        end)
    elseif framework == 'qb' then
        CreateThread(function()
            while not QBCore do
                Wait(0)
            end

            QBCore.Functions.CreateUseableItem(cfg.stretcherItem, function(src)
                if cfg.requiredJobsToUseItem then
                    local player = QBCore.Functions.GetPlayer(src)
                    if not player then return end
                    if cfg.requiredJobsToUseItem[player.PlayerData.job.name] then
                        TriggerClientEvent('sh-ambulanceint:client:spawnStretcher', src)
                    else
                        sh.notification(src, 'error', sh._t('accessError'))
                    end
                else
                    TriggerClientEvent('sh-ambulanceint:client:spawnStretcher', src)
                end
                if cfg.removeStretcherItemOnUse then
                    sh.removeStretcherItem(src)
                end
            end)
        end)
    end
end
