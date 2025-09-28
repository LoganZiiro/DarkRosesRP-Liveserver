-- modules/animations/client.lua - KORRIGIERTES SYSTEM MIT YACA LAUTSPRECHER

local ESX = nil
local currentPhoneAnimation = nil
local phoneProps = nil
local isPhoneOpen = false
local isInCall = false
local isSpeakerMode = false -- YACA Lautsprecher-Modus

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

-- Erweiterte Animation-Konfiguration mit Lautsprecher
local PhoneAnimations = {
    -- Animation für das Halten des Telefons beim Benutzen
    holding = {
        type = "scenario",
        scenario = "WORLD_HUMAN_STAND_MOBILE",
        dict = nil,
        anim = nil,
        flag = nil,
        blendIn = nil,
        blendOut = nil,
        duration = -1,
        playbackRate = nil,
        lockX = false,
        lockY = false,
        lockZ = false
    },

    holding_vehicle = {
        type = "anim",
        dict = "cellphone@in_car@ds",
        anim = "cellphone_text_read_base",
        flag = 49,
        blendIn = 2.0,
        blendOut = 2.0,
        duration = -1,
        playbackRate = 0,
        lockX = false,
        lockY = false,
        lockZ = false
    },
    
    -- Animation für Telefonieren (Handy am Ohr)
    calling = {
        type = "anim",
        dict = "cellphone@",
        anim = "cellphone_call_listen_base",
        flag = 49,
        blendIn = 2.0,
        blendOut = 2.0,
        duration = -1,
        playbackRate = 0,
        lockX = false,
        lockY = false,
        lockZ = false
    },

    calling_vehicle = {
        type = "anim",
        dict = "cellphone@in_car@ds",
        anim = "cellphone_call_listen_base",
        flag = 49,
        blendIn = 2.0,
        blendOut = 2.0,
        duration = -1,
        playbackRate = 0,
        lockX = false,
        lockY = false,
        lockZ = false
    },
    
    -- NEU: Animation für Lautsprecher-Modus (Telefon weggesteckt)
    speaker = {
        type = "scenario",
        scenario = "WORLD_HUMAN_HANG_OUT_STREET", -- Entspanntes Stehen ohne Handy
        dict = nil,
        anim = nil,
        flag = nil,
        blendIn = nil,
        blendOut = nil,
        duration = -1,
        playbackRate = nil,
        lockX = false,
        lockY = false,
        lockZ = false
    }
}

-- Telefon-Prop-Konfiguration (bleibt gleich)
local PhonePropsConfig = {
    holding = {
        model = "prop_phone_ing",
        bone = 28422,
        offset = {x = 0.0, y = 0.0, z = 0.0},
        rotation = {x = 0.0, y = 0.0, z = 0.0}
    },
    holding_vehicle = {
        model = "prop_phone_ing",
        bone = 28422,
        offset = {x = 0.0, y = 0.0, z = 0.0},
        rotation = {x = 0.0, y = 0.0, z = 0.0}
    },
    calling = {
        model = "prop_phone_ing",
        bone = 28422,
        offset = {x = 0.0, y = 0.0, z = 0.0},
        rotation = {x = 0.0, y = 0.0, z = 0.0}
    },
    calling_vehicle = {
        model = "prop_phone_ing",
        bone = 28422,
        offset = {x = 0.0, y = 0.0, z = 0.0},
        rotation = {x = 0.0, y = 0.0, z = 0.0}
    }
}

local function AnimationUsesProp(animationType)
    return animationType == "holding_vehicle" or animationType == "calling" or animationType == "calling_vehicle"
end

local function GetHoldingAnimationType()
    local playerPed = PlayerPedId()
    if DoesEntityExist(playerPed) and IsPedInAnyVehicle(playerPed, false) then
        return "holding_vehicle"
    end
    return "holding"
end

local function GetCallingAnimationType()
    local playerPed = PlayerPedId()
    if DoesEntityExist(playerPed) and IsPedInAnyVehicle(playerPed, false) then
        return "calling_vehicle"
    end
    return "calling"
end

local function ApplyPropForAnimation(animationType)
    if AnimationUsesProp(animationType) then
        CreatePhoneProp(animationType)
    else
        RemovePhoneProp()
    end
end

local function PlayPhoneAnimationWithFallback(primaryType, fallbackType)
    local triedAnimations = {}

    local function tryAnimation(animationType)
        if not animationType or triedAnimations[animationType] then
            return nil
        end

        triedAnimations[animationType] = true
        ApplyPropForAnimation(animationType)

        if PlayPhoneAnimation(animationType) then
            return animationType
        end

        return nil
    end

    local usedAnimation = tryAnimation(primaryType)
    if usedAnimation then
        return usedAnimation
    end

    usedAnimation = tryAnimation(fallbackType)
    if usedAnimation then
        return usedAnimation
    end

    RemovePhoneProp()
    return nil
end

local function MapAnimationForUI(animationType)
    if animationType == "calling_vehicle" then
        return "calling"
    elseif animationType == "holding_vehicle" then
        return "holding"
    elseif animationType == "calling" or animationType == "holding" or animationType == "speaker" then
        return animationType
    end

    return "none"
end

-- Utility-Funktionen (bleiben gleich)
function LoadAnimationDict(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do
            Citizen.Wait(1)
        end
    end
end

function LoadPropModel(model)
    local modelHash = GetHashKey(model)
    if not HasModelLoaded(modelHash) then
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Citizen.Wait(1)
        end
    end
    return modelHash
end

function CreatePhoneProp(propType)
    if phoneProps then
        DeleteObject(phoneProps)
        phoneProps = nil
    end
    
    local config = PhonePropsConfig[propType]
    if not config then
        if Config.Debug then
            print("^1[DEBUG][Animation] ^7Unbekannter Prop-Typ: " .. tostring(propType))
        end
        return
    end
    
    local playerPed = PlayerPedId()
    local modelHash = LoadPropModel(config.model)
    
    local coords = GetEntityCoords(playerPed)
    phoneProps = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, false)
    
    AttachEntityToEntity(
        phoneProps, 
        playerPed, 
        GetPedBoneIndex(playerPed, config.bone),
        config.offset.x, config.offset.y, config.offset.z,
        config.rotation.x, config.rotation.y, config.rotation.z,
        true, true, false, true, 1, true
    )
    
    SetModelAsNoLongerNeeded(modelHash)
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Telefon-Prop erstellt: " .. config.model)
    end
end

function RemovePhoneProp()
    if phoneProps then
        if DoesEntityExist(phoneProps) then
            DeleteObject(phoneProps)
        end
        phoneProps = nil
        
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Telefon-Prop entfernt")
        end
    end
end

function PlayPhoneAnimation(animationType)
    local playerPed = PlayerPedId()
    local anim = PhoneAnimations[animationType]
    
    if not anim then
        if Config.Debug then
            print("^1[DEBUG][Animation] ^7Unbekannte Animation: " .. tostring(animationType))
        end
        return false
    end
    
    if not DoesEntityExist(playerPed) then
        if Config.Debug then
            print("^1[DEBUG][Animation] ^7Spieler-Ped existiert nicht!")
        end
        return false
    end
    
    if currentPhoneAnimation then
        StopCurrentAnimation(playerPed)
    end
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Starte " .. anim.type .. ": " .. (anim.scenario or (anim.dict .. " -> " .. anim.anim)))
    end
    
    if anim.type == "scenario" then
        TaskStartScenarioInPlace(playerPed, anim.scenario, 0, true)
        
        Citizen.Wait(100)
        if IsPedUsingScenario(playerPed, anim.scenario) then
            if Config.Debug then
                print("^2[DEBUG][Animation] ^7Scenario erfolgreich gestartet!")
            end
        else
            if Config.Debug then
                print("^1[DEBUG][Animation] ^7WARNUNG: Scenario läuft möglicherweise nicht!")
            end
        end
        
    elseif anim.type == "anim" then
        LoadAnimationDict(anim.dict)
        
        TaskPlayAnim(
            playerPed,
            anim.dict,
            anim.anim,
            anim.blendIn,
            anim.blendOut,
            anim.duration,
            anim.flag,
            anim.playbackRate,
            anim.lockX,
            anim.lockY,
            anim.lockZ
        )
        
        Citizen.Wait(100)
        if IsEntityPlayingAnim(playerPed, anim.dict, anim.anim, 3) then
            if Config.Debug then
                print("^2[DEBUG][Animation] ^7Animation erfolgreich gestartet!")
            end
        else
            if Config.Debug then
                print("^1[DEBUG][Animation] ^7WARNUNG: Animation läuft möglicherweise nicht!")
            end
        end
    end
    
    currentPhoneAnimation = animationType
    return true
end

function StopCurrentAnimation(playerPed)
    local currentAnim = PhoneAnimations[currentPhoneAnimation]
    
    if currentAnim then
        if currentAnim.type == "scenario" then
            ClearPedTasks(playerPed)
            if Config.Debug then
                print("^3[DEBUG][Animation] ^7Scenario gestoppt: " .. currentAnim.scenario)
            end
        elseif currentAnim.type == "anim" then
            ClearPedSecondaryTask(playerPed)
            if Config.Debug then
                print("^3[DEBUG][Animation] ^7Animation gestoppt: " .. currentAnim.dict .. " -> " .. currentAnim.anim)
            end
        end
    else
        ClearPedTasks(playerPed)
    end
end

function StopPhoneAnimation()
    if currentPhoneAnimation then
        local playerPed = PlayerPedId()
        
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Stoppe Animation: " .. currentPhoneAnimation)
        end
        
        StopCurrentAnimation(playerPed)
        currentPhoneAnimation = nil
        
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Animation gestoppt")
        end
    end
end

-- HAUPTFUNKTIONEN MIT YACA LAUTSPRECHER INTEGRATION

function StartPhoneHoldingAnimation()
    if isPhoneOpen then 
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Telefon bereits offen, ignoriere StartPhoneHoldingAnimation")
        end
        return 
    end

    isPhoneOpen = true

    local primaryAnimationType = GetHoldingAnimationType()

    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Starte Telefon-Halte-Animation...")
        print("^2[DEBUG][Animation] ^7Status: isInCall=" .. tostring(isInCall) .. ", isSpeakerMode=" .. tostring(isSpeakerMode) .. ", primaryAnimationType=" .. tostring(primaryAnimationType))
    end

    -- KORRIGIERT: Lautsprecher-Modus beenden wenn Telefon wieder geöffnet wird
    if isSpeakerMode then
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Beende Lautsprecher-Modus da Telefon geöffnet wird")
        end
        StopSpeakerMode()
        return -- Animation wird durch StopSpeakerMode gesetzt
    end

    local usedAnimation = PlayPhoneAnimationWithFallback(primaryAnimationType, "holding")

    if Config.Debug then
        if usedAnimation then
            print("^2[DEBUG][Animation] ^7Telefon-Halte-Animation gestartet (" .. usedAnimation .. ")")
        else
            print("^1[DEBUG][Animation] ^7Keine Telefon-Halte-Animation gefunden")
        end
    end

    local uiAnimation = MapAnimationForUI(usedAnimation)
    SendNUIMessage({
        action = "phoneAnimationChanged",
        animationType = uiAnimation,
        speakerMode = false
    })
end

-- KORRIGIERT: StopPhoneHoldingAnimation prüft Anruf-Status
function StopPhoneHoldingAnimation()
    if Config.Debug then
        print("^3[DEBUG][Animation] ^7StopPhoneHoldingAnimation aufgerufen")
        print("^3[DEBUG][Animation] ^7Status: isPhoneOpen=" .. tostring(isPhoneOpen) .. ", isInCall=" .. tostring(isInCall) .. ", isSpeakerMode=" .. tostring(isSpeakerMode))
    end
    
    -- WICHTIG: Wenn wir im Anruf sind, Lautsprecher aktivieren aber Animation stoppen!
    if isInCall then
        if Config.Debug then
            print("^2[DEBUG][Animation] ^7Anruf aktiv - aktiviere Lautsprecher und stoppe Animation")
        end
        
        -- Telefon als "geschlossen" markieren
        isPhoneOpen = false
        
        -- Immer Lautsprecher aktivieren wenn Handy weggesteckt wird
        if not isSpeakerMode then
            StartSpeakerMode()
        end
        
        return
    end
    
    if not isPhoneOpen then 
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Telefon bereits geschlossen")
        end
        return 
    end
    
    isPhoneOpen = false
    
    -- Lautsprecher-Modus beenden nur wenn NICHT im Anruf
    if isSpeakerMode and not isInCall then
        StopSpeakerMode()
    end
    
    StopPhoneAnimation()
    RemovePhoneProp()
    
    if Config.Debug then
        print("^3[DEBUG][Animation] ^7Telefon-Halte-Animation gestoppt")
    end
end

function StartCallAnimation()
    if isInCall then 
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Bereits im Anruf, ignoriere StartCallAnimation")
        end
        return 
    end
    
    isInCall = true
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Starte Anruf-Animation...")
        print("^2[DEBUG][Animation] ^7Status: isPhoneOpen=" .. tostring(isPhoneOpen) .. ", isSpeakerMode=" .. tostring(isSpeakerMode))
    end
    
    -- Wenn im Lautsprecher-Modus, bleibe dabei
    if isSpeakerMode then
        if Config.Debug then
            print("^2[DEBUG][Animation] ^7Anruf im Lautsprecher-Modus beibehalten")
        end
        return
    end
    
    -- Wenn Telefon geschlossen ist (ESC gedrückt), aktiviere Lautsprecher
    if not isPhoneOpen then
        StartSpeakerMode()
        return
    end
    
    -- Normale Anruf-Animation mit Prop
    local primaryAnimationType = GetCallingAnimationType()
    local usedAnimation = PlayPhoneAnimationWithFallback(primaryAnimationType, "calling")

    if Config.Debug then
        if usedAnimation then
            print("^2[DEBUG][Animation] ^7Anruf-Animation gestartet (" .. usedAnimation .. ")")
        else
            print("^1[DEBUG][Animation] ^7Keine Anruf-Animation gefunden")
        end
    end

    local uiAnimation = MapAnimationForUI(usedAnimation)
    SendNUIMessage({
        action = "phoneAnimationChanged",
        animationType = uiAnimation,
        speakerMode = false
    })
end

function StopCallAnimation()
    if not isInCall then 
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Nicht im Anruf, ignoriere StopCallAnimation")
        end
        return 
    end
    
    isInCall = false
    
    if Config.Debug then
        print("^3[DEBUG][Animation] ^7Stoppe Anruf-Animation...")
        print("^3[DEBUG][Animation] ^7Status: isPhoneOpen=" .. tostring(isPhoneOpen) .. ", isSpeakerMode=" .. tostring(isSpeakerMode))
    end
    
    -- Lautsprecher-Modus automatisch beenden
    if isSpeakerMode then
        StopSpeakerMode()
    end
    
    -- Zurück zur normalen Halte-Animation, falls Telefon noch offen
    if isPhoneOpen then
        local usedAnimation = PlayPhoneAnimationWithFallback(GetHoldingAnimationType(), "holding")

        if Config.Debug then
            print("^2[DEBUG][Animation] ^7Zurück zur Halte-Animation (" .. tostring(usedAnimation) .. ")")
        end
    else
        StopPhoneAnimation()
        RemovePhoneProp()
        
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Alle Animationen gestoppt")
        end
    end
    
    if Config.Debug then
        print("^3[DEBUG][Animation] ^7Anruf-Animation gestoppt")
    end
end

-- YACA LAUTSPRECHER-FUNKTIONEN

function StartSpeakerMode()
    if isSpeakerMode then 
        if Config.Debug then
            print("^3[DEBUG][Speaker] ^7Bereits im Lautsprecher-Modus")
        end
        return 
    end
    
    isSpeakerMode = true
    
    if Config.Debug then
        print("^2[DEBUG][Speaker] ^7Starte Lautsprecher-Modus (Telefon wegstecken)...")
    end
    
    -- Aktuelles Prop entfernen (Telefon wird weggesteckt)
    RemovePhoneProp()
    
    -- KORRIGIERT: Alle Animationen stoppen für freie Bewegung
    StopPhoneAnimation()
    
    if Config.Debug then
        print("^2[DEBUG][Speaker] ^7Alle Animationen gestoppt für freie Bewegung")
    end
    
    -- Server über Telefon wegstecken informieren
    TriggerServerEvent('phone:putPhoneAway', isInCall)
    
    -- UI über Animation-Änderung informieren
    SendNUIMessage({
        action = "phoneAnimationChanged",
        animationType = "speaker",
        speakerMode = true
    })
    
    if Config.Debug then
        print("^2[DEBUG][Speaker] ^7Lautsprecher-Modus aktiviert")
    end
end

function StopSpeakerMode()
    if not isSpeakerMode then 
        if Config.Debug then
            print("^3[DEBUG][Speaker] ^7Nicht im Lautsprecher-Modus")
        end
        return 
    end
    
    isSpeakerMode = false
    
    if Config.Debug then
        print("^3[DEBUG][Speaker] ^7Stoppe Lautsprecher-Modus (Telefon rausholen)...")
    end
    
    -- Server über Telefon rausholen informieren
    TriggerServerEvent('phone:takePhoneOut', isInCall)
    
    -- Zurück zur entsprechenden Animation
    local usedAnimation = nil

    if isInCall then
        usedAnimation = PlayPhoneAnimationWithFallback(GetCallingAnimationType(), "calling")

        if Config.Debug then
            print("^2[DEBUG][Speaker] ^7Zurück zur Anruf-Animation (" .. tostring(usedAnimation) .. ")")
        end
    elseif isPhoneOpen then
        -- Zurück zur normalen Halte-Animation
        usedAnimation = PlayPhoneAnimationWithFallback(GetHoldingAnimationType(), "holding")

        if Config.Debug then
            print("^2[DEBUG][Speaker] ^7Zurück zur Halte-Animation (" .. tostring(usedAnimation) .. ")")
        end
    else
        -- Telefon komplett ausblenden
        StopPhoneAnimation()
        RemovePhoneProp()
        
        if Config.Debug then
            print("^3[DEBUG][Speaker] ^7Alle Animationen gestoppt")
        end
    end

    -- UI über Animation-Änderung informieren
    SendNUIMessage({
        action = "phoneAnimationChanged",
        animationType = MapAnimationForUI(usedAnimation),
        speakerMode = false
    })
    
    if Config.Debug then
        print("^3[DEBUG][Speaker] ^7Lautsprecher-Modus deaktiviert")
    end
end

-- STATUS-FUNKTIONEN
function IsPlayingPhoneAnimation()
    return currentPhoneAnimation ~= nil
end

function IsPhoneOpen()
    return isPhoneOpen
end

function IsInCall()
    return isInCall
end

function IsSpeakerMode()
    return isSpeakerMode
end

-- EVENTS FÜR DAS HAUPTSKRIPT
RegisterNetEvent('phone:startHoldingAnimation')
AddEventHandler('phone:startHoldingAnimation', function()
    StartPhoneHoldingAnimation()
end)

RegisterNetEvent('phone:stopHoldingAnimation')
AddEventHandler('phone:stopHoldingAnimation', function()
    StopPhoneHoldingAnimation()
end)

RegisterNetEvent('phone:startCallAnimation')
AddEventHandler('phone:startCallAnimation', function()
    StartCallAnimation()
end)

RegisterNetEvent('phone:stopCallAnimation')
AddEventHandler('phone:stopCallAnimation', function()
    StopCallAnimation()
end)

-- NEUE EVENTS FÜR LAUTSPRECHER-SYSTEM
RegisterNetEvent('phone:enableSpeaker')
AddEventHandler('phone:enableSpeaker', function()
    if isInCall then
        StartSpeakerMode()
    end
end)

RegisterNetEvent('phone:disableSpeaker')
AddEventHandler('phone:disableSpeaker', function()
    if isSpeakerMode then
        StopSpeakerMode()
    end
end)

RegisterNetEvent('phone:speakerStatusChanged')
AddEventHandler('phone:speakerStatusChanged', function(enabled)
    if enabled and isInCall and not isSpeakerMode then
        StartSpeakerMode()
    elseif not enabled and isSpeakerMode then
        StopSpeakerMode()
    end
end)

-- NUI CALLBACKS
RegisterNUICallback('startPhoneAnimation', function(data, cb)
    local animationType = data.type or "holding"
    
    if animationType == "holding" then
        StartPhoneHoldingAnimation()
    elseif animationType == "calling" then
        StartCallAnimation()
    elseif animationType == "speaker" then
        StartSpeakerMode()
    end
    
    cb({success = true})
end)

RegisterNUICallback('stopPhoneAnimation', function(data, cb)
    local animationType = data.type or "all"
    
    if animationType == "holding" then
        StopPhoneHoldingAnimation()
    elseif animationType == "calling" then
        StopCallAnimation()
    elseif animationType == "speaker" then
        StopSpeakerMode()
    elseif animationType == "all" then
        -- KORRIGIERT: Nur stoppen wenn nicht im Anruf
        if not isInCall then
            StopPhoneHoldingAnimation()
        else
            StartSpeakerMode() -- Im Anruf automatisch Lautsprecher
        end
    end
    
    cb({success = true})
end)

RegisterNUICallback('toggleSpeaker', function(data, cb)
    if isInCall then
        if isSpeakerMode then
            StopSpeakerMode()
        else
            StartSpeakerMode()
        end
    end
    
    cb({
        success = true,
        speakerMode = isSpeakerMode
    })
end)

-- AUFRÄUMEN BEI RESSOURCE-STOPP
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        isSpeakerMode = false
        isInCall = false
        isPhoneOpen = false
        StopPhoneAnimation()
        RemovePhoneProp()
    end
end)

-- EXPORT-FUNKTIONEN FÜR ANDERE RESSOURCEN
exports('StartPhoneHoldingAnimation', StartPhoneHoldingAnimation)
exports('StopPhoneHoldingAnimation', StopPhoneHoldingAnimation)
exports('StartCallAnimation', StartCallAnimation)
exports('StopCallAnimation', StopCallAnimation)
exports('StartSpeakerMode', StartSpeakerMode)
exports('StopSpeakerMode', StopSpeakerMode)
exports('IsPlayingPhoneAnimation', IsPlayingPhoneAnimation)
exports('IsPhoneOpen', IsPhoneOpen)
exports('IsInCall', IsInCall)
exports('IsSpeakerMode', IsSpeakerMode)

-- DEBUG-COMMANDS FÜR ENTWICKLUNG
RegisterCommand('debuganimations', function()
    if Config.Debug then
        print("^3[DEBUG] ^7=== ANIMATION STATUS ===")
        print("^7isPhoneOpen: " .. tostring(isPhoneOpen))
        print("^7isInCall: " .. tostring(isInCall))
        print("^7isSpeakerMode: " .. tostring(isSpeakerMode))
        print("^7currentPhoneAnimation: " .. tostring(currentPhoneAnimation))
        print("^7phoneProps exists: " .. tostring(phoneProps ~= nil))
        
        if phoneProps then
            print("^7phoneProps entity: " .. tostring(phoneProps))
            print("^7phoneProps exists: " .. tostring(DoesEntityExist(phoneProps)))
        end
        
        print("^3[DEBUG] ^7========================")
    end
end, false)

RegisterCommand('forcespeaker', function(source, args)
    if Config.Debug then
        if args[1] == "on" then
            StartSpeakerMode()
            print("^2[DEBUG] ^7Lautsprecher-Modus FORCE aktiviert")
        elseif args[1] == "off" then
            StopSpeakerMode()
            print("^3[DEBUG] ^7Lautsprecher-Modus FORCE deaktiviert")
        else
            print("^1[DEBUG] ^7Verwendung: /forcespeaker [on|off]")
        end
    end
end, false)

RegisterCommand('phonestate', function()
    if Config.Debug then
        print("^3[DEBUG] ^7=== PHONE STATE ===")
        print("^7isPhoneOpen: " .. tostring(isPhoneOpen))
        print("^7isInCall: " .. tostring(isInCall) .. "   ")
        print("^7isSpeakerMode: " .. tostring(isSpeakerMode))
        print("^7currentAnimation: " .. tostring(currentPhoneAnimation))
        print("^7phoneProps exists: " .. tostring(phoneProps ~= nil))
        
        -- Status-Zusammenfassung
        print("^3[DEBUG] ^7--- STATUS ZUSAMMENFASSUNG ---")
        if isInCall and isSpeakerMode then
            print("^2[STATUS] ^7Im Anruf - Lautsprecher AN - Kann frei laufen")
        elseif isInCall and not isSpeakerMode then
            print("^2[STATUS] ^7Im Anruf - Telefon am Ohr - Animation aktiv")
        elseif isPhoneOpen and not isInCall then
            print("^2[STATUS] ^7Telefon offen - Halte-Animation")
        else
            print("^2[STATUS] ^7Telefon geschlossen - Keine Animation")
        end
        print("^3[DEBUG] ^7==================")
    end
end, false)