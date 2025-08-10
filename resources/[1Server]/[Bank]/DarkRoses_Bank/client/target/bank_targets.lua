-- ===========================
-- BANK SYSTEM - ox_target INTEGRATION (MODULAR)
-- ===========================

BankTargets = {}
BankTargets.__index = BankTargets

-- Lokale Variablen
local createdZones = {}
local createdBlips = {}
local isInitialized = false

-- ===========================
-- INITIALISIERUNG
-- ===========================
function BankTargets.Initialize()
    if isInitialized then
        if Config.Debug then
            print("[BANK TARGETS] Bereits initialisiert, überspringe...")
        end
        return true
    end
    
    if Config.Debug then
        print("[BANK TARGETS] Starte Initialisierung...")
    end
    
    -- Überprüfen ob ox_target verfügbar ist
    if not exports.ox_target then
        print("^1[BANK TARGETS] FEHLER: ox_target nicht gefunden!^7")
        return false
    end
    
    -- Warten bis UIManager verfügbar ist
    local maxWaitTime = 5000  -- 5 Sekunden
    local waitTime = 0
    local waitInterval = 100
    
    while not UIManager and waitTime < maxWaitTime do
        Citizen.Wait(waitInterval)
        waitTime = waitTime + waitInterval
    end
    
    if not UIManager then
        print("^1[BANK TARGETS] WARNUNG: UIManager nicht gefunden nach 5 Sekunden Wartezeit^7")
    end
    
    -- Bank-Standorte initialisieren
    Citizen.CreateThread(function()
        BankTargets.InitializeBankLocations()
        isInitialized = true
    end)
    
    return true
end

-- ===========================
-- BANK STANDORTE SETUP
-- ===========================
function BankTargets.InitializeBankLocations()
    if not Config.BankLocations then
        print("^1[BANK TARGETS] FEHLER: Keine Bank-Standorte in Config gefunden!^7")
        return
    end
    
    if Config.Debug then
        print("[BANK TARGETS] Initialisiere Bank-Standorte mit ox_target...")
    end
    
    local successCount = 0
    
    -- Durch alle Bank-Standorte iterieren
    for index, location in ipairs(Config.BankLocations) do
        if BankTargets.CreateBankLocation(location, index) then
            successCount = successCount + 1
            
            if Config.Debug then
                print(string.format("[BANK TARGETS] Standort %d initialisiert: %s", 
                    index, location.name or "Unbekannt"))
            end
        else
            print(string.format("^3[BANK TARGETS] Fehler bei Standort %d: %s^7", 
                index, location.name or "Unbekannt"))
        end
        
        -- Kurze Pause zwischen den Standorten
        Citizen.Wait(50)
    end
    
    if Config.Debug then
        print(string.format("[BANK TARGETS] %d Bank-Standorte erfolgreich initialisiert", successCount))
    end
end

-- ===========================
-- EINZELNEN STANDORT ERSTELLEN
-- ===========================
function BankTargets.CreateBankLocation(location, index)
    if not location or not location.coords then
        print("^1[BANK TARGETS] Ungültige Location-Daten für Index " .. index .. "^7")
        return false
    end
    
    local success = true
    
    -- Blip erstellen (optional)
    if location.blip and location.blip.enabled then
        local blipId = BankTargets.CreateBlip(location, index)
        if blipId then
            table.insert(createdBlips, blipId)
        else
            success = false
        end
    end
    
    -- ox_target Zone erstellen
    local zoneId = BankTargets.CreateTargetZone(location, index)
    if zoneId then
        table.insert(createdZones, zoneId)
    else
        success = false
    end
    
    return success
end

-- ===========================
-- BLIP ERSTELLUNG
-- ===========================
function BankTargets.CreateBlip(location, index)
    local coords = location.coords
    local blipConfig = location.blip or {}
    
    if not coords then return nil end
    
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    
    if blip and DoesBlipExist(blip) then
        -- Blip-Eigenschaften setzen
        SetBlipSprite(blip, blipConfig.sprite or 108)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, blipConfig.scale or 0.8)
        SetBlipColour(blip, blipConfig.color or 2)
        SetBlipAsShortRange(blip, true)
        
        -- Blip-Name setzen
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(blipConfig.name or location.name or "Bank")
        EndTextCommandSetBlipName(blip)
        
        if Config.Debug then
            print(string.format("[BANK TARGETS] Blip erstellt für %s (ID: %d)", 
                location.name or "Unbekannt", blip))
        end
        
        return blip
    end
    
    return nil
end

-- ===========================
-- ox_target ZONE ERSTELLUNG
-- ===========================
function BankTargets.CreateTargetZone(location, index)
    local coords = location.coords
    local targetConfig = location.target or {}
    
    -- Zone-Optionen definieren
    local options = {
        {
            name = 'bank_access_' .. index,
            icon = targetConfig.icon or 'fas fa-university',
            label = targetConfig.label or 'Bank öffnen',
            onSelect = function()
                -- Debug-Ausgabe
                if Config.Debug then
                    print("[BANK TARGETS] Bank-Zugang aktiviert: " .. (location.name or "Unbekannt"))
                end
                
                -- UI öffnen - Mehrere Fallback-Methoden
                BankTargets.OpenBankUI()
            end,
            distance = targetConfig.distance or 2.0
        }
    }
    
    -- Zone-Konfiguration
    local zoneConfig = {
        coords = vector3(coords.x, coords.y, coords.z),
        radius = targetConfig.radius or 2.0,
        debug = Config.Debug or false,
        options = options
    }
    
    -- Versuche Zone zu erstellen
    local success, result = pcall(function()
        return exports.ox_target:addSphereZone(zoneConfig)
    end)
    
    if success and result then
        if Config.Debug then
            print(string.format("[BANK TARGETS] ox_target Zone erstellt für %s bei %s", 
                location.name or "Unbekannt", coords))
        end
        return result
    else
        print(string.format("^3[BANK TARGETS] Fehler beim Erstellen der ox_target Zone für %s: %s^7", 
            location.name or "Unbekannt", tostring(result)))
        return nil
    end
end

-- ===========================
-- UI ÖFFNUNG MIT FALLBACKS
-- ===========================
function BankTargets.OpenBankUI()
    if Config.Debug then
        print("[BANK TARGETS] Versuche Bank UI zu öffnen...")
    end
    
    -- Methode 1: UIManager verwenden (bevorzugt)
    if UIManager and UIManager.OpenBank then
        if Config.Debug then
            print("[BANK TARGETS] Verwende UIManager.OpenBank")
        end
        UIManager.OpenBank()
        return true
    end
    
    -- Methode 2: Globale Funktion verwenden
    if _G.OpenBankUI then
        if Config.Debug then
            print("[BANK TARGETS] Verwende globale OpenBankUI Funktion")
        end
        _G.OpenBankUI()
        return true
    end
    
    -- Methode 3: Export verwenden
    local success, result = pcall(function()
        exports.DarkRoses_Bank:openBankUI()
    end)
    
    if success then
        if Config.Debug then
            print("[BANK TARGETS] Verwende Export-Funktion")
        end
        return true
    end
    
    -- Methode 4: Event triggern (Letzter Fallback)
    if Config.Debug then
        print("[BANK TARGETS] Verwende Event Fallback")
    end
    TriggerEvent('bank:openUI')
    
    -- Zusätzlicher Fallback: Direkt NUI öffnen
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "openBank",
        playerName = "Spieler",
        bankName = Config.BankName or "Bank"
    })
    
    return true
end

-- ===========================
-- CLEANUP FUNCTIONS
-- ===========================
function BankTargets.RemoveBankTargets()
    if Config.Debug then
        print("[BANK TARGETS] Entferne alle Bank-Targets...")
    end
    
    -- ox_target Zones entfernen
    for _, zoneId in ipairs(createdZones) do
        local success = pcall(function()
            exports.ox_target:removeZone(zoneId)
        end)
        
        if success and Config.Debug then
            print(string.format("[BANK TARGETS] Zone %s entfernt", tostring(zoneId)))
        end
    end
    
    -- Blips entfernen
    for _, blipId in ipairs(createdBlips) do
        if DoesBlipExist(blipId) then
            RemoveBlip(blipId)
            if Config.Debug then
                print(string.format("[BANK TARGETS] Blip %d entfernt", blipId))
            end
        end
    end
    
    -- Arrays leeren
    createdZones = {}
    createdBlips = {}
    isInitialized = false
    
    if Config.Debug then
        print("[BANK TARGETS] Cleanup abgeschlossen")
    end
end

-- ===========================
-- STATUS FUNCTIONS
-- ===========================
function BankTargets.GetStatus()
    return {
        initialized = isInitialized,
        zonesCount = #createdZones,
        blipsCount = #createdBlips,
        oxTargetAvailable = exports.ox_target ~= nil,
        uiManagerAvailable = UIManager ~= nil
    }
end

-- ===========================
-- RESOURCE EVENTS
-- ===========================
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        BankTargets.RemoveBankTargets()
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        -- Kurz warten und dann initialisieren
        Citizen.SetTimeout(2000, function()
            BankTargets.Initialize()
        end)
    end
end)

-- ===========================
-- DEBUG COMMANDS
-- ===========================
if Config.Debug then
    RegisterCommand('bank_debug_targets', function()
        local status = BankTargets.GetStatus()
        print("=== BANK TARGETS DEBUG ===")
        print("Initialisiert: " .. tostring(status.initialized))
        print("Erstellte Zones: " .. status.zonesCount)
        print("Erstellte Blips: " .. status.blipsCount)
        print("ox_target verfügbar: " .. tostring(status.oxTargetAvailable))
        print("UIManager verfügbar: " .. tostring(status.uiManagerAvailable))
        print("========================")
    end, false)
    
    RegisterCommand('bank_force_open', function()
        print("[DEBUG] Erzwinge Bank-Öffnung...")
        BankTargets.OpenBankUI()
    end, false)
    
    RegisterCommand('bank_reinit', function()
        print("[DEBUG] Reinitialisiere Bank Targets...")
        BankTargets.RemoveBankTargets()
        Citizen.SetTimeout(1000, function()
            BankTargets.Initialize()
        end)
    end, false)
end

-- ===========================
-- EXPORT FUNCTIONS
-- ===========================
exports('initializeBankTargets', function()
    return BankTargets.Initialize()
end)

exports('removeBankTargets', function()
    BankTargets.RemoveBankTargets()
end)

exports('openBankUI', function()
    BankTargets.OpenBankUI()
end)

exports('getBankTargetsStatus', function()
    return BankTargets.GetStatus()
end)

-- ===========================
-- AUTO-INITIALISIERUNG
-- ===========================
Citizen.CreateThread(function()
    -- Warten bis ESX geladen ist
    while not ESX do
        Citizen.Wait(100)
    end
    
    -- Zusätzlich warten um sicherzustellen dass alle Systeme geladen sind
    Citizen.Wait(3000)
    
    -- Bank Targets initialisieren
    local success = BankTargets.Initialize()
    
    if success then
        if Config.Debug then
            print("^2[BANK TARGETS] Erfolgreich initialisiert!^7")
        end
    else
        print("^1[BANK TARGETS] Initialisierung fehlgeschlagen!^7")
        
        -- Retry nach 5 Sekunden
        Citizen.SetTimeout(5000, function()
            print("^3[BANK TARGETS] Versuche erneute Initialisierung...^7")
            BankTargets.Initialize()
        end)
    end
end)