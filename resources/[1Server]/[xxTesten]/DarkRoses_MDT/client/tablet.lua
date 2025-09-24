-- Tablet spezifische Funktionen
local tabletConfig = {
    defaultTransparency = 0.8,
    minTransparency = 0.1,
    maxTransparency = 1.0,
    defaultDarkMode = false
}

-- Tablet Einstellungen laden
function LoadTabletSettings()
    local settings = LoadResourceFile(GetCurrentResourceName(), 'database/tablet_settings.json')
    if settings then
        local data = json.decode(settings)
        if data then
            return data
        end
    end
    return tabletConfig
end

-- Tablet Einstellungen speichern
function SaveTabletSettings(settings)
    local data = json.encode(settings)
    SaveResourceFile(GetCurrentResourceName(), 'database/tablet_settings.json', data, -1)
end

-- Export für andere Ressourcen
exports('getTabletConfig', function()
    return LoadTabletSettings()
end)

exports('setTabletConfig', function(config)
    SaveTabletSettings(config)
end)
