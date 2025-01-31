Config.DefaultVehicleModel = "carbonizzare" -- this is the default model if no model is found in the database for vehicle (only if vehicle exists) and no vehicle is given on the car = table
Config.DefaultLocation = "airport"
Config.Locations = {
	["airport"] = {
		name = "airport", -- has to be same as top
		label = "Airport Los Santos",
		camTransitiontime = 1200,
		coords = {
			[1] = {
				ped = vector4(-1037.6882, -2737.6169, 19.1693, 337.2398),
				animation = { dict = "random@street_race", anim = "_car_b_lookout" },
				camera = { -1034.5759, -2731.6763, 20.1693, 5.54, 1.0, 151.2281, 45.0 },
			},
			[2] = {
				ped = vector4(-1016.1873, -2695.3647, 12.9764, 145.5294),
				animation = { dict = "random@street_race", anim = "_car_b_lookout" },
				camera = { -1020.6783, -2702.7168, 13.7566, 5.54, 1.0, 327.4337, 45.0 },
			},
		},
	},
	["golf_clubhouse"] = {
		name = "golf_clubhouse", -- has to be same as top
		label = "Golf Clubhouse",
		camTransitiontime = 1200,
		allowedjobs = { "golf", "unemployed" },
		allowedidentifier = { "identifier:" },
		allowedgroups = { "superadmin", "admin" },
		coords = {
			[1] = {
				ped = vector4(-1354.1371, 130.6898, 55.2398, 277.4493),
				animation = { dict = "random@street_race", anim = "_car_b_lookout" },
				scenariooffsett = { x = 0, y = 0, z = 0, h = 0.0 },
				camera = { -1348.3738, 132.0392, 56.2442, 5.54, 1.0, 110.9347, 45.0 },
				vehicle = { coords = vector4(-1356.8722, 129.3651, 55.8202, 181.5523), model = "t20" }, -- model = "t20"} -- if model == nil then it takes the first owned_vehicle from the player or Config.Defaultmodel
			},
			[2] = {
				ped = vector4(-1313.9437, 122.2292, 57.0090, 323.8900),
				scenario = "PROP_HUMAN_SEAT_BENCH",
				scenariooffsett = { x = 0, y = 0.7, z = 0.4, h = 0.0 },
				camera = { -1311.3715, 125.9490, 57.4631, 5.54, 1.0, 146.5854, 45.0 }, ---1037.1891, -2736.7886, 20.1693, 151.2881
			},
			[3] = {
				ped = vector4(-1267.7717, 104.0099, 55.4311, 303.6502),
				camera = { -1261.6033, 106.4874, 56.5083, 5.54, 1.0, 109.4817, 45.0 }, ---1037.1891, -2736.7886, 20.1693, 151.2881
				--  scenariooffsettp = { x = 0, y = 0, z = 0, h = 0.0}, -- p goes for prop
				-- scenariooffsett = { x = 0, y = 0, z = 0, h = 0.0},
				-- scenario = "WORLD_HUMAN_GOLF_PLAYER",
				-- scenarioprop = "prop_golf_driver",
			},
		},
	},
	["mymulticharv1"] = {
		name = "mymulticharv1", -- has to be same as top
		label = "MyMultichar V1",
		camTransitiontime = 0,
		allowedjobs = { "unemployed" },
		allowedidentifier = { "identifier:" },
		allowedgroups = { "superadmin", "admin" },
		coords = {
			[1] = {
				ped = vector4(402.7822, -996.3895, -100.0003, 185.0480),
				camera = { 403.0878, -1001.0132, -99.0041, 5.54, 1.0, 8.3774, 45.0 },
			},
			[2] = {
				ped = vector4(402.7822, -996.3895, -100.0003, 185.0480),
				camera = { 403.0878, -1001.0132, -99.0041, 5.54, 1.0, 8.3774, 45.0 },
			},
			[3] = {
				ped = vector4(402.7822, -996.3895, -100.0003, 185.0480),
				camera = { 403.0878, -1001.0132, -99.0041, 5.54, 1.0, 8.3774, 45.0 },
			},
		},
	},
	["mymulticharv2"] = {
		name = "mymulticharv2",
		label = "Penthouse-Apartment",
		camTransitiontime = 0,
		allowedgroups = { "superadmin", "admin" },
		coords = {
			[1] = {
				ped = vector4(-37.4829, -583.7223, 82.899, 249.2246),
				camera = { -34.9076, -584.5678, 84.6974, 5.54, 1.00, 71.2302, 70.00 },
				ipl = function()
					-- Getting the object to interact with
					GTAOApartmentHi1 = exports["bob74_ipl"]:GetGTAOApartmentHi1Object()

					-- Enable all strip-tease clothes
					GTAOApartmentHi1.Strip.Enable(
						{ GTAOApartmentHi1.Strip.A, GTAOApartmentHi1.Strip.B, GTAOApartmentHi1.Strip.C },
						true
					)

					-- Enable a bit of booze bottles
					GTAOApartmentHi1.Booze.Enable(GTAOApartmentHi1.Booze.A, true)

					-- Enable a bit of cigarettes
					GTAOApartmentHi1.Smoke.Enable({ GTAOApartmentHi1.Smoke.A, GTAOApartmentHi1.Smoke.B }, false)

					RefreshInterior(GTAOApartmentHi1.interiorId)
				end,
			},
		},
	},
	["lspd"] = {
		name = "lspd", -- has to be same as top
		label = "LSPD",
		camTransitiontime = 1200,
		allowedjobs = { "police" },
		allowedidentifier = { "identifier:" },
		allowedgroups = { "superadmin", "admin" },
		coords = {
			[1] = {
				ped = vector4(428.5919, -982.7035, 29.7102, 89.4478),
				camera = { 422.4370, -982.2643, 30.7218, 5.54, 1.0, 265.2652, 45.0 },
				skin = { torso_1 = 55 },
				animation = { dict = "rcmjosh1", anim = "idle" },
			},
			[2] = {
				ped = vector4(409.0788, -996.9067, 28.2666, 336.5106),
				camera = { 411.4800, -992.0253, 29.4115, 5.54, 1.0, 151.1292, 45.0 },
			},
		},
	},
}
