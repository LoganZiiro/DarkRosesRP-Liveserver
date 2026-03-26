-- Enhanced config.lua with all settings centralized

Config = {}

-- Debug Mode
Config.Debug = false -- Set to true to enable debug information in console

-- Synchronization Modes
Config.SyncModes = {
    DISABLED = -1,
    DYNAMIC = 0,
    STATIC = 1,
    REAL = 2,
    HYBRID = 3  -- New hybrid mode that combines real and dynamic weather
}

-- Current synchronization modes for Weather, Time, and Lights
Config.WeatherMode = Config.SyncModes.HYBRID -- Default: Real (OpenWeatherMap)
Config.TimeMode = Config.SyncModes.REAL  -- Default: Dynamic time progression
Config.LightsMode = Config.SyncModes.STATIC -- Default: Static (manual control)

-- OpenWeather API Settings
Config.OpenWeather = {
    APIKey = "0b026563dd1807d1128b6181e0f7895f", -- Your OpenWeatherMap API key
}

-- The three weather zones with their OpenWeather cities
Config.WeatherZones = {
    ["city"] = {
        name = "Los Santos",
        openWeatherCity = "Elmshorn",
        currentWeather = "CLEAR",
        transitionWeather = "CLEAR",
        transitionFinish = 10000,
        -- New fields for hybrid mode:
        realWeatherCategory = nil,
        realWeatherIntensity = nil,
        weatherVariations = nil,
        openWeatherId = nil,
        openWeatherDescription = nil
    },
    ["paleto"] = {
        name = "Paleto Bay",
        openWeatherCity = "Saas-Fee",
        currentWeather = "CLEAR",
        transitionWeather = "CLEAR",
        transitionFinish = 10000,
        -- New fields for hybrid mode:
        realWeatherCategory = nil,
        realWeatherIntensity = nil,
        weatherVariations = nil,
        openWeatherId = nil,
        openWeatherDescription = nil
    },
    ["cayo"] = {
        name = "Cayo Perico",
        openWeatherCity = "Havana",
        currentWeather = "CLEAR",
        transitionWeather = "CLEAR", 
        transitionFinish = 10000,
        -- New fields for hybrid mode:
        realWeatherCategory = nil,
        realWeatherIntensity = nil,
        weatherVariations = nil,
        openWeatherId = nil,
        openWeatherDescription = nil
    }
}

-- Time Configuration
Config.Time = {
    Scale = 2000,      -- Time interval in ms for dynamic time
    Increase = 1,      -- Minute increase per interval
    DefaultHours = 12, -- Default starting hours
    DefaultMinutes = 0, -- Default starting minutes
    TimeZone = "Europe/Berlin" -- Default timezone for real time
}

-- Weather Configuration
Config.Weather = {
    Transition = 10000,   -- Transition time between weather states in ms
    MinSwitch = 600000,   -- Minimum time between weather switches (10 minutes)
    MaxSwitch = 1800000,  -- Maximum time between weather switches (30 minutes)
    RealWeatherInterval = 1800000, -- 30 minutes between real weather fetches
    MinDynamicCycle = 300000,  -- 5 minutes minimum between dynamic variations
    MaxDynamicCycle = 900000,  -- 15 minutes maximum between dynamic variations
}

-- Lights/Blackout Configuration
Config.Lights = {
    Enabled = true,             -- Default state of artificial lights
    BlackoutEffects = true,     -- Enable special effects during blackouts
    BlackoutSwitchMin = 600000, -- Minimum time between blackouts (10 minutes)
    BlackoutSwitchMax = 1800000, -- Maximum time between blackouts (30 minutes)
    BlackoutDurationMin = 60000, -- Minimum duration of a blackout (1 minute)
    BlackoutDurationMax = 120000, -- Maximum duration of a blackout (2 minutes)
}

-- Valid weather types
Config.ValidWeather = {
    "CLEAR",
    "EXTRASUNNY",
    "CLOUDS",
    "OVERCAST",
    "RAIN",
    "CLEARING",
    "THUNDER",
    "SMOG",
    "FOGGY",
    "XMAS",
    "SNOWLIGHT",
    "BLIZZARD"
}

-- Weather switches for dynamic mode
Config.WeatherSwitches = {
    ["CLEAR"] = {"CLEARING", "OVERCAST"},
    ["CLOUDS"] = {"CLEARING", "OVERCAST"},
    ["OVERCAST"] = {"CLEARING", "CLEAR"},
    ["EXTRASUNNY"] = {"CLEARING", "OVERCAST"},
    ["CLEARING"] = {"FOGGY", "RAIN", "CLOUDS", "EXTRASUNNY", "SMOG"},
    ["THUNDER"] = {"CLEARING", "RAIN"},
    ["RAIN"] = {"CLEARING", "THUNDER", "BLIZZARD", "XMAS"},
    ["BLIZZARD"] = {"XMAS", "RAIN"},
    ["XMAS"] = {"BLIZZARD", "RAIN"},
    ["SMOG"] = {"CLEAR"},
    ["FOGGY"] = {"CLEAR"}
}

-- OpenWeather Condition Codes to GTA-V Weather
Config.OpenWeatherCodes = {
    -- Group 2xx: Thunderstorm
    [200] = "THUNDER", -- thunderstorm with light rain
    [201] = "THUNDER", -- thunderstorm with rain
    [202] = "THUNDER", -- thunderstorm with heavy rain
    [210] = "THUNDER", -- light thunderstorm
    [211] = "THUNDER", -- thunderstorm
    [212] = "THUNDER", -- heavy thunderstorm
    [221] = "THUNDER", -- ragged thunderstorm
    [230] = "THUNDER", -- thunderstorm with light drizzle
    [231] = "THUNDER", -- thunderstorm with drizzle
    [232] = "THUNDER", -- thunderstorm with heavy drizzle
    
    -- Group 3xx: Drizzle
    [300] = "RAIN", -- light intensity drizzle
    [301] = "RAIN", -- drizzle
    [302] = "RAIN", -- heavy intensity drizzle
    [310] = "RAIN", -- light intensity drizzle rain
    [311] = "RAIN", -- drizzle rain
    [312] = "RAIN", -- heavy intensity drizzle rain
    [313] = "RAIN", -- shower rain and drizzle
    [314] = "RAIN", -- heavy shower rain and drizzle
    [321] = "RAIN", -- shower drizzle
    
    -- Group 5xx: Rain
    [500] = "RAIN", -- light rain
    [501] = "RAIN", -- moderate rain
    [502] = "RAIN", -- heavy intensity rain
    [503] = "RAIN", -- very heavy rain
    [504] = "RAIN", -- extreme rain
    [511] = "RAIN", -- freezing rain
    [520] = "RAIN", -- light intensity shower rain
    [521] = "RAIN", -- shower rain
    [522] = "RAIN", -- heavy intensity shower rain
    [531] = "RAIN", -- ragged shower rain
    
    -- Group 6xx: Snow
    [600] = "XMAS", -- light snow
    [601] = "XMAS", -- Snow
    [602] = "XMAS", -- Heavy snow
    [611] = "XMAS", -- Sleet
    [612] = "XMAS", -- Light shower sleet
    [613] = "XMAS", -- Shower sleet
    [615] = "XMAS", -- Light rain and snow
    [616] = "XMAS", -- Rain and snow
    [620] = "XMAS", -- Light shower snow
    [621] = "XMAS", -- Shower snow
    [622] = "XMAS", -- Heavy shower snow
    
    -- Group 7xx: Atmosphere
    [701] = "SMOG", -- mist
    [711] = "SMOG", -- Smoke
    [721] = "SMOG", -- Haze
    [731] = "SMOG", -- sand/ dust whirls
    [741] = "SMOG", -- fog
    [751] = "SMOG", -- sand
    [761] = "SMOG", -- dust
    [762] = "SMOG", -- volcanic ash
    [771] = "SMOG", -- squalls
    [781] = "SMOG", -- tornado
    
    -- Group 800: Clear
    [800] = "CLEAR", -- clear sky
    
    -- Group 80x: Clouds
    [801] = "CLOUDS", -- few clouds: 11-25%
    [802] = "CLOUDS", -- scattered clouds: 25-50%
    [803] = "CLOUDS", -- broken clouds: 51-84%
    [804] = "CLOUDS", -- overcast clouds: 85-100%
}

-- New Weather Categories system for hybrid mode
Config.WeatherCategories = {
    SNOW = {
        base = "XMAS", -- Base weather type
        variations = {
            "XMAS",      -- Regular snow
            "SNOWLIGHT", -- Light snow
            "BLIZZARD"   -- Heavy snow/blizzard
        },
        intensity = {
            light = {600, 620}, -- Light snow IDs
            medium = {601, 621, 615, 616}, -- Medium snow IDs
            heavy = {602, 622, 612, 613} -- Heavy snow IDs
        }
    },
    RAIN = {
        base = "RAIN",
        variations = {
            "RAIN",     -- Regular rain
            "CLEARING", -- Light rain/clearing
            "THUNDER"   -- Heavy rain with thunder
        },
        intensity = {
            light = {300, 301, 310, 311, 500, 520}, -- Light rain/drizzle IDs
            medium = {302, 312, 313, 501, 521}, -- Medium rain IDs
            heavy = {314, 502, 503, 504, 522, 531} -- Heavy rain IDs
        }
    },
    CLEAR = {
        base = "CLEAR",
        variations = {
            "CLEAR",
            "EXTRASUNNY"
        }
    },
    CLOUDS = {
        base = "CLOUDS",
        variations = {
            "CLOUDS",
            "OVERCAST",
            "CLEARING"
        },
        intensity = {
            light = {801}, -- Few clouds
            medium = {802}, -- Scattered clouds
            heavy = {803, 804} -- Broken/overcast clouds
        }
    },
    FOG = {
        base = "FOGGY",
        variations = {
            "FOGGY",
            "SMOG"
        }
    }
}

-- PolyZone Configuration
Config.Zones = {
    -- Los Santos Zone (City)
    city = {
        points = {
            vector2(2798.0125, -3191.9573),
            vector2(4074.7417, 461.4183),
            vector2(4009.5410, 2763.2852),
            vector2(3477.8962, 3254.2024),
            vector2(2949.7356, 3341.5857),
            vector2(2689.1099, 3354.3862),
            vector2(2233.8401, 3242.8552),
            vector2(1943.7421, 3214.3064),
            vector2(1904.2917, 3216.0007),
            vector2(1560.7150, 3097.2590),
            vector2(1361.3981, 2944.7056),
            vector2(766.0138, 2822.1086),
            vector2(705.0204, 2843.1287),
            vector2(336.7398, 2931.6853),
            vector2(-14.5627, 2806.0310),
            vector2(-697.6678, 2771.8057),
            vector2(-1308.5787, 2452.4702),
            vector2(-1575.0428, 2391.2864),
            vector2(-2043.1719, 2310.1433),
            vector2(-2448.2661, 2260.3755),
            vector2(-3317.9448, 2186.0166),
            vector2(-3732.4385, 1300.0002),
            vector2(-3237.3196, -817.2089),
            vector2(-2792.6230, -4093.4666),
            vector2(-506.7281, -4586.1694)
        },
        minZ = 0.0,
        maxZ = 900.0  -- Erhöht für Mount Chiliad (Spitze bei ~850)
    },
    
    -- Paleto Bay Zone
    paleto = {
        points = {
            vector2(4009.5410, 2763.2852),
            vector2(3477.8962, 3254.2024),
            vector2(2949.7356, 3341.5857),
            vector2(2689.1099, 3354.3862),
            vector2(2233.8401, 3242.8552),
            vector2(1943.7421, 3214.3064),
            vector2(1904.2917, 3216.0007),
            vector2(1560.7150, 3097.2590),
            vector2(1361.3981, 2944.7056),
            vector2(766.0138, 2822.1086),
            vector2(705.0204, 2843.1287),
            vector2(336.7398, 2931.6853),
            vector2(-14.5627, 2806.0310),
            vector2(-697.6678, 2771.8057),
            vector2(-1308.5787, 2452.4702),
            vector2(-1575.0428, 2391.2864),
            vector2(-2043.1719, 2310.1433),
            vector2(-2448.2661, 2260.3755),
            vector2(-3317.9448, 2186.0166),
            vector2(-4806.5039, 3156.1306),
            vector2(-2631.0400, 9589.2148),
            vector2(2924.1123, 8670.9912),
            vector2(5648.7681, 5223.2915),
            vector2(4866.2954, 2354.5413)
        },
        minZ = 0.0,
        maxZ = 900.0  -- Erhöht für Mount Chiliad (Spitze bei ~850)
    },
    
    -- Cayo Perico Zone
    cayo = {
        points = {
            vector2(2485.2888, -4410.5869),
            vector2(4985.5088, -3119.2478),
            vector2(7054.2715, -5706.0234),
            vector2(4407.5903, -7692.0186)
        },
        minZ = 0.0,
        maxZ = 900.0  -- Erhöht für Konsistenz mit anderen Zonen
    }
}

-- Permission settings for commands
Config.CommandPermissions = {
    weather = "command.weather",       -- Permission for weather command
    time = "command.time",             -- Permission for time command
    weathermode = "command.weathermode", -- Permission for weathermode command
    timemode = "command.timemode",     -- Permission for timemode command
    lights = "command.lights",         -- Permission for lights command
    lightsmode = "command.lightsmode", -- Permission for lightsmode command
    fetchweather = "command.fetchweather", -- Permission for fetchweather command
    zones = "command.zones",           -- Permission for zones command
    setcity = "command.setcity",       -- Permission for setcity command
    showzone = "command.showzone",      -- Permission for showzone command
    weatherinfo = "command.weatherinfo", -- Permission for new weatherinfo command
    weatherdebug = "command.weatherdebug" -- Permission for debug commands
}