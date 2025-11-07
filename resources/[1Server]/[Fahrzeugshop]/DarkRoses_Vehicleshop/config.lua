Config = {}
Translation = {}

Config.Locale = 'de'
Config.ESXEvent = 'esx:getSharedObject'
Config.useESXExports = true

Config.useCDGarage = false

Config.AccessKey = 38
-- If you want to enable this you have to use esx_license
Config.DrivingLicenseRequired = true
Config.VehicleKeysCount = 2

-- Ox_Target Integration
Config.useOxTarget = true -- Set to true to use Ox_Target instead of E key interaction

-- You can select "kmh" or "mph"
Config.MileageUnit = 'kmh'

-- CUSTOM GARAGE SUPPORT
Config.useMyGarage = false
Config.useAdvancedGarage = false
Config.useDNZGarage = false
Config.useLoaf_Garage = false
Config.advancedGarageDefaultCategory = 'modded' -- category which is set when you use esx_advancedgarage
Config.useTypeSetting = false

Config.AdvancedParkingSaveMode = false -- can cause debug spam - usually this can be disabled.

Config.useLegacyFuel = true

-- If this is enabled the vehicle will be spawned after purchase. Otherwise it goes straight to the garage
Config.spawnVehicleAfterPurchase = true 

-- if this option is enabled, the vehicle owner will be set to society_jobname, when it's paid with society money
--                   disabled, the vehicle owner will be the player who purchases it.
Config.setSocietyIdentifier = false

-- those grades can buy and sell vehicles with society money 
Config.gradesAllowedForSocietyMoney = {
    'boss',
    'lieutenant',
}

Config.defaultBanner = {dict = 'cardealerbanner', bannername = 'default'}
Config.SellMultiplier = 0.05

-- Important Setting!
-- When this is enabled the vehicle preview is only there when you click on the certain vehicle.
-- This is required when you use modded vehicles, which are pretty big (otherwise they will glitch into each other)
Config.loadVehicleOnClick = false

-- Should the player be teleported to the entrance when closing the menu?
Config.teleportBackOnExit = true 

-- Should the player be able to open the cardealer menu when he is near the preview zone?
Config.openCardealerInShowroom = false 

Config.typeFromCategory = {
    ['BOAT'] =  'boat',
    ['JETSKI'] =  'boat',
    ['SUBMERSIBLE'] = 'boat',
    ['HELIS'] = 'aircraft',
    ['PLANES'] = 'aircraft',
}
Config.defaultType = 'car'

Config.vehicleShops = {
    {
        name = 'PDM',
        requiredJob = nil,
        license = 'drive',
        location = {x = -57.88, y = -1096.43, z = 26.42},
        notificationPicture = 'CHAR_CARSITE',
        banner = {dict = 'cardealerbanner', bannername = 'motorsportbanner'}, -- nil means default
        useMarker = false,

        useNPC = true,
        npc = {x = -56.69, y = -1098.84, z = 26.42, rot = 16.11}, -- only when useNPC = true
        pedModel = 'cs_carbuyer', -- only when useNPC = true
        teleportBackLocation = {x = -58.0327, y = -1097.5859, z = 26.4224, rot = 238.8396}, -- where to teleport player when closing menu
        showroom = {x = -44.17, y = -1097.14, z = 26.42, rot = 148.65},
        showroomCam = {x = -48.73, y = -1100.69, z = 27.42},
        vehicleSpawn = {x = -27.88, y = -1082.12, z = 26.64, rot = 67.2},
        sellZone = {x = -46.02, y = -1081.99, z = 26.71},
   
        enableTestDrives = true,
   
        classes = {
            'Coupes',
            'Gelaendewagen',
            'Klassische Sportwagen',
            'Kompaktwagen',
            'Mittelklassewagen',
            'Musclecars',
            'Sportwagen',
            'Supersportwagen',
            'SUVS',
            'Vans',
        },
   
        paymentMethods = {
            cash = true,
            bank = true,
            society = true,
            black_money = false,
        },
   
        defaultGarageID = 1, -- to which garage should vehicles go
   
        blip = {
           hide = false,
           Sprite = 523,
           Color = 0,
           Display = 2,
           Scale = 1.0,
        },
       },
   
       {
           name = 'Motorradhändler',
           requiredJob = nil,
           license = 'drive_bike',
           location = {x = 1224.7668, y = 2732.0276, z = 37.9767},
           notificationPicture = 'CHAR_CARSITE',
           banner = {dict = 'cardealerbanner', bannername = 'motorsportbanner'}, -- nil means default
           useMarker = false,
      
           useNPC = true,
           npc = {x = 1224.4327, y = 2733.6221, z = 37.9767, rot = 184.6758}, -- only when useNPC = true 
           pedModel = 'cs_carbuyer', -- only when useNPC = true
           teleportBackLocation = {x = 1224.7668, y = 2732.0276, z = 37.9767, rot = 184.6758}, -- where to teleport player when closing menu
           showroom = {x = 1224.1066, y = 2743.5229, z = 38.0056, rot = 336.2294},
           showroomCam = {x = 1223.6202, y = 2747.2769, z = 40.4528}, 
           vehicleSpawn = {x = 1235.1429, y = 2729.8196, z = 37.4715, rot = 179.1507}, 
           sellZone = {x = 1213.7345, y = 2730.9539, z = 38.0056}, 
      
           enableTestDrives = true,
      
           classes = {
               'Motorraeder',
               'Pocketbikes',
               'Quads',
           },
      
           paymentMethods = {
               cash = true,
               bank = true,
               society = false,
               black_money = false,
           },
      
           defaultGarageID = 1, -- to which garage should vehicles go
      
           blip = {
              hide = false,
              Sprite = 348,
              Color = 0,
              Display = 2,
              Scale = 1.0,
           },
          },
   
       {
           name = 'Boothändler',
           requiredJob = nil,
           license = 'drive_boat',
           location = {x = -714.68, y = -1297.04, z = 5.1},
           notificationPicture = 'CHAR_BOATSITE',
           banner = {dict = 'cardealerbanner', bannername = 'boats'},
           useMarker = false,
      
           useNPC = true,
           npc = {x = -714.68, y = -1297.04, z = 5.1, rot = 52.8}, -- only when useNPC = true
           pedModel = 'mp_m_boatstaff_01', -- only when useNPC = true
           teleportBackLocation = {x = -715.7014, y = -1296.9460, z = 5.1019, rot = 261.2350}, -- where to teleport player when closing menu
           showroom = {x = -705.2818, y = -1343.0820, z = 0.3898, rot = 140.9757},
           showroomCam = {x = -725.9504, y = -1340.3469, z = 10.8710},
           vehicleSpawn = {x = -714.65, y = -1338.21, z = 1.05, rot = 139.2},
           sellZone = {x = -718.82, y = -1319.94, z = 1.05},
      
           enableTestDrives = true,
   
           classes = {
               'Boot',
               'Jetski',
               'UBoot',
           },
      
           paymentMethods = {
               cash = true,
               bank = true,
               society = false,
               black_money = false,
           },
      
           defaultGarageID = 3, -- to which garage should vehicles go
      
           blip = {
              hide = false,
              Sprite = 455,
              Color = 2,
              Display = 2,
              Scale = 1.0,
           },
       },

       {
        name = 'Fahrradhändler',
        requiredJob = nil,
        location = {x = -776.7904, y = 5596.0454, z = 33.6248},
        notificationPicture = 'CHAR_CARSITE',
        banner = {dict = 'cardealerbanner', bannername = 'motorsportbanner'},
        useMarker = false,
   
        useNPC = true,
        npc = {x = -776.7904, y = 5596.0454, z = 33.6248, rot = 343.6225}, -- only when useNPC = true
        pedModel = 'cs_carbuyer', -- only when useNPC = true
        teleportBackLocation = {x = -776.0416, y = 5597.4971, z = 33.6172, rot = 160.9799}, -- where to teleport player when closing menu

        showroom = {x = -775.3839, y = 5577.7681, z = 32.8676, rot = 175.9111},
        showroomCam = {x = -772.3729, y = 5576.2476, z = 35.5791}, 
        vehicleSpawn = {x = -777.2992, y = 5587.3750, z = 32.8667, rot = 158.9368}, 
        sellZone = {x = -769.0021, y = 5596.3550, z = 33.6059},
   
        enableTestDrives = false,

        classes = {
            'Fahrraeder',
            'E-Bikes',
        },
   
        paymentMethods = {
            cash = true,
            bank = true,
            society = false,
            black_money = false,
        },
   
        defaultGarageID = 2, -- to which garage should vehicles go
   
        blip = {
           hide = false,
           Sprite = 226,
           Color = 2,
           Display = 2,
           Scale = 1.0,
        },
    },
   
       {
           name = 'Justiz Dealership',
           requiredJob = {
               'justiz',
           },
           license = 'drive',
           location = {x = -560.0371, y = -177.5805, z = 38.0556}, 
           notificationPicture = 'CHAR_CARSITE',
           banner = {dict = 'cardealerbanner', bannername = 'motorsportbanner'},
           useMarker = false,
      
           useNPC = true,
           npc = {x = -560.0371, y = -177.5805, z = 38.0556, rot = 21.9781}, -- only when useNPC = true
           pedModel = 's_m_y_cop_01', -- only when useNPC = true
           teleportBackLocation = {x = -559.0, y = -176.0, z = 38.0556, rot = 21.9781}, -- where to teleport player when closing menu

           showroom = {x = -575.5740, y = -180.7731, z = 37.0653, rot = 72.6035},
           showroomCam = {x = -582.5083, y = -173.1204, z = 41.2291}, 
           vehicleSpawn = {x = -559.9444, y = -162.6381, z = 38.2173, rot = 112.8398}, 
           sellZone = {x = -567.0135, y = -171.8902, z = 38.1886},
      
           classes = {
               'LSPD',
               'LSMD',
               'LSFD',
               'SASP',
               'JUSTIZ',
               'BENNYS',
               'TAXI',
               'FBI',
               'RENNFAHRZEUGE',
               'MUSSNOCH',
           },
      
           paymentMethods = {
               cash = true,
               bank = true,
               society = false,
               black_money = false,
           },
      
           defaultGarageID = 2, -- to which garage should vehicles go
      
           blip = {
              hide = false,
              Sprite = 60,
              Color = 38,
              Display = 2,
              Scale = 0.8,
           },
   
           platePrefix = 'DOJ'
       },

        {
        name = 'Vehicle Black Market',
        requiredJob = nil,
        location = {x = 1183.75, y = -3142.45, z = 5.53},
        notificationPicture = 'CHAR_SIMEON',
        banner = {dict = 'cardealerbanner', bannername = 'black_market'},
        useMarker = false,
   
        useNPC = true,
        npc = {x = 1183.75, y = -3142.45, z = 5.53, rot = 90.29}, -- only when useNPC = true
        pedModel = 'csb_oscar', -- only when useNPC = true
        teleportBackLocation = {x = 1182.0, y = -3141.0, z = 5.53, rot = 90.29}, -- where to teleport player when closing menu

        showroom = {x = 1178.71, y = -3142.24, z = 5.56, rot = 90.0},
        showroomCam = {x = 1173.77, y = -3139.94, z = 7.32},
        vehicleSpawn = {x = 1169.01, y = -3147.1, z = 5.8, rot = 176.9},
        sellZone = {x = 1169.11, y = -3135.08, z = 5.8},
   
        enableTestDrives = true,

        classes = {
            'BLACK MARKET ONLY',
            'LSPD Marked',
            'OFFROAD',
        },
   
        paymentMethods = {
            cash = false,
            bank = false,
            society = false,
            black_money = true,
        },
   
        defaultGarageID = 1, -- to which garage should vehicles go
   
        blip = {
           hide = false,
           Sprite = 523,
           Color = 40,
           Display = 2,
           Scale = 1.0,
        },
    },



}

Config.testDriveCaution = 200 -- $ caution for the test drive
Config.TestDriveTime = 120 -- in seconds

Config.PlateLetters  = 3
Config.PlateNumbers  = 4
Config.PlateUseSpace = true

Config.benchmarks = {
    ['speed'] = { 
        {level = 1, beginValue = 0.0, endValue = 114.99},
        {level = 2, beginValue = 115.0, endValue = 134.99},
        {level = 3, beginValue = 135.0, endValue = 154.99},
        {level = 4, beginValue = 155.0, endValue = 169.99},
        {level = 5, beginValue = 170.0, endValue = 184.99},
        {level = 6, beginValue = 185.0, endValue = 1000.0}, -- 185 to 1000 km/h. Divide through 3.6 to get miles
    },
    ['accleration'] = { 
        {level = 1, beginValue = 0.0, endValue = 0.14},
        {level = 2, beginValue = 0.15, endValue = 0.19},
        {level = 3, beginValue = 0.20, endValue = 0.24},
        {level = 4, beginValue = 0.25, endValue = 0.29},
        {level = 5, beginValue = 0.30, endValue = 0.32},
        {level = 6, beginValue = 0.33, endValue = 1.0},
    },

    ['breaking'] = { 
        {level = 1, beginValue = 0.0, endValue = 0.59},
        {level = 2, beginValue = 0.60, endValue = 0.69},
        {level = 3, beginValue = 0.70, endValue = 0.79},
        {level = 4, beginValue = 0.80, endValue = 0.89},
        {level = 5, beginValue = 0.90, endValue = 0.99},
        {level = 6, beginValue = 1.00, endValue = 10.0}, 
    },

    ['traction'] = { 
        {level = 1, beginValue = 0.0, endValue = 1.79},
        {level = 2, beginValue = 1.80, endValue = 1.99},
        {level = 3, beginValue = 2.00, endValue = 2.19},
        {level = 4, beginValue = 2.20, endValue = 2.49},
        {level = 5, beginValue = 2.50, endValue = 2.59},
        {level = 6, beginValue = 2.60, endValue = 10.0},
    },

}

Translation = {
    ['de'] = {
        ['infobar_npc'] = 'Drücke ~g~E~s~, um mit dem Händler zu sprechen',
        ['categories'] = 'Kategorien',
        ['favourties'] = 'Gespeicherte Fahrzeuge',
        ['mark_as_favourite'] = 'Als Favorit markieren',
        ['marked_as_favourite'] = ' ~g~wurde als Favorit gespeichert!',
        ['not_marked_as_favourite'] = ' ~g~ist nun nicht mehr markiert!',
        ['estMaxSpeedDesc'] = 'Erwartete max. Geschw.: ~b~',
        ['mph'] = 'mp/h',
        ['kmh'] = 'km/h',
        ['not_enough_money'] = '~r~Nicht genügend Geld!',
        ['car_brands'] = 'Marken',
        ['vehicle_is_not_yours'] = '~r~Das Fahrzeug gehört dir nicht!',
        ['end_testdrive'] = 'Drücke ~o~E~s~, um die Probefahrt zu beenden',
        ['sell_vehicle'] = 'Drücke ~o~E~s~, um das Fahrzeug zu verkaufen',
        ['countdown'] = ' Sekunden ~s~verbleiben',
        ['price_sell'] = 'Verkaufspreis: ',
        ['sell_button'] = 'Fahrzeug verkaufen',
        ['vehicle_sold'] = 'Das Fahrzeug wurde für ~g~',
        ['vehicle_sold2'] = '$ ~s~verkauft!\nDas Geld wird an das ~p~Firmenkonto ~s~überwiesen.',
        ['vehicle_sold_non_society'] = 'Das Fahrzeug wurde erfolgreich für ~g~',
        ['vehicle_sold_non_society2'] = '$ ~s~verkauft!',
        ['seats'] = 'Sitzplätze',
        ['speed'] = 'Geschwindigkeit',
        ['acclearation'] = 'Beschleunigung',
        ['breaks'] = 'Bremsen',
        ['handling'] = 'Handling',
        ['test_drive'] = 'Probefahrt',
        ['caution'] = 'Kaution:',
        ['start_test_drive'] = 'Probefahrt starten',
        ['buy_veh'] = 'Fahrzeug kaufen',
        ['cash'] = 'Bargeld',
        ['bank'] = 'Karte',
        ['black_money'] = 'Schwarzgeld',
        ['society'] = 'Firmenkonto',
        ['vehicle_purchased'] = 'Das Fahrzeug ~p~',
        ['vehicle_purchased2'] = '~s~) gehört nun dir!',
        ['test_drive_end_success'] = '~g~Probefahrt wurde beendet.\n~g~Die Kaution wird zurücküberwiesen!',
        ['test_drive_end_fail'] = '~r~Du hast das Fahrzeug nicht zurückgebracht.\n~r~Die Kaution bleibt einbehalten!',
        ['no_license'] = '~r~Du hast keinen Führerschein',
        ['fuel_type'] = 'Tankart',
        ['trunk_size'] = 'Kofferraum in Slots',
        ['trunk_max_weight'] = 'Kofferraum in Gewicht',
        ['tank_volume'] = 'Tankvolumen',
        ['fuel_consumption'] = 'Verbrauch',
    },
    ['en'] = {
        ['infobar_npc'] = 'Press  ~g~E~s~, to show available vehicles',
        ['categories'] = 'Categories',
        ['favourties'] = 'Favourite vehicles',
        ['mark_as_favourite'] = 'Mark as favourite',
        ['marked_as_favourite'] = ' ~g~was marked as favourite!',
        ['not_marked_as_favourite'] = ' ~g~is no longer marked!',
        ['estMaxSpeedDesc'] = 'Expected max. speed: ~b~',
        ['mph'] = 'mp/h',
        ['kmh'] = 'km/h',
        ['not_enough_money'] = '~r~Not enough money!',
        ['car_brands'] = 'Car Brands',
        ['vehicle_is_not_yours'] = '~r~This vehicle is not yours!',
        ['end_testdrive'] = 'Press ~o~E~s~, to end the test drive',
        ['sell_vehicle'] = 'Press ~o~E~s~, to sell the vehicle',
        ['countdown'] = ' seconds ~s~remaining',
        ['price_sell'] = 'Price: ',
        ['sell_button'] = 'Sell vehicle',
        ['vehicle_sold'] = 'The vehicle was sold for ~g~',
        ['vehicle_sold2'] = '$~s~\nMoney was sent to the ~p~society~s~.',
        ['vehicle_sold_non_society'] = 'The vehicle was sold for ~g~',
        ['vehicle_sold_non_society2'] = '$',
        ['seats'] = 'Seats',
        ['speed'] = 'Speed',
        ['acclearation'] = 'Acclearation',
        ['breaks'] = 'Breaks',
        ['handling'] = 'Handling',
        ['test_drive'] = 'Test drive',
        ['caution'] = 'Caution:',
        ['start_test_drive'] = 'Start a test drive',
        ['buy_veh'] = 'Buy vehicle',
        ['cash'] = 'Cash',
        ['bank'] = 'Credit Card (Bank)',
        ['black_money'] = 'Black money',
        ['society'] = 'Society money',
        ['vehicle_purchased'] = 'The vehicle ~p~',
        ['vehicle_purchased2'] = '~s~) is now yours!',
        ['test_drive_end_success'] = '~g~Test drive was stopped.\n~g~Caution will be given back!',
        ['test_drive_end_fail'] = '~r~Vehicle was not returned to the dealership.\n~r~The caution will is retained',
        ['no_license'] = '~r~You do not have a driving license',
        ['tank_volume'] = 'Tank Volume',
        ['fuel_consumption'] = 'Fuel Consumption',
    }
}