Config = {}

-- General Settings
Config.Debug = true -- Set to true for debug information
Config.UseESX = true -- Set to false if you don't use ESX framework

-- Bus System Settings
Config.BusSystem = {
    Enabled = true,
    BusStopBlip = {
        Sprite = 513,
        Color = 3,
        Display = 4,
        Scale = 0.7,
        Name = "Bushaltestelle"
    },
    BusMarker = {
        Type = 1,
        Size = {x = 1.5, y = 1.5, z = 0.5},
        Color = {r = 255, g = 165, b = 0, a = 100},
        BobUpAndDown = true
    },
    BusFare = 10, -- Cost in $ for taking the bus
    DriverModel = "s_m_m_gentransport", -- Model name for bus driver
    WaitTimeAtStop = 30000, -- Time in ms bus waits at stop
    NpcRespawnOnFail = true, -- If NPC driver gets stuck or crashes, should we respawn
    BusList = { -- List of possible bus models to use
        "bus",
        "coach",
        "airbus"
    },
    RouteColors = { -- Colors for each route blip
        [1] = 5,  -- Yellow
        [2] = 38, -- Orange
        [3] = 46, -- Purple
        [4] = 2   -- Green
    },
    ShowRoutesOnMap = false, -- Show all routes on map
    MaxPassengers = 15, -- Maximum number of players that can be on a bus
}

Config.BusSystem.BusBlip = {
    Enabled = true,
    Sprite = 513,     -- Das Bus-Symbol
    Color = 0,        -- Die Farbe wird später durch die Route überschrieben
    Display = 4,
    Scale = 0.7,
    Name = "Bus"
}

-- Ticket System Settings
Config.TicketSystem = {
    Enabled = true,
    Tickets = {
        {
            ItemName = "bus_ticket_day",  -- Item name in database
            Label = "1-Day Transit Pass",
            Duration = "day"
        },
        {
            ItemName = "bus_ticket_week", -- Item name in database
            Label = "7-Day Transit Pass",
            Duration = "week"
        },
        {
            ItemName = "bus_ticket_month", -- Item name in database
            Label = "30-Day Transit Pass",
            Duration = "month"
        }
    },
    FareEvasionDetectionChance = 20, -- Percentage chance (0-100) of fare evasion being detected
    DispatchJobs = {"police", "sheriff"} -- Jobs that will receive fare evasion alerts
}

-- Bus Routes
Config.BusRoutes = {
    {
        Id = 1,
        Name = "Stadtlinie 1",
        VehicleModel = "bus",
        ActiveBuses = 1, -- Number of buses on this route
        TravelTimeFactor = 1.0, -- Multiplier for travel time between stops (1.0 is normal)
        RouteColor = 5, -- Color for the route display
        Stops = {
            {
                Name = "Zentrum",
                Coords = vector3(229.1764, -833.4077, 30.2650),
                Heading = 70.0,
                IsStop = true, -- Bus will stop here
            },
            {
                Name = "Krankenhaus",
                Coords = vector3(114.4950, -784.1721, 31.3081),
                Heading = 71.0,
                IsStop = true, -- Bus will stop here
            },
            {
                Name = "Strawberry", 
                Coords = vector3(-25.6333, -1140.8928, 26.9531),
                Heading = 273.00,
                IsStop = false, -- Bus will drive by without stopping
            }
        }
    },
    {
        Id = 2,
        Name = "Flughafenlinie",
        VehicleModel = "bus",
        ActiveBuses = 1, -- Number of buses on this route
        TravelTimeFactor = 1.0, -- Multiplier for travel time between stops (1.0 is normal)
        RouteColor = 6, -- Color for the route display
        Stops = {
            {
                Name = "Flughafen",
                Coords = vector3(-1049.9297, -2720.5579, 20.0891),
                Heading = 244.3849,
                IsStop = true, -- Bus will stop here
            },
            {
                Name = "Flughafen Wegpunkt",
                Coords = vector3(-780.0635, -2489.8796, 14.0570),
                Heading = 331.2242,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "City Wegpunkt",
                Coords = vector3(-146.9425, -1752.7324, 30.1087),
                Heading = 320.8505,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Polizei",
                Coords = vector3(375.1035, -958.3176, 29.3477),
                Heading = 266.2293,
                IsStop = true, -- Bus will stop here
            },
            {
                Name = "Polizei Wegpunkt1",
                Coords = vector3(396.7071, -992.7396, 29.3987),
                Heading = 177.0526,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Polizei Wegpunkt2",
                Coords = vector3(357.3060, -1043.4116, 29.3388),
                Heading = 86.9575,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Meetingpoint Wegpunkt1",
                Coords = vector3(250.5237, -975.8851, 29.4090),
                Heading = 339.1876,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Meetingpoint Wegpunkt2",
                Coords = vector3(278.7336, -883.9158, 29.1617),
                Heading = 339.7984,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Meetingpoint Wegpunkt3",
                Coords = vector3(207.8950, -820.0908, 30.7754),
                Heading = 70.3664,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "MD",
                Coords = vector3(273.6500, -589.2087, 43.1491),
                Heading = 338.0041,
                IsStop = true, -- Bus will stop here
            },
            {
                Name = "MD Wegpunkt1",
                Coords = vector3(303.9991, -490.7916, 43.3588),
                Heading = 339.4751,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "MD Wegpunkt2",
                Coords = vector3(311.7317, -414.6801, 45.0331),
                Heading = 346.9371,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Kortz Wegpunkt",
                Coords = vector3(-198.7818, -188.4701, 43.7550),
                Heading = 70.2725,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "LSC",
                Coords = vector3(-370.3343, -194.6379, 37.1074),
                Heading = 111.7649,
                IsStop = true, -- Bus will stop here
            },
            {
                Name = "LSC Wegpunkt1",
                Coords = vector3(-437.3842, -232.6573, 36.1776),
                Heading = 120.9076,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "LSC Wegpunkt2",
                Coords = vector3(-545.8040, -281.8844, 35.1930),
                Heading = 112.4349,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "CityHall Wegpunkt1",
                Coords = vector3(-612.5029, -199.3248, 37.4207),
                Heading = 29.7817,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "CityHall Wegpunkt2",
                Coords = vector3(-678.1633, -87.4326, 37.7525),
                Heading = 30.0487,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "CityHall Wegpunkt3",
                Coords = vector3(-699.1775, -46.3451, 37.7937),
                Heading = 27.1461,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "CityHall Wegpunkt4",
                Coords = vector3(-768.5580, -58.3865, 37.8790),
                Heading = 117.7063,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "CityHall Wegpunkt5",
                Coords = vector3(-785.7018, -97.3866, 37.6944),
                Heading = 207.6038,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Fahrschule",
                Coords = vector3(-909.7374, -179.4881, 37.6418),
                Heading = 117.2020,
                IsStop = true, -- Bus will stop here
            },
            {
                Name = "Fahrschule Wegpunkt1",
                Coords = vector3(-959.7610, -200.5589, 37.5632),
                Heading = 116.5117,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Fahrschule Wegpunkt2",
                Coords = vector3(-1040.7418, -249.9720, 37.7977),
                Heading = 117.8195,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Fahrschule Wegpunkt3",
                Coords = vector3(-1138.2202, -278.8123, 37.7858),
                Heading = 64.1022,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Fahrschule Wegpunkt4",
                Coords = vector3(-1278.9766, -328.1075, 36.7903),
                Heading = 115.5059,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Fahrschule Wegpunkt5",
                Coords = vector3(-1359.8406, -374.6398, 36.7629),
                Heading = 122.2127,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "Fahrschule Wegpunkt6",
                Coords = vector3(-1320.4548, -488.6015, 33.3272),
                Heading = 216.7595,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "DOJ",
                Coords = vector3(-1273.6003, -553.6360, 30.3992),
                Heading = 219.0511,
                IsStop = true, -- Bus will stop here
            },
            {
                Name = "DOJ Wegpunkt1",
                Coords = vector3(-771.6398, -1690.7522, 29.0931),
                Heading = 180.4261,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "DOJ Wegpunkt2",
                Coords = vector3(-729.3235, -1914.2523, 27.2117),
                Heading = 194.8869,
                IsStop = false, -- Bus will stop here
            },
            {
                Name = "DOJ Wegpunkt3",
                Coords = vector3(-783.7383, -2186.6382, 16.1899),
                Heading = 131.9946,
                IsStop = false, -- Bus will stop here
            },
        }
    }
    
}

-- Translations
Config.Locale = 'de' -- Change to your locale

Config.Locales = {
    ['de'] = {
        ['press_to_use'] = 'Drücke ~INPUT_CONTEXT~ um den Bus zu nutzen',
        ['bus_fare'] = 'Busfahrkarte für $%s gekauft',
        ['not_enough_money'] = 'Du hast nicht genug Geld für ein Ticket',
        ['bus_full'] = 'Der Bus ist voll, warte auf den nächsten',
        ['board_bus'] = 'Du bist eingestiegen',
        ['leave_bus'] = 'Du bist ausgestiegen',
        ['next_stop'] = 'Nächster Halt: %s',
        ['arriving_at'] = 'Ankunft an: %s',
        ['no_buses'] = 'Momentan sind keine Busse verfügbar',
        ['cannot_exit_moving_bus'] = 'Du kannst nicht aussteigen während der Bus fährt.',
        -- Ticket system translations
        ['ticket_title'] = 'Fahrkartensystem',
        ['ticket_activated'] = 'Dein %s wurde aktiviert und ist gültig bis %s',
        ['already_have_ticket'] = 'Du hast bereits eine gültige Fahrkarte bis %s',
        ['ticket_valid_until'] = 'Deine Fahrkarte ist gültig bis %s',
        ['ticket_valid_until_unknown'] = 'Deine Fahrkarte ist gültig',
        ['ticket_status_valid'] = 'Du hast eine gültige Fahrkarte bis %s',
        ['ticket_status_invalid'] = 'Du hast keine gültige Fahrkarte',
        ['fare_evasion_title'] = 'Schwarzfahren',
        ['fare_evasion_warning'] = 'Du hast keine gültige Fahrkarte. Vorsicht vor Kontrolleuren!',
        ['fare_evasion_report'] = 'Schwarzfahrer erwischt (automatischer Notruf)'
    },
    ['en'] = {
        ['press_to_use'] = 'Press ~INPUT_CONTEXT~ to use the bus',
        ['bus_fare'] = 'Purchased bus ticket for $%s',
        ['not_enough_money'] = 'You do not have enough money for a ticket',
        ['bus_full'] = 'The bus is full, wait for the next one',
        ['board_bus'] = 'You have boarded the bus',
        ['leave_bus'] = 'You have left the bus',
        ['next_stop'] = 'Next stop: %s',
        ['arriving_at'] = 'Arriving at: %s',
        ['no_buses'] = 'No buses are currently available',
        ['cannot_exit_moving_bus'] = 'You cannot exit while the bus is moving.',
        -- Ticket system translations
        ['ticket_title'] = 'Transit Ticket System',
        ['ticket_activated'] = 'Your %s has been activated and is valid until %s',
        ['already_have_ticket'] = 'You already have a valid ticket until %s',
        ['ticket_valid_until'] = 'Your ticket is valid until %s',
        ['ticket_valid_until_unknown'] = 'Your ticket is valid',
        ['ticket_status_valid'] = 'You have a valid ticket until %s',
        ['ticket_status_invalid'] = 'You do not have a valid ticket',
        ['fare_evasion_title'] = 'Fare Evasion',
        ['fare_evasion_warning'] = 'You do not have a valid ticket. Watch out for ticket inspectors!',
        ['fare_evasion_report'] = 'Fare evader detected (automatic alert)'
    }
}
