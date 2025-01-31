Config.NativeUIOldMode = false -- this enables the mode where all characters are just listede without any items, disables the items! :) only works for nativeui for now
Config.Menu = "NativeUI" -- this is the menus that can be used. for now its "NativeUI" and "ox-lib" only.. but nui and esx-menu-default are on their way!
-- if you want to use ox-lib you have to enable it in the fxmanifest
Config.MenuItems = {
	money = true,
	bank = true,
	cash = false,
	job = true,
	dateofbirth = true,
	sex = true,
	job_grade = true,
	id = true,
	height = true,
	last_seen = true,
	created_at = true,
	hunger = true,
	thirst = true,
	MaxDeath = true
}
Config.DeleteCharacters = true
Config.NativeUIMenuOptions = {
	Color = { R = 120, G = 0, B = 0, A = 255 },
	Position = { X = nil, Y = nil }, -- NIL if you want it in the default position
	Font = 1,
}
Config.DayBeforeMonth = true
-- if you want to add banner, use this below and add your file to the stream folder following this tutorial: -->  https://www.youtube.com/watch?v=gqyfOLbd6S0

-- AND you need to remove the menu headings in the translations if you want it to only show your banner!

-- Config.NativeUIBanner = { "cardealerbanner", "default" }
