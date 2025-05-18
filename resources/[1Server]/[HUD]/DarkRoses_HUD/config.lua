Config = {}

Config.Locale = 'de' -- en or de

-- set to true if you want to use the /togglehud command

Config.usecommand = true

-- set to true if you want to use the helth bar from the hud 

Config.useheartbar = true

-- Only Set to true if you use MyCarMilage

Config.useMilage = true

-- choose your Voice Plugin

Config.VoicePlugin = 'Yaca' --SaltyChat or PMA or Yaca

-- Seatbelt Configuration
Config.UseSeatbelt = true
Config.SeatbeltKey = 'G' -- Key to toggle seatbelt
Config.EjectVelocity = 35.0 -- Minimum velocity to eject player if not wearing seatbelt (km/h)
Config.EjectDeceleration = 1.0 -- Minimum deceleration required for ejection to occur
Config.EjectChance = 0.9 -- Chance of being ejected (0.0 to 1.0)
Config.SeatbeltNotification = true -- Show notifications for seatbelt status

-- Blutgruppen-Konfiguration
Config.BloodTypes = {
    [1] = {name = "A+", textColor = "#e74c3c", percentage = 35}, -- 35% der Bevölkerung
    [2] = {name = "A-", textColor = "#c0392b", percentage = 6},  -- 6% der Bevölkerung
    [3] = {name = "B+", textColor = "#3498db", percentage = 8},  -- 8% der Bevölkerung
    [4] = {name = "B-", textColor = "#2980b9", percentage = 2},  -- 2% der Bevölkerung
    [5] = {name = "AB+", textColor = "#9b59b6", percentage = 3}, -- 3% der Bevölkerung
    [6] = {name = "AB-", textColor = "#8e44ad", percentage = 1}, -- 1% der Bevölkerung
    [7] = {name = "0+", textColor = "#2ecc71", percentage = 38}, -- 38% der Bevölkerung
    [8] = {name = "0-", textColor = "#27ae60", percentage = 7}   -- 7% der Bevölkerung
}

-- set your Yaca Voice Ranges
Config.YacaRangeMuted = true
Config.YacaRange1 = 1
Config.YacaRange2 = 2
Config.YacaRange3 = 3
Config.YacaRange4 = 4
Config.YacaRange5 = 5
Config.YacaRange6 = 6
Config.YacaRange7 = 7
Config.YacaRange8 = 8
Config.YacaRange9 = 9
Config.YacaRange10 = 10
Config.YacaRange11 = 11
Config.YacaRange12 = 12
Config.YacaRange13 = 13
Config.YacaRange14 = 14
Config.YacaRange15 = 15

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
        ['Togglehudon'] = 'Hud angeschaltet',
        ['Togglehudoff'] = 'Hud ausgeschaltet',
        ['LowHunger'] = 'Du bist hungrig du solltest bald etwas essen',
        ['LowThirst'] = 'Du bist durstig du solltest bald etwas Trinken',
        ['SeatbeltOn'] = 'Gurt angelegt',
        ['SeatbeltOff'] = 'Gurt abgelegt',
        ['EjectedFromVehicle'] = 'Du wurdest aus dem Fahrzeug geschleudert!',
        ['SeatbeltBlocking'] = 'Du musst den Sicherheitsgurt lösen, bevor du aussteigen kannst',
        ['NoSeatbeltAvailable'] = 'In diesem Fahrzeug ist kein Sicherheitsgurt verfügbar'
    },
    ['en'] = {
        ['Togglehudon'] = 'Toggled Hud ~g~On',
        ['Togglehudoff'] = 'Toggled Hud ~r~Off',
        ['LowHunger'] = '~y~You are hungry you should eat something soon',
        ['LowThirst'] = '~y~You are thirsty you should drink something soon',
        ['SeatbeltOn'] = '~g~Seatbelt fastened',
        ['SeatbeltOff'] = '~r~Seatbelt unfastened',
        ['EjectedFromVehicle'] = '~r~You were ejected from the vehicle!',
        ['SeatbeltBlocking'] = 'You must unbuckle your seatbelt before exiting the vehicle',
        ['NoSeatbeltAvailable'] = 'This vehicle does not have a seatbelt available'
    },
}