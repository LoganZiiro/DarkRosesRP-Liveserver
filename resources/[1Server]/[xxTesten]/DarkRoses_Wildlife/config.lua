Config = {}

Config.Debug = true

Config.ServerTickMs = 10000
Config.ClientCheckIntervalMs = 5000
Config.SpawnAttemptLimit = 20
Config.DefaultSpawnRadius = 25.0
Config.SpawnMinDistanceFromPlayer = 15.0
Config.CacheSaveIntervalMs = 30000
Config.DefaultHarvestWeapon = 'WEAPON_KNIFE'

Config.Animals = {
    ['a_c_deer'] = {
        label = 'Hirsch',
        requiredWeapon = 'WEAPON_KNIFE',
        inspectLabel = 'Hirsch untersuchen',
        harvestLabel = 'Hirsch ausweiden',
        inspectText = 'Ein erlegter Hirsch. Mit dem richtigen Werkzeug lässt sich hier noch einiges holen.',
        loot = {
            { item = 'test_1', min = 2, max = 4 },
            { item = 'test_2', min = 1, max = 1 }
        }
    },
    ['a_c_boar'] = {
        label = 'Wildschwein',
        requiredWeapon = 'WEAPON_KNIFE',
        inspectLabel = 'Wildschwein untersuchen',
        harvestLabel = 'Wildschwein ausweiden',
        inspectText = 'Das Wildschwein ist verendet. Vielleicht lohnt sich ein Messer.',
        loot = {
            { item = 'test_3', min = 2, max = 3 },
            { item = 'test_4', min = 1, max = 1 }
        }
    }
}

Config.Zones = {
    -- Beispielzone: Koordinaten bitte auf euren Server anpassen!
    {
        name = "kuhfeld",
        label = "Kuh Farm",
        poly = {
            points = {
                vector2(1169.5391, 1821.6132),
                vector2(1174.0109, 1826.2018),
                vector2(1179.8186, 1842.9115),
                vector2(1185.5293, 1855.0558),
                vector2(1188.6079, 1860.5134),
                vector2(1200.9508, 1875.1527),
                vector2(1206.6333, 1883.3047),
                vector2(1205.8824, 1902.9617),
                vector2(1218.8635, 1918.5719),
                vector2(1236.8795, 1927.4569),
                vector2(1253.9066, 1938.7379),
                vector2(1270.7439, 1936.7177),
                vector2(1218.2531, 1981.8645),
                vector2(1156.4431, 2042.0790),
                vector2(1131.6111, 2044.0239),
                vector2(1075.1772, 2048.3262),
                vector2(1079.8160, 2025.8683),
                vector2(1102.0834, 1980.5624),
                vector2(1116.1415, 1947.0046),
                vector2(1131.4882, 1901.7468),
                vector2(1144.8296, 1867.3995),
                vector2(1156.0673, 1841.9519)
            },
            minZ = 45.0, 
            maxZ = 83.0
        },
        spawn = {
            zoneMax = 2,
            models = {
                { model = 'a_c_deer', max = 1 },
                { model = 'a_c_boar', max = 1 }
            },
            spawnRadius = 35.0,
            taskScenario = nil, -- z. B. 'WORLD_DEER_GRAZING'
            wander = true
        }
    }
}

Config.Messages = {
    missingZone = "Zone %s nicht gefunden.",
    noPlayersAvailable = "Keine Spieler in Zone %s für Spawn verfügbar.",
    noModelAvailable = "Keine NPC-Modelle verfügbar für Zone %s.",
    spawnFailed = "Spawn in Zone %s für Modell %s fehlgeschlagen.",
    harvestUnavailable = "Dieses Tier kann derzeit nicht ausgeweidet werden.",
    harvestFinished = "Dieses Tier wurde bereits ausgeweidet.",
    noHarvestData = "Für dieses Tier wurde keine Beute definiert.",
    harvestInvalid = "Ungültiger Spielerzustand.",
    harvestNoTool = "Du benötigst ein Messer, um das Tier auszunehmen.",
    harvestSuccess = "Du hast das Tier erfolgreich ausgeweidet.",
    inspectLabel = "Tier untersuchen",
    harvestLabel = "Tier ausweiden",
    inspectDefault = "Ein Tierkadaver liegt vor dir."
}

