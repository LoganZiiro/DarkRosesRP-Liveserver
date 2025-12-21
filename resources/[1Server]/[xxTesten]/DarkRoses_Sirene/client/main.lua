-- DarkRoses Sirenen System
-- Client-seitiges Script mit Config-Unterstützung
-- Version 2.5 - Horizontales/Vertikales Layout System + Position System

local isUIOpen = false
local lightsOn = false
local sirenOn = false
local currentToneIndex = 1
local hornActive = false
local currentVehicle = nil
local currentVehicleModel = nil

-- Layout System
local playerLayout = "horizontal" -- Standard: horizontal

-- Position System
local playerPosition = nil -- nil = Standard aus Config verwenden
local playerScale = nil -- nil = Standard aus Config verwenden
local isMoveMode = false -- Move-Modus aktiv?

-- Sound IDs
local sirenSoundId = nil
local hornSoundId = nil

-- Sounds von anderen Spielern
local otherPlayersSirenSounds = {}
local otherPlayersHornSounds = {}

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
    local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle)
    
    if GetPedInVehicleSeat(vehicle, -1) == ped then
        return -1
    end
    
    for seat = 0, maxSeats - 1 do
        if GetPedInVehicleSeat(vehicle, seat) == ped then
            return seat
        end
    end
    
    return nil
end

local function IsSeatAllowed(seat)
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
    
    local seat = GetPedVehicleSeat(ped, vehicle)
    
    if seat == nil then
        return false, nil
    end
    
    if seat == -1 then
        return true, vehicle
    end
    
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
    
    -- Anzahl der Modi an UI senden
    SendNUIMessage({ action = "setTotalModes", count = #currentTones })
    
    return currentTones
end

local function GetCurrentToneName()
    if currentTones[currentToneIndex] then
        return currentTones[currentToneIndex].name
    end
    return "---"
end

local function GetCurrentToneSound()
    if currentTones[currentToneIndex] then
        return currentTones[currentToneIndex].sound
    end
    return "VEHICLES_HORNS_SIREN_1"
end

local function GetHornSoundString()
    if Config.Sirens[currentHornId] then
        return Config.Sirens[currentHornId].String
    end
    return "SIRENS_AIRHORN"
end

-- Position für das aktuelle Layout ermitteln
local function GetCurrentPosition()
    -- Spieler-Position hat Priorität
    if playerPosition then
        return playerPosition.x, playerPosition.y
    end
    
    -- Sonst Standard aus Config
    if playerLayout == "horizontal" then
        return Config.DefaultPositions.horizontal.x, Config.DefaultPositions.horizontal.y
    else
        return Config.DefaultPositions.vertical.x, Config.DefaultPositions.vertical.y
    end
end

-- Skalierung für das aktuelle Layout ermitteln
local function GetCurrentScale()
    -- Spieler-Skalierung hat Priorität
    if playerScale then
        return playerScale
    end
    
    -- Dann aus playerPosition (falls dort gespeichert)
    if playerPosition and playerPosition.scale then
        return playerPosition.scale
    end
    
    -- Sonst Standard aus Config
    if playerLayout == "horizontal" then
        return Config.DefaultScale.horizontal
    else
        return Config.DefaultScale.vertical
    end
end

local function ToggleUI(show)
    isUIOpen = show
    local posX, posY = GetCurrentPosition()
    local scale = GetCurrentScale()
    
    SendNUIMessage({
        action = "toggleUI",
        show = show,
        layout = playerLayout,
        posX = posX,
        posY = posY,
        scale = scale
    })
end

-- UI-Position und Skalierung aktualisieren (ohne UI zu zeigen/verstecken)
local function UpdateUIPosition()
    if not isUIOpen then return end
    
    local posX, posY = GetCurrentPosition()
    local scale = GetCurrentScale()
    
    SendNUIMessage({
        action = "setPosition",
        posX = posX,
        posY = posY,
        scale = scale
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
    
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    
    if not lightsOn then
        if sirenOn then
            sirenOn = false
            -- Sirene stoppen
            if sirenSoundId then
                StopSound(sirenSoundId)
                ReleaseSoundId(sirenSoundId)
                sirenSoundId = nil
            end
            TriggerServerEvent('DarkRoses_Sirene:StopSiren', netId)
            SendNUIMessage({ action = "updateSiren", state = false })
        end
    end
    
    SetLightsState(vehicle, lightsOn)
    SendNUIMessage({ action = "updateLights", state = lightsOn })
    
    -- UI Sync für andere Insassen
    TriggerServerEvent('DarkRoses_Sirene:ToggleLights', netId, lightsOn)
end

-- ============================================
-- SIRENEN-TON STEUERUNG (Custom Sounds + Server-Sync!)
-- ============================================

local function PlaySirenSoundLocal(vehicle)
    -- Lokalen Sound stoppen falls vorhanden
    if sirenSoundId then
        StopSound(sirenSoundId)
        ReleaseSoundId(sirenSoundId)
        sirenSoundId = nil
    end
    
    if not vehicle or not DoesEntityExist(vehicle) then return end
    
    local sirenSound = GetCurrentToneSound()
    sirenSoundId = GetSoundId()
    PlaySoundFromEntity(sirenSoundId, sirenSound, vehicle, 0, true, 0)
    
    DebugPrint("Sirene gestartet: " .. sirenSound)
end

local function StopSirenSoundLocal()
    if sirenSoundId then
        StopSound(sirenSoundId)
        ReleaseSoundId(sirenSoundId)
        sirenSoundId = nil
        DebugPrint("Sirene gestoppt")
    end
end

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
        -- Auch Lichter syncen
        local netId = NetworkGetNetworkIdFromEntity(vehicle)
        TriggerServerEvent('DarkRoses_Sirene:ToggleLights', netId, true)
    end
    
    sirenOn = not sirenOn
    
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    
    if sirenOn then
        -- Sirene AN
        PlaySirenSoundLocal(vehicle)
        TriggerServerEvent('DarkRoses_Sirene:StartSiren', netId, GetCurrentToneSound(), GetCurrentToneName())
    else
        -- Sirene AUS
        StopSirenSoundLocal()
        TriggerServerEvent('DarkRoses_Sirene:StopSiren', netId)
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
    
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    
    -- Wenn Sirene läuft, Sound wechseln
    if sirenOn then
        PlaySirenSoundLocal(vehicle)
        TriggerServerEvent('DarkRoses_Sirene:ChangeSirenMode', netId, GetCurrentToneSound(), GetCurrentToneName())
    else
        -- Auch wenn Sirene aus ist, Modus für UI syncen
        TriggerServerEvent('DarkRoses_Sirene:ChangeSirenMode', netId, GetCurrentToneSound(), GetCurrentToneName())
    end
    
    -- Mode Index für horizontales Layout (0-basiert)
    SendNUIMessage({ 
        action = "updateMode", 
        mode = GetCurrentToneName(),
        modeIndex = currentToneIndex - 1
    })
end

-- ============================================
-- HORN STEUERUNG (Custom Sounds + Server-Sync!)
-- ============================================

local sirenWasOn = false

local function StartHorn()
    local isEmergency, vehicle = IsInEmergencyVehicle()
    if not isEmergency or hornActive then return end
    
    hornActive = true
    SendNUIMessage({ action = "updateHorn", state = true })
    
    -- Sirene pausieren
    sirenWasOn = sirenOn
    if sirenWasOn then
        StopSirenSoundLocal()
    end
    
    -- Horn-Sound lokal starten
    local hornSound = GetHornSoundString()
    hornSoundId = GetSoundId()
    PlaySoundFromEntity(hornSoundId, hornSound, vehicle, 0, true, 0)
    
    -- Server-Event
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    TriggerServerEvent('DarkRoses_Sirene:PlayHorn', netId, hornSound)
    
    DebugPrint("Horn gestartet: " .. hornSound)
end

local function StopHorn()
    if not hornActive then return end
    
    hornActive = false
    
    -- Horn stoppen
    if hornSoundId then
        StopSound(hornSoundId)
        ReleaseSoundId(hornSoundId)
        hornSoundId = nil
    end
    
    -- Server-Event
    local isEmergency, vehicle = IsInEmergencyVehicle()
    if vehicle and vehicle ~= 0 then
        local netId = NetworkGetNetworkIdFromEntity(vehicle)
        TriggerServerEvent('DarkRoses_Sirene:StopHorn', netId)
        
        -- Sirene wieder starten
        if sirenWasOn and sirenOn then
            PlaySirenSoundLocal(vehicle)
        end
    end
    sirenWasOn = false
    
    DebugPrint("Horn gestoppt")
    SendNUIMessage({ action = "updateHorn", state = false })
end

-- ============================================
-- EVENTS VON ANDEREN SPIELERN
-- ============================================

-- Sirene starten (von anderem Spieler)
RegisterNetEvent('DarkRoses_Sirene:PlaySirenSound')
AddEventHandler('DarkRoses_Sirene:PlaySirenSound', function(sourcePlayer, netId, sirenSound)
    if sourcePlayer == GetPlayerServerId(PlayerId()) then return end
    
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return end
    
    -- Alten Sound stoppen
    if otherPlayersSirenSounds[netId] then
        StopSound(otherPlayersSirenSounds[netId])
        ReleaseSoundId(otherPlayersSirenSounds[netId])
    end
    
    -- Neuen Sound starten
    local soundId = GetSoundId()
    PlaySoundFromEntity(soundId, sirenSound, vehicle, 0, true, 0)
    otherPlayersSirenSounds[netId] = soundId
    
    DebugPrint("Sirene von Spieler " .. sourcePlayer .. " empfangen: " .. sirenSound)
end)

-- Sirene stoppen (von anderem Spieler)
RegisterNetEvent('DarkRoses_Sirene:StopSirenSound')
AddEventHandler('DarkRoses_Sirene:StopSirenSound', function(sourcePlayer, netId)
    if sourcePlayer == GetPlayerServerId(PlayerId()) then return end
    
    if otherPlayersSirenSounds[netId] then
        StopSound(otherPlayersSirenSounds[netId])
        ReleaseSoundId(otherPlayersSirenSounds[netId])
        otherPlayersSirenSounds[netId] = nil
    end
end)

-- Sirenen-Modus wechseln (von anderem Spieler)
RegisterNetEvent('DarkRoses_Sirene:ChangeSirenSound')
AddEventHandler('DarkRoses_Sirene:ChangeSirenSound', function(sourcePlayer, netId, sirenSound)
    if sourcePlayer == GetPlayerServerId(PlayerId()) then return end
    
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return end
    
    -- Alten Sound stoppen
    if otherPlayersSirenSounds[netId] then
        StopSound(otherPlayersSirenSounds[netId])
        ReleaseSoundId(otherPlayersSirenSounds[netId])
    end
    
    -- Neuen Sound starten
    local soundId = GetSoundId()
    PlaySoundFromEntity(soundId, sirenSound, vehicle, 0, true, 0)
    otherPlayersSirenSounds[netId] = soundId
    
    DebugPrint("Sirenen-Wechsel von Spieler " .. sourcePlayer .. ": " .. sirenSound)
end)

-- Horn starten (von anderem Spieler)
RegisterNetEvent('DarkRoses_Sirene:PlayHornSound')
AddEventHandler('DarkRoses_Sirene:PlayHornSound', function(sourcePlayer, netId, hornSound)
    if sourcePlayer == GetPlayerServerId(PlayerId()) then return end
    
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return end
    
    local soundId = GetSoundId()
    PlaySoundFromEntity(soundId, hornSound, vehicle, 0, true, 0)
    otherPlayersHornSounds[netId] = soundId
    
    DebugPrint("Horn von Spieler " .. sourcePlayer .. " empfangen")
end)

-- Horn stoppen (von anderem Spieler)
RegisterNetEvent('DarkRoses_Sirene:StopHornSound')
AddEventHandler('DarkRoses_Sirene:StopHornSound', function(sourcePlayer, netId)
    if sourcePlayer == GetPlayerServerId(PlayerId()) then return end
    
    if otherPlayersHornSounds[netId] then
        StopSound(otherPlayersHornSounds[netId])
        ReleaseSoundId(otherPlayersHornSounds[netId])
        otherPlayersHornSounds[netId] = nil
    end
end)

-- ============================================
-- UI SYNCHRONISATION (für Fahrzeug-Insassen)
-- ============================================

RegisterNetEvent('DarkRoses_Sirene:SyncUI')
AddEventHandler('DarkRoses_Sirene:SyncUI', function(sourcePlayer, netId, uiType, state, modeName)
    -- Prüfe ob wir im gleichen Fahrzeug sitzen
    local isEmergency, myVehicle = IsInEmergencyVehicle()
    if not isEmergency or not myVehicle then return end
    
    local myNetId = NetworkGetNetworkIdFromEntity(myVehicle)
    if myNetId ~= netId then return end
    
    -- Wir sind im gleichen Fahrzeug! UI aktualisieren
    DebugPrint("UI Sync empfangen: " .. uiType .. " von Spieler " .. sourcePlayer)
    
    if uiType == 'lights' then
        lightsOn = state
        -- Auch Fahrzeug-Status setzen
        if state then
            SetVehicleSiren(myVehicle, true)
            SetVehicleHasMutedSirens(myVehicle, true)
        else
            SetVehicleSiren(myVehicle, false)
        end
        SendNUIMessage({ action = "updateLights", state = state })
        
    elseif uiType == 'siren' then
        sirenOn = state
        SendNUIMessage({ action = "updateSiren", state = state })
        if modeName then
            for i, tone in ipairs(currentTones) do
                if tone.name == modeName then
                    currentToneIndex = i
                    break
                end
            end
            SendNUIMessage({ 
                action = "updateMode", 
                mode = modeName,
                modeIndex = currentToneIndex - 1
            })
        end
        
    elseif uiType == 'mode' then
        if modeName then
            for i, tone in ipairs(currentTones) do
                if tone.name == modeName then
                    currentToneIndex = i
                    break
                end
            end
            SendNUIMessage({ 
                action = "updateMode", 
                mode = modeName,
                modeIndex = currentToneIndex - 1
            })
        end
        
    elseif uiType == 'horn' then
        SendNUIMessage({ action = "updateHorn", state = state })
    end
end)

-- ============================================
-- ACTION BLOCKED (Server hat Aktion abgelehnt)
-- ============================================

RegisterNetEvent('DarkRoses_Sirene:ActionBlocked')
AddEventHandler('DarkRoses_Sirene:ActionBlocked', function(netId, actionType, correctState)
    DebugPrint("Aktion blockiert: " .. actionType .. " - korrekter Status: " .. tostring(correctState))
    
    -- UI auf korrekten Status zurücksetzen
    if actionType == 'lights' then
        lightsOn = correctState
        SendNUIMessage({ action = "updateLights", state = correctState })
        
        -- Fahrzeug-Status auch korrigieren
        local isEmergency, vehicle = IsInEmergencyVehicle()
        if isEmergency and vehicle then
            if correctState then
                SetVehicleSiren(vehicle, true)
                SetVehicleHasMutedSirens(vehicle, true)
            else
                SetVehicleSiren(vehicle, false)
            end
        end
        
    elseif actionType == 'siren' then
        sirenOn = correctState
        SendNUIMessage({ action = "updateSiren", state = correctState })
        
        -- Sound korrigieren
        if correctState and not sirenSoundId then
            local isEmergency, vehicle = IsInEmergencyVehicle()
            if isEmergency then
                PlaySirenSoundLocal(vehicle)
            end
        elseif not correctState and sirenSoundId then
            StopSirenSoundLocal()
        end
    end
end)

-- Horn blockiert
RegisterNetEvent('DarkRoses_Sirene:HornBlocked')
AddEventHandler('DarkRoses_Sirene:HornBlocked', function(netId)
    DebugPrint("Horn blockiert - anderer Spieler benutzt es bereits")
    
    -- Horn-Status zurücksetzen
    hornActive = false
    
    -- Lokalen Sound stoppen falls gestartet
    if hornSoundId then
        StopSound(hornSoundId)
        ReleaseSoundId(hornSoundId)
        hornSoundId = nil
    end
    
    SendNUIMessage({ action = "updateHorn", state = false })
end)

-- ============================================
-- LAYOUT SYSTEM
-- ============================================

-- Layout vom Server empfangen
RegisterNetEvent('DarkRoses_Sirene:SetLayout')
AddEventHandler('DarkRoses_Sirene:SetLayout', function(layout)
    playerLayout = layout
    DebugPrint("Layout gesetzt: " .. layout)
    
    -- UI aktualisieren wenn bereits offen
    if isUIOpen then
        local posX, posY = GetCurrentPosition()
        local scale = GetCurrentScale()
        SendNUIMessage({
            action = "setLayout",
            layout = layout,
            posX = posX,
            posY = posY,
            scale = scale
        })
    end
end)

-- ============================================
-- POSITION & SKALIERUNG SYSTEM
-- ============================================

-- Position und Skalierung vom Server empfangen
RegisterNetEvent('DarkRoses_Sirene:SetPosition')
AddEventHandler('DarkRoses_Sirene:SetPosition', function(position, layout)
    playerPosition = position
    if layout then
        playerLayout = layout
    end
    
    -- Skalierung aus Position extrahieren
    if position and position.scale then
        playerScale = position.scale
    else
        playerScale = nil
    end
    
    if position then
        DebugPrint("Position gesetzt: X=" .. position.x .. ", Y=" .. position.y .. ", Scale=" .. (position.scale or "Standard"))
    else
        DebugPrint("Position auf Standard gesetzt")
    end
    
    -- UI aktualisieren wenn bereits offen
    UpdateUIPosition()
end)

-- Move-Modus beenden (Position und Skalierung speichern)
RegisterNUICallback('savePosition', function(data, cb)
    local x = data.x
    local y = data.y
    local scale = data.scale or 1.0
    
    -- Lokal speichern
    playerPosition = { x = x, y = y, scale = scale, layout = playerLayout }
    playerScale = scale
    
    -- An Server senden zum Speichern
    TriggerServerEvent('DarkRoses_Sirene:SavePosition', x, y, scale, playerLayout)
    
    -- Move-Modus beenden
    isMoveMode = false
    SetNuiFocus(false, false)
    
    cb('ok')
end)

-- Move-Modus abbrechen
RegisterNUICallback('cancelMove', function(data, cb)
    isMoveMode = false
    SetNuiFocus(false, false)
    
    -- Position zurücksetzen auf alte Position
    UpdateUIPosition()
    
    cb('ok')
end)

-- Command: /sirenmove - Startet den Move-Modus
RegisterCommand('sirenmove', function(source, args, rawCommand)
    local isEmergency, vehicle = IsInEmergencyVehicle()
    
    if not isEmergency or not isUIOpen then
        TriggerEvent('chat:addMessage', {
            color = {255, 165, 0},
            multiline = true,
            args = {"DarkRoses Sirene", "Du musst in einem Einsatzfahrzeug sitzen, um das Menü anzupassen!"}
        })
        return
    end
    
    -- Move-Modus starten
    isMoveMode = true
    SetNuiFocus(true, true)
    
    local currentScale = GetCurrentScale()
    
    SendNUIMessage({
        action = "startMoveMode",
        currentScale = currentScale
    })
    
    TriggerEvent('chat:addMessage', {
        color = {0, 255, 255},
        multiline = true,
        args = {"DarkRoses Sirene", "Anpassungs-Modus aktiv! Ziehe das Menü und nutze +/- für die Größe. ESC zum Abbrechen."}
    })
end, false)

-- Command: /sirenreset - Setzt Position und Skalierung auf Standard zurück
RegisterCommand('sirenreset', function(source, args, rawCommand)
    playerScale = nil
    TriggerServerEvent('DarkRoses_Sirene:ResetPosition')
end, false)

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
                -- Alte Sounds stoppen
                StopSirenSoundLocal()
                if hornSoundId then
                    StopSound(hornSoundId)
                    ReleaseSoundId(hornSoundId)
                    hornSoundId = nil
                end
                
                -- Neue Sirenen laden
                LoadVehicleSirens(vehicle)
                
                -- Status prüfen
                if IsVehicleSirenOn(vehicle) then
                    lightsOn = true
                else
                    lightsOn = false
                end
                sirenOn = false
                
                currentVehicle = vehicle
                
                SendNUIMessage({ action = "updateLights", state = lightsOn })
                SendNUIMessage({ action = "updateSiren", state = sirenOn })
                SendNUIMessage({ 
                    action = "updateMode", 
                    mode = GetCurrentToneName(),
                    modeIndex = currentToneIndex - 1
                })
            end
            
            -- UI anzeigen
            if not isUIOpen and Config.Settings.AutoShowUI then
                ToggleUI(true)
                SendNUIMessage({ 
                    action = "updateMode", 
                    mode = GetCurrentToneName(),
                    modeIndex = currentToneIndex - 1
                })
                SendNUIMessage({ action = "updateLights", state = lightsOn })
                SendNUIMessage({ action = "updateSiren", state = sirenOn })
            end
            
            -- Native Controls blockieren
            DisableControlAction(0, 84, true)
            DisableControlAction(0, 85, true)
            DisableControlAction(0, 86, true)
            DisableControlAction(0, 172, true)
            
            -- Lichter-Status nur synchronisieren (ohne native Sirene)
            if lightsOn then
                if not IsVehicleSirenOn(vehicle) then
                    SetVehicleSiren(vehicle, true)
                end
                -- Immer stumm - wir verwenden unsere eigenen Sounds
                SetVehicleHasMutedSirens(vehicle, true)
            end
            
        else
            -- Nicht im Fahrzeug
            if isUIOpen then
                ToggleUI(false)
                
                -- Sounds stoppen
                if sirenOn and currentVehicle then
                    local netId = NetworkGetNetworkIdFromEntity(currentVehicle)
                    TriggerServerEvent('DarkRoses_Sirene:StopSiren', netId)
                end
                StopSirenSoundLocal()
                
                if hornActive then
                    StopHorn()
                end
                
                -- Beim Aussteigen
                if currentVehicle and DoesEntityExist(currentVehicle) then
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
-- WICHTIG: Native Sirenen bei ALLEN Fahrzeugen stumm schalten!
-- Das verhindert dass neu gejoinnte Spieler die GTA-Sirene hören
-- ============================================

Citizen.CreateThread(function()
    while true do
        -- Alle Fahrzeuge im Umkreis prüfen
        local vehicles = GetGamePool('CVehicle')
        
        for _, vehicle in ipairs(vehicles) do
            if DoesEntityExist(vehicle) then
                local vehicleClass = GetVehicleClass(vehicle)
                
                -- Nur Einsatzfahrzeuge (Klasse 18)
                if vehicleClass == 18 then
                    -- IMMER die native Sirene stumm schalten!
                    if IsVehicleSirenOn(vehicle) then
                        SetVehicleHasMutedSirens(vehicle, true)
                    end
                end
            end
        end
        
        Citizen.Wait(500)
    end
end)

-- ============================================
-- STATE SYNCHRONISATION
-- Fragt beim Spawnen den Server nach aktiven Sirenen und Layout
-- ============================================

local hasRequestedState = false

Citizen.CreateThread(function()
    -- Warte bis Spieler vollständig geladen ist
    while not NetworkIsPlayerActive(PlayerId()) do
        Citizen.Wait(100)
    end
    
    -- Kurz warten damit alles geladen ist
    Citizen.Wait(2000)
    
    -- Status vom Server anfragen
    if not hasRequestedState then
        hasRequestedState = true
        TriggerServerEvent('DarkRoses_Sirene:RequestState')
        TriggerServerEvent('DarkRoses_Sirene:RequestLayout')
        TriggerServerEvent('DarkRoses_Sirene:RequestPosition')
        DebugPrint("State, Layout und Position vom Server angefragt")
    end
end)

-- Status vom Server empfangen
RegisterNetEvent('DarkRoses_Sirene:ReceiveState')
AddEventHandler('DarkRoses_Sirene:ReceiveState', function(serverSirens, serverLights)
    DebugPrint("State vom Server empfangen: " .. (serverSirens and #serverSirens or 0) .. " aktive Sirenen")
    
    -- Für jede aktive Sirene den Sound starten
    for netId, sirenData in pairs(serverSirens) do
        local vehicle = NetworkGetEntityFromNetworkId(netId)
        
        if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
            -- Sound starten
            local soundId = GetSoundId()
            PlaySoundFromEntity(soundId, sirenData.sound, vehicle, 0, true, 0)
            otherPlayersSirenSounds[netId] = soundId
            
            DebugPrint("Sirene gestartet für NetId " .. netId .. ": " .. sirenData.sound)
        end
    end
end)

-- ============================================
-- CLEANUP: Sounds stoppen wenn Resource stoppt
-- ============================================

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Alle lokalen Sounds stoppen
    if sirenSoundId then
        StopSound(sirenSoundId)
        ReleaseSoundId(sirenSoundId)
    end
    if hornSoundId then
        StopSound(hornSoundId)
        ReleaseSoundId(hornSoundId)
    end
    
    -- Sounds von anderen Spielern stoppen
    for netId, soundId in pairs(otherPlayersSirenSounds) do
        StopSound(soundId)
        ReleaseSoundId(soundId)
    end
    for netId, soundId in pairs(otherPlayersHornSounds) do
        StopSound(soundId)
        ReleaseSoundId(soundId)
    end
end)
