-- client/adminmenu.lua - Adminmenü für DarkRoses_WeatherSync mit Ox_Lib

local isMenuOpen = false
local libReady = false

-- Warten, bis Ox_Lib geladen ist
Citizen.CreateThread(function()
    -- Warten, bis lib verfügbar ist
    while true do
        -- Prüfe, ob lib global verfügbar ist
        if lib and lib.registerContext then
            libReady = true
            break
        -- Prüfe, ob lib über exports verfügbar ist
        elseif exports.ox_lib and exports.ox_lib.registerContext then
            -- Setze lib global, falls es über exports geladen wird
            lib = exports.ox_lib
            libReady = true
            break
        end
        Citizen.Wait(100)
    end
    
    if Config.Debug then
        print('DarkRoses_WeatherSync: Adminmenü bereit (Ox_Lib geladen)')
    end
end)

-- Hilfsfunktion: Modus-Text abrufen
local function GetModeText(mode)
    if mode == Config.SyncModes.DISABLED then return "DEAKTIVIERT"
    elseif mode == Config.SyncModes.DYNAMIC then return "DYNAMISCH"
    elseif mode == Config.SyncModes.STATIC then return "STATISCH"
    elseif mode == Config.SyncModes.REAL then return "ECHTZEIT"
    elseif mode == Config.SyncModes.HYBRID then return "HYBRID"
    else return "UNBEKANNT"
    end
end

-- Hauptmenü öffnen
local function OpenAdminMenu()
    if isMenuOpen then return end
    
    -- Prüfen, ob Ox_Lib bereit ist
    if not libReady or not lib then
        TriggerEvent('chat:addMessage', {
            args = {"^1DarkRoses_WeatherSync", "Ox_Lib ist noch nicht geladen. Bitte warten..."}
        })
        return
    end
    
    isMenuOpen = true

    -- Daten vom Server abrufen
    ESX.TriggerServerCallback('darkroses_weathersync:getAdminData', function(data)
        if not data then
            if lib and lib.notify then
                lib.notify({
                    title = 'DarkRoses_WeatherSync',
                    description = 'Fehler beim Laden der Daten',
                    type = 'error'
                })
            else
                TriggerEvent('chat:addMessage', {
                    args = {"^1DarkRoses_WeatherSync", "Fehler beim Laden der Daten"}
                })
            end
            isMenuOpen = false
            return
        end

        -- Validierung der Daten
        if not data.zones then data.zones = {} end
        if not data.modes then data.modes = {} end
        if not data.time then data.time = {} end
        if not data.lights then data.lights = {} end
        if not data.api then data.api = {} end
        if not data.zonePlayers then data.zonePlayers = {} end

        -- Sicherstellen, dass lib verfügbar ist
        if not lib or not lib.registerContext then
            TriggerEvent('chat:addMessage', {
                args = {"^1DarkRoses_WeatherSync", "Ox_Lib ist nicht verfügbar. Bitte stelle sicher, dass ox_lib installiert ist."}
            })
            isMenuOpen = false
            return
        end

        -- Hauptmenü-Optionen erstellen
        local menuOptions = {
            {
                title = 'Wetter-Informationen',
                description = 'Zeigt alle Wetterdaten für alle Zonen',
                icon = 'cloud',
                onSelect = function()
                    OpenWeatherMenu(data)
                end
            },
            {
                title = 'Zeit-Informationen',
                description = 'Zeigt aktuelle Zeit und Einstellungen',
                icon = 'clock',
                onSelect = function()
                    OpenTimeMenu(data)
                end
            },
            {
                title = 'Beleuchtungs-Informationen',
                description = 'Zeigt Beleuchtungsstatus und Einstellungen',
                icon = 'lightbulb',
                onSelect = function()
                    OpenLightsMenu(data)
                end
            },
            {
                title = 'Modi & Einstellungen',
                description = 'Zeigt alle aktiven Modi',
                icon = 'gear',
                onSelect = function()
                    OpenModesMenu(data)
                end
            },
            {
                title = 'Zonen-Übersicht',
                description = 'Zeigt alle Wetterzonen und Spieler',
                icon = 'map',
                onSelect = function()
                    OpenZonesMenu(data)
                end
            },
            {
                title = 'OpenWeather API',
                description = 'Zeigt API-Status und Informationen',
                icon = 'globe',
                onSelect = function()
                    OpenAPIMenu(data)
                end
            }
        }

        -- Sicherstellen, dass menuOptions eine gültige Tabelle ist
        if not menuOptions or type(menuOptions) ~= 'table' then
            print('^1[ERROR] menuOptions ist keine Tabelle!')
            TriggerEvent('chat:addMessage', {
                args = {"^1DarkRoses_WeatherSync", "Fehler beim Erstellen des Menüs: menuOptions ist keine Tabelle"}
            })
            isMenuOpen = false
            return
        end

        if #menuOptions == 0 then
            print('^1[ERROR] menuOptions ist leer!')
            TriggerEvent('chat:addMessage', {
                args = {"^1DarkRoses_WeatherSync", "Fehler beim Erstellen des Menüs: menuOptions ist leer"}
            })
            isMenuOpen = false
            return
        end

        -- Debug: Prüfe menuOptions
        print('^2[DEBUG] DarkRoses_WeatherSync: Erstelle Menü mit ' .. #menuOptions .. ' Optionen')
        print('^2[DEBUG] menuOptions Type: ' .. type(menuOptions))
        print('^2[DEBUG] lib.registerContext Type: ' .. type(lib.registerContext))

        -- Versuche, das Menü zu registrieren
        -- Verwende exports.ox_lib direkt, falls lib nicht funktioniert
        local oxLib = lib or exports.ox_lib
        
        if not oxLib or not oxLib.registerContext then
            TriggerEvent('chat:addMessage', {
                args = {"^1DarkRoses_WeatherSync", "Ox_Lib registerContext ist nicht verfügbar"}
            })
            isMenuOpen = false
            return
        end

        -- Erstelle die Menü-Konfiguration
        local menuConfig = {
            id = 'weathersync_admin_main',
            title = 'DarkRoses WeatherSync - Admin',
            options = menuOptions,
            onExit = function()
                isMenuOpen = false
            end
        }

        -- Debug: Zeige die Konfiguration
        print('^2[DEBUG] Menü-Konfiguration erstellt')
        print('^2[DEBUG] options count: ' .. #menuConfig.options)

        -- Versuche, das Menü zu registrieren
        local success, err = pcall(function()
            oxLib.registerContext(menuConfig)
        end)

        if not success then
            print('^1[ERROR] Fehler beim Registrieren des Menüs: ' .. tostring(err))
            print('^1[ERROR] menuConfig.options type: ' .. type(menuConfig.options))
            print('^1[ERROR] menuConfig.options value: ' .. tostring(menuConfig.options))
            TriggerEvent('chat:addMessage', {
                args = {"^1DarkRoses_WeatherSync", "Fehler beim Registrieren des Menüs"}
            })
            isMenuOpen = false
            return
        end

        oxLib.showContext('weathersync_admin_main')
    end)
end

-- Wetter-Menü
function OpenWeatherMenu(data)
    if not lib or not lib.registerContext then return end
    
    local weatherOptions = {}

    -- Für jede Zone Wetterdaten hinzufügen
    for zone, zoneData in pairs(data.zones) do
        local weatherInfo = {
            title = zoneData.name,
            description = string.format('Wetter: %s | Stadt: %s', zoneData.currentWeather, zoneData.city or 'N/A'),
            icon = 'cloud-sun',
        }

        -- Zusätzliche Informationen für Hybrid-Modus
        if zoneData.realWeatherCategory then
            weatherInfo.description = weatherInfo.description .. string.format('\nKategorie: %s | Intensität: %s', 
                zoneData.realWeatherCategory, zoneData.realWeatherIntensity or 'N/A')
        end

        if zoneData.openWeatherDescription then
            weatherInfo.description = weatherInfo.description .. string.format('\nBeschreibung: %s', zoneData.openWeatherDescription)
        end

        if zoneData.transitionWeather and zoneData.transitionWeather ~= zoneData.currentWeather then
            weatherInfo.description = weatherInfo.description .. string.format('\nÜbergang zu: %s', zoneData.transitionWeather)
        end

        table.insert(weatherOptions, weatherInfo)
    end

    -- Gesamtübersicht hinzufügen
    table.insert(weatherOptions, {
        title = 'Wetter-Modus',
        description = 'Aktueller Modus: ' .. GetModeText(data.modes.weather),
        icon = 'gear'
    })

    lib.registerContext({
        id = 'weathersync_weather_menu',
        title = 'Wetter-Informationen',
        menu = 'weathersync_admin_main',
        options = weatherOptions
    })

    lib.showContext('weathersync_weather_menu')
end

-- Zeit-Menü
function OpenTimeMenu(data)
    if not lib or not lib.registerContext then return end
    
    local timeOptions = {
        {
            title = 'Aktuelle Zeit',
            description = string.format('%02d:%02d Uhr', data.time.hours, data.time.minutes),
            icon = 'clock'
        },
        {
            title = 'Zeit-Modus',
            description = 'Aktueller Modus: ' .. GetModeText(data.time.mode),
            icon = 'gear'
        },
        {
            title = 'Zeitzone',
            description = 'Zeitzone: ' .. (data.time.timezone or 'N/A'),
            icon = 'globe'
        }
    }

    if data.time.scale then
        table.insert(timeOptions, {
            title = 'Zeit-Skalierung',
            description = string.format('Intervall: %d ms | Erhöhung: %d Min', data.time.scale, data.time.increase or 1),
            icon = 'timer'
        })
    end

    lib.registerContext({
        id = 'weathersync_time_menu',
        title = 'Zeit-Informationen',
        menu = 'weathersync_admin_main',
        options = timeOptions
    })

    lib.showContext('weathersync_time_menu')
end

-- Beleuchtungs-Menü
function OpenLightsMenu(data)
    if not lib or not lib.registerContext then return end
    
    local lightsOptions = {
        {
            title = 'Beleuchtungs-Status',
            description = data.lights.enabled and 'Eingeschaltet' or 'Ausgeschaltet',
            icon = data.lights.enabled and 'lightbulb' or 'lightbulb-off'
        },
        {
            title = 'Beleuchtungs-Modus',
            description = 'Aktueller Modus: ' .. GetModeText(data.modes.lights),
            icon = 'gear'
        }
    }

    if data.lights.blackoutEffects ~= nil then
        table.insert(lightsOptions, {
            title = 'Blackout-Effekte',
            description = data.lights.blackoutEffects and 'Aktiviert' or 'Deaktiviert',
            icon = 'bolt'
        })
    end

    lib.registerContext({
        id = 'weathersync_lights_menu',
        title = 'Beleuchtungs-Informationen',
        menu = 'weathersync_admin_main',
        options = lightsOptions
    })

    lib.showContext('weathersync_lights_menu')
end

-- Modi-Menü
function OpenModesMenu(data)
    if not lib or not lib.registerContext then return end
    
    local modesOptions = {
        {
            title = 'Wetter-Modus',
            description = GetModeText(data.modes.weather),
            icon = 'cloud'
        },
        {
            title = 'Zeit-Modus',
            description = GetModeText(data.modes.time),
            icon = 'clock'
        },
        {
            title = 'Beleuchtungs-Modus',
            description = GetModeText(data.modes.lights),
            icon = 'lightbulb'
        }
    }

    lib.registerContext({
        id = 'weathersync_modes_menu',
        title = 'Modi & Einstellungen',
        menu = 'weathersync_admin_main',
        options = modesOptions
    })

    lib.showContext('weathersync_modes_menu')
end

-- Zonen-Menü
function OpenZonesMenu(data)
    if not lib or not lib.registerContext then return end
    
    local zonesOptions = {}

    for zone, zoneData in pairs(data.zones) do
        local playerCount = data.zonePlayers[zone] or 0
        table.insert(zonesOptions, {
            title = zoneData.name .. ' (' .. zone .. ')',
            description = string.format('Wetter: %s | Spieler: %d | Stadt: %s', 
                zoneData.currentWeather, playerCount, zoneData.city or 'N/A'),
            icon = 'map-pin'
        })
    end

    -- Aktuelle Zone des Spielers hinzufügen
    if data.playerZone then
        table.insert(zonesOptions, {
            title = 'Deine aktuelle Zone',
            description = data.playerZone.name .. ' (' .. data.playerZone.zone .. ')',
            icon = 'location-dot'
        })
    end

    lib.registerContext({
        id = 'weathersync_zones_menu',
        title = 'Zonen-Übersicht',
        menu = 'weathersync_admin_main',
        options = zonesOptions
    })

    lib.showContext('weathersync_zones_menu')
end

-- API-Menü
function OpenAPIMenu(data)
    if not lib or not lib.registerContext then return end
    
    local apiOptions = {
        {
            title = 'API-Status',
            description = data.api.hasKey and 'API-Key vorhanden' or 'Kein API-Key',
            icon = data.api.hasKey and 'check' or 'xmark'
        }
    }

    if data.api.lastFetch then
        table.insert(apiOptions, {
            title = 'Letzte Abfrage',
            description = data.api.lastFetch,
            icon = 'clock'
        })
    end

    if data.api.fetchInterval then
        table.insert(apiOptions, {
            title = 'Abfrage-Intervall',
            description = string.format('%d Minuten', data.api.fetchInterval / 60000),
            icon = 'timer'
        })
    end

    lib.registerContext({
        id = 'weathersync_api_menu',
        title = 'OpenWeather API',
        menu = 'weathersync_admin_main',
        options = apiOptions
    })

    lib.showContext('weathersync_api_menu')
end

-- Befehl zum Öffnen des Adminmenüs
RegisterCommand('weatheradmin', function()
    local playerData = ESX.GetPlayerData()
    
    -- Berechtigung prüfen (kann auch über ACE-Permissions gemacht werden)
    if playerData.job and (playerData.job.name == 'admin' or playerData.job.grade_name == 'boss') then
        OpenAdminMenu()
    else
        -- Alternative: ACE-Permission prüfen
        TriggerServerEvent('darkroses_weathersync:checkAdminPermission')
    end
end, false)

-- Server-Event für Berechtigungsprüfung
RegisterNetEvent('darkroses_weathersync:openAdminMenu')
AddEventHandler('darkroses_weathersync:openAdminMenu', function()
    OpenAdminMenu()
end)

-- ESC-Taste wird automatisch von Ox_Lib gehandhabt

