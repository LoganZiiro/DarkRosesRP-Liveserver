activeAnkletrackers = {}

----------------------------------------------------------------
-- Register all Items
----------------------------------------------------------------
for k, item in pairs(Config.cuffItems) do
    ESX.RegisterUsableItem(item, function(source)
        TriggerClientEvent('msk_handcuffs:cuff', source, item)
    end)
end

for k, item in pairs(Config.hardcuffItems) do
    ESX.RegisterUsableItem(item, function(source)
        TriggerClientEvent('msk_handcuffs:hardcuff', source, item)
    end)
end

for k, item in pairs(Config.uncuffItems) do
    ESX.RegisterUsableItem(item, function(source)
        TriggerClientEvent('msk_handcuffs:uncuff', source, item)
    end)
end

if Config.AnkleTracker.enable then
    ESX.RegisterUsableItem(Config.AnkleTracker.item, function(source)
        TriggerClientEvent('msk_handcuffs:setAnkletracker', source)
    end)

    if Config.AnkleTracker.item ~= Config.AnkleTracker.removeItem then
        ESX.RegisterUsableItem(Config.AnkleTracker.removeItem, function(source)
            TriggerClientEvent('msk_handcuffs:setAnkletracker', source, nil, true)
        end)
    else
        logging('error', 'Config.AnkleTracker.removeItem has to be another item than Config.AnkleTracker.item')
    end
end

if Config.HeadBag.enable then
    ESX.RegisterUsableItem(Config.HeadBag.item, function(source)
        TriggerClientEvent('msk_handcuffs:setHeadbag', source)
    end)

    if Config.HeadBag.item ~= Config.HeadBag.removeItem then
        ESX.RegisterUsableItem(Config.HeadBag.removeItem, function(source)
            TriggerClientEvent('msk_handcuffs:setHeadbag', source, nil, true)
        end)
    else
        logging('error', 'Config.HeadBag.removeItem has to be another item than Config.HeadBag.item')
    end
end

if Config.Tape.enable then
    ESX.RegisterUsableItem(Config.Tape.item, function(source)
        TriggerClientEvent('msk_handcuffs:setTape', source)
    end)

    if Config.Tape.item ~= Config.Tape.removeItem then
        ESX.RegisterUsableItem(Config.Tape.removeItem, function(source)
            TriggerClientEvent('msk_handcuffs:setTape', source, nil, true)
        end)
    else
        logging('error', 'Config.Tape.removeItem has to be another item than Config.Tape.item')
    end
end

----------------------------------------------------------------
-- Register Events
----------------------------------------------------------------
RegisterNetEvent('msk_handcuffs:setCuff', function(targetId, item, action)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xTarget = ESX.GetPlayerFromId(targetId)

    if action == 'cuff' then
        if item then xPlayer.removeInventoryItem(item, 1) end
        cuffPlayer(xTarget.identifier, item)
    elseif action == 'hardcuff' then
        if item then xPlayer.removeInventoryItem(item, 1) end
        hardcuffPlayer(xTarget.identifier, item)
    elseif action == 'uncuff' then
        local cuffItem = database[xTarget.identifier].cuffItem
        local hardcuffItem = database[xTarget.identifier].hardcuffItem

        if cuffItem and Config.GiveCuffItemBack[cuffItem] then
            xPlayer.addInventoryItem(cuffItem, 1)
        end

        if hardcuffItem and Config.GiveCuffItemBack[hardcuffItem] then
            xPlayer.addInventoryItem(hardcuffItem, 1)
        end

        uncuffPlayer(xTarget.identifier)
    end

    sendDiscordLog(xPlayer, xTarget, action)
    TriggerClientEvent('msk_handcuffs:handcuff', targetId, item, action, src)

    TriggerEvent('msk_handcuffs:handler', src, targetId, action, item)
    TriggerClientEvent('msk_handcuffs:handler', targetId, src, targetId, action, item)
end)

RegisterNetEvent('msk_handcuffs:setDrag', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xTarget = ESX.GetPlayerFromId(targetId)
    local isHandcuffed = getIsPlayerHandcuffed({player = xTarget})

    if isHandcuffed then
        TriggerClientEvent('msk_handcuffs:drag', targetId, src)
        TriggerClientEvent('msk_handcuffs:dragAnimation', src)
    else
        Config.Notification(src, Translation[Config.Locale]['drag_not_handcuffed'], 'error')
    end
end)

RegisterNetEvent('msk_handcuffs:stopDragAnimation', function(playerId)
    TriggerClientEvent('msk_handcuffs:dragAnimation', playerId, true)
end)

RegisterNetEvent('msk_handcuffs:putInCar', function(targetId)
    local src = source
    TriggerClientEvent('msk_handcuffs:putInCar', targetId, src)
end)

RegisterNetEvent('msk_handcuffs:outOfCar', function(targetId)
    TriggerClientEvent('msk_handcuffs:outOfCar', targetId)
end)

RegisterNetEvent('msk_handcuffs:playSound', function(distance, sound, volume)
    local src = source
    TriggerClientEvent('msk_handcuffs:playSound', -1, GetEntityCoords(GetPlayerPed(src)), distance, sound, volume)
end)

RegisterNetEvent('msk_handcuffs:setAnkletracker', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xTarget = ESX.GetPlayerFromId(targetId)
    local activated = false

    if not activeAnkletrackers[xTarget.source] then
        activated = true
        local targetPed = GetPlayerPed(xTarget.source)

        activeAnkletrackers[xTarget.source] = {
            player = xTarget,
            netId = NetworkGetNetworkIdFromEntity(targetPed),
            coords = GetEntityCoords(targetPed),
        }
        
        if src ~= targetId then
            if xPlayer then xPlayer.removeInventoryItem(Config.AnkleTracker.item, 1) end
            TriggerClientEvent('msk_handcuffs:handcuff', targetId, Config.AnkleTracker.item, 'ankleTracker', src)
        end
        Config.Notification(targetId, Translation[Config.Locale]['ankletracker_activated'], 'info')

        for k, playerId in pairs(GetPlayers()) do
            local playerJob = getPlayerJob(playerId)
    
            if MSK.Table.Contains(Config.AnkleTracker.jobs, playerJob) then
                TriggerClientEvent('msk_handcuffs:addBlipFromAnkletracker', playerId, xTarget, activeAnkletrackers[xTarget.source])
            end
        end
    else
        removeBlipById(xTarget)

        if src ~= targetId and xPlayer then
            if Config.GiveCuffItemBack[Config.AnkleTracker.item] then
                xPlayer.addInventoryItem(Config.AnkleTracker.item, 1)
            end
        end

        Config.Notification(targetId, Translation[Config.Locale]['ankletracker_deactivated'], 'info')
    end

    if src ~= targetId then
        ankleTrackPlayer(xTarget.identifier)
        sendAnkleTrackDiscordLog(xPlayer, xTarget, activated)

        TriggerEvent('msk_handcuffs:handler', src, targetId, activated and 'ankletrackerOn' or 'ankletrackerOff')
        TriggerClientEvent('msk_handcuffs:handler', targetId, src, targetId, activated and 'ankletrackerOn' or 'ankletrackerOff')
    end
end)

RegisterNetEvent('msk_handcuffs:setHeadbag', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xTarget = ESX.GetPlayerFromId(targetId)
    local activated = false

    if not gethasPlayerHeadbag({player = xTarget}) then
        activated = true
        if src ~= targetId then xPlayer.removeInventoryItem(Config.HeadBag.item, 1) end
    else
        if src ~= targetId and xPlayer then
            if Config.GiveCuffItemBack[Config.HeadBag.item] then
                xPlayer.addInventoryItem(Config.HeadBag.item, 1)
            end
        end
    end

    TriggerClientEvent('msk_handcuffs:blackScreenPlayer', targetId)

    if src ~= targetId then
        headbagPlayer(xTarget.identifier)
        sendHeadbagDiscordLog(xPlayer, xTarget, activated)

        TriggerEvent('msk_handcuffs:handler', src, targetId, activated and 'headbagOn' or 'headbagOff')
        TriggerClientEvent('msk_handcuffs:handler', targetId, src, targetId, activated and 'headbagOn' or 'headbagOff')
    end
end)

RegisterNetEvent('msk_handcuffs:setTape', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xTarget = ESX.GetPlayerFromId(targetId)
    local activated = false

    if not gethasPlayerTape({player = xTarget}) then
        activated = true
        if src ~= targetId then xPlayer.removeInventoryItem(Config.Tape.item, 1) end
    else
        if src ~= targetId and xPlayer then
            if Config.GiveCuffItemBack[Config.Tape.item] then
                xPlayer.addInventoryItem(Config.Tape.item, 1)
            end
        end
    end

    Config.MutePlayer(xTarget.source, activated)
    TriggerClientEvent('msk_handcuffs:mutePlayer', targetId, activated)

    if src ~= targetId then
        tapePlayer(xTarget.identifier)
        sendTapeDiscordLog(xPlayer, xTarget, activated)

        TriggerEvent('msk_handcuffs:handler', src, targetId, activated and 'tapeOn' or 'tapeOff')
        TriggerClientEvent('msk_handcuffs:handler', targetId, src, targetId, activated and 'tapeOn' or 'tapeOff')
    end
end)

RegisterServerEvent('esx:onPlayerDeath')
AddEventHandler('esx:onPlayerDeath', function(data)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if gethasPlayerHeadbag({player = xPlayer}) then
        headbagPlayer(xPlayer.identifier)
        TriggerClientEvent('msk_handcuffs:blackScreenPlayer', src)
    end

    if gethasPlayerTape({player = xPlayer}) then
        tapePlayer(xPlayer.identifier)
        TriggerClientEvent('msk_handcuffs:mutePlayer', src)
    end
end)

----------------------------------------------------------------
-- Register Callbacks
----------------------------------------------------------------
MSK.Register("msk_handcuffs:getIsHandcuffed", function(source, player)
    return getIsPlayerHandcuffed(player)
end)

MSK.Register("msk_handcuffs:getIsHardcuffed", function(source, player)
    return getIsPlayerHardcuffed(player)
end)

MSK.Register("msk_handcuffs:getHasAnkleTracker", function(source, player)
    return gethasPlayerAnkleTracker(player)
end)

MSK.Register("msk_handcuffs:getHasHeadbag", function(source, player)
    return gethasPlayerHeadbag(player)
end)

MSK.Register("msk_handcuffs:getHasTape", function(source, player)
    return gethasPlayerTape(player)
end)

MSK.Register("msk_handcuffs:canUncuff", function(source, playerId, uncuffItem)
    -- For uncuff someone without an Item with Event or Export -> TriggerClientEvent('msk_handcuffs:uncuff', playerId)
    if not uncuffItem then return true, true end

    local isHandcuffed = getIsPlayerHandcuffed({source = playerId})
    if not isHandcuffed then return false end
    if isHandcuffed == 'isAdminCuffed' then return true, true end

    local isCorrectItem = isCorrectItem(isHandcuffed, uncuffItem)
    if isCorrectItem then return true, true end

    return true, false
end)

----------------------------------------------------------------
-- Threads
----------------------------------------------------------------
if Config.AnkleTracker.enable then
    CreateThread(function()
        while true do
            local sleep = 1000 * Config.AnkleTracker.refreshTime

            for playerId, data in pairs(activeAnkletrackers) do
                activeAnkletrackers[playerId].coords = GetEntityCoords(GetPlayerPed(playerId))
            end

            for k, playerId in pairs(GetPlayers()) do
                local playerJob = getPlayerJob(playerId)
        
                if MSK.Table.Contains(Config.AnkleTracker.jobs, playerJob) then
                    TriggerClientEvent('msk_handcuffs:refreshBlipsFromAnkletracker', playerId, activeAnkletrackers)
                end
            end

            Wait(sleep)
        end
    end)
end