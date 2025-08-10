-- Bank Locations Configuration

Config.BankLocations = {
    {
        name = "Fleeca Bank - Downtown",
        coords = vector3(150.02, -1040.54, 29.37),
        heading = 340.0,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Fleeca Bank - West",
        coords = vector3(-1212.98, -330.84, 37.79),
        heading = 26.5,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Fleeca Bank - Great Ocean",
        coords = vector3(-2962.71, 482.93, 15.7),
        heading = 357.5,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Fleeca Bank - Highway",
        coords = vector3(1175.07, 2706.41, 38.09),
        heading = 180.0,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Fleeca Bank - Route 68",
        coords = vector3(1653.51, 4850.42, 42.01),
        heading = 280.0,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Pacific Standard Bank",
        coords = vector3(241.04, 227.19, 106.29),
        heading = 340.0,
        blip = {
            enabled = true,
            sprite = 108,
            color = 3,
            scale = 1.0,
            name = "Pacific Standard Bank"
        },
        target = {
            distance = 3.0,
            icon = "fas fa-university",
            label = "Hauptbank öffnen"
        }
    }
}

-- ATM Locations (für zukünftige Erweiterungen)
Config.ATMLocations = {
    -- Downtown
    {coords = vector3(147.71, -1035.77, 29.34), model = `prop_atm_01`},
    {coords = vector3(-56.96, -1752.07, 29.42), model = `prop_atm_02`},
    {coords = vector3(-273.86, -2025.09, 30.14), model = `prop_atm_01`},
    
    -- Vinewood
    {coords = vector3(296.14, -894.34, 29.23), model = `prop_atm_01`},
    {coords = vector3(527.26, -160.76, 57.09), model = `prop_atm_02`},
    
    -- Sandy Shores
    {coords = vector3(1701.21, 6426.55, 32.76), model = `prop_atm_01`},
    {coords = vector3(1735.32, 6410.52, 35.04), model = `prop_atm_02`},
    
    -- Paleto Bay
    {coords = vector3(-112.20, 6471.03, 31.63), model = `prop_atm_01`},
    {coords = vector3(-97.29, 6455.48, 31.46), model = `prop_atm_02`},
    
    -- Airport
    {coords = vector3(-821.62, -1081.88, 11.13), model = `prop_atm_01`},
    {coords = vector3(-846.27, -341.79, 38.68), model = `prop_atm_02`},
    
    -- Mirror Park
    {coords = vector3(1171.54, 2702.55, 38.18), model = `prop_atm_01`},
    {coords = vector3(1153.70, 2671.36, 38.14), model = `prop_atm_02`}
}