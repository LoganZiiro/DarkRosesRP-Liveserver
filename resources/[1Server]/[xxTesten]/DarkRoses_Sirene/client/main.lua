-- DarkRoses Sirenen System
-- Client-seitiges Script mit Config-Unterstützung
-- Version 2.1 - Mit Multiplayer Synchronisation

local isUIOpen = false
local lightsOn = false
local sirenOn = false
local currentToneIndex = 1
local hornActive = false
local currentVehicle = nil
local currentVehicleModel = nil

-- Aktuelle Sirenen-Konfiguration für das Fahrzeug
local currentTones = {}
local currentHornId = 1

-- Cooldowns
local lastLightToggle = 0
local lastSirenToggle = 0
local lastModeChange = 0

-- ============================================
-- HELPER FUNKTIONEN
-- ============================================

local function DebugPrint(msg)
    if Config.Settings.Debug then
        print("[DarkRoses Sirene] " .. msg)
    end
end

local function GetVehicleModelName(vehicle)
    if not vehicle or vehicle == 0 then return nil end
    local hash = GetEntityModel(vehicle)
    return GetDisplayNameFromVehicleModel(hash):lower()
end

local function GetPedVehicleSeat(ped, vehicle)
    -- Finde heraus auf welchem Sitz der Spieler sitzt
    local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle)
    
    -- Prüfe Fahrersitz (-1)
    if GetPedInVehicleSeat(vehicle, -1) == ped then
        return -1
    end
    
    -- Prüfe Passagier-Sitze (0 bis maxSeats-1)
    for seat = 0, maxSeats - 1 do
        if GetPedInVehicleSeat(vehicle, seat) == ped then
            return seat
        end
    end
    
    return nil
end

local function IsSeatAllowed(seat)
    -- Prüfe ob der Sitz in der erlaubten Liste ist
    for _, allowedSeat in ipairs(Config.Settings.AllowedSeats) do
        if allowedSeat == seat then
            return true
        end
    end
    return false
end

local function IsInEmergencyVehicle()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        return false, nil
    end
    
    local vehicleClass = GetVehicleClass(vehicle)
    if vehicleClass ~= 18 then
        return false, nil
    end
    
    -- Finde den Sitz des Spielers
    local seat = GetPedVehicleSeat(ped, vehicle)
    
    if seat == nil then
        return false, nil
    end
    
    -- Fahrer hat immer Zugriff
    if seat == -1 then
        return true, vehicle
    end
    
    -- Passagier-Zugriff prüfen
    if Config.Settings.AllowPassenger and IsSeatAllowed(seat) then
        return true, vehicle
    end
    
    return false, nil
end

local function GetSirenConfig(vehicleModel)
    if Config.SirenAssignments[vehicleModel] then
        return Config.SirenAssignments[vehicleModel]
    end
    return Config.SirenAssignments['DEFAULT']
end

local function LoadVehicleSirens(vehicle)
    local modelName = GetVehicleModelName(vehicle)
    currentVehicleModel = modelName
    
    local config = GetSirenConfig(modelName)
    
    currentTones = {}
    for i, toneId in ipairs(config.tones) do
        if Config.Sirens[toneId] then
            table.insert(currentTones, {
                id = toneId,
                name = Config.Sirens[toneId].Name,
                sound = Config.Sirens[toneId].String
            })
        end
    end
    
    currentHornId = config.horn
    currentToneIndex = 1
    
    DebugPrint("Fahrzeug: " .. modelName .. " - " .. #currentTones .. " Sirenen geladen")
    
    return currentTones
end

local function GetCurrentToneName()
    if currentTones[currentToneIndex] then
        return currentTones[currentToneIndex].name
    end
    return "---"
end

local function ToggleUI(show)
    isUIOpen = show
    SendNUIMessage({
        action = "toggleUI",
        show = show
    })
end

-- ============================================
-- LICHTER STEUERUNG (Nativ - Synchronisiert!)
-- ============================================

local function SetLightsState(vehicle, state)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    
    if state then
        SetVehicleSiren(vehicle, true)
        SetVehicleHasMutedSirens(vehicle, true)
        DebugPrint("Lichter AN")
    else
        SetVehicleHasMutedSirens(vehicle, true)
        SetVehicleSiren(vehicle, false)
        
        Citizen.SetTimeout(100, function()
            if vehicle and DoesEntityExist(vehicle) and not lightsOn then
                SetVehicleSiren(vehicle, false)
            end
        end)
        DebugPrint("Lichter AUS")
    end
end

local function ToggleLights()
    local currentTime = GetGameTimer()
    if currentTime - lastLightToggle < Config.Settings.Cooldown then return end
    lastLightToggle = currentTime
    
    local isEmergency, vehicle = IsInEmergencyVehicle()
    if not isEmergency then return end
    
    lightsOn = not lightsOn
    
    if not lightsOn then
        if sirenOn then
            sirenOn = false
            SendNUIMessage({ action = "updateSiren", state = false })
        end
    end
    
    SetLightsState(vehicle, lightsOn)
    SendNUIMessage({ action = "updateLights", state = lightsOn })
end

-- ============================================
-- SIRENEN-TON STEUERUNG (Nativ - Synchronisiert!)
-- Verwendet die native GTA Sirene die alle Spieler hören
-- ============================================

local function ToggleSiren()
    local currentTime = GetGameTimer()
    if currentTime - lastSirenToggle < Config.Settings.Cooldown then return end
    lastSirenToggle = currentTime
    
    local isEmergency, vehicle = IsInEmergencyVehicle()
    if not isEmergency then return end
    
    -- Sirene braucht Lichter
    if not lightsOn then
        lightsOn = true
        SetLightsState(vehicle, true)
        SendNUIMessage({ action = "updateLights", state = true })
    end
    
    sirenOn = not sirenOn
    
    if sirenOn then
        -- Sirene AN - Native GTA Sirene (alle Spieler hören das!)
        SetVehicleHasMutedSirens(vehicle, false)
        DebugPrint("Sirene AN (nativ)")
    else
        -- Sirene AUS
        SetVehicleHasMutedSirens(vehicle, true)
        DebugPrint("Sirene AUS")
    end
    
    SendNUIMessage({ action = "updateSiren", state = sirenOn })
end

-- ============================================
-- SIRENEN-MODUS WECHSELN
-- Wechselt die native GTA Sirene durch Horn-Taste Simulation
-- ============================================

local function ChangeSirenMode()
    local currentTime = GetGameTimer()
    if currentTime - lastModeChange < Config.Settings.Cooldown then return end
    lastModeChange = currentTime
    
    local isEmergency, vehicle = IsInEmergencyVehicle()
    if not isEmergency then return end
    
    if #currentTones == 0 then return end
    
    currentToneIndex = currentToneIndex + 1
    if currentToneIndex > #currentTones then
        currentToneIndex = 1
    end
    
    DebugPrint("Modus gewechselt zu: " .. GetCurrentToneName())
    
    -- Wenn Sirene läuft, native Sirene durchschalten
    -- Bei aktiver Sirene wechselt SoundVehicleHornThisFrame zum nächsten Ton
    if sirenOn then
        Citizen.CreateThread(function()
            local startTime = GetGameTimer()
            while GetGameTimer() - startTime < 100 do
                SoundVehicleHornThisFrame(vehicle)
                Citizen.Wait(0)
            end
        end)
    end
    
    SendNUIMessage({ action = "updateMode", mode = GetCurrentToneName() })
end

-- ============================================
-- HORN STEUERUNG (Nativ - Synchronisiert!)
-- Verwendet SoundVehicleHornThisFrame - alle Spieler hören das!
-- ============================================

local sirenWasOn = false

local function StartHorn()
    local isEmergency, vehicle = IsInEmergencyVehicle()
    if not isEmergency or hornActive then return end
    
    hornActive = true
    SendNUIMessage({ action = "updateHorn", state = true })
    
    -- Merke ob Sirene an war (wir müssen sie pausieren für Horn)
    sirenWasOn = sirenOn
    
    -- Wenn Sirene an war, stumm schalten damit Horn hörbar ist
    if sirenWasOn then
        SetVehicleHasMutedSirens(vehicle, true)
    end
    
    DebugPrint("Horn gestartet")
    
    -- Horn-Thread: Native Horn-Funktion (alle Spieler hören das!)
    Citizen.CreateThread(function()
        while hornActive do
            local ped = PlayerPedId()
            local veh = GetVehiclePedIsIn(ped, false)
            if veh ~= 0 then
                -- Native Horn - synchronisiert für alle Spieler!
                SoundVehicleHornThisFrame(veh)
            else
                hornActive = false
            end
            Citizen.Wait(0)
        end
        
        -- Horn beendet - Sirene wieder aktivieren falls sie an war
        if sirenWasOn and sirenOn then
            local isEmergency2, vehicle2 = IsInEmergencyVehicle()
            if isEmergency2 and vehicle2 then
                SetVehicleHasMutedSirens(vehicle2, false)
            end
        end
        sirenWasOn = false
        
        DebugPrint("Horn gestoppt")
        SendNUIMessage({ action = "updateHorn", state = false })
    end)
end

local function StopHorn()
    hornActive = false
end

-- ============================================
-- KEYBINDINGS
-- ============================================

RegisterCommand('siren_mode', function()
    ChangeSirenMode()
end, false)
RegisterKeyMapping('siren_mode', 'Sirenen-Modus wechseln', 'keyboard', Config.Keys.ChangeMode)

RegisterCommand('siren_lights', function()
    ToggleLights()
end, false)
RegisterKeyMapping('siren_lights', 'Blaulicht an/aus', 'keyboard', Config.Keys.ToggleLights)

RegisterCommand('siren_sound', function()
    ToggleSiren()
end, false)
RegisterKeyMapping('siren_sound', 'Sirenen-Ton an/aus', 'keyboard', Config.Keys.ToggleSiren)

RegisterCommand('+siren_horn', function()
    StartHorn()
end, false)
RegisterCommand('-siren_horn', function()
    StopHorn()
end, false)
RegisterKeyMapping('+siren_horn', 'Sirenen-Horn', 'keyboard', Config.Keys.Horn)

-- ============================================
-- HAUPT-THREAD
-- ============================================

Citizen.CreateThread(function()
    while true do
        local sleep = 200
        
        local isEmergency, vehicle = IsInEmergencyVehicle()
        
        if isEmergency then
            sleep = 0
            
            -- Fahrzeug-Wechsel erkennen
            if currentVehicle ~= vehicle then
                LoadVehicleSirens(vehicle)
                
                -- Prüfe ob Lichter bereits an sind
                if IsVehicleSirenOn(vehicle) then
                    lightsOn = true
                    -- Prüfe ob Sirene (nicht stumm) läuft
                    sirenOn = not IsVehicleSirenAudioOff(vehicle)
                else
                    lightsOn = false
                    sirenOn = false
                end
                
                currentVehicle = vehicle
                
                SendNUIMessage({ action = "updateLights", state = lightsOn })
                SendNUIMessage({ action = "updateSiren", state = sirenOn })
                SendNUIMessage({ action = "updateMode", mode = GetCurrentToneName() })
            end
            
            -- UI anzeigen
            if not isUIOpen and Config.Settings.AutoShowUI then
                ToggleUI(true)
                SendNUIMessage({ action = "updateMode", mode = GetCurrentToneName() })
                SendNUIMessage({ action = "updateLights", state = lightsOn })
                SendNUIMessage({ action = "updateSiren", state = sirenOn })
            end
            
            -- Native Controls blockieren
            DisableControlAction(0, 84, true)
            DisableControlAction(0, 85, true)
            DisableControlAction(0, 86, true)
            DisableControlAction(0, 172, true)
            
            -- Lichter-Status synchronisieren
            if lightsOn then
                if not IsVehicleSirenOn(vehicle) then
                    SetVehicleSiren(vehicle, true)
                end
                -- Mute-Status nur setzen wenn sich was geändert hat
                if sirenOn then
                    if IsVehicleSirenAudioOff(vehicle) then
                        SetVehicleHasMutedSirens(vehicle, false)
                    end
                else
                    if not IsVehicleSirenAudioOff(vehicle) then
                        SetVehicleHasMutedSirens(vehicle, true)
                    end
                end
            end
            
        else
            -- Nicht im Fahrzeug
            if isUIOpen then
                ToggleUI(false)
                
                -- Beim Aussteigen
                if currentVehicle and DoesEntityExist(currentVehicle) then
                    -- Sirene stumm schalten
                    SetVehicleHasMutedSirens(currentVehicle, true)
                    
                    if not Config.Settings.KeepLightsOnExit then
                        SetVehicleSiren(currentVehicle, false)
                        lightsOn = false
                    end
                end
                
                sirenOn = false
                hornActive = false
                currentVehicle = nil
            end
        end
        
        Citizen.Wait(sleep)
    end
end)

-- ============================================
-- Native Check Funktion (Fallback)
-- ============================================

if not IsVehicleSirenAudioOff then
    IsVehicleSirenAudioOff = function(vehicle)
        -- Können wir nicht direkt prüfen, also false zurückgeben
        return false
    end
end
