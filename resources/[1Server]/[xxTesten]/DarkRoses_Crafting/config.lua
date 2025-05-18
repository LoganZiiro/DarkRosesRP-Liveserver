-- ====================================================
-- ============= Crafting-System Konfiguration ===========
-- ====================================================

Config = {}
Config.Debug = false -- Debug-Modus aktivieren/deaktivieren

-- Craftingstationen
Config.CraftingStations = {
    ["waffentisch"] = {
        label = "Waffenwerkbank",
        model = `prop_toolchest_03`, -- Prop Model Hash
        coords = {
            vector3(1224.4, -1434.6, 34.8), -- Standort 1
            vector3(1775.4, 3335.6, 41.1),  -- Standort 2
        },
        radius = 2.0, -- Interaktionsradius
        allowedRecipes = {"minderwertige_waffenteile", "billige_waffenteile", "billige_waffenteile2", "waffen_oel"} -- Erlaubte Rezepte an dieser Station
    },
}

-- Rezepte
Config.Recipes = {
    ["minderwertige_waffenteile"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "Minderwertige Waffenteile",
        ingredients = {
            {item = "eisen", amount = 1},
            {item = "gummi", amount = 1}
        },
        time = 5, -- Sekunden für die Herstellung
        output = {item = "minderwertige_waffenteile", amount = 1},
        requiresRecipe = false, -- Spieler benötigt Rezept
        showAlways = false,
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    },
    ["billige_waffenteile"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "billige Waffenteile",
        ingredients = {
            {item = "eisen", amount = 1},
            {item = "gummi", amount = 1}
        },
        time = 5,
        output = {item = "billige_waffenteile", amount = 1},
        requiresRecipe = true,
        showAlways = false,
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    },
    ["rezept_waffenoel"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "Waffen Oel",
        ingredients = {
            {item = "eisen", amount = 1},
            {item = "phone", amount = 1}
        },
        time = 5,
        output = {item = "billige_waffenteile", amount = 1},
        requiresRecipe = true,
        showAlways = false,
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    },
    ["billige_waffenteile2"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "billige Waffenteile 2",
        ingredients = {
            {item = "eisen", amount = 1},
            {item = "gummi", amount = 1},
            {item = "gummi2", amount = 1}
        },
        time = 5,
        output = {item = "billige_waffenteile2", amount = 1},
        requiresRecipe = false,
        showAlways = true,
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    }
}

-- Benachrichtigungen (passen Sie diese an Ihr Benachrichtigungssystem an)
Config.Notifications = {
    cooldown = 5000, -- Anzeigedauer in Millisekunden
    types = {
        success = "success",
        error = "error",
        info = "info"
    }
}

-- UI-Einstellungen
Config.UI = {
    menu = "esx_menu_default", -- ESX Menüsystem
    progressbar = "DarkRoses_Progressbar", -- Welche Progressbar-Ressource soll verwendet werden?
}
