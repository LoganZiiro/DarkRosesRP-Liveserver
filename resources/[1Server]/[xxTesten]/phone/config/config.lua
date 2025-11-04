Config = {}
Config.DebugMode = false

-- Framework Features
Config.UsingESX = true -- support for esx framework
Config.UsingQB = false -- support for qbcore framework
Config.RequireItem = false -- checks if player has `phone` item
Config.MultiCharacterSupport = true -- esx-multicharacter/qb-multicharacter

-- Main
Config.OpenKey = "f1" -- open key (gta keybind)
Config.AnswerCallKey = "f5" -- answer call key (gta keybind)
Config.StopCallKey = "f6" -- stop call key (gta keybind)
Config.MuteCallKey = "f7" -- mute/unmute call key (gta keybind)
Config.WalkWhenOpen = true -- allows the player to walk when the phone is open
Config.PhoneModel = "prop_npc_phone" -- change the phone prop the player holds
Config.OpenPhoneWhilstDead = true -- allows the player to open phone whilst dead
Config.VOIP = "yaca" -- supported: pma-voice/mumblevoip/saltychat/yaca | default: "pma-voice"
Config.StartingDigits = "555" -- the starting digits for phone number (max 4) (example: 111234421) | default: "111"
Config.SaveInterval = 10 -- how often should the phone save data to database (minutes) | default: 10
Config.MaxAccountsPerApp = 2 -- how many accounts can the user create per app, put 0 for unlimited | default: 2

-- Camera (Zipline Configuration)
-- Zipline server URL (e.g., "https://your-zipline-server.com")
Config.ZiplineServerURL = "https://files.darkroses-rp.de/"
-- Zipline API token for authentication
Config.ZiplineApiToken = "MTc1ODkzMzg4NTg2Ng==.N2IxMzQyOWZiNmI5OWE4NjU5YTFiM2VhZWNkMmE2ODkuNWFiMjBiNGQ1MDBkYWEzY2E5MjE3Y2NiNTliOTQ1Njk3ZDBmMGRhMDE1ZTVhNjQ1YTIxODUwMGI2NDRhOGQ3NGE0OTM0NGVhOTQ4MzA0NjhlMmU5Yjg0OGQ5ZjA0MWQ2ZjdiMDg2YWVhMmE5ZDc4MWNjYzY2NjI5MWRlZTg1MTRkMTU0MGM2MWNiZTEwNTQyNDA3ODdlMWY2MzVjYTBmNg=="
-- Optional: Folder ID for organizing uploads
Config.ZiplineFolderId = "cmg1iztta000701mte0li3bb4"

-- Voicemail (Zipline Configuration)
-- Zipline server URL for voicemails (can be different from camera)
Config.VoicemailZiplineServerURL = "https://files.darkroses-rp.de/"
-- Zipline API token for voicemails (using same as camera)
Config.VoicemailZiplineApiToken = "MTc1ODkzMzg4NTg2Ng==.N2IxMzQyOWZiNmI5OWE4NjU5YTFiM2VhZWNkMmE2ODkuNWFiMjBiNGQ1MDBkYWEzY2E5MjE3Y2NiNTliOTQ1Njk3ZDBmMGRhMDE1ZTVhNjQ1YTIxODUwMGI2NDRhOGQ3NGE0OTM0NGVhOTQ4MzA0NjhlMmU5Yjg0OGQ5ZjA0MWQ2ZjdiMDg2YWVhMmE5ZDc4MWNjYzY2NjI5MWRlZTg1MTRkMTU0MGM2MWNiZTEwNTQyNDA3ODdlMWY2MzVjYTBmNg=="
-- Optional: Folder ID for voicemails (using same as camera for now)
Config.VoicemailZiplineFolderId = "cmg2chroj001901mtc48brlek"

-- Default Contacts (players cannot remove/edit)
-- name = Label
-- number = QB/ESX Job Name
-- connectToDispath = connect to dispatch app
Config.DefaultContacts = {
  { name = "Mailbox", number = "mailbox", connectToDispatch = false },
  { name = "Police", number = "police", connectToDispatch = true },
  { name = "Medic", number = "medic", connectToDispatch = true }
}

-- Ringtones
-- Add ringtones in dist/sounds/ringtones & public/sounds/ringtones
-- id = Unique ID
-- file = Ringtone file
-- label
Config.Ringtones = {
  { id = "default", file = "ringtones/rick.mp3", label = "Rick" },
  { id = "boujee", file = "ringtones/boujee.mp3", label = "Boujee" },
  { id = "discord", file = "ringtones/discord.mp3", label = "Discord" },
}

-- Default Backgrounds
-- Add backgrounds in dist/backgrounds & public/backgrounds
Config.DefaultBackgrounds = { "default.jpg", "city.gif", "landschaft.jpg", "ride.gif", "landschaft_2.jpg", "maple_leaves.gif" }

-- Saving (server cache)
Config.SaveAds = false
Config.SaveTweets = false -- saves last 30 tweets
Config.SaveTor = true

-- Balance System
Config.BalanceSystem = {
  enabled = true, -- enable/disable balance system
  
  -- Cost settings
  callCostPerMinute = 5.0, -- cost per minute for calls (will be rounded up)
  smsCost = 2.0, -- cost per SMS
  
  -- Free numbers (e.g., emergency services)
  freeNumbers = {
    "police", -- Police dispatch
    "medic", -- Medical dispatch
    "911", -- Emergency number
    "112" -- Emergency number
  },
  
  -- Starting balance for new players
  startingBalance = 100.0,
  
  -- Notifications
  lowBalanceWarning = 20.0, -- warn when balance is below this amount
  insufficientBalanceMessage = "Insufficient balance",
  callEndedDueToBalanceMessage = "Call ended - insufficient balance",
  balanceDeductedMessage = "Balance deducted: $%s"
}

-- Mailbox System
Config.MailboxSystem = {
  enabled = true, -- enable/disable mailbox system
  
  -- Voicemail settings
  voicemailEnabled = true, -- enable voicemail recording
  voicemailTimeout = 10, -- seconds before voicemail starts
  
  -- SMS settings for missed calls
  sendMissedCallSMS = true, -- send SMS when call is missed
  missedCallSMSMessage = "Sie haben einen verpassten Anruf von %s um %s.",
  
  -- Voicemail storage
  maxVoicemails = 50, -- maximum voicemails per player
  voicemailMaxDuration = 120, -- maximum voicemail duration in seconds
}