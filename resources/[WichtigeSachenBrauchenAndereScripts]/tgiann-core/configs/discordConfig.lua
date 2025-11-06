-- Don't share the bot token with anyone
configCore.discordConfig = {
    guildId = '1325212825634734272',               -- Set to the ID of your guild
    botToken = 'MTMyODAxMTQ3Mjc5MzUwMTcwNg.GC_eCt.Qql60VseJI2acAvirqDrUEr-F4wWe1TEIn_VOM',              -- Search google "How to get discord bot token"
    cacheDiscordRoles = true,   -- true to cache player roles, false to make a new Discord Request every time
    cacheDiscordRolesTime = 60, -- if CacheDiscordRoles is true, how long to cache roles before clearing (in seconds)
}

configCore.discordLog = {
    name = "Dark Roses",
    avatar = "",
}
