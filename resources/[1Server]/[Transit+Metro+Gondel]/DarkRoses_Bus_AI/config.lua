Config = {}
Config.WaitTimeAtBusStop = 20 -- In seconds
-- If you want to change this go here https://www.vespura.com/fivem/drivingstyle/
-- There are some problems with traffic lights, sometimes the vehicle takes a weird path
Config.DriveStyle = 536871343
-- ========================
-- BAKE PARAMS
-- Distance between points in the baked path
Config.BakeStepUnits = 35.0
Config.AverageSpeed = 10.0 -- 20 m/s - about 72 km/h

Config.Routes = {
	{
		-- routeId = 1
		info = { 
			color = 84, -- Route color https://wiki.gtanet.work/index.php?title=Blips#Blip_Colors
			hash = "bus", -- name of vehicle to use https://wiki.gtanet.work/index.php?title=Vehicle_Models
			numberOfBuses = 4, -- number of buses per route (>= 1)
			timeBetweenBus = 540, -- Heisst alle xxx Sekunden spawnt ein neueer Bus auf der Route.
			startHeading = 239.2803 -- Spawn heding
		},
		busStops = {
			{ pos = vector3(-1031.5511, -2730.9473, 20.0967), stop = true }, -- Airport -- The first bus stop is also the spawn point
			{ pos = vector3(102.7321, -1336.8412, 29.2761), stop = true }, -- Strip Club  -- stop = false -> the bus won't stop but is forced to pass here
			{ pos = vector3(214.5528, -820.9084, 30.560), stop = true }, -- Meeting Point
			{ pos = vector3(-1257.2527, -537.0895, 30.5748), stop = true }, -- Justiz
			{ pos = vector3(-1350.1184, -527.9297, 30.6692), stop = false }, -- Justiz 2
			{ pos = vector3(-1503.2324, -715.7216, 26.9293), stop = false }, -- Justiz 2
		}
	},
	--{
	--	-- routeId = 2
	--	info = { 
	--		color = 22, 
	--		hash = "coach",
	--		numberOfBuses = 5,
	--		timeBetweenBus = 120,
	--		startHeading = 215.433,
	--	},
	--	busStops = {
	--		{ pos = vector3(227.26, -853.93, 29.94), stop = true },
	--		{ pos = vector3(2896.43, 4151.39, 50.31), stop = true },
	--		{ pos = vector3(202.79, 6567.09, 32.01), stop = true },
	--		{ pos = vector3(-2733.92, 2275.52, 20.01), stop = true },
	--		{ pos = vector3(-1873.32, -565.0, 11.64), stop = true }
	--	}
	--},
	--{
		-- routeId = 3
	--	info = { 
	--		color = 24, 
	--		hash = "bus", 
	--		numberOfBuses = 4,
	--		timeBetweenBus = 60, 
	--		startHeading = 215.433 
	--	},
	--	busStops = {
	--		{ pos = vector3(-1167.943, -1471.187, 3.634399), stop = true },
	--		{ pos = vector3(-1107.257, -1467.336, 4.342163), stop = true },
	--		{ pos = vector3(-808.1934, -1029.653, 12.48059), stop = true },
	--		{ pos = vector3(-560.1099, -843.8505, 26.75244), stop = true },
	--		{ pos = vector3(-248.822, -881.9077, 29.95386), stop = true },
	--		{ pos = vector3(194.5978, -789.3494, 30.96484), stop = true },
	--		{ pos = vector3(131.578, -578.3077, 43.07983), stop = true },
	--		{ pos = vector3(-757.6219, -936.4088, 17.33337), stop = true },
	--	}
	--},
}