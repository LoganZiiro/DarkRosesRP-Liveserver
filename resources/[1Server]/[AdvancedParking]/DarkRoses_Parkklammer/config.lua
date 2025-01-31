
-- desired language (available by default: en (English), de (German))
language = "de"

-- if the vehicle should be completely frozen when a clamp is attached
--   true: freezes vehicle (cannot be moved)
--   false: uses handbrake to make vehicle undrivable (can still be moved by external forces)
freezeVehicle = false

-- min and max wheel radius for a clamp (in meters)
minWheelRadius = 0.3
maxWheelRadius = 0.45

mainClampModel		= `wheel_clamp_main`
barClampModel		= `wheel_clamp_metal_bar`

-- if players can destroy the clamp (check "destroyItemName" below)
canDestroyClamp = true

-- if the clamp item should be removed when using it (check "clampItemName" below)
removeClampItemOnUse = false

-- item names (set to nil if you don't want the respective feature as an item)
clampItemName		= "wheel_clamp"
removalToolItemName	= "wheel_clamp_key"
destroyItemName		= "wheel_clamp_destroy"

-- commands (for administration)
commandPermissions = { "admin", "god" }
attachClampCommand = "attachclamp"
removeClampCommand = "removeclamp"

-- set this to true if you have a script that allows toggling the handbrake
useHandbrakeWorkaround = false

-- vehicle class blacklist (https://docs.fivem.net/natives/?_0x29439776AAA00A62)
classBlacklist = {
	14,	-- boats
	15,	-- helis
	16,	-- planes
	21,	-- trains
}

-- vehicle model blacklist (https://docs.fivem.net/docs/game-references/vehicle-models/)
modelBlacklist = {
	--`adder`,
	--`blista`,
}

-- vehicle plate blacklist (supports partial strings)
plateBlacklist = {
	--"LSPD",
	--"MED",
}
