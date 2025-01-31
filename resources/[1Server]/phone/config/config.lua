Config = {}
Config.DebugMode = false

-- Framework Features
Config.UsingESX = true -- support for esx framework
Config.UsingQB = false -- support for qbcore framework
Config.RequireItem = true -- checks if player has `phone` item
Config.MultiCharacterSupport = true -- esx-multicharacter/qb-multicharacter

-- Main
Config.OpenKey = "f1" -- open key (gta keybind)
Config.AnswerCallKey = "PAGEUP" -- answer call key (gta keybind)
Config.StopCallKey = "PAGEDOWN" -- stop call key (gta keybind)
Config.WalkWhenOpen = true -- allows the player to walk when the phone is open
Config.PhoneModel = "prop_npc_phone" -- change the phone prop the player holds
Config.OpenPhoneWhilstDead = false -- allows the player to open phone whilst dead
Config.VOIP = "saltychat" -- supported: pma-voice/mumblevoip/saltychat | default: "pma-voice"
Config.StartingDigits = "555" -- the starting digits for phone number (max 4) (example: 111234421) | default: "111"
Config.SaveInterval = 10 -- how often should the phone save data to database (minutes) | default: 10
Config.MaxAccountsPerApp = 2 -- how many accounts can the user create per app, put 0 for unlimited | default: 2

-- Camera (Get an API Key from https://api.imgbb.com/)
-- for devs: head over to web/src/lib/cam.js to create your own logic
Config.ImgBBProviderKey = "389dd5dee40bf16cacece6fc591e1b2b"

-- Default Contacts (players cannot remove/edit)
-- name = Label
-- number = QB/ESX Job Name
-- connectToDispath = connect to dispatch app
Config.DefaultContacts = {
  { name = "Justiz", number = "910", connectToDispatch = false },
  { name = "LS Motors", number = "101", connectToDispatch = false },
  { name = "The Town Bar & Grill", number = "6969", connectToDispatch = false },
  { name = "Benny Motorworks", number = "55555", connectToDispatch = false },
  { name = "Wheelers Heelers", number = "8813", connectToDispatch = false },
  { name = "Secret Service Los Santos", number = "55527166", connectToDispatch = false },
  { name = "Reaper Bikes", number = "666", connectToDispatch = false },
  { name = "Jayden Specter", number = "555212121", connectToDispatch = false },
}

-- Ringtones
-- Add ringtones in dist/sounds/ringtones & public/sounds/ringtones
-- id = Unique ID
-- file = Ringtone file
-- label
Config.Ringtones = {
  { id = "default", file = "ringtones/default.mp3", label = "Default" },
  { id = "Cantina_Band", file = "ringtones/Cantina_Band.mp3", label = "Cantina Band" },
  { id = "Gangsta_Paradise", file = "ringtones/Gangsta_Paradise.mp3", label = "Gangsta Paradise" },
  { id = "Sailor_Moon", file = "ringtones/Sailor_Moon.mp3", label = "Sailor Moon" },
  { id = "Shahmen_Mark", file = "ringtones/Shahmen_Mark.mp3", label = "Shahmen Mark" },
  { id = "XXXTENTACION_RIP_Roach", file = "ringtones/XXXTENTACION_RIP_Roach.mp3", label = "RIP Roach" },
}

-- Default Backgrounds
-- Add backgrounds in dist/backgrounds & public/backgrounds
Config.DefaultBackgrounds = { "default.jpg", "default.gif" }

-- Saving (server cache)
Config.SaveAds = true
Config.SaveTweets = true -- saves last 30 tweets
Config.SaveTor = true