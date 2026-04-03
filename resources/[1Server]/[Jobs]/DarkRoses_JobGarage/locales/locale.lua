Locales = {}

-- Debug-Funktion
local function DebugPrint(...)
    if Config and Config.Debug then
        print(...)
    end
end

function _(str, ...)
    local locale = Config and Config.Locale or 'de'
    
    if Locales[locale] then
        if Locales[locale][str] then
            return string.format(Locales[locale][str], ...)
        else
            -- Debug: Zeige welcher Key fehlt
            DebugPrint('[Homelands Garage] Fehlende Übersetzung: [' .. locale .. '][' .. str .. ']')
            return 'Translation [' .. locale .. '][' .. str .. '] does not exist'
        end
    else
        DebugPrint('[Homelands Garage] Sprache nicht geladen: ' .. locale)
        return 'Locale [' .. locale .. '] not loaded'
    end
end

function _U(str, ...)
    return tostring(_(str, ...)):upper()
end

-- Debug: Zeige geladene Sprachen beim Start
if IsDuplicityVersion() then
    -- Server-seitig
    CreateThread(function()
        Wait(2000)
        DebugPrint('[Homelands Garage] SERVER - Geladene Locales:')
        for locale, keys in pairs(Locales) do
            local count = 0
            for key in pairs(keys) do count = count + 1 end
            DebugPrint('  - ' .. locale .. ': ' .. count .. ' Übersetzungen')
        end
        DebugPrint('[Homelands Garage] SERVER - Aktive Sprache: ' .. (Config and Config.Locale or 'nicht gesetzt'))
    end)
else
    -- Client-seitig
    CreateThread(function()
        Wait(2000)
        DebugPrint('[Homelands Garage] CLIENT - Geladene Locales:')
        for locale, keys in pairs(Locales) do
            local count = 0
            for key in pairs(keys) do count = count + 1 end
            DebugPrint('  - ' .. locale .. ': ' .. count .. ' Übersetzungen')
        end
        DebugPrint('[Homelands Garage] CLIENT - Aktive Sprache: ' .. (Config and Config.Locale or 'nicht gesetzt'))
    end)
end

