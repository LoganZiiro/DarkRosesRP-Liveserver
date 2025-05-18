Config = {
    SaltyChatVersion = 2, -- 1 = 2.0 -> 2.x.x | 2 = 3.0 -> 3.x.x

    ErrorsMsgs = { -- Error Messages for every state currently only working for saltychat version over 3.0!
        [-1] = 'Teamspeak nicht gestartet',
        [0] = 'Teamspeak gestartet. Falscher Teamspeak Server',
        [3] = 'Ab in den Ingame Wartebreich mit dir',
        ["muted"] = 'Du hast dein Sound gemutet'
    },

    UI_Settings = {
        ErrorLabel = "Yaca Voice Fehler",
        ErrorMsg = "Du brauchst das TeamSpeak3 und das Yaca Voice Plugin",

        SubText = "Joine auf unseren Teamspeak um zu spielen.",

        DiscordLabel = "Discord",
        DiscordCleanURL = "discord.gg/zJJmmpvkzy",
        DiscordClickURL = "https://discord.gg/zJJmmpvkzy",

        Ts3Label = "Teamspeak",
        Ts3 = "NeonLight"
    }
}