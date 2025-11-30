----------------------------------------------------------------
-- Commands for Admins
----------------------------------------------------------------
if Config.AdminCommands.cuff.enable then
    MSK.RegisterCommand(Config.AdminCommands.cuff.command, function(source, args, showError)
        local playerId = args.playerId
        if getIsPlayerHandcuffed({source = playerId}) then return end

        cuffAdmin({source = playerId})
        if source > 0 then Config.Notification(source, Translation[Config.Locale]['admin_cuff']:format(playerId), 'info') end
    end, {
        allowConsole = true,
        restricted = Config.AdminGroups,
        help = 'Cuff a Player', 
        params = {
            {name = 'playerId', type = 'playerId', help = 'Target players server id'}
        }
    })
end

if Config.AdminCommands.hardcuff.enable then
    MSK.RegisterCommand(Config.AdminCommands.hardcuff.command, function(source, args, showError)
        local playerId = args.playerId

        if not getIsPlayerHandcuffed({source = playerId}) then 
            cuffAdmin({source = playerId})
        end

        hardcuffAdmin({source = playerId})
        if source > 0 then Config.Notification(source, Translation[Config.Locale]['admin_hardcuff']:format(playerId), 'info') end
    end, {
        allowConsole = true,
        restricted = Config.AdminGroups,
        help = 'Hardcuff a Player', 
        params = {
            {name = 'playerId', type = 'playerId', help = 'Target players server id'}
        }
    })
end

if Config.AdminCommands.uncuff.enable then
    MSK.RegisterCommand(Config.AdminCommands.uncuff.command, function(source, args, showError)
        local playerId = args.playerId
        if not getIsPlayerHandcuffed({source = playerId}) then return end

        uncuffAdmin({source = playerId})
        if source > 0 then Config.Notification(source, Translation[Config.Locale]['admin_uncuff']:format(playerId), 'info') end
    end, {
        allowConsole = true,
        restricted = Config.AdminGroups,
        help = 'Uncuff a Player', 
        params = {
            {name = 'playerId', type = 'playerId', help = 'Target players server id'}
        }
    })
end

if Config.AdminCommands.ankleTracker.enable and Config.AnkleTracker.enable then
    MSK.RegisterCommand(Config.AdminCommands.ankleTracker.command, function(source, args, showError)
        local playerId = args.playerId

        if source > 0 then
            if gethasPlayerAnkleTracker({source = playerId}) then
                Config.Notification(source, Translation[Config.Locale]['admin_ankletracker_deactivated']:format(playerId), 'info')
            else
                Config.Notification(source, Translation[Config.Locale]['admin_ankletracker_activated']:format(playerId), 'info')
            end
        end

        ankleTrackAdmin({source = playerId})
    end, {
        allowConsole = true,
        restricted = Config.AdminGroups,
        help = 'Set Ankletracker for a Player', 
        params = {
            {name = 'playerId', type = 'playerId', help = 'Target players server id'}
        }
    })
end

if Config.AdminCommands.headbag.enable and Config.HeadBag.enable then
    MSK.RegisterCommand(Config.AdminCommands.headbag.command, function(source, args, showError)
        local playerId = args.playerId

        if source > 0 then
            if gethasPlayerHeadbag({source = playerId}) then
                Config.Notification(source, Translation[Config.Locale]['admin_headbag_deactivated']:format(playerId), 'info')
            else
                Config.Notification(source, Translation[Config.Locale]['admin_headbag_activated']:format(playerId), 'info')
            end
        end

        headbagAdmin({source = playerId})
    end, {
        allowConsole = true,
        restricted = Config.AdminGroups,
        help = 'Set Headbag for a Player', 
        params = {
            {name = 'playerId', type = 'playerId', help = 'Target players server id'}
        }
    })
end

if Config.AdminCommands.tape.enable and Config.Tape.enable then
    MSK.RegisterCommand(Config.AdminCommands.tape.command, function(source, args, showError)
        local playerId = args.playerId

        if source > 0 then
            if gethasPlayerTape({source = playerId}) then
                Config.Notification(source, Translation[Config.Locale]['admin_tape_deactivated']:format(playerId), 'info')
            else
                Config.Notification(source, Translation[Config.Locale]['admin_tape_activated']:format(playerId), 'info')
            end
        end

        tapeAdmin({source = playerId})
    end, {
        allowConsole = true,
        restricted = Config.AdminGroups,
        help = 'Set Tape for a Player', 
        params = {
            {name = 'playerId', type = 'playerId', help = 'Target players server id'}
        }
    })
end

----------------------------------------------------------------
-- Commands for Players
----------------------------------------------------------------
if Config.Commands.cuff.enable then 
    MSK.RegisterCommand(Config.Commands.cuff.command, function(xPlayer, args, showError)
        local item = Config.Commands.cuff.jobs[xPlayer.job.name] or Config.Commands.cuff.item
        TriggerClientEvent('msk_handcuffs:cuff', xPlayer.source, item or Config.Commands.cuff.item)
    end, {
        allowConsole = false,
        returnPlayer = true,
        help = 'Handcuff the player next to you',
    })
end

if Config.Commands.hardcuff.enable then 
    MSK.RegisterCommand(Config.Commands.hardcuff.command, function(xPlayer, args, showError)
        local item = Config.Commands.hardcuff.jobs[xPlayer.job.name] or Config.Commands.hardcuff.item
        TriggerClientEvent('msk_handcuffs:hardcuff', xPlayer.source, item or Config.Commands.hardcuff.item)
    end, {
        allowConsole = false,
        returnPlayer = true,
        help = 'Hardcuff the player next to you',
    })
end

if Config.Commands.uncuff.enable then 
    MSK.RegisterCommand(Config.Commands.uncuff.command, function(xPlayer, args, showError)
        local item = Config.Commands.uncuff.jobs[xPlayer.job.name] or Config.Commands.uncuff.item
        TriggerClientEvent('msk_handcuffs:uncuff', xPlayer.source, item or Config.Commands.uncuff.item)
    end, {
        allowConsole = false,
        returnPlayer = true,
        help = 'Uncuff the player next to you',
    })
end

if Config.AnkleTracker.enable and Config.AnkleTracker.command and Config.AnkleTracker.command ~= 'false' then 
    MSK.RegisterCommand(Config.AnkleTracker.command, function(source, args, showError)
        TriggerClientEvent('msk_handcuffs:setAnkletracker', source)
    end, {
        allowConsole = false,
        help = 'Set Ankletracker to the player next to you',
    })
end

if Config.HeadBag.enable and Config.HeadBag.command and Config.HeadBag.command ~= 'false' then 
    MSK.RegisterCommand(Config.HeadBag.command, function(source, args, showError)
        TriggerClientEvent('msk_handcuffs:setHeadbag', source)
    end, {
        allowConsole = false,
        help = 'Set Headbag to the player next to you',
    })
end

if Config.Tape.enable and Config.Tape.command and Config.Tape.command ~= 'false' then 
    MSK.RegisterCommand(Config.Tape.command, function(source, args, showError)
        TriggerClientEvent('msk_handcuffs:setTape', source)
    end, {
        allowConsole = false,
        help = 'Set Tape to the player next to you',
    })
end