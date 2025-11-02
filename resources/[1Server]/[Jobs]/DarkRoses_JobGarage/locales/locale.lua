Locales = {}

function _(str, ...)
    local locale = Config and Config.Locale or 'de'
    
    if Locales[locale] then
        if Locales[locale][str] then
            return string.format(Locales[locale][str], ...)
        else
            -- Debug: Zeige welcher Key fehlt
            print('[DarkRoses Garage] Fehlende Übersetzung: [' .. locale .. '][' .. str .. ']')
            return 'Translation [' .. locale .. '][' .. str .. '] does not exist'
        end
    else
        print('[DarkRoses Garage] Sprache nicht geladen: ' .. locale)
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
        print('[DarkRoses Garage] SERVER - Geladene Locales:')
        for locale, keys in pairs(Locales) do
            local count = 0
            for key in pairs(keys) do count = count + 1 end
            print('  - ' .. locale .. ': ' .. count .. ' Übersetzungen')
        end
        print('[DarkRoses Garage] SERVER - Aktive Sprache: ' .. (Config and Config.Locale or 'nicht gesetzt'))
    end)
else
    -- Client-seitig
    CreateThread(function()
        Wait(2000)
        print('[DarkRoses Garage] CLIENT - Geladene Locales:')
        for locale, keys in pairs(Locales) do
            local count = 0
            for key in pairs(keys) do count = count + 1 end
            print('  - ' .. locale .. ': ' .. count .. ' Übersetzungen')
        end
        print('[DarkRoses Garage] CLIENT - Aktive Sprache: ' .. (Config and Config.Locale or 'nicht gesetzt'))
    end)
end

