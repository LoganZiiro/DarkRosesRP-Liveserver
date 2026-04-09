-- ══════════════════════════════════════════════════════════════════════════
-- App: Einstellungen — Server
-- ══════════════════════════════════════════════════════════════════════════

local playerSettings = {}   -- { [src] = { voiceRange, notifications, ... } }

-- ─── Standardwerte ──────────────────────────────────────────────────────

local defaults = {
    voiceRange    = 3,
    notifications = true,
    inVehicle     = true,
}

local function GetSettings(src)
    if not playerSettings[src] then
        playerSettings[src] = table.clone and table.clone(defaults) or {
            voiceRange    = defaults.voiceRange,
            notifications = defaults.notifications,
            inVehicle     = defaults.inVehicle,
        }
    end
    return playerSettings[src]
end

-- ─── Spieler-Lifecycle ──────────────────────────────────────────────────

AddEventHandler('playerJoining', function()
    playerSettings[source] = nil   -- wird bei erstem Aufruf initialisiert
    -- TODO: Aus DB laden
end)

AddEventHandler('playerDropped', function()
    playerSettings[source] = nil
end)

-- ─── Events ─────────────────────────────────────────────────────────────

-- Einstellungen senden
RegisterNetEvent('homelands_phone:settings:get', function()
    local src = source
    TriggerClientEvent('homelands_phone:settings:receive', src, GetSettings(src))
end)

-- Einstellung speichern (einzeln oder als Tabelle)
RegisterNetEvent('homelands_phone:settings:save', function(data)
    local src      = source
    local settings = GetSettings(src)
    for k, v in pairs(data) do
        if defaults[k] ~= nil then   -- nur bekannte Keys erlauben
            settings[k] = v
        end
    end
    -- TODO: In DB schreiben
end)

-- Sprachbereich explizit speichern
RegisterNetEvent('homelands_phone:settings:saveVoiceRange', function(range)
    local src      = source
    local settings = GetSettings(src)
    settings.voiceRange = tonumber(range) or defaults.voiceRange
    -- TODO: In DB schreiben
end)
