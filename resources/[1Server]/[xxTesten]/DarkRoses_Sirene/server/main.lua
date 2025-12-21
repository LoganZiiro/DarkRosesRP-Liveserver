-- DarkRoses Sirenen System
-- Server-seitiges Script für Sound- und UI-Synchronisation

-- ============================================
-- PLAYER LAYOUT SYSTEM
-- Lädt Layout-Einstellungen aus JSON
-- ============================================

local playerLayouts = {}
local defaultLayout = "horizontal"

-- JSON Datei laden
local function LoadPlayerLayouts()
    local resourcePath = GetResourcePath(GetCurrentResourceName())
    local filePath = resourcePath .. "/data/player_layouts.json"
    
    local file = io.open(filePath, "r")
    if file then
        local content = file:read("*all")
        file:close()
        
        local success, data = pcall(json.decode, content)
        if success and data then
            playerLayouts = data.players or {}
            defaultLayout = data.default_layout or "horizontal"
            print("[DarkRoses Sirene] Layout-Konfiguration geladen: " .. #playerLayouts .. " Spieler-Einträge")
        else
            print("[DarkRoses Sirene] Fehler beim Parsen der Layout-Datei")
        end
    else
        print("[DarkRoses Sirene] Layout-Datei nicht gefunden, verwende Standard-Layout: " .. defaultLayout)
    end
end

-- Layout-Datei bei Resource-Start laden
LoadPlayerLayouts()

-- Layout für einen Spieler abrufen
local function GetPlayerLayout(source)
    local identifiers = GetPlayerIdentifiers(source)
    
    for _, identifier in ipairs(identifiers) do
        if playerLayouts[identifier] then
            return playerLayouts[identifier]
        end
    end
    
    return defaultLayout
end

-- Spieler fragt sein Layout an
RegisterNetEvent('DarkRoses_Sirene:RequestLayout')
AddEventHandler('DarkRoses_Sirene:RequestLayout', function()
    local source = source
    local layout = GetPlayerLayout(source)
    TriggerClientEvent('DarkRoses_Sirene:SetLayout', source, layout)
end)

-- Admin-Befehl zum Neuladen der Layout-Datei
RegisterCommand('sirenreloadlayouts', function(source, args, rawCommand)
    if source == 0 then
        -- Server-Konsole
        LoadPlayerLayouts()
        print("[DarkRoses Sirene] Layouts neu geladen!")
    else
        -- Spieler - hier könntest du eine Permission-Prüfung hinzufügen
        LoadPlayerLayouts()
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 165, 0},
            multiline = true,
            args = {"DarkRoses Sirene", "Layouts wurden neu geladen!"}
        })
    end
end, true)

-- ============================================
-- STATE SYNCHRONISATION
-- Speichert alle aktiven Sirenen für neue Spieler
-- ============================================

local activeSirens = {}  -- [netId] = { sound = "...", mode = "..." }
local activeLights = {}  -- [netId] = true/false

-- ============================================
-- LOCK SYSTEM
-- Verhindert dass zwei Spieler gleichzeitig etwas machen
-- ============================================

local vehicleLocks = {}      -- [netId] = timestamp (wann Lock gesetzt wurde)
local hornLocks = {}         -- [netId] = playerId (wer gerade Horn benutzt)
local lockDuration = 300     -- Lock dauert 300ms

local function IsVehicleLocked(netId)
    if not vehicleLocks[netId] then return false end
    
    local currentTime = GetGameTimer()
    if currentTime - vehicleLocks[netId] > lockDuration then
        vehicleLocks[netId] = nil
        return false
    end
    
    return true
end

local function LockVehicle(netId)
    vehicleLocks[netId] = GetGameTimer()
end

local function IsHornLocked(netId, playerId)
    if not hornLocks[netId] then return false end
    -- Nur gesperrt wenn ANDERER Spieler das Horn benutzt
    return hornLocks[netId] ~= playerId
end

local function LockHorn(netId, playerId)
    hornLocks[netId] = playerId
end

local function UnlockHorn(netId)
    hornLocks[netId] = nil
end

-- Cleanup: Entferne Einträge für Fahrzeuge die nicht mehr existieren
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(30000) -- Alle 30 Sekunden aufräumen
        
        for netId, _ in pairs(activeSirens) do
            local entity = NetworkGetEntityFromNetworkId(netId)
            if not entity or entity == 0 or not DoesEntityExist(entity) then
                activeSirens[netId] = nil
                activeLights[netId] = nil
                vehicleLocks[netId] = nil
                hornLocks[netId] = nil
            end
        end
        
        -- Auch alte Locks aufräumen
        for netId, _ in pairs(vehicleLocks) do
            if not activeSirens[netId] and not activeLights[netId] then
                vehicleLocks[netId] = nil
            end
        end
    end
end)

-- Spieler fragt nach aktuellem Status (beim Spawnen)
RegisterNetEvent('DarkRoses_Sirene:RequestState')
AddEventHandler('DarkRoses_Sirene:RequestState', function()
    local source = source
    -- Sende alle aktiven Sirenen an den neuen Spieler
    TriggerClientEvent('DarkRoses_Sirene:ReceiveState', source, activeSirens, activeLights)
end)

-- ============================================
-- SIRENEN SYNCHRONISATION (mit Lock-Schutz)
-- ============================================

-- Sirene starten
RegisterNetEvent('DarkRoses_Sirene:StartSiren')
AddEventHandler('DarkRoses_Sirene:StartSiren', function(netId, sirenSound, modeName)
    local source = source
    
    -- Lock prüfen
    if IsVehicleLocked(netId) then
        -- Bereits gesperrt - sende aktuellen Status zurück zum Client
        TriggerClientEvent('DarkRoses_Sirene:ActionBlocked', source, netId, 'siren', activeSirens[netId] ~= nil)
        return
    end
    
    -- Lock setzen
    LockVehicle(netId)
    
    -- State speichern
    activeSirens[netId] = { sound = sirenSound, mode = modeName }
    activeLights[netId] = true
    
    TriggerClientEvent('DarkRoses_Sirene:PlaySirenSound', -1, source, netId, sirenSound)
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'siren', true, modeName)
end)

-- Sirene stoppen
RegisterNetEvent('DarkRoses_Sirene:StopSiren')
AddEventHandler('DarkRoses_Sirene:StopSiren', function(netId)
    local source = source
    
    -- Lock prüfen
    if IsVehicleLocked(netId) then
        TriggerClientEvent('DarkRoses_Sirene:ActionBlocked', source, netId, 'siren', activeSirens[netId] ~= nil)
        return
    end
    
    -- Lock setzen
    LockVehicle(netId)
    
    -- State entfernen
    activeSirens[netId] = nil
    
    TriggerClientEvent('DarkRoses_Sirene:StopSirenSound', -1, source, netId)
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'siren', false, nil)
end)

-- Sirenen-Modus wechseln
RegisterNetEvent('DarkRoses_Sirene:ChangeSirenMode')
AddEventHandler('DarkRoses_Sirene:ChangeSirenMode', function(netId, sirenSound, modeName)
    local source = source
    
    -- Lock prüfen
    if IsVehicleLocked(netId) then
        return -- Modus-Wechsel einfach ignorieren
    end
    
    -- Lock setzen
    LockVehicle(netId)
    
    -- State aktualisieren
    if activeSirens[netId] then
        activeSirens[netId] = { sound = sirenSound, mode = modeName }
    end
    
    TriggerClientEvent('DarkRoses_Sirene:ChangeSirenSound', -1, source, netId, sirenSound)
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'mode', nil, modeName)
end)

-- ============================================
-- LICHTER SYNCHRONISATION (mit Lock-Schutz)
-- ============================================

RegisterNetEvent('DarkRoses_Sirene:ToggleLights')
AddEventHandler('DarkRoses_Sirene:ToggleLights', function(netId, state)
    local source = source
    
    -- Lock prüfen
    if IsVehicleLocked(netId) then
        TriggerClientEvent('DarkRoses_Sirene:ActionBlocked', source, netId, 'lights', activeLights[netId] == true)
        return
    end
    
    -- Lock setzen
    LockVehicle(netId)
    
    -- State speichern
    activeLights[netId] = state
    if not state then
        activeSirens[netId] = nil
    end
    
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'lights', state, nil)
end)

-- ============================================
-- HORN SYNCHRONISATION (mit exklusivem Lock)
-- ============================================

-- Horn starten
RegisterNetEvent('DarkRoses_Sirene:PlayHorn')
AddEventHandler('DarkRoses_Sirene:PlayHorn', function(netId, hornSound)
    local source = source
    
    -- Prüfe ob Horn bereits von anderem Spieler benutzt wird
    if IsHornLocked(netId, source) then
        TriggerClientEvent('DarkRoses_Sirene:HornBlocked', source, netId)
        return
    end
    
    -- Horn für diesen Spieler locken
    LockHorn(netId, source)
    
    TriggerClientEvent('DarkRoses_Sirene:PlayHornSound', -1, source, netId, hornSound)
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'horn', true, nil)
end)

-- Horn stoppen
RegisterNetEvent('DarkRoses_Sirene:StopHorn')
AddEventHandler('DarkRoses_Sirene:StopHorn', function(netId)
    local source = source
    
    -- Horn-Lock freigeben
    UnlockHorn(netId)
    
    TriggerClientEvent('DarkRoses_Sirene:StopHornSound', -1, source, netId)
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'horn', false, nil)
end)
