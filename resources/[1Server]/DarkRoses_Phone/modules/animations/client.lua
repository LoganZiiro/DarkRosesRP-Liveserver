-- modules/animation/client.lua - SYNTAX-KORRIGIERTE VERSION

local ESX = nil
local currentPhoneAnimation = nil
local phoneProps = nil
local isPhoneOpen = false
local isInCall = false

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

-- Animation-Konfiguration
local PhoneAnimations = {
    -- Animation für das Halten des Telefons beim Benutzen (GEÄNDERT ZU SCENARIO)
    holding = {
        type = "scenario", -- Neu: Typ für Scenario-Animation
        scenario = "WORLD_HUMAN_STAND_MOBILE",
        dict = nil, -- Nicht benötigt für Scenarios
        anim = nil, -- Nicht benötigt für Scenarios
        flag = nil, -- Nicht benötigt für Scenarios
        blendIn = nil,
        blendOut = nil,
        duration = -1,
        playbackRate = nil,
        lockX = false,
        lockY = false,
        lockZ = false
    },
    
    -- Animation für Telefonieren (Handy am Ohr) - BLEIBT GLEICH
    calling = {
        type = "anim", -- Typ für normale Animation
        dict = "cellphone@",
        anim = "cellphone_call_listen_base",
        flag = 49, -- ANIM_FLAG_ENABLE_PLAYER_CONTROL
        blendIn = 2.0,
        blendOut = 2.0,
        duration = -1,
        playbackRate = 0,
        lockX = false,
        lockY = false,
        lockZ = false
    }
}

-- Telefon-Prop-Konfiguration
local PhonePropsConfig = {
    -- Prop für das normale Handy-Halten
    holding = {
        model = "prop_phone_ing",
        bone = 28422, -- rechte Hand
        offset = {x = 0.0, y = 0.0, z = 0.0},
        rotation = {x = 0.0, y = 0.0, z = 0.0}
    },
    
    -- Prop für das Telefonieren
    calling = {
        model = "prop_phone_ing",
        bone = 28422, -- rechte Hand
        offset = {x = 0.0, y = 0.0, z = 0.0},
        rotation = {x = 0.0, y = 0.0, z = 0.0}
    }
}

-- Animation Dictionary laden
function LoadAnimationDict(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do
            Citizen.Wait(1)
        end
    end
end

-- Prop-Model laden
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

-- Telefon-Prop erstellen und anhängen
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
    
    -- Prop an der Hand erstellen
    local coords = GetEntityCoords(playerPed)
    phoneProps = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, false)
    
    -- Prop an die Hand anhängen
    AttachEntityToEntity(
        phoneProps, 
        playerPed, 
        GetPedBoneIndex(playerPed, config.bone),
        config.offset.x, config.offset.y, config.offset.z,
        config.rotation.x, config.rotation.y, config.rotation.z,
        true, true, false, true, 1, true
    )
    
    -- Model nicht mehr benötigt
    SetModelAsNoLongerNeeded(modelHash)
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Telefon-Prop erstellt: " .. config.model)
    end
end

-- Telefon-Prop entfernen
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

-- Animation spielen - ERWEITERT FÜR SCENARIOS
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
    
    -- Aktuelle Animation/Scenario stoppen, falls vorhanden
    if currentPhoneAnimation then
        StopCurrentAnimation(playerPed)
    end
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Starte " .. anim.type .. ": " .. (anim.scenario or (anim.dict .. " -> " .. anim.anim)))
    end
    
    -- Unterscheidung zwischen Scenario und normaler Animation
    if anim.type == "scenario" then
        -- Scenario-Animation starten
        TaskStartScenarioInPlace(playerPed, anim.scenario, 0, true)
        
        -- Prüfen ob Scenario läuft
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
        -- Normale Animation starten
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
        
        -- Prüfen ob Animation läuft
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

-- Hilfsfunktion zum Stoppen der aktuellen Animation
function StopCurrentAnimation(playerPed)
    local currentAnim = PhoneAnimations[currentPhoneAnimation]
    
    if currentAnim then
        if currentAnim.type == "scenario" then
            -- Scenario stoppen
            ClearPedTasks(playerPed)
            if Config.Debug then
                print("^3[DEBUG][Animation] ^7Scenario gestoppt: " .. currentAnim.scenario)
            end
        elseif currentAnim.type == "anim" then
            -- Normale Animation stoppen
            ClearPedSecondaryTask(playerPed)
            if Config.Debug then
                print("^3[DEBUG][Animation] ^7Animation gestoppt: " .. currentAnim.dict .. " -> " .. currentAnim.anim)
            end
        end
    else
        -- Fallback: Alles stoppen
        ClearPedTasks(playerPed)
    end
end

-- Animation stoppen - ERWEITERT FÜR SCENARIOS
function StopPhoneAnimation()
    if currentPhoneAnimation then
        local playerPed = PlayerPedId()
        
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Stoppe Animation: " .. currentPhoneAnimation)
        end
        
        -- Verwende die neue Hilfsfunktion
        StopCurrentAnimation(playerPed)
        
        currentPhoneAnimation = nil
        
        if Config.Debug then
            print("^3[DEBUG][Animation] ^7Animation gestoppt")
        end
    end
end

-- Telefon öffnen (Animation + Prop) - KEIN PROP BEI SCENARIO
function StartPhoneHoldingAnimation()
    if isPhoneOpen then return end
    
    isPhoneOpen = true
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Starte Telefon-Halte-Animation (WORLD_HUMAN_STAND_MOBILE)...")
    end
    
    -- WICHTIG: Kein Prop bei Scenario-Animation erstellen
    -- Das Scenario enthält bereits ein virtuelles Handy
    -- CreatePhoneProp("holding") -- AUSKOMMENTIERT
    
    -- Animation starten
    PlayPhoneAnimation("holding")
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Telefon-Halte-Scenario gestartet (ohne separates Prop)")
    end
end

-- Telefon schließen
function StopPhoneHoldingAnimation()
    if not isPhoneOpen then return end
    
    isPhoneOpen = false
    isInCall = false
    
    -- Animation stoppen
    StopPhoneAnimation()
    
    -- Prop entfernen
    RemovePhoneProp()
    
    if Config.Debug then
        print("^3[DEBUG][Animation] ^7Telefon-Halte-Animation gestoppt")
    end
end

-- Anruf-Animation starten - MIT PROP FÜR CALLING
function StartCallAnimation()
    if isInCall then return end
    
    isInCall = true
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Starte Anruf-Animation (mit Prop)...")
    end
    
    -- Prop für Anruf erstellen (da normale Animation verwendet wird)
    CreatePhoneProp("calling")
    
    -- Anruf-Animation starten
    PlayPhoneAnimation("calling")
    
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Anruf-Animation gestartet")
    end
end

-- Anruf-Animation stoppen - KORRIGIERT FÜR MIXED ANIMATIONS
function StopCallAnimation()
    if not isInCall then return end
    
    isInCall = false
    
    if Config.Debug then
        print("^3[DEBUG][Animation] ^7Stoppe Anruf-Animation...")
    end
    
    -- Zurück zur normalen Halte-Animation, falls Telefon noch offen
    if isPhoneOpen then
        -- Prop entfernen, da Scenario kein Prop benötigt
        RemovePhoneProp()
        
        -- Zurück zum Scenario
        PlayPhoneAnimation("holding")
        
        if Config.Debug then
            print("^2[DEBUG][Animation] ^7Zurück zur Halte-Scenario (ohne Prop)")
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

-- Prüfen, ob eine Animation läuft
function IsPlayingPhoneAnimation()
    return currentPhoneAnimation ~= nil
end

-- Status-Funktionen
function IsPhoneOpen()
    return isPhoneOpen
end

function IsInCall()
    return isInCall
end

-- Events für das Hauptskript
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

-- NUI Callbacks für direkte Animation-Steuerung
RegisterNUICallback('startPhoneAnimation', function(data, cb)
    local animationType = data.type or "holding"
    
    if animationType == "holding" then
        StartPhoneHoldingAnimation()
    elseif animationType == "calling" then
        StartCallAnimation()
    end
    
    cb({success = true})
end)

RegisterNUICallback('stopPhoneAnimation', function(data, cb)
    local animationType = data.type or "all"
    
    if animationType == "holding" then
        StopPhoneHoldingAnimation()
    elseif animationType == "calling" then
        StopCallAnimation()
    elseif animationType == "all" then
        StopPhoneHoldingAnimation()
    end
    
    cb({success = true})
end)

-- Aufräumen beim Ressource-Stopp
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        StopPhoneHoldingAnimation()
    end
end)

-- Aufräumen beim Spieler-Disconnect
AddEventHandler('playerDropped', function()
    StopPhoneHoldingAnimation()
end)

-- Automatisches Aufräumen bei besonderen Situationen
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000) -- Jede Sekunde prüfen
        
        local playerPed = PlayerPedId()
        
        -- Prüfen, ob der Spieler tot ist
        if IsEntityDead(playerPed) and (isPhoneOpen or isInCall) then
            if Config.Debug then
                print("^1[DEBUG][Animation] ^7Spieler ist tot - Animationen werden gestoppt")
            end
            StopPhoneHoldingAnimation()
        end
        
        -- Prüfen, ob der Spieler in einem Fahrzeug ist
        if IsPedInAnyVehicle(playerPed, false) and isPhoneOpen then
            -- Optional: Animation im Fahrzeug anpassen oder beibehalten
            -- Hier können Sie entscheiden, ob das Telefon im Auto anders gehalten werden soll
        end
        
        -- Prüfen, ob der Spieler schwimmt
        if IsPedSwimming(playerPed) and (isPhoneOpen or isInCall) then
            if Config.Debug then
                print("^1[DEBUG][Animation] ^7Spieler schwimmt - Animationen werden gestoppt")
            end
            StopPhoneHoldingAnimation()
        end
    end
end)

-- Export-Funktionen für andere Ressourcen
exports('StartPhoneHoldingAnimation', StartPhoneHoldingAnimation)
exports('StopPhoneHoldingAnimation', StopPhoneHoldingAnimation)
exports('StartCallAnimation', StartCallAnimation)
exports('StopCallAnimation', StopCallAnimation)
exports('IsPlayingPhoneAnimation', IsPlayingPhoneAnimation)
exports('IsPhoneOpen', IsPhoneOpen)
exports('IsInCall', IsInCall)