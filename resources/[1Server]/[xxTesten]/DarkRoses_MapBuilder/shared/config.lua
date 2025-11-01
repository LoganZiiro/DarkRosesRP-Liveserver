Config = {}

function DebugPrint(...)
    if not Config.Debug then return end
    print(...)
end

Config.Debug = false



Config.locale = "de"

-- ════════════════════════════════════════════════════════════════════════════════════
-- PERMISSION SYSTEM
-- ════════════════════════════════════════════════════════════════════════════════════

-- Permission system type
-- Options: "ace", "discord", "steam", "license", "everyone"
Config.permissionSystem = "ace"

-- ACE Permission (only used when permissionSystem = "ace")
Config.acePermission = "command.spawnobject"

-- Discord Roles (only used when permissionSystem = "discord")
-- Note: You need to implement your own Discord role checking logic
Config.allowedDiscordAccess = {
    "Owner",
    "Admin Team"
}

-- Steam IDs (only used when permissionSystem = "steam")
Config.allowedSteamIDs = {
    "steam:123456789",
    "steam:987654321"
}

-- License IDs (only used when permissionSystem = "license")
Config.allowedLicenses = {
    "license:abc123",
    "license:def456"
}

-- ════════════════════════════════════════════════════════════════════════════════════
-- COMMANDS
-- ════════════════════════════════════════════════════════════════════════════════════

Config.commands = {
    mainMenu = "mapbuilder"          
}

Config.ignoreSceneType = {
    "christmas"
}

Config.itemsPerPage = 20

Config.renderDistance = 150.0

Config.maxDuration = 20160

Config.enablePredefinedProps = false

Config.propsSource = "both"

Config.predefinedPropsUrl = "https://raw.githubusercontent.com/LoganZiiro/ObjectList-MapBuilder/refs/heads/main/ObjectList.ini"

Config.predefinedProps = {}

Config.customPredefinedProps = {
    -- Work Barriers & Cones
    "ch_chint03_pallet_pile_01",
    
    -- Tool Chests
    "prop_toolchest_01",
    "prop_toolchest_02",
    "prop_toolchest_03",
    "prop_toolchest_04",
    "prop_toolchest_05",
    
    -- Gazebos
    "prop_gazebo_02",
    "prop_gazebo_03",
    
    -- Chairs
    "prop_chair_01a",
    "prop_chair_01b",
    "prop_chair_02",
    "prop_chair_03",
    "prop_chair_04a",
    "prop_chair_05",
    "prop_chair_06",
    "prop_chair_07",
    "prop_chair_08",
    "prop_chair_09",
    "prop_chair_10",
    
    -- Tables
    "prop_table_01",
    "prop_table_02",
    "prop_table_03_chr",
    "prop_table_04_chr",
    "prop_table_05_chr",
    "prop_table_06_chr",
    "prop_picnictable_02",
    "prop_picnictable_01",
    
    -- Benches
    "prop_bench_01a",
    "prop_bench_01b",
    "prop_bench_01c",
    "prop_bench_02",
    "prop_bench_03",
    "prop_bench_04",
    "prop_bench_05",
    "prop_bench_06",
    "prop_bench_07",
    "prop_bench_08",
    "prop_bench_09",
    "prop_bench_10",
    "prop_bench_11"
}

Config.propsChunkSize = 1000

Config.preloadProps = true

Config.scanner = {
    nearDistance = 150.0,     -- <= this distance -> nearIntervalMs
    midDistance = 300.0,      -- <= this distance -> midIntervalMs
    nearIntervalMs = 1000,    -- 1s
    midIntervalMs = 2000,     -- 2s
    farIntervalMs = 5000      -- 5s when > midDistance
}

Config.renderRate = {
    maxPerSecond = 10
}

Config.enableItemSystem = true

-- ════════════════════════════════════════════════════════════════════════════════════
-- OBJECT SPAWN SETTINGS
-- ════════════════════════════════════════════════════════════════════════════════════

-- Standard-Einstellungen für neue Objekte
Config.defaultObjectSettings = {
    hasCollision = true,    -- Objekte haben standardmäßig Kollision
    isFrozen = true         -- Objekte sind standardmäßig eingefroren (statisch)
}

-- Erlaubt Benutzern, Kollision und Freeze beim Spawnen einzustellen
Config.allowSpawnSettings = true

Config.itemGroups = {
    ["mapbuilder_ramp"] = {
        label = "Rampen",
        description = "Verschiedene Rampen für den Straßenbau",
        props = {
            {
                model = "prop_byard_rampold",
                label = "Alte Holzrampe",
                description = "Rampe"
            },
            {
                model = "prop_water_ramp_02",
                label = "Standard Rampe",
                description = "Rampe"
            },
            {
                model = "prop_byard_rampold_cr",
                label = "Große Rampe",
                description = "Rampe"
            },
            {
                model = "prop_water_ramp_03",
                label = "Flache Rampe",
                description = "Rampe"
            }
        }
    },
    ["mapbuilder_barrier"] = {
        label = "Barrieren",
        description = "Verschiedene Absperrungen und Barrieren",
        props = {
            {
                model = "prop_barrier_work05",
                label = "Arbeitsbarriere",
                description = "Standard Baustellenabsperrung"
            },
            {
                model = "prop_barrier_wat_03a",
                label = "Wasserbarrikade",
                description = "Barriere mit Wasserfüllung"
            },
            {
                model = "prop_mp_barrier_01",
                label = "Event Barriere",
                description = "Barriere für Events"
            },
            {
                model = "prop_barrier_work06a",
                label = "Schwere Barriere",
                description = "Schwere Absperrung"
            }
        }
    }
}
