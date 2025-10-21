local blacklistCache = {}
local lastCacheUpdate = 0
local apiAvailable = false

-- ==================== API FUNKTIONEN ====================

-- API Request mit Retry-Logik
function PerformAPIRequest(endpoint, method, data, callback, retryCount)
    retryCount = retryCount or 0
    
    local url = Config.API.URL .. endpoint
    local headers = {
        ['Content-Type'] = 'application/json',
        ['X-API-Key'] = Config.API.Key
    }
    
    local body = data and json.encode(data) or nil
    
    PerformHttpRequest(url, function(statusCode, responseText, headers)
        if statusCode == 200 then
            local success, response = pcall(json.decode, responseText)
            if success and response then
                callback(true, response)
            else
                callback(false, 'Fehlerhafte API-Antwort')
            end
        else
            -- Retry bei Fehler
            if retryCount < Config.RetryAttempts then
                Wait(500) -- Kurz warten
                PerformAPIRequest(endpoint, method, data, callback, retryCount + 1)
            else
                callback(false, 'API Fehler: ' .. (statusCode or 'Timeout'))
            end
        end
    end, method or 'GET', body, headers, {timeout = Config.API.Timeout})
end

-- Blacklist Cache von API laden
function RefreshBlacklistCache()
    PerformAPIRequest('/api/blacklist', 'GET', nil, function(success, response)
        if success and response.success then
            blacklistCache = response.data or {}
            lastCacheUpdate = os.time()
            apiAvailable = true
            print(string.format('[BLACKLIST] ^2Cache aktualisiert: %d Einträge geladen^7', #blacklistCache))
        else
            apiAvailable = false
            print('[BLACKLIST] ^3Warnung: API nicht erreichbar^7')
        end
    end)
end

-- Spieler direkt über API prüfen (ohne Cache)
function CheckPlayerViaAPI(identifiers, callback)
    local identifierList = {}
    
    for idType, shouldCheck in pairs(Config.CheckIdentifiers) do
        if shouldCheck and identifiers[idType] then
            table.insert(identifierList, identifiers[idType])
        end
    end
    
    if #identifierList == 0 then
        callback(false, nil, nil)
        return
    end
    
    PerformAPIRequest('/api/check', 'POST', {identifiers = identifierList}, function(success, response)
        if success and response.success then
            if response.blacklisted then
                callback(true, response.category, response.reason)
            else
                callback(false, nil, nil)
            end
        else
            -- API-Fehler
            callback(nil, nil, nil) -- nil = Fehler
        end
    end)
end

-- ==================== HELPER FUNKTIONEN ====================

-- Spieler-Identifikatoren abrufen
function GetPlayerIdentifiers(source)
    local identifiers = {
        steam = nil,
        license = nil,
        discord = nil,
        ip = nil
    }
    
    for i = 0, GetNumPlayerIdentifiers(source) - 1 do
        local id = GetPlayerIdentifier(source, i)
        
        if string.find(id, "steam:") then
            identifiers.steam = id
        elseif string.find(id, "license:") then
            identifiers.license = id
        elseif string.find(id, "discord:") then
            identifiers.discord = id
        elseif string.find(id, "ip:") then
            identifiers.ip = id
        end
    end
    
    return identifiers
end

-- Überprüfen ob Spieler auf Blacklist steht (aus Cache)
function IsPlayerBlacklistedCache(identifiers)
    for _, entry in ipairs(blacklistCache) do
        -- Nur aktive Kategorien prüfen
        if Config.ActiveCategories[entry.category] then
            -- Alle konfigurierten Identifier-Typen überprüfen
            for idType, shouldCheck in pairs(Config.CheckIdentifiers) do
                if shouldCheck and identifiers[idType] then
                    if entry.identifier == identifiers[idType] then
                        return true, entry.category, entry.reason
                    end
                end
            end
        end
    end
    
    return false, nil, nil
end

-- ==================== EVENTS ====================

-- Event: Spieler verbindet sich
AddEventHandler('playerConnecting', function(playerName, setKickReason, deferrals)
    local source = source
    deferrals.defer()
    
    Wait(0)
    deferrals.update("Überprüfe Blacklist...")
    
    local identifiers = GetPlayerIdentifiers(source)
    local isBlacklisted = false
    local category = nil
    local reason = nil
    
    -- Prüfung über Cache (schnell)
    if Config.CacheEnabled and #blacklistCache > 0 then
        isBlacklisted, category, reason = IsPlayerBlacklistedCache(identifiers)
        
        if isBlacklisted then
            -- Im Cache gefunden - Kick
            local kickMessage = Config.KickMessages[category] or Config.DefaultKickMessage
            if reason and reason ~= "" and reason ~= "Kein Grund angegeben" then
                kickMessage = kickMessage .. "\n\nGrund: " .. reason
            end
            
            deferrals.done(kickMessage)
            LogBlockedPlayer(playerName, identifiers, category, reason)
            return
        end
    end
    
    -- Prüfung über API (falls Cache leer oder deaktiviert)
    if not Config.CacheEnabled or #blacklistCache == 0 or not apiAvailable then
        deferrals.update("Prüfe API...")
        
        local apiCheckComplete = false
        local apiResult = nil
        
        CheckPlayerViaAPI(identifiers, function(blacklisted, cat, reas)
            apiCheckComplete = true
            
            if blacklisted == nil then
                -- API-Fehler
                apiResult = 'error'
            elseif blacklisted then
                apiResult = 'blacklisted'
                category = cat
                reason = reas
            else
                apiResult = 'clean'
            end
        end)
        
        -- Warten auf API-Antwort (max 10 Sekunden)
        local waited = 0
        while not apiCheckComplete and waited < 10000 do
            Wait(100)
            waited = waited + 100
        end
        
        if apiResult == 'blacklisted' then
            -- Auf Blacklist
            local kickMessage = Config.KickMessages[category] or Config.DefaultKickMessage
            if reason and reason ~= "" and reason ~= "Kein Grund angegeben" then
                kickMessage = kickMessage .. "\n\nGrund: " .. reason
            end
            
            deferrals.done(kickMessage)
            LogBlockedPlayer(playerName, identifiers, category, reason)
            return
        elseif apiResult == 'error' then
            -- API-Fehler
            if Config.AllowJoinOnAPIError then
                print(string.format('[BLACKLIST] ^3Warnung: API-Fehler, Spieler %s wurde durchgelassen^7', playerName))
                deferrals.done()
            else
                deferrals.done("Blacklist-System nicht erreichbar. Bitte versuche es später erneut.")
            end
            return
        end
    end
    
    -- Spieler ist sauber
    deferrals.done()
end)

-- ==================== LOGGING ====================

function LogBlockedPlayer(playerName, identifiers, category, reason)
    if Config.EnableLogging then
        local idString = identifiers.steam or identifiers.license or identifiers.discord or "Unbekannt"
        print(string.format('[BLACKLIST] ^1Blockiert:^7 %s ^3(%s)^7 | Kategorie: ^5%s^7', 
            playerName, idString, category))
        
        if Config.LogWebhook and Config.LogWebhook ~= "" then
            SendWebhookLog(playerName, identifiers, category, reason)
        end
    end
end

function SendWebhookLog(playerName, identifiers, category, reason)
    local categoryColors = {
        ["troller"] = 16776960,   -- Gelb
        ["cheater"] = 16711680,   -- Rot
        ["leaker"] = 16753920,    -- Orange
        ["privatliste"] = 8421504,-- Grau
        ["spammer"] = 10181046,   -- Lila
        ["HL_GlobalBan"] = 3447003-- Blau
    }
    
    local embed = {
        {
            ["title"] = "🚫 Spieler blockiert",
            ["color"] = categoryColors[category] or 16711680,
            ["fields"] = {
                {
                    ["name"] = "Spieler",
                    ["value"] = playerName,
                    ["inline"] = true
                },
                {
                    ["name"] = "Kategorie",
                    ["value"] = category,
                    ["inline"] = true
                },
                {
                    ["name"] = "Grund",
                    ["value"] = reason or "Nicht angegeben",
                    ["inline"] = false
                },
                {
                    ["name"] = "Steam",
                    ["value"] = identifiers.steam or "Nicht verfügbar",
                    ["inline"] = true
                },
                {
                    ["name"] = "License",
                    ["value"] = identifiers.license or "Nicht verfügbar",
                    ["inline"] = true
                },
                {
                    ["name"] = "Discord",
                    ["value"] = identifiers.discord or "Nicht verfügbar",
                    ["inline"] = true
                }
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S"),
            ["footer"] = {
                ["text"] = "Blacklist System"
            }
        }
    }
    
    PerformHttpRequest(Config.LogWebhook, function(err, text, headers) end, 'POST', json.encode({
        username = "FiveM Blacklist",
        embeds = embed
    }), {['Content-Type'] = 'application/json'})
end

-- ==================== CONSOLE BEFEHLE ====================

-- Cache manuell neu laden
RegisterCommand('blacklist_reload', function(source)
    if source == 0 then
        print('[BLACKLIST] ^3Cache wird neu geladen...^7')
        RefreshBlacklistCache()
    end
end, false)

-- Identifier anzeigen
RegisterCommand('blacklist_showid', function(source, args)
    if source == 0 then
        local target = tonumber(args[1])
        if target then
            local name = GetPlayerName(target)
            if name then
                local identifiers = GetPlayerIdentifiers(target)
                print('========================================')
                print('[BLACKLIST] Identifiers für: ' .. name .. ' [' .. target .. ']')
                print('========================================')
                print('Steam:   ' .. (identifiers.steam or 'Nicht verfügbar'))
                print('License: ' .. (identifiers.license or 'Nicht verfügbar'))
                print('Discord: ' .. (identifiers.discord or 'Nicht verfügbar'))
                print('IP:      ' .. (identifiers.ip or 'Nicht verfügbar'))
                print('========================================')
            else
                print('[BLACKLIST] ^1Spieler nicht gefunden^7')
            end
        else
            print('[BLACKLIST] Verwendung: blacklist_showid <ServerID>')
        end
    end
end, false)

-- Status anzeigen
RegisterCommand('blacklist_status', function(source)
    if source == 0 then
        print('========================================')
        print('[BLACKLIST] System Status')
        print('========================================')
        print('API URL: ' .. Config.API.URL)
        print('API Status: ' .. (apiAvailable and '^2Online^7' or '^1Offline^7'))
        print('Cache: ' .. #blacklistCache .. ' Einträge')
        if lastCacheUpdate > 0 then
            print('Letzte Aktualisierung: ' .. os.date('%H:%M:%S', lastCacheUpdate))
        else
            print('Letzte Aktualisierung: Noch nie')
        end
        print('Cache aktiviert: ' .. (Config.CacheEnabled and 'Ja' or 'Nein'))
        print('\nAktive Kategorien:')
        for category, active in pairs(Config.ActiveCategories) do
            if active then
                print('  ^2✓^7 ' .. category)
            else
                print('  ^1✗^7 ' .. category)
            end
        end
        print('========================================')
    end
end, false)

-- API-Test
RegisterCommand('blacklist_apitest', function(source)
    if source == 0 then
        print('[BLACKLIST] ^3Teste API-Verbindung...^7')
        
        PerformAPIRequest('/api/status', 'GET', nil, function(success, response)
            if success and response.success then
                print('[BLACKLIST] ^2API ist erreichbar!^7')
                print('Gesamt Einträge: ' .. response.total)
                if response.categories then
                    print('Kategorien:')
                    for category, count in pairs(response.categories) do
                        print('  - ' .. category .. ': ' .. count)
                    end
                end
            else
                print('[BLACKLIST] ^1API nicht erreichbar!^7')
                print('Überprüfe URL und API Key in config.lua')
            end
        end)
    end
end, false)

-- ==================== INITIALISIERUNG ====================

-- Automatische Cache-Aktualisierung
if Config.CacheEnabled then
    CreateThread(function()
        while true do
            Wait(Config.CacheRefreshInterval * 1000)
            RefreshBlacklistCache()
        end
    end)
end

-- Beim Start
CreateThread(function()
    Wait(2000)
    
    print('========================================')
    print('[BLACKLIST] ^2System gestartet^7')
    print('[BLACKLIST] Modus: ^3API-Abfrage^7')
    print('[BLACKLIST] API: ^3' .. Config.API.URL .. '^7')
    print('========================================')
    
    if Config.CacheEnabled then
        print('[BLACKLIST] Cache aktiviert (Refresh: ' .. Config.CacheRefreshInterval .. 's)')
        RefreshBlacklistCache()
    else
        print('[BLACKLIST] ^3Cache deaktiviert - Jede Verbindung wird live geprüft^7')
    end
    
    print('[BLACKLIST] Aktive Kategorien:')
    for category, active in pairs(Config.ActiveCategories) do
        if active then
            print('  ^2✓^7 ' .. category)
        else
            print('  ^1✗^7 ' .. category)
        end
    end
    
    if Config.AllowJoinOnAPIError then
        print('[BLACKLIST] ^3Warnung: Join erlaubt bei API-Fehler^7')
    else
        print('[BLACKLIST] ^2Sicherheitsmodus: Kein Join bei API-Fehler^7')
    end
    
    print('========================================')
    print('[BLACKLIST] Befehle:')
    print('  blacklist_reload   - Cache neu laden')
    print('  blacklist_status   - Status anzeigen')
    print('  blacklist_showid   - Identifier anzeigen')
    print('  blacklist_apitest  - API-Verbindung testen')
    print('========================================')
end)
