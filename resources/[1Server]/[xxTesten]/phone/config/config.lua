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
Config.DefaultContacts = {
  { name = "Mailbox", number = "mailbox" },
  { name = "Police", number = "police" },
  { name = "Medic", number = "medic" }
}

-- Kontakt-Freigabe (AirDrop-Stil)
-- Spieler koennen ihre Nummer + Handy-Namen an Handys in der Naehe senden.
Config.ContactShare = {
  range = 10.0,        -- Reichweite in Metern, in der Handys sichtbar sind
  requestTimeout = 60, -- Sekunden, bis eine Freigabe-Anfrage verfaellt
  cooldown = 3         -- Sekunden Wartezeit zwischen zwei Sendeversuchen
}

-- Klingelndes Handy fuer Umstehende
-- Spieler im Umkreis hoeren den Klingelton eines eingehenden Anrufs
-- (Lautstaerke nimmt mit der Entfernung ab). Klingelt das Handy nicht
-- (z.B. Akku leer), hoeren Umstehende auch nichts.
Config.RingSound = {
  enabled = true,
  distance = 15.0, -- Umkreis in Metern, in dem das Klingeln zu hoeren ist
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
    "police",
    "medic",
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

-- Prepaid-SIM-System
-- Spieler bekommen KEINE Nummer mehr automatisch. Sie muessen im Laden ein
-- SIM-Item kaufen und benutzen -> Item verschwindet, SIM (mit Nummer +
-- Startguthaben) landet automatisch im Handy (Einstellungen -> SIM-Karten).
-- Aufladekarten-Items laden Guthaben auf eine waehlbare SIM.
-- WICHTIG: Die Item-Namen muessen als Items im Inventar/Shop existieren!
Config.PrepaidSystem = {
  enabled = true,
  maxSims = 5, -- maximale Anzahl SIM-Karten pro Handy

  -- SIM-Karten Items: Item benutzen -> neue SIM mit Startguthaben
  simItems = {
    { item = "prepaid_sim_100", credit = 100.0, label = "Prepaid SIM (100$)" },
    { item = "prepaid_sim_150", credit = 150.0, label = "Prepaid SIM (150$)" },
  },

  -- Aufladekarten Items: Item benutzen -> SIM auswaehlen -> Guthaben drauf
  topupItems = {
    { item = "prepaid_card_50", credit = 50.0, label = "Guthabenkarte (50$)" },
    { item = "prepaid_card_100", credit = 100.0, label = "Guthabenkarte (100$)" },
  },
}

-- Batterie-System
-- Das Handy hat einen Akku, der sich ueber Spielzeit entlaedt. Bei 0% laesst sich
-- das Handy nicht mehr oeffnen und Anrufe/Benachrichtigungen kommen nicht mehr an.
-- Aufladen: Ladeitem benutzen (z.B. Powerbank) oder im Fahrzeug auf das
-- Ladesymbol (Blitz) in der Statusleiste klicken.
Config.BatterySystem = {
  enabled = true, -- komplettes Batterie-System ein-/ausschalten

  -- Akkulaufzeit: Minuten Spielzeit von 100% bis 0%
  fullBatteryMinutes = 600, -- Standard: 10 Stunden
  openDrainMultiplier = 2.0, -- Akku entlaedt sich x-fach so schnell, solange das Handy offen ist (1.0 = kein Unterschied)

  -- Anzeige-Farben in der Statusleiste
  orangeAt = 25, -- unter diesem Wert wird die Batterie-Anzeige orange
  redAt = 10, -- unter diesem Wert wird die Batterie-Anzeige rot

  lowBatteryNotifyAt = 10, -- einmalige Warnung, wenn der Akku unter diesen Wert faellt (0 = keine Warnung)

  -- Ladeitems: Item benutzen -> Akku wird um "percent" aufgeladen
  -- remove = true -> Item wird beim Benutzen verbraucht, false -> Item bleibt im Inventar
  -- WICHTIG: Die Item-Namen muessen als Items im Inventar/Shop existieren!
  chargeItems = {
    { item = "powerbank", percent = 50, remove = true, label = "Powerbank" },
    { item = "phone_charger", percent = 100, remove = true, label = "Ladegeraet" },
  },

  -- Laden im Fahrzeug: Ladesymbol in der Statusleiste anklicken (nur im Fahrzeug sichtbar)
  vehicleCharging = {
    enabled = true,
    percentPerMinute = 20.0, -- Ladegeschwindigkeit in % pro Minute
  },
}

-- Telefonzellen (Payphones)
Config.Payphone = {
  enabled = true,

  -- Props, die per ox_target benutzbar sind (beliebig erweiterbar)
  props = {
    "prop_phonebox_04",
    "prop_phonebox_02",
    "prop_phonebox_01a",
    "prop_phonebox_01c",
  },

  startingDigits = "444",       -- Vorwahl der Telefonzellen-Nummern (Rest wird zufaellig generiert)
  currency = "$",               -- Waehrungszeichen im Display
  costPerMinute = 5,            -- Bargeld-Kosten pro angefangene Minute
  insertAmounts = { 1, 5, 10 }, -- Betraege, die eingeworfen werden koennen
  maxCredit = 100,              -- maximales Guthaben in der Zelle
  refundRemaining = false,      -- true = Restguthaben wird beim Verlassen zurueckgegeben (Standard: kein Rueckgeld)

  ringTimeout = 25,             -- Sekunden, bis ein unbeantworteter Anruf endet
  ringDistance = 30.0,          -- Umkreis in Metern, in dem das Klingeln einer Zelle zu hoeren ist
  targetDistance = 2.0,         -- ox_target Interaktions-Distanz
  maxUseDistance = 3.0,         -- entfernt sich der Spieler weiter, wird aufgelegt/geschlossen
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

-- Polizei-Ortungssystem (Export)
-- Andere Ressourcen (z.B. Polizei-MDT/Dispatch) koennen ein Handy per Nummer
-- orten:  local loc = exports['phone']:locatePhone("555123456")
-- Es wird NICHT der exakte Standort zurueckgegeben, sondern ein zufaellig
-- versetzter Mittelpunkt + Umkreis. Der Spieler ist garantiert INNERHALB des
-- Kreises, aber nie exakt in dessen Mitte. Ist das Handy ausgeschaltet oder der
-- Akku leer, schlaegt die Ortung fehl (reason = "phoneOff").
Config.PoliceTracking = {
  enabled = true,
  radius = 150.0,        -- Umkreis in Metern, den der Anfragende angezeigt bekommt
  refreshInterval = 20,  -- Sekunden, bis der versetzte Mittelpunkt neu ausgewuerfelt wird
                         -- (verhindert Triangulation durch schnelles Mehrfach-Abfragen)
}

-- Handy an-/ausschalten
-- Spieler koennen ihr Handy komplett ausschalten (Einstellungen -> System ->
-- "Ausschalten", per Slide-to-Power-Off). Ein ausgeschaltetes Handy empfaengt
-- keine Anrufe/Benachrichtigungen und ist fuer die Polizei-Ortung nicht
-- auffindbar. Drueckt man die Oeffnen-Taste, faehrt das Handy mit einem schwarzen
-- Power-Screen heraus (Einschalt-Button in der Mitte) -> Klick startet die
-- Boot-Animation.
Config.PowerSystem = {
  enabled = true,
  persistOff = true, -- true = ausgeschaltetes Handy bleibt nach Relog/Neustart aus (KVP pro Geraet)
}