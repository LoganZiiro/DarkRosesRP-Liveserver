Config = {}

-- Mapper Einstellungen
Config.Mapper = {
    key = 'F6', -- Taste zum Öffnen des Mappers
    maxDistance = 50.0, -- Maximale Distanz für Prop Platzierung
    gridSize = 0.5, -- Grid Größe für Snap-to-Grid
    enableSnap = true, -- Snap-to-Grid aktivieren
    enableRotation = true, -- Rotation aktivieren
    enableScaling = true, -- Skalierung aktivieren
    defaultPermission = 'private', -- Standard-Berechtigung (private, job, public)
}

-- Berechtigungssystem
Config.Permissions = {
    private = {
        name = 'Privat',
        description = 'Nur du kannst es abbauen',
        color = '#ff6b6b'
    },
    job = {
        name = 'Job',
        description = 'Alle mit dem gleichen Job können es abbauen',
        color = '#4ecdc4'
    },
    public = {
        name = 'Öffentlich',
        description = 'Alle können es abbauen',
        color = '#45b7d1'
    }
}

-- Item Konfiguration
Config.Items = {
    -- Option 1: Gruppierte Items (ein Item = mehrere Props)
    ['ramp'] = {
        name = 'Rampen',
        type = 'group',
        props = {
            'prop_bench_01a',
            'prop_ramp_02', 
            'prop_ramp_03',
            'prop_ramp_04',
            'prop_ramp_05'
        }
    },
    ['barrier'] = {
        name = 'Barrieren',
        type = 'group',
        props = {
            'prop_barrier_work01',
            'prop_barrier_work02',
            'prop_barrier_work03',
            'prop_barrier_work04',
            'prop_barrier_work05'
        }
    },
    ['cone'] = {
        name = 'Kegel',
        type = 'group',
        props = {
            'prop_roadcone01a',
            'prop_roadcone01b',
            'prop_roadcone01c',
            'prop_roadcone02a',
            'prop_roadcone02b'
        }
    },
    
    -- Option 2: Einzelne Items (ein Item = ein Prop)
    ['single_ramp'] = {
        name = 'Ramp 01',
        type = 'single',
        prop = 'prop_ramp_01'
    },
    ['single_barrier'] = {
        name = 'Barriere 01', 
        type = 'single',
        prop = 'prop_barrier_work01'
    },
    ['single_cone'] = {
        name = 'Kegel 01',
        type = 'single', 
        prop = 'prop_roadcone01a'
    }
}

-- UI Einstellungen
Config.UI = {
    position = 'top-right',
    width = 300,
    height = 400,
    showPreview = true,
    previewSize = 100
}

-- Speicher Einstellungen
Config.Save = {
    maxMaps = 10,
    autoSave = true,
    saveInterval = 30000 -- 30 Sekunden
}
