-- Insert you Discord Webhook here
local webhookLink = ""

sendDiscordLog = function(xPlayer, xTarget, action)
	if not Config.DiscordLog then return end
	local desc = ''

	if action == 'cuff' then
		desc = ('**%s (ID: %s)** has cuffed **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	elseif action == 'hardcuff' then 
		desc = ('**%s (ID: %s)** has hardcuffed **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	elseif action == 'uncuff' then 
		desc = ('**%s (ID: %s)** has uncuffed **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	end

	local botColor = Config.botColor
	local botName = Config.botName
	local botAvatar = Config.botAvatar
	local title = "MSK Handcuffs"
	local description = desc
	local fields = {
		{name = "Name", value = ('%s (ID: %s)'):format(xPlayer.name, xPlayer.source), inline = true},
		{name = "Target", value = ('%s (ID: %s)'):format(xTarget.name, xTarget.source), inline = true},
	}
	local footer = {
		text = "© MSK Scripts", 
		link = "https://i.imgur.com/PizJGsh.png"
	}
	local time = "%d/%m/%Y %H:%M:%S" -- format: "day/month/year hour:minute:second"

	MSK.AddWebhook(webhookLink, botColor, botName, botAvatar, title, description, fields, footer, time)
end

sendAnkleTrackDiscordLog = function(xPlayer, xTarget, activated)
	if not Config.DiscordLog then return end
	local desc = ''

	if activated then
		desc = ('**%s (ID: %s)** activated the AnkleTracker on **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	else
		desc = ('**%s (ID: %s)** deactivated the AnkleTracker on **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	end

	local botColor = Config.botColor
	local botName = Config.botName
	local botAvatar = Config.botAvatar
	local title = "MSK Handcuffs"
	local description = desc
	local fields = {
		{name = "Name", value = ('%s (ID: %s)'):format(xPlayer.name, xPlayer.source), inline = true},
		{name = "Target", value = ('%s (ID: %s)'):format(xTarget.name, xTarget.source), inline = true},
	}
	local footer = {
		text = "© MSK Scripts", 
		link = "https://i.imgur.com/PizJGsh.png"
	}
	local time = "%d/%m/%Y %H:%M:%S" -- format: "day/month/year hour:minute:second"

	MSK.AddWebhook(webhookLink, botColor, botName, botAvatar, title, description, fields, footer, time)
end

sendHeadbagDiscordLog = function(xPlayer, xTarget, activated)
	if not Config.DiscordLog then return end
	local desc = ''

	if activated then
		desc = ('**%s (ID: %s)** put on a Headbag on **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	else
		desc = ('**%s (ID: %s)** put off the Headbag on **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	end

	local botColor = Config.botColor
	local botName = Config.botName
	local botAvatar = Config.botAvatar
	local title = "MSK Handcuffs"
	local description = desc
	local fields = {
		{name = "Name", value = ('%s (ID: %s)'):format(xPlayer.name, xPlayer.source), inline = true},
		{name = "Target", value = ('%s (ID: %s)'):format(xTarget.name, xTarget.source), inline = true},
	}
	local footer = {
		text = "© MSK Scripts", 
		link = "https://i.imgur.com/PizJGsh.png"
	}
	local time = "%d/%m/%Y %H:%M:%S" -- format: "day/month/year hour:minute:second"

	MSK.AddWebhook(webhookLink, botColor, botName, botAvatar, title, description, fields, footer, time)
end

sendTapeDiscordLog = function(xPlayer, xTarget, activated)
	if not Config.DiscordLog then return end
	local desc = ''

	if activated then
		desc = ('**%s (ID: %s)** put on a Tape on **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	else
		desc = ('**%s (ID: %s)** put off the Tape on **%s (ID: %s)**'):format(xPlayer.name, xPlayer.source, xTarget.name, xTarget.source)
	end

	local botColor = Config.botColor
	local botName = Config.botName
	local botAvatar = Config.botAvatar
	local title = "MSK Handcuffs"
	local description = desc
	local fields = {
		{name = "Name", value = ('%s (ID: %s)'):format(xPlayer.name, xPlayer.source), inline = true},
		{name = "Target", value = ('%s (ID: %s)'):format(xTarget.name, xTarget.source), inline = true},
	}
	local footer = {
		text = "© MSK Scripts", 
		link = "https://i.imgur.com/PizJGsh.png"
	}
	local time = "%d/%m/%Y %H:%M:%S" -- format: "day/month/year hour:minute:second"

	MSK.AddWebhook(webhookLink, botColor, botName, botAvatar, title, description, fields, footer, time)
end