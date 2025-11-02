
-- desired language (available by default: en (English), de (German))
language = "de"

-- choose your menu(s)
useContextMenu = false
useNativeUI = true

-- use ox_target for keymaker interaction (requires ox_target resource)
useOxTarget = true

-- command text for (un)locking a vehicle
--lockCommand = false

-- command text for opening the key inventory
--keyMenuCommand = false

-- maximum distance for the remote door (un)locking to work
lockDistance = 15.0

-- maximum distance between the player and ContextMenu interaction point
maxDistance = 5.0

-- maximum number of items before separating into pages (only affects ContextMenu)
subCategoryThreshhold = 10

-- if temp keys should be shown in the key inventory
showTempKeysInMenu = true

-- keymaker peds
Keymakers = {
	{
		model = `s_m_m_autoshop_01`,
		position = vector3(164.06, -1807.19, 28.32),
		heading = 318.0
	},
}

-- allows vehicle owners to give away their vehicles to other players
enableGiveAwayVehicle = true

-- costs for keymaker
newKeyCosts			= 500
exchangeLocksCosts	= 5000

-- define job vehicles like this (this acts as a key for those vehicles)
--   models in ``
--   either exact plates or just a string that should be in the vehicles plate
--     e.g. "LSPD" will let a police officer lock/unlock any vehicle with the plate "LSPD1337" or "13LSPD37"
JobVehicles = {
	["police"] = {
		models = {
			`police`,
			`pbus`,
		},
		plates = {
			"LSPD",
			"POL",
		},
		ranks = {
			["sheriff"] = {
				models = {
					`policeb`,
				},
				plates = {
					"SHERIFF",
					"POL",
				}
			},
		}
	},
}

-- exclude vehicle models from keymaker
modelBlacklist = {
	--`bison`,
}

