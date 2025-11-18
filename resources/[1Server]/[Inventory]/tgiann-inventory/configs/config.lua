--[[
    - this script needs tgiann-core script to work, you can download the script from your keymaster account
      Start tgiann-core script after es_extented/qb-core script and before tgiann-* scripts
      Adjust the tgiann-core config file according to the framework you are using

    Docs: https://tgiann.gitbook.io/tgiann/scripts/tgiann-inventory
	Other Language Files: https://discord.com/channels/813192868906532905/1307000341547454595 (Discord > Translations Thread)
]]

tgiCoreExports                        = exports["tgiann-core"]
config                                = tgiCoreExports:getConfig()

-- The config.locale value is retrieved from tgiann-core.
config.locale.symbol                  = "$"

-- Recommendation:
-- It is recommended to use the needRegisterStash setting or disableClientOpenInventory setting to true.
-- If needRegisterStash is true, inventories not registered by the client cannot be opened
-- If disableClientOpenInventory is true, the client will not be able to trigger openinventory events or exports, so cheaters will not be able to open inventories on client side.
-- if you activate these two settings, you should edit all your scripts and move the openinventory exports or events to the server side.
-- while doing this, you must first register the inventory with register stash and write extra protections in your server side event that opens the inventory.
-- for example, if it is a police stash, checking the player's job first is an extra precaution against cheaters.
config.needRegisterStash              = false -- When true, the inventory must be registered with RegisterStash for stash and craft inventories. if the inventory is not registered. you cannot open the inventory with openInventory
config.disableClientOpenInventory     = {
	disabled = false,                         -- When true, openinventory events and exports triggered from client will not work
	ignoreTypeList = {                        -- When the type is in this list, it will not be disabled
		glovebox = true,                      -- Don't remove this
		trunk = true,                         -- Don't remove this
		drop = true,                          -- Don't remove this
		--crafting = true,
		--shop = true
	}
}

-- https://docs.fivem.net/docs/scripting-manual/working-with-events/triggering-events/#triggering-latent-server-events
config.latentEvent                    = {
	-- If you are having a problem with items being invisible when you move them in your inventory, set this to false.
	-- If your inventory is opening slowly, there is a very long string or json value in your inventory data. The script sends this long string value or JSON value in parts, which is why the inventory is opening slowly.
	active = true,
	-- Latent events take an extra paramater 'bps' which stands for 'bytes per second', this defines how fast it should send data to the server. If 'bps' is set to -1 or 0 - default bps of 25000 will be applied.
	bps = 100000
}

config.moneyAsItem                    = { -- https://docs.tgiann.com/scripts/tgiann-inventory/how-do-money-as-item
	active = true,
	items = {
		-- item name / money type
		qb = { -- for qb and qbox
			money_item = "cash",
			-- black_money  = "black_money" -- for black money
		},
		esx = { -- for esx
			money_item = "money",
			black_money  = "black_money" -- for black money
		},
	}
}

config.blockWeaponWheel               = true  -- If you don't have a script that blocks weaponwheel make it true, if you do have a script than false
config.preventHandWeaponChangingSlots = true  -- prevents the player from changing the slot of the weapon they are using
config.showItemLabelOnMainInventory   = false -- turn on/off the label of items in the main inventory
config.accessDropWhenInVehicle        = false -- if true, players can drop items and access drop inventory while in the vehicle
config.kickPlayerWhenHackingDatected  = false -- if true, the player will be kicked when the inventory hack is detected (U can edit ban function from editable)
config.autoEmote                      = true  -- if true, the player will automatically me and do the emote when the trunk etc is opened
config.inventorySaveTime              = 10    -- How often should updated inventory data be saved to the database? (Minute)
config.createDropWhenPlayerFull       = true  -- if true, when the player is full, the item will be dropped to the ground (only work with AddItem export)

-- false -  "serverid" -  "citizenid"
-- citizenid: QB: citizenid, ESX: identifier
config.contextGiveItemId              = "serverid"
config.contextGiveShowPlayerName      = false -- if true, the player name will be shown in the context menu when giving an item to another player

config.searchPlayer                   = {
	askTarget = {
		active = true, -- If true, when a player is searched, a request is sent to the other player to accept the search.		
		keys = {
			accept = { key = 246, label = "Z" },
			cancel = { key = 249, label = "N" },
		}
	},
	animation = {
		active = true, -- If true, the target player should play one of the following animations. if it's not playing one of the animations, it can't be searched.
		list = {  -- animation list
			{ name = "missminuteman_1ig_2", anim = "handsup_base", },
			{ name = "mp_arresting",        anim = "idle", },
		},
	},
	deadPlayer = true,  -- if true, the player can be searched while dead.
	needArmWeapon = false, -- if true, the player must have a weapon in their hand to search another player.
}

config.openMaxDistance                = {
	player = 5, -- The distance the player can open the other player inventory
	trunk = 10, -- The distance the player can open the trunk
	other = 20, -- The distance the player can open any other inventory (stash, shop, etc) (For this to work, the coords value must be defined before with register exports or during inventory opening.)
}

config.defaultSettings                = {
	blurbg = true, -- Sets the background blur setting of the player entering the server for the first time to the value in config.
	blurMenu = false, -- Sets the menu background blur setting of the player entering the server for the first time to the value in config. (causes these players to make the screen flicker)
	character = true, -- Sets the character visibility setting for the first player to enter the server to the value in config.

	-- if you leave only one color the player will not change the color of the ui
	-- if you are using tgiann-lumihud this setting will not work. colors will be changed from the /hud menu of lumihud
	-- only use hex color
	defaultColors = {
		{ label = "Green",              background = config.defaultColor.background, color = config.defaultColor.color }, -- The first index is set as the default color of the inventory.
		{ label = "Lime Green",         background = "#32CD32",                      color = "#252525" },
		{ label = "Sea Green",          background = "#2E8B57",                      color = "#fff" },
		{ label = "Bright Blue",        background = "#00BFFF",                      color = "#252525" },
		{ label = "Electric Blue",      background = "#7DF9FF",                      color = "#252525" },
		{ label = "Neon Red",           background = "#FF073A",                      color = "#fff" },
		{ label = "Electric Red",       background = "#FF3333",                      color = "#fff" },
		{ label = "Neon Orange",        background = "#FF4500",                      color = "#fff" },
		{ label = "Bright Orange",      background = "#FFA500",                      color = "#252525" },
		{ label = "Fluorescent Yellow", background = "#CCFF00",                      color = "#252525" },
		{ label = "Hot Pink",           background = "#FF69B4",                      color = "#fff" },
		{ label = "Deep Pink",          background = "#FF1493",                      color = "#fff" },
		{ label = "Fuchsia",            background = "#FF00FF",                      color = "#fff" },
		{ label = "Violet",             background = "#8A2BE2",                      color = "#fff" },
		{ label = "Plum",               background = "#DDA0DD",                      color = "#252525" },
		{ label = "Lavender",           background = "#E6E6FA",                      color = "#252525" },
		{ label = "Light Green",        background = "#90EE90",                      color = "#252525" },
		{ label = "Light Blue",         background = "#ADD8E6",                      color = "#252525" },
		{ label = "Golden",             background = "#FFD700",                      color = "#252525" },
		{ label = "Cobalt Blue",        background = "#0047AB",                      color = "#fff" },
		{ label = "Rose Red",           background = "#FFC0CB",                      color = "#252525" },
		{ label = "Peach",              background = "#FFDAB9",                      color = "#252525" },
		{ label = "Copper",             background = "#B87333",                      color = "#252525" },
		{ label = "Cream",              background = "#FFFDD0",                      color = "#252525" },
	}
}

-- You can make the inventory, trunk and glovebox keys the same if you want
-- When you change the key, it will not change from your fivem cache. You must change the key in your gta5 > keybinds settings.
config.keys = {
	inventoryClose = { "Escape", "F2" }, --JS event code, https://www.toptal.com/developers/keycode
	inventory = "F2",
	glovebox = "K",
	trunk = "K",
	hotbar = "TAB",
	getGround = {
		label = "G",
		key = 47 -- https://docs.fivem.net/docs/game-references/controls/
	}
}

config.jerryCan                       = {
	ammoKey = "ammo",
	item = "weapon_petrolcan",
	removeAmmoZero = false, -- if true, the item will be removed when the ammo is 0
	disableAmmoZero = true, -- if true, the item will not be used when the ammo is 0
	invSetAmmoData = true, -- If true, it sets Jerry Can's data into an inventory
}
config.jerryCan.metadata              = { [config.jerryCan.ammoKey] = 10000 }

-- Additions to this config will activate rare on items.
-- Add the key name as rareName="weaponPlus" to the item in your items.lua file
-- EXAMPLE:     stungun_ammo = { rareName="weaponPlus", name = 'stungun_ammo', label = 'Stungun ammo', weight = 200, type = 'item', image = 'stungun_ammo.webp', unique = false, useable = true, shouldClose = true, description = 'Ammo for Stungun' },
config.rare                           = {
	geld = {
		color = { r = 255, g = 235, b = 59 },
		label = "Geld"
	},
	common = {
		color = { r = 40, g = 217, b = 241 },
		label = "Normal"
	},
	rare = {
		color = { r = 40, g = 217, b = 241 },
		label = "Selten"
	},
	legendary = {
		color = { r = 40, g = 217, b = 241 },
		label = "Legendär"
	}
}

-- the buttons at the top when you open the inventory.
config.topHeaderIcons                 = {
	{
		icon = "bug",             -- fontawasome icon name (https://fontawesome.com/icons)
		click = "headerClickReportFunction", -- u can edit this function from topHeader.lua
		style = {                    -- css style
			color = "#ff00007f"      -- icon color
		}
	},
	{
		icon = "pen-ruler",           -- fontawasome icon name (https://fontawesome.com/icons))
		click = "headerClickCraftFunction", -- u can edit this function from topHeader.lua
		style = {                     -- css style
			color = "var(--green)"    -- icon color
		}
	},
}

config.dropWhenDie                    = {
	weapons = true,    -- when you die, the gun in your hand falls to the ground
	money = false,      -- when you die, your money falls to the ground

	dropMinMoney = 100, -- if the player's money is above this value, it drop to the ground
	dropMaxMoney = 25000, -- if the player's money is above this value, the max drops by this value

	distance = {
		propRender = 50,
		drawTextDist = 8,
		pressDist = 1.8
	},
}

config.slotsMaxWeights                = {
	player = {
		slots = 55,
		maxWeight = 100000
	},
	drop = {
		slots = 20,
		maxWeight = 1000000
	},
	default = { -- These values will be active if maxweight and slots data is not sent in the stash event
		slots = 100,
		maxWeight = 1000000
	},
}

-- backpack command settings "(/backpack)"
config.backpack                       = {
	{ -- Default (Level 1)
		weight = config.slotsMaxWeights.player.maxWeight,
		slots = config.slotsMaxWeights.player.slots,
	},
	{ -- Level 2
		weight = config.slotsMaxWeights.player.maxWeight + 50000,
		slots = config.slotsMaxWeights.player.slots + 30,
	},
	{ -- Level 3
		weight = config.slotsMaxWeights.player.maxWeight + 100000,
		slots = config.slotsMaxWeights.player.slots + 55,
	}
}

config.langs                          = {}  -- don't change
config.strengthDivision               = 100 -- for my server :(
