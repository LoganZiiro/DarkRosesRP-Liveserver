Config = {}

-- Props to be detected
Config.ParkMetersModels = {
	[-1940238623] = true, -- prop_parknmeter_01
	[2108567945] = true,   -- prop_parknmeter_02
	[-130712762] = true   -- prop_dock_moor_06
}

-- Blacklisted vehicles. Use names or hashes. https://wiki.gtanet.work/index.php?title=Vehicle_Models
Config.Blacklist = {
	--"Adder",
	--276773164
}

-- Price to park vehicle
Config.Price = 25

-- Distance to show vehicle
Config.Show = 100.0

-- Configure the strings
Config.Strings = {
	ExitVehicle = "Du musst aus dem Fahrzeug aussteigen um es abzustellen",
	EToPay = "Dein Fahrzeug parken für $" .. Config.Price,
	EToGetVeh = "Dein Fahrzeug ausparken",
	NotEnoughCash = "Nicht genügend Geld",
	TakeVehicle = "Dein Fahrzeug ausparken",
	ParkFull = "Hier steht bereits ein Fahrzeug such dir einen anderen Standort",
	ParkEmpty = "Parkplatz frei",
	VehStocked = "Dein Fahrzeug wurde geparkt",
	VehUnStocked = "Dein Fahrzeug wurde ausgeparkt",
	NotYourVeh = "Das ist nicht dein Fahrzeug!",
	VehStockedPlate = "Du hast das Fahrzeug eingeparkt Kennzeichen : ",
	NotAvailable = 'Du bist zu weit weg von dem Ticket Automaten wie willst du Geld reinlegen ?',
}