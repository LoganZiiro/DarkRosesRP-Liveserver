Config = {}

-- YaCA Voice Integration
Config.YaCA = {
    Enabled = true,             -- Auf false setzen wenn YaCA nicht installiert ist
    Ranges = {
        { label = 'Flüstern',  range = 1  },
        { label = 'Normal',    range = 3  },
        { label = 'Rufen',     range = 8  },
    }
}

-- Aktive Module (Ordnernamen aus /modules)
-- Beispiel: Config.Modules = { 'bank', 'radio' }
Config.Modules = {
    -- 'example_app',
}

-- Handy-Einstellungen
Config.Phone = {
    ShowInVehicle = true,       -- Handy auch im Fahrzeug nutzbar
}
