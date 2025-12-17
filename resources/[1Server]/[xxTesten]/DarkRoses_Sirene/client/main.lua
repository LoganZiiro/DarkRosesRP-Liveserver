-- DarkRoses Sirenen System
-- Client-seitiges Script mit Config-Unterstützung

local isUIOpen = false
local lightsOn = false
local sirenOn = false
local currentToneIndex = 1
local hornActive = false
local currentVehicle = nil
local currentVehicleModel = nil
local currentSirenSoundId = nil
local currentHornSoundId = nil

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

local function IsInEmergencyVehicle()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        return false, nil
    end
    
    local vehicleClass = GetVehicleClass(vehicle)
    if vehicleClass == 18 then
        return true, vehicle
    end
    
    return false, nil
end

local function GetSirenConfig(vehicleModel)
    -- Prüfe ob es eine spezifische Config für dieses Fahrzeug gibt
    if Config.SirenAssignments[vehicleModel] then
        return Config.SirenAssignments[vehicleModel]
    end
    -- Sonst verwende DEFAULT
    return Config.SirenAssignments['DEFAULT']
end

local function LoadVehicleSirens(vehicle)
    local modelName = GetVehicleModelName(vehicle)
    currentVehicleModel = modelName
    
    local config = GetSirenConfig(modelName)
    
    -- Lade die Töne aus der Config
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
    
    -- Lade Horn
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
-- SIRENEN-SOUND STEUERUNG
-- ============================================

local function StopSirenSound()
    if currentSirenSoundId then
        StopSound(currentSirenSoundId)
        ReleaseSoundId(currentSirenSoundId)
        currentSirenSoundId = nil
        DebugPrint("Sirenen-Sound gestoppt")
    end
end

local function PlaySirenSound(vehicle)
    StopSirenSound()
    
    if not vehicle or not DoesEntityExist(vehicle) then return end
    if not currentTones[currentToneIndex] then return end
    
    local soundString = currentTones[currentToneIndex].sound
    
    currentSirenSoundId = GetSoundId()
    PlaySoundFromEntity(currentSirenSoundId, soundString, vehicle, 0, true, 0)
    
    DebugPrint("Spiele Sirene: " .. soundString)
end

-- ============================================
-- LICHTER STEUERUNG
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
            StopSirenSound()
            SendNUIMessage({ action = "updateSiren", state = false })
        end
    end
    
    SetLightsState(vehicle, lightsOn)
    SendNUIMessage({ action = "updateLights", state = lightsOn })
end

-- ============================================
-- SIRENEN-TON STEUERUNG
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
        -- Sirene AN - Spiele Sound
        PlaySirenSound(vehicle)
    else
        -- Sirene AUS
        StopSirenSound()
    end
    
    SendNUIMessage({ action = "updateSiren", state = sirenOn })
end

-- ============================================
-- SIRENEN-MODUS WECHSELN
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
    
    -- Wenn Sirene läuft, Sound wechseln
    if sirenOn then
        PlaySirenSound(vehicle)
    end
    
    SendNUIMessage({ action = "updateMode", mode = GetCurrentToneName() })
end

-- ============================================
-- HORN STEUERUNG
-- ============================================

local function StartHorn()
    local isEmergency, vehicle = IsInEmergencyVehicle()
    if not isEmergency or hornActive then return end
    
    hornActive = true
    SendNUIMessage({ action = "updateHorn", state = true })
    
    -- Hole Horn-Sound aus Config
    local hornSound = "SIRENS_AIRHORN"
    if Config.Sirens[currentHornId] then
        hornSound = Config.Sirens[currentHornId].String
    end
    
    -- Sirene pausieren falls aktiv
    local sirenWasPlaying = sirenOn
    if sirenWasPlaying then
        StopSirenSound()
    end
    
    -- Horn-Sound starten
    currentHornSoundId = GetSoundId()
    PlaySoundFromEntity(currentHornSoundId, hornSound, vehicle, 0, true, 0)
    
    DebugPrint("Horn gestartet: " .. hornSound)
    
    -- Wenn Horn losgelassen wird, Sirene wieder starten
    Citizen.CreateThread(function()
        while hornActive do
            Citizen.Wait(50)
        end
        
        -- Horn beendet - Sirene wieder starten falls sie an war
        if sirenWasPlaying and sirenOn then
            local isEmergency2, vehicle2 = IsInEmergencyVehicle()
            if isEmergency2 then
                PlaySirenSound(vehicle2)
            end
        end
    end)
end

local function StopHorn()
    if not hornActive then return end
    
    hornActive = false
    
    if currentHornSoundId then
        StopSound(currentHornSoundId)
        ReleaseSoundId(currentHornSoundId)
        currentHornSoundId = nil
    end
    
    DebugPrint("Horn gestoppt")
    SendNUIMessage({ action = "updateHorn", state = false })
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
                -- Neues Fahrzeug - Sirenen laden
                LoadVehicleSirens(vehicle)
                
                -- Prüfe ob Lichter bereits an sind
                if IsVehicleSirenOn(vehicle) then
                    lightsOn = true
                else
                    lightsOn = false
                end
                sirenOn = false
                StopSirenSound()
                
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
                SetVehicleHasMutedSirens(vehicle, true)
            end
            
        else
            -- Nicht im Fahrzeug
            if isUIOpen then
                ToggleUI(false)
                
                -- Beim Aussteigen
                if currentVehicle and DoesEntityExist(currentVehicle) then
                    -- Sirene stoppen
                    StopSirenSound()
                    
                    if Config.Settings.KeepLightsOnExit then
                        -- Lichter bleiben AN
                        SetVehicleHasMutedSirens(currentVehicle, true)
                    else
                        -- Alles aus
                        SetVehicleSiren(currentVehicle, false)
                        lightsOn = false
                    end
                end
                
                StopHorn()
                sirenOn = false
                hornActive = false
                currentVehicle = nil
            end
        end
        
        Citizen.Wait(sleep)
    end
end)
