Config = {}

Config.MenuOptions = {
	lock				= true,

	doorMenu			= true,
	enterClosestSeat	= true,
	openWindows			= true,

	engine				= true,

	headlights			= true,
	neonlights			= true,

	radio				= true,

	alarm				= true,

	shuffleSeat			= false,

	hydraulics			= true,

	extras				= true,

	-- only in admin menu
	delete				= true,
	restore				= true,
	setOnWheels			= true
}

-- max distance for the menu to open (in meters)
Config.maxDistance = 5.0

-- set this to true if you are using ESX or QB
Config.useESX	= true
Config.useQB	= false

-- set this to true if you want specific groups to be able to use administrative related 
-- options to be shown (e.g. delete a vehicle)
Config.useAsAdminMenu = true

-- list of groups that are allowed to use the administrative functions
Config.allowedGroups = { "superadmin", "admin", "god" }

-- if players cannot exit locked vehicles
Config.cannotExitLockedVehicle	= true

-- if vehicle can be locked by button press (can be defined below)
Config.lockButton				= true

-- if driver can control the vehicles indicators
Config.canControlIndicators		= true

-- if auto shuffle to driver seat should be disabled
Config.disableAutoShuffle		= true

-- if players can shuffle to the next free seat (button can be defined below)
Config.canShuffleToFreeSeat		= false

-- if players should only be able to toggle the engine on owned vehicles (or key owners when using VehicleKeyChain)
Config.canOnlyToggleEngineOnOwnedVehicles = false

-- keeps the engine on when exiting a vehicle
Config.keepEngineOn				= true

-- keeps the engine off when entering a Vehicle
Config.keepEngineOff			= true

-- automatically turns on the engine when accelerating/reversing
Config.engineOnByAccelerating	= false

-- turn engine on via button press
Config.engineOnByButton			= true

-- disable air controls
Config.cannotUseAirControls		= true

-- disable rolling the vehicle when on the back
Config.cannotAutoRollVehicle	= true

-- if players can flip their vehicles from outside (walking against it)
Config.canFlipVehicle			= false

-- multiplier for the flipping force
--   needs playing around
--   0.5 is enough for two players and a small car
--   1.0 is enough to do it solo
--   higher for more strength
Config.flipForceMultiplier		= 0.5

-- controls (https://docs.fivem.net/docs/game-references/controls/)
Config.Controls = {
	-- left/right indicator
	LeftIndicator	= 174,
	RightIndicator	= 175,

	-- shuffle to next seat (hold button)
	Shuffle			= false,

	-- lock Vehicle
	Lock			= 182,

	-- toggle engine
	EngineButton	= 301,

	-- flip vehicle (hold button)
	FlipVehicle		= 51,

	-- do not change these:
	Accelerate		= 71,
	Brake			= 72
}

-- translation
Config.Strings = {
    lockstatus            = "Lockstatus",
    locked                = "Abgeschlossen",
    unlocked            = "Aufgeschlossen",

    doorsAndSeats        = "Türen und Sitze",
    enterClosestSeat    = "Sitzplatz besetzen",
    allDoors            = "Alle Türen",
    doors = {
                          "Fahrer",
                          "Beifahrer",
                          "Beifahrer hinten links",
                          "Beifahrer hinten rechts",
                          "Motorhaube",
                          "Kofferraum",
                          "Extra 1",
                          "Extra 2"
    },

    windows                = "Fenster",
    windowNames = {
                          "Fahrer Tür",
                          "Beifahrer Tür",
                          "Linke hintere Tür",
                          "Rechte hintere Tür"
    },

    toggleEngine        = "Motor ein/ausschalten",

    toggleHeadlights    = "Scheinwerfer ein/ausschalten",
    toggleNeons            = "Neonlichter ein/ausschalten",

    radioSubmenu        = "Radio",
    radioStation        = "Radiosender auswählen",
    radioLoud            = "Radio Lautstärke ändern",

    toggleAlarm            = "Alarm ein/ausschalten",

    shuffleSeat            = "Sitz wechseln",

    hydraulicsSubmenu    = "Hydraulik",
    hydraulicControls = {
        raiseLower        = "Alle",
        front            = "Vorne",
        rear            = "Hinten",
        left            = "Links",
        right            = "Rechts",
        wheels            = "Räder",
        wheel            = "Rad",
    },

    extrasSubmenu        = "Extras",
    extra                = "Extra",

    adminMenu            = "Admin Menü",
    deleteVehicle        = "DV",
    restoreVehicle        = "Reparieren",
    setOnWheels            = "Auf die Räder drehen",

    unlockedNotif        = "Fahrzeug aufgeschlossen",
    lockedNotif            = "Fahrzeug verschlossen",

    flipVehicle            = "Halte ~INPUT_CONTEXT~ gedrückt, um zu versuchen, das Fahrzeug zu wenden."
}