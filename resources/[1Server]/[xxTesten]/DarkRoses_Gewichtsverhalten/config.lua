Config = {}

-- Player weight configuration
Config.Player = {
    -- Weight thresholds as percentage of max capacity
    Thresholds = {
        Light = 60,    -- 0-60% (normal speed)
        Medium = 80,   -- 61-80% (slightly reduced speed)
        Heavy = 90,    -- 81-90% (significantly reduced speed)
        Overload = 100 -- 91-100% (severely reduced speed + stamina drain)
    },
    
    -- Speed multipliers for each weight threshold
    SpeedMultipliers = {
        Light = 1.0,   -- 100% normal speed
        Medium = 0.85, -- 85% normal speed
        Heavy = 0.65,  -- 65% normal speed
        Overload = 0.4 -- 40% normal speed
    },
    
    -- Stamina drain multipliers
    StaminaDrain = {
        Light = 1.0,   -- Normal stamina drain
        Medium = 1.5,  -- 50% increased stamina drain
        Heavy = 2.5,   -- 150% increased stamina drain
        Overload = 4.0 -- 300% increased stamina drain
    },
    
    -- Visual effects
    Effects = {
        EnableScreenEffect = true,  -- Enable screen effects at high weights
        EffectTime = 10000,         -- Effect duration in ms
        NotifyEnabled = true,       -- Show notification when weight category changes
        NotifyDuration = 5000,      -- Notification duration in ms
    }
}

-- Vehicle weight configuration
Config.Vehicle = {
    -- Weight thresholds as percentage of trunk capacity
    Thresholds = {
        Light = 60,    -- 0-60% (normal handling)
        Medium = 80,   -- 61-80% (slightly reduced handling)
        Heavy = 90,    -- 81-90% (significantly reduced handling)
        Overload = 100 -- 91-100% (severely reduced handling + acceleration)
    },
    
    -- Handling multipliers for each weight threshold
    HandlingMultipliers = {
        Light = 1.0,   -- 100% normal handling
        Medium = 0.9,  -- 90% normal handling
        Heavy = 0.7,   -- 70% normal handling
        Overload = 0.5 -- 50% normal handling
    },
    
    -- Acceleration multipliers
    AccelerationMultipliers = {
        Light = 1.0,   -- 100% normal acceleration
        Medium = 0.85, -- 85% normal acceleration
        Heavy = 0.65,  -- 65% normal acceleration
        Overload = 0.4 -- 40% normal acceleration
    },
    
    -- Brake power multipliers
    BrakeMultipliers = {
        Light = 1.0,   -- 100% normal braking
        Medium = 0.9,  -- 90% normal braking
        Heavy = 0.75,  -- 75% normal braking
        Overload = 0.6 -- 60% normal braking
    },
    
    -- Visual effects
    Effects = {
        NotifyEnabled = true,       -- Show notification when weight category changes
        NotifyDuration = 5000,      -- Notification duration in ms
        VehicleSmokeAtOverload = true  -- Vehicle emits smoke when overloaded
    }
}

-- Notification configuration
Config.Notifications = {
    Player = {
        Light = {
            Title = "Gewicht",
            Message = "Du fühlst dich leicht und beweglich",
            Type = "success"
        },
        Medium = {
            Title = "Gewicht",
            Message = "Du beginnst, die Last zu spüren",
            Type = "primary"
        },
        Heavy = {
            Title = "Gewicht",
            Message = "Deine Last verlangsamt dich deutlich",
            Type = "warning"
        },
        Overload = {
            Title = "Gewicht",
            Message = "Du bist überladen und kaum bewegungsfähig!",
            Type = "error"
        }
    },
    Vehicle = {
        Light = {
            Title = "Fahrzeug Beladung",
            Message = "Fahrzeug ist normal beladen",
            Type = "success"
        },
        Medium = {
            Title = "Fahrzeug Beladung",
            Message = "Die Beladung beeinflusst leicht das Fahrverhalten",
            Type = "primary"
        },
        Heavy = {
            Title = "Fahrzeug Beladung",
            Message = "Schwere Beladung beeinträchtigt das Fahrverhalten",
            Type = "warning"
        },
        Overload = {
            Title = "Fahrzeug Beladung",
            Message = "Fahrzeug ist überladen! Fahrverhalten stark beeinträchtigt!",
            Type = "error"
        }
    }
}

-- Update intervals (in ms)
Config.UpdateInterval = {
    Player = 1000,  -- Check player weight every second
    Vehicle = 1500  -- Check vehicle weight every 1.5 seconds
}