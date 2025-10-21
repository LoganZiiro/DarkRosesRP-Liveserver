Config = {}

-- ==================== API KONFIGURATION ====================
-- Die API URL zu deinem Blacklist-Server
Config.API = {
    URL = "http://45.84.196.208:3091",  -- Deine API URL
    Key = "68ad831e058e9f310271dd368dea6ae64101c00a117636d988e22085e57d47ae",             -- Dein API Key (muss mit dem Server übereinstimmen)
    Timeout = 5000                         -- Timeout in ms (5 Sekunden)
}

-- ==================== BLACKLIST KATEGORIEN ====================
-- Welche Blacklist-Kategorien sind aktiv?
-- Nur aktivierte Kategorien werden beim Join überprüft
Config.ActiveCategories = {
    ["troller"] = true,     -- Troller blockieren
    ["cheater"] = true,     -- Cheater blockieren
    ["leaker"] = true,      -- Leaker blockieren
    ["privatliste"] = true, -- Privatliste blockieren
    ["spammer"] = true,     -- Spammer blockieren
    ["HL_GlobalBan"] = true -- HL Global Ban blockieren
}

-- ==================== KICK-NACHRICHTEN ====================
-- Kick-Nachrichten für jede Kategorie
Config.KickMessages = {
    ["troller"] = "Du wurdest vom Server ausgeschlossen.\nGrund: Trolling",
    ["cheater"] = "Du wurdest vom Server ausgeschlossen.\nGrund: Cheating",
    ["leaker"] = "Du wurdest vom Server ausgeschlossen.\nGrund: Leaking",
    ["privatliste"] = "Du wurdest vom Server ausgeschlossen.\nDu stehst auf der Privatliste",
    ["spammer"] = "Du wurdest vom Server ausgeschlossen.\nGrund: Spamming",
    ["HL_GlobalBan"] = "Du wurdest vom Server ausgeschlossen.\nGrund: HL Global Ban - Netzwerkweiter Ausschluss"
}

-- Standard Kick-Nachricht (falls Kategorie keine eigene Nachricht hat)
Config.DefaultKickMessage = "Du stehst auf der Blacklist dieses Servers."

-- ==================== LOGGING ====================
-- Log-Einstellungen
Config.EnableLogging = true
Config.LogWebhook = "" -- Optional: Discord Webhook URL für Logs

-- ==================== IDENTIFIER ====================
-- Überprüfungsmethoden (Identifier-Typen)
-- Das Script prüft alle aktivierten Identifier-Typen
Config.CheckIdentifiers = {
    ["steam"] = true,
    ["license"] = true,
    ["discord"] = true,
    ["ip"] = false  -- IP nicht empfohlen wegen dynamischen IPs
}

-- ==================== CACHE ====================
-- Cache-Einstellungen (Performance-Optimierung)
Config.CacheEnabled = true         -- Cache aktivieren?
Config.CacheRefreshInterval = 300   -- Sekunden (5 Minuten)

-- ==================== ERWEITERTE EINSTELLUNGEN ====================
-- Fehlerbehandlung
Config.AllowJoinOnAPIError = false  -- Erlaube Join wenn API nicht erreichbar ist? (false = sicherer)
Config.RetryAttempts = 3            -- Anzahl Wiederholungsversuche bei API-Fehler
