Config = {}
Config.Locale = 'de'

Config.giveCautionToSociety = true
Config.society = 'society_justiz'

Config.Jobname = 'police'
Config.Jobname2 = 'justiz'
Config.Jobname3 = 'sheriff'

-- for the impound event
Config.DefaultImpound = 'Police Impound'
Config.DefaultCaution = 3000

-- VEHICLES NOT IN GARAGE

-- Option for vehicles which are not impounded and not in any garage
-- This option disables/enables the whole category
Config.allowSpawnAllVehiclesNotInGarage = true
-- When you use AdvancedParking, those vehicles can be hiden.
Config.hideAdvancedParkingVehicles = true
-- Do you use deformation saving by myGarage
Config.useMyGarageDeformation = false
Config.useLegacyFuel = true
-- when you use esx_advancedgarage that is f.e. "stored"
Config.garageColumn = "garageID" 

-- Cooldown when you spawned a vehicle from the Impound, until you spawn this vehicle again.
-- In minutes
Config.ImpoundCooldown = 180

-- Should the car mileage be in the vehicle info. This requires myCarMilage (included in myGarage)
Config.useCarMileage = true
-- You can select whether the mileage unit should be "mph" or "kph"
Config.MileageUnit = 'kph'

-- fee when you get the vehicle from the Impound
Config.SpawnFee = 115

-- Radius zum Suchen von Fahrzeugen beim Beschlagnahmen (in Metern)
Config.ImpoundSearchRadius = 25.0
-- 

Config.Impounder = {

    {
        name = 'Polizei Abschlepphof',
        blipSprite = 58,
        blipColor = 29,
        loc = {x = 369.3420, y = -1607.5474, z = 29.2919, rot = 230.5002},
        pedModel = 's_m_y_garbage',
        park = {x = 377.1381, y = -1613.2145, z = 29.2919, rot = 225.5902},
        spawn = {x = 394.0416, y = -1616.9590, z = 29.3657, rot = 321.2650},
    },

    {
        name = 'Landverkehr Abschlepphof (Stadt)',
        blipSprite = 67,
        blipColor = 17,
        loc = {x = 409.0758, y = -1622.8353, z = 29.2919, rot = 229.7259},
        pedModel = 's_m_y_garbage',
        park = {x = -145.1531, y = -980.3021, z = 114.1361, rot = 343.6034},
        spawn = {x = 401.9067, y = -1635.7322, z = 29.3657, rot = 140.4202},
    },

    {
        name = 'Wasserverkehr Abschlepphof (Stadt)',
        blipSprite = 410,
        blipColor = 17,
        loc = {x = -788.38, y = -1490.3, z = 1.6, rot = 289.21},
        pedModel = 's_m_y_uscg_01',
        park = {x = -795.29, y = -1502.06, z = 1.0, rot = 109.6},
        spawn = {x = -797.84, y = -1490.21, z = -0.47, rot = 301.0},
    },

    {
        name = 'Luftverkehr Abschlepphof (Stadt)',
        blipSprite = 582,
        blipColor = 17,
        loc = {x = -1032.8596, y = -3015.9185, z = 13.9466, rot = 55.1458},
        pedModel = 's_m_y_uscg_01',
        park = {x = -1070.6587, y = -2989.6521, z = 13.7510, rot = 149.4326},
        spawn = {x = -1013.4315, y = -2984.9795, z = 13.7424, rot = 61.8586}, 
    },

    {
        name = 'Luftverkehr Abschlepphof (Sandy)',
        blipSprite = 582,
        blipColor = 17,
        loc = {x = 2120.6404, y = 4784.6826, z = 40.9703, rot = 292.2419},
        pedModel = 's_m_y_uscg_01',
        park = {x = 2135.3657, y = 4810.0908, z = 41.1960, rot = 299.8427},
        spawn = {x = 2127.4021, y = 4806.3892, z = 41.0705, rot = 113.4392},
    },

    {
        name = 'Landverkehr Abschlepphof (Paleto)',
        blipSprite = 67,
        blipColor = 17,
        loc = {x = 119.5007, y = 6626.4531, z = 31.9564, rot = 232.5061},
        pedModel = 's_m_y_garbage',
        park = {x = -145.1531, y = -980.3021, z = 114.1361, rot = 343.6034}, 
        spawn = {x = 132.0290, y = 6622.3838, z = 31.8139, rot = 314.7908},
    },

    {
        name = 'Wasserverkehr Abschlepphof (Paleto)',
        blipSprite = 410,
        blipColor = 17,
        loc = {x = -1607.6140, y = 5264.9053, z = 3.9741, rot = 167.6555},
        pedModel = 's_m_y_uscg_01',
        park = {x = -1594.2258, y = 5253.4062, z = 1.1274, rot = 24.7285},
        spawn = {x = -1586.3982, y = 5235.0815, z = -1.0823, rot = 205.3903}
    },

}

--[[
Vehicle Classes:  
0: Compacts  
1: Sedans  
2: SUVs  
3: Coupes  
4: Muscle  
5: Sports Classics  
6: Sports  
7: Super  
8: Motorcycles  
9: Off-road  
10: Industrial  
11: Utility  
12: Vans  
13: Cycles  
14: Boats  
15: Helicopters  
16: Planes  
17: Service  
18: Emergency  
19: Military  
20: Commercial  
21: Trains  
]]

Config.restrictedVehicleClassesImpound = {
    ['Polizei Abschlepphof'] = {21, 16, 15, 14},
    ['Landverkehr Abschlepphof (Stadt)'] = {21, 16, 15, 14},
    ['Landverkehr Abschlepphof (Paleto)'] = {21, 16, 15, 14},
    ['Wasserverkehr Abschlepphof (Stadt)'] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 15, 16, 17, 18, 19, 20, 21},
    ['Wasserverkehr Abschlepphof (Paleto)'] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 15, 16, 17, 18, 19, 20, 21},
    ['Luftverkehr Abschlepphof (Stadt)'] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 17, 18, 19, 20, 21},
    ['Luftverkehr Abschlepphof (Sandy)'] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 17, 18, 19, 20, 21},
}


Translation = {
    ['de'] = {
        ['interact_impound'] = 'Drücke ~g~E~s~, um abgeschleppte Fahrzeuge anzuzeigen',
        ['impound'] = 'Impound',
        ['my_impounded_vehicles'] = 'Meine beschlagnahmten Fahrzeuge',
        ['vehicle_model'] = 'Fahrzeugmodell: ',
        ['plate'] = 'Kennzeichen: ',
        ['impound_at'] = 'Beschlagnahmt am: ',
        ['impound_by'] = 'Beschlagnahmt von: ',
        ['caution_allowed'] = 'Zur Kaution freigegeben? ',
        ['desc_impound_by'] = 'Beschlagnahmt von ~b~',
        ['yes'] = '~g~Ja',
        ['no'] = '~r~Nein',
        ['caution'] = 'Kaution: ',
        ['pay_caution'] = 'Kaution bezahlen',
        ['caution_paid'] = 'Dein Fahrzeug ~s~mit dem Kennzeichen ~y~',
        ['caution_paid2'] = ' ~s~wurde für ~r~ ',
        ['caution_paid3'] = '$ ~s~wieder freigegeben.',
        ['not_enough_money'] = '~r~Du hast nicht genügend Geld!',
        ['impound_vehicle'] = 'Fahrzeug beschlagnahmen',
        ['impound_vehicle_final'] = '~r~Fahrzeug beschlagnahmen',
        ['check_caution_allowed'] = 'Zur Kaution freigeben?',
        ['set_caution'] = 'Kaution festlegen',
        ['vehicle_has_no_owner'] = '~r~Das Fahrzeug hat keinen Besitzer!',
        ['impounded_vehicles'] = 'Beschlagnahmte Fahrzeuge',
        ['vehicle_of'] = 'Fahrzeug von ',
        ['impounded_by'] = 'Beschlagnahmt von ~b~',
        ['caution_changed_true'] = '~g~Das Fahrzeug wurde auf Kaution freigegeben.',
        ['caution_changed_false'] = '~g~Das Fahrzeug ist nun nicht mehr auf Kaution freigegeben.',
        ['release_vehicle'] = 'Fahrzeug freigeben',
        ['released_vehicle'] = 'Das Fahrzeug mit dem Kennzeichen ~y~',
        ['released_vehicle2'] = ' ~s~wurde ~g~freigegeben~s~.',
        ['vehicle_impounded'] = 'Das Fahrzeug mit dem Kennzeichen ~y~',
        ['vehicle_impounded2'] = ' ~s~wurde beschlagnahmt',
        ['mph'] = 'mi',
        ['kph'] = 'km',
        ['fuel_tank'] = 'Tank:',
        ['mileage'] = 'Kilometerstand:',
        ['full'] = 'voll',
        ['liter'] = ' Liter',
        ['engine_health'] = 'Motorzustand:',
        ['body_health'] = 'Karosseriezustand:',
        ['impound_fee'] = 'Abschleppgebühr:',
        ['impound_fee_desc'] = 'Fällt an, wenn du hier ausparkst.',
        ['impound_spawn'] = '~o~Fahrzeug ausparken',
        ['cooldown'] = 'Warte noch ~r~',
        ['cooldown2'] = ' Minuten ~s~bevor du das Fahrzeug erneut ausparkst.',
        ['fee_paid'] = 'Fahrzeug für ~o~',
        ['fee_paid2'] = '$ ~s~vom ~o~Abschlepphof ~s~ausgelöst.',
        ['not_in_garage'] = 'Meine abgeschleppten Fahrzeuge',
        ['target_open_impound'] = 'Abschlepphof öffnen',
        ['target_impound_vehicle'] = 'Fahrzeug beschlagnahmen',
    },

    ['en'] = {
        ['interact_impound'] = 'Press ~g~E~s~, to access the Impound',
        ['impound'] = 'Impound',
        ['my_impounded_vehicles'] = 'My impounded vehicles',
        ['vehicle_model'] = 'Vehicle model: ',
        ['plate'] = 'Plate: ',
        ['impound_at'] = 'Impounded at: ',
        ['impound_by'] = 'Impounded by: ',
        ['caution_allowed'] = 'Accessable with security deposit? ',
        ['desc_impound_by'] = 'Impounded by ~b~',
        ['yes'] = '~g~Yes',
        ['no'] = '~r~No',
        ['caution'] = 'Security deposit: ',
        ['pay_caution'] = 'Pay the security deposit',
        ['caution_paid'] = 'Your vehicle ~s~with the plate ~y~',
        ['caution_paid2'] = ' ~s~was released for ~r~ ',
        ['caution_paid3'] = '$ ~s~.',
        ['not_enough_money'] = '~r~You do not have enough money!',
        ['impound_vehicle'] = 'Impound vehicle',
        ['impound_vehicle_final'] = '~r~Impound vehicle',
        ['check_caution_allowed'] = 'Allow security deposit?',
        ['set_caution'] = 'Set security deposit',
        ['vehicle_has_no_owner'] = '~r~Tis vehicle does not have an owner!',
        ['impounded_vehicles'] = 'Impounded vehicles',
        ['vehicle_of'] = 'Vehicle of ',
        ['impounded_by'] = 'Impounded by ~b~',
        ['caution_changed_true'] = '~g~The vehicle is now accessable with a security deposit.',
        ['caution_changed_false'] = '~g~This vehicle can not be accessed with a security deposit anymore.',
        ['release_vehicle'] = 'Release vehicle',
        ['released_vehicle'] = 'The vehicle with the plate ~y~',
        ['released_vehicle2'] = ' ~s~was ~g~released~s~.',
        ['vehicle_impounded'] = 'The vehicle with the plate ~y~',
        ['vehicle_impounded2'] = ' ~s~was ~g~impounded~s~!',
        ['mph'] = 'mi',
        ['kph'] = 'km',
        ['full'] = 'full',
        ['liter'] = ' litre',
        ['engine_health'] = 'Engine health:',
        ['body_health'] = 'Body health:',
        ['fuel_tank'] = 'Fuel:',
        ['mileage'] = 'Mileage:',
        ['impound_fee'] = 'Impound fee:',
        ['impound_fee_desc'] = 'You have to pay this when you get your vehicle here.',
        ['impound_spawn'] = '~o~Get my vehicle',
        ['cooldown'] = 'Wait ~r~',
        ['cooldown2'] = ' minutes ~s~until you get your vehicle again.',
        ['fee_paid'] = 'Got the vehicle from the ~o~Impound ~s~for',
        ['fee_paid2'] = '$~s~.',
        ['not_in_garage'] = 'My despawned vehicles',
        ['target_open_impound'] = 'Open Impound',
        ['target_impound_vehicle'] = 'Impound Vehicle',
    }
}