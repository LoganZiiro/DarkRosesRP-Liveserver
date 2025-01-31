Config.Slots = 2 -- default slots (slots = how many characters people can have)
Config.Relog = true -- /relog yes(true) or no(false)
Config.AdminGroups = { "superadmin", "admin" } -- Admingroups, i guess thats self explanatory.
Config.DefaultSpawn = vector3(-1036.2644, -2737.3149, 20.1693) -- the default spawn where everyone should land.
Config.IgnoreLocationSize = true -- every location has a Size (Spaces) (airport has 2) ignore them and let people have infinite slots? (true = yes, false = no) (repeats the same slots over and over)
Config.InvinciblityTime = 10000 -- 10 seconds how long the player is invincible
Config.DayBeforeMonth = true -- day before month in registration
Config.Routingbuckets = true -- this enables routing buckets (own dimensions) while in multichar :)
Config.SearchForExtraColumnsUponDeletingCharacter = true -- if you have extra columns in your database, and you delete a character, it will search for the extra columns and delete them too (true = yes, false = no)
Config.Databasename = "darkroses_testserver" -- name of the database (this is needed to enable deleting everything from the database when a a player deletes their character. if you set it to nil it will only delete users)
Config.MaxDeath = 5 -- how many times can a player die before they are forced to delete their characters (0 = infinite)
Config.GiveItemsFromMyMultichar = false -- DISABLE THIS IF YOU DONT WANT HTE ITEMS TO COME FROM MYMULTICHAR ESX GIVES ITEMS BY DEFAULT!
Config.Identifier = nil -- you can insert your preferred identifier here ("discord" for discord, "steam" for steam, "license" for license) default its license, and will be set so if its nil "ip" is also valid, :) changing this will reset all characters! 


-- THESE THINGS ARE OPTIONAL THEY ARE NORMALY HANDLED BY ESX BUT YOUR FREE TO ENABLE THEM TO BE HANDLED BY MYMULTICHERV3
Config.StarterItems =
	{
		{name = "phone", chance = 100, count = 1}, -- this will give 1 phone 100% of the time!
		{name = "bread", chance = 50, count = math.random(5, 10)}, -- this has 50% chance of giving the player a random amount of bread between 5 and 10
		{name = "water", chance = 50, count = math.random(5, 10)}, -- this has 50% chance of giving the player a random amount of water between 5 and 10
		{name = "WEAPON_PISTOL", chance = 10, count = 1}, -- this has a 10% chance of giving the player a pistol
	}

Config.StartingAccounts = {
	-- {
	-- 	name = "money", -- Name of the account
	-- 	count = 9000, -- Starting money
	-- },
	-- {
	-- 	name = "bank", -- Name of the account
	-- 	count = 500, -- Starting money
	-- },
}

Config.JoinSound = false -- neds xsound   https://github.com/Xogy/xsound

Config.JoinSoundData = {
	 sound = "https://youtu.be/dQw4w9WgXcQ",
	volume = 0.5,
	distance = 10.0,
	foreveryone = true, 
	soundlength = 5000,
	timestamp = 0, -- if 0 then it starts from the beginning, if not it starts from the timestamp
}