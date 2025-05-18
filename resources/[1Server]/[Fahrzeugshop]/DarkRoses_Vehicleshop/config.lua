Config = {}
Translation = {}

Config.Locale = 'de'
Config.ESXEvent = 'esx:getSharedObject'
Config.useESXExports = true

Config.useCDGarage = false

Config.AccessKey = 38
-- If you want to enable this you have to use esx_license
Config.DrivingLicenseRequired = true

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
Config.setSocietyIdentifier = true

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
Config.teleportBackOnExit = false 

-- Should the player be able to open the cardealer menu when he is near the preview zone?
Config.openCardealerInShowroom = true 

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
     license = 'drive',
     requiredJob = nil,
     location = {x = -57.88, y = -1096.43, z = 26.42},
     notificationPicture = 'CHAR_CARSITE',
     banner = {dict = 'cardealerbanner', bannername = 'motorsportbanner'}, -- nil means default
     useMarker = false,

     useNPC = true,
     npc = {x = -56.69, y = -1098.84, z = 26.42, rot = 16.11}, -- only when useNPC = true
     pedModel = 'cs_carbuyer', -- only when useNPC = true

     showroom = {x = -44.17, y = -1097.14, z = 26.42, rot = 148.65},
     showroomCam = {x = -48.73, y = -1100.69, z = 27.42},
     vehicleSpawn = {x = -27.88, y = -1082.12, z = 26.64, rot = 67.2},
     sellZone = {x = -46.02, y = -1081.99, z = 26.71},

     enableTestDrives = true,

     classes = {
         'COMPACTS',
         'COUPES',
         'MOTORCYCLES',
         'MUSCLE',
         'OFFROAD',
         'SEDANS',
         'SPORTS',
         'SPORTSCLASSICS',
         'SUPER',
         'SUVS',
         'VANS',
         'BIKE',
         --'TRANS',
         'HAUL',
         'OTHER',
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
        name = 'Vehicle Black Market',
        requiredJob = nil,
        location = {x = 1183.75, y = -3142.45, z = 5.53},
        notificationPicture = 'CHAR_SIMEON',
        banner = {dict = 'cardealerbanner', bannername = 'black_market'},
        useMarker = false,
   
        useNPC = true,
        npc = {x = 1183.75, y = -3142.45, z = 5.53, rot = 90.29}, -- only when useNPC = true
        pedModel = 'csb_oscar', -- only when useNPC = true
   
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
    }
}