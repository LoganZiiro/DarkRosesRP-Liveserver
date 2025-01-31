Config = {}

Config.Locale = 'de' -- en or de

-- set to true if you want to use the /togglehud command

Config.usecommand = true

-- set to true if you want to use the helth bar from the hud 

Config.useheartbar = false

-- Only Set to true if you use MyCarMilage

Config.useMilage = true

-- choose your Voice Plugin

Config.VoicePlugin = 'SaltyChat' --SaltyChat or PMA

-- set your Saltychat Voice Ranges

Config.Saltyvoicerange1 = 1
Config.Saltyvoicerange2 = 3
Config.Saltyvoicerange3 = 8
Config.Saltyvoicerange4 = 15

-- set your PMA Voice Ranges

Config.PMAvoicerange1 = 1.5
Config.PMAvoicerange2 = 3
Config.PMAvoicerange3 = 6

-- Change the Translation

Translation = {
    ['de'] = {
        ['Togglehudon'] = 'Hud ~g~angeschaltet',
        ['Togglehudoff'] = 'Hud ~r~ausgeschaltet',
        ['LowHunger'] = '~y~Du bist hungrig du solltest bald etwas essen',
        ['LowThirst'] = '~y~Du bist durstig du solltest bald etwas Trinken'
    },
    ['en'] = {
        ['Togglehudon'] = 'Toggled Hud ~g~On',
        ['Togglehudoff'] = 'Toggled Hud ~r~Off',
        ['LowHunger'] = '~y~You are hungry you should eat something soon',
        ['LowThirst'] = '~y~You are thirsty you should drink something soon'
    },
}