Config = {}
----------------------------------------------------------------
Config.Debug = true
Config.Locale = 'de'
Config.VersionChecker = false
----------------------------------------------------------------
-- Add the Webhook Link in server_discordlog.lua
Config.DiscordLog = false
Config.botColor = "6205745" -- https://www.mathsisfun.com/hexadecimal-decimal-colors.html
Config.botName = "MSK Scripts"
Config.botAvatar = "https://i.imgur.com/PizJGsh.png"
Config.botTitle = "MSK SaveCoordMenu"
----------------------------------------------------------------
Config.ESX = 'legacy' -- Set to '1.1' or legacy // 'legacy' is recommended
Config.Command = 'openAdminMenu' -- Command to open the NativeUI
Config.Ranks = {'superadmin', 'admin'} -- Groups that can use the Command

Config.DefaultCoords = {
    {rank = 'superadmin', name = 'Admin Map', coords = {x = -3485.9868, y = -4120.0557, z = 801.0087}},
}

-- Export um das Menu durch ein anderes Menü zu öffnen:
-- exports["msk_saveCoordMenu"]:openSaveCoordMenu()