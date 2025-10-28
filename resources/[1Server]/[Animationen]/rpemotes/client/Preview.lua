-- Preview System für RPEmotes
-- Erstellt einen transparenten Ped, der die Animation vorschaut

local previewPed = nil
local previewNPC = nil
local previewProps = {}
local isPreviewActive = false
local lastHoveredItem = nil
local previewThread = nil

-- Globale Variablen für Menü-Status
local isMenuOpen = false
local currentMenuItem = nil

-- Debug-Funktion (früh definiert)
function DebugPrint(text)
    if Config.DebugEmotePreview and text then
        print("[RPEmotes Preview] " .. tostring(text))
    end
end

-- Script-Start bestätigen - SOFORT beim Laden
print("^2========================================^7")
print("^2[RPEmotes Preview] Script wird JETZT geladen!^7")
print("^2========================================^7")
Citizen.Wait(100)
print("^3[RPEmotes Preview] Config.EnableEmotePreview = " .. tostring(Config.EnableEmotePreview) .. "^7")

-- WICHTIG: Diese Funktionen müssen im GLOBALEN Kontext sein!
-- Wir speichern sie im _G Table, damit sie zwischen Scripts verfügbar sind

-- Cleanup-Funktion für alle Preview-Elemente (sofort definiert)
_G.DeletePreview = function()
    if previewPed and DoesEntityExist(previewPed) then
        DeleteEntity(previewPed)
        previewPed = nil
    end
    
    if previewNPC and DoesEntityExist(previewNPC) then
        DeleteEntity(previewNPC)
        previewNPC = nil
    end
    
    for _, prop in pairs(previewProps) do
        if DoesEntityExist(prop) then
            DeleteEntity(prop)
        end
    end
    previewProps = {}
    
    isPreviewActive = false
    lastHoveredItem = nil
    DebugPrint("Vorschau gelöscht")
end

-- NPC für Shared Emotes mit SyncOffset erstellen
function CreatePreviewNPCWithOffset(syncOffsetFront, syncOffsetSide, syncOffsetZ)
    if previewNPC and DoesEntityExist(previewNPC) then
        DeleteEntity(previewNPC)
    end
    
    if not previewPed or not DoesEntityExist(previewPed) then
        DebugPrint("Kein Preview-Ped vorhanden für NPC-Erstellung")
        return
    end
    
    -- NPC-Model auswählen
    local npcModels = Config.PreviewNPCModels or {
        "a_m_y_business_01", "a_f_y_business_01"
    }
    local npcModel = GetHashKey(npcModels[math.random(#npcModels)])
    
    RequestModel(npcModel)
    local attempts = 0
    while not HasModelLoaded(npcModel) and attempts < 100 do
        Wait(10)
        attempts = attempts + 1
    end
    
    if HasModelLoaded(npcModel) then
        -- NPC Position RELATIV ZUM PREVIEW-PED mit SyncOffsets
        local npcCoords = GetOffsetFromEntityInWorldCoords(
            previewPed,
            syncOffsetSide,
            syncOffsetFront,
            0.0
        )
        
        -- Z-Koordinate korrigieren: Immer auf dem Boden, dann SyncOffsetZ addieren
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        npcCoords = vector3(npcCoords.x, npcCoords.y, playerCoords.z - 1.0 + syncOffsetZ)
        
        -- NPC soll die gleiche Richtung wie der Preview-Ped haben (zum Spieler)
        local npcHeading = GetEntityHeading(previewPed)
        
        previewNPC = CreatePed(4, npcModel, npcCoords.x, npcCoords.y, npcCoords.z, npcHeading, false, true)
        
        if DoesEntityExist(previewNPC) then
            local transparency = Config.PreviewTransparency or 150
            SetEntityAlpha(previewNPC, transparency, false)
            SetPedCanBeTargetted(previewNPC, false)
            SetEntityInvincible(previewNPC, true)
            FreezeEntityPosition(previewNPC, true)
            SetEntityCollision(previewNPC, false, false)
            NetworkSetEntityInvisibleToNetwork(previewNPC, true)
            SetEntityVisible(previewNPC, true, false)
            DebugPrint("Preview NPC erstellt mit Offsets: Side=" .. syncOffsetSide .. " Front=" .. syncOffsetFront .. " Z=" .. syncOffsetZ)
        end
    end
    
    SetModelAsNoLongerNeeded(npcModel)
end

-- Props für Animationen erstellen
function CreatePreviewProp(propName, boneIndex, propPlacement, targetPed)
    local prop = CreateObject(GetHashKey(propName), 0, 0, 0, true, true, true)
    
    if DoesEntityExist(prop) then
        SetEntityCollision(prop, false, false)
        AttachEntityToEntity(prop, targetPed, GetPedBoneIndex(targetPed, boneIndex), 
            propPlacement[1], propPlacement[2], propPlacement[3],
            propPlacement[4], propPlacement[5], propPlacement[6], 
            true, true, false, true, 1, true)
        
        table.insert(previewProps, prop)
        DebugPrint("Preview Prop erstellt: " .. propName)
    end
    
    SetModelAsNoLongerNeeded(propName)
    return prop
end

-- Hauptfunktion für die Emote-Vorschau
function ShowEmotePreview(emoteName, emoteType)
    if not Config.EnableEmotePreview then 
        DebugPrint("Preview disabled in config")
        return 
    end
    
    if not emoteName or emoteName == "" then
        DebugPrint("Invalid emote name")
        return
    end
    
    if lastHoveredItem == emoteName then 
        DebugPrint("Same emote already previewed: " .. emoteName)
        return 
    end
    
    lastHoveredItem = emoteName
    
    -- Alte Vorschau löschen
    DeletePreview()
    
    local playerPed = PlayerPedId()
    local emoteData = nil
    local isShared = false
    
    -- Emote-Daten basierend auf Typ abrufen
    if emoteType == "emotes" and RP.Emotes[emoteName] then
        emoteData = RP.Emotes[emoteName]
    elseif emoteType == "dances" and RP.Dances[emoteName] then
        emoteData = RP.Dances[emoteName]
    elseif emoteType == "props" and RP.PropEmotes[emoteName] then
        emoteData = RP.PropEmotes[emoteName]
    elseif emoteType == "animals" and RP.AnimalEmotes[emoteName] then
        emoteData = RP.AnimalEmotes[emoteName]
    elseif emoteType == "shared" and RP.Shared[emoteName] then
        emoteData = RP.Shared[emoteName]
        isShared = true
    end
    
    if not emoteData then 
        DebugPrint("Emote nicht gefunden: " .. emoteName .. " (" .. emoteType .. ")")
        return 
    end
    
    DebugPrint("Creating preview for: " .. emoteName .. " (" .. emoteType .. ")")
    
    -- Vorschau-Ped erstellen (transparente Kopie des Spielers)
    local playerModel = GetEntityModel(playerPed)
    local playerCoords = GetEntityCoords(playerPed)
    local playerHeading = GetEntityHeading(playerPed)
    
    -- Vorschau-Position (vor dem Spieler)
    local previewDistance = Config.PreviewDistance or 2.0
    local previewCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, previewDistance, 0.0)
    
    -- Preview-Ped soll zum Spieler schauen (180 Grad gedreht)
    local previewHeading = playerHeading + 180.0
    if previewHeading >= 360.0 then
        previewHeading = previewHeading - 360.0
    end
    
    -- Z-Koordinate um 1 Meter senken
    previewPed = CreatePed(4, playerModel, previewCoords.x, previewCoords.y, previewCoords.z - 1.0, previewHeading, false, true)
    
    if DoesEntityExist(previewPed) then
        -- Vorschau-Ped Einstellungen
        local transparency = Config.PreviewTransparency or 150
        SetEntityAlpha(previewPed, transparency, false)
        SetPedCanBeTargetted(previewPed, false)
        SetEntityInvincible(previewPed, true)
        FreezeEntityPosition(previewPed, true)
        SetEntityCollision(previewPed, false, false)
        NetworkSetEntityInvisibleToNetwork(previewPed, true)
        SetEntityVisible(previewPed, true, false)
        
        -- Spieler-Outfit kopieren
        ClonePedToTarget(playerPed, previewPed)
        
        -- Animation laden und abspielen
        local dict = emoteData[1]
        local anim = emoteData[2]
        local animOptions = emoteData.AnimationOptions or {}
        
        -- Für Shared Emotes: Partner-Animation finden
        local partnerEmoteName = nil
        local partnerEmoteData = nil
        if isShared and #emoteData >= 4 and emoteData[4] and emoteData[4] ~= "" then
            partnerEmoteName = emoteData[4]
            partnerEmoteData = RP.Shared[partnerEmoteName]
            DebugPrint("Partner Emote gefunden: " .. partnerEmoteName)
        end
        
        if dict and anim then
            RequestAnimDict(dict)
            local attempts = 0
            while not HasAnimDictLoaded(dict) and attempts < 100 do
                Wait(10)
                attempts = attempts + 1
            end
            
            if HasAnimDictLoaded(dict) then
                -- Animation-Flags
                local flags = 1 -- ANIM_FLAG_REPEAT
                if animOptions.EmoteLoop then flags = flags + 1 end
                if animOptions.EmoteMoving then flags = flags + 2 end
                
                -- Animation auf Vorschau-Ped anwenden
                TaskPlayAnim(previewPed, dict, anim, 8.0, -8.0, -1, flags, 0, false, false, false)
                
                -- Props hinzufügen falls vorhanden
                if animOptions.Prop then
                    CreatePreviewProp(animOptions.Prop, animOptions.PropBone or 60309, 
                        animOptions.PropPlacement, previewPed)
                end
                
                if animOptions.SecondProp then
                    CreatePreviewProp(animOptions.SecondProp, animOptions.SecondPropBone or 60309,
                        animOptions.SecondPropPlacement, previewPed)
                end
                
                -- Für shared Emotes: NPC mit Partner-Animation erstellen
                if isShared and partnerEmoteData then
                    -- NPC Position basierend auf SyncOffset berechnen
                    local syncOffsetFront = animOptions.SyncOffsetFront or 1.0
                    local syncOffsetSide = animOptions.SyncOffsetSide or 0.0
                    local syncOffsetZ = animOptions.SyncOffsetHeight or 0.0
                    
                    -- NPC mit korrekten Offsets erstellen
                    CreatePreviewNPCWithOffset(syncOffsetFront, syncOffsetSide, syncOffsetZ)
                    
                    -- Warte kurz, damit NPC richtig positioniert ist
                    Wait(100)
                    
                    if previewNPC and DoesEntityExist(previewNPC) then
                        -- Partner-Animation laden
                        local npcDict = partnerEmoteData[1]
                        local npcAnim = partnerEmoteData[2]
                        local npcAnimOptions = partnerEmoteData.AnimationOptions or {}
                        
                        DebugPrint("Lade Partner Animation: " .. npcDict .. " - " .. npcAnim)
                        
                        RequestAnimDict(npcDict)
                        local npcAttempts = 0
                        while not HasAnimDictLoaded(npcDict) and npcAttempts < 100 do
                            Wait(10)
                            npcAttempts = npcAttempts + 1
                        end
                        
                        if HasAnimDictLoaded(npcDict) then
                            -- NPC Animation Flags
                            local npcFlags = 1
                            if npcAnimOptions.EmoteLoop then npcFlags = npcFlags + 1 end
                            if npcAnimOptions.EmoteMoving then npcFlags = npcFlags + 2 end
                            
                            DebugPrint("Flags für NPC: " .. npcFlags)
                            
                            -- Partner-Animation abspielen
                            TaskPlayAnim(previewNPC, npcDict, npcAnim, 8.0, -8.0, -1, npcFlags, 0, false, false, false)
                            DebugPrint("Partner Animation gestartet: " .. npcDict .. " - " .. npcAnim)
                            
                            -- NPC Props falls vorhanden
                            if npcAnimOptions.Prop then
                                CreatePreviewProp(npcAnimOptions.Prop, npcAnimOptions.PropBone or 60309,
                                    npcAnimOptions.PropPlacement, previewNPC)
                            end
                            
                            if npcAnimOptions.SecondProp then
                                CreatePreviewProp(npcAnimOptions.SecondProp, npcAnimOptions.SecondPropBone or 60309,
                                    npcAnimOptions.SecondPropPlacement, previewNPC)
                            end
                        else
                            DebugPrint("FEHLER: Konnte NPC Animation Dict nicht laden: " .. npcDict)
                        end
                    end
                end
                
                isPreviewActive = true
                DebugPrint("Vorschau erstellt für: " .. emoteName)
            else
                DebugPrint("Animation Dict konnte nicht geladen werden: " .. dict)
            end
        else
            DebugPrint("Ungültige Animation-Daten für: " .. emoteName)
        end
    else
        DebugPrint("Konnte Vorschau-Ped nicht erstellen")
    end
end

-- Event-Handler für Menu-Hover (mit Verzögerung) - Global definiert
_G.OnMenuItemHover = function(emoteName, emoteType)
    if not Config.EnableEmotePreview then return end
    if not emoteName or emoteName == "" then return end
    
    DebugPrint("OnMenuItemHover called: " .. emoteName .. " (" .. (emoteType or "unknown") .. ")")
    
    -- Thread für verzögerte Vorschau erstellen
    if previewThread then
        previewThread = nil
    end
    
    previewThread = CreateThread(function()
        local delay = Config.PreviewHoverDelay or 500
        Wait(delay)
        
        -- Prüfen ob Menü noch offen und Item noch gehovered
        if _menuPool and _menuPool:IsAnyMenuOpen() and previewThread then
            ShowEmotePreview(emoteName, emoteType)
        end
        previewThread = nil
    end)
end

-- Event-Handler für Menu-Close - Global definiert
_G.OnMenuClose = function()
    DebugPrint("OnMenuClose called")
    if previewThread then
        previewThread = nil
    end
    _G.DeletePreview()
end

-- Bestätigung dass Funktionen definiert sind
print("^2[RPEmotes Preview] Funktionen definiert: OnMenuItemHover=" .. tostring(_G.OnMenuItemHover ~= nil) .. ", DeletePreview=" .. tostring(_G.DeletePreview ~= nil) .. ", OnMenuClose=" .. tostring(_G.OnMenuClose ~= nil) .. "^7")

-- Thread für automatische Cleanup
CreateThread(function()
    while true do
        Wait(1000)
        
        local playerPed = PlayerPedId()
        
        -- Wenn Menü geschlossen wurde, Vorschau löschen
        if isPreviewActive and (_menuPool == nil or not _menuPool:IsAnyMenuOpen()) then
            DeletePreview()
        end
        
        -- Wenn Spieler zu weit von der Vorschau entfernt ist
        if isPreviewActive and previewPed and DoesEntityExist(previewPed) then
            local playerCoords = GetEntityCoords(playerPed)
            local previewCoords = GetEntityCoords(previewPed)
            local distance = #(playerCoords - previewCoords)
            local maxDistance = Config.PreviewAutoCleanup or 10.0
            
            if distance > maxDistance then
                DeletePreview()
            end
        end
        
        -- Cleanup wenn Spieler in einem Fahrzeug ist
        if isPreviewActive and IsPedInAnyVehicle(playerPed, false) then
            DeletePreview()
        end
    end
end)

-- Commands für Debugging und Toggle
RegisterCommand('togglepreview', function()
    Config.EnableEmotePreview = not Config.EnableEmotePreview
    if Config.EnableEmotePreview then
        SimpleNotify("~g~Emote-Vorschau aktiviert")
    else
        SimpleNotify("~r~Emote-Vorschau deaktiviert")
        DeletePreview()
    end
end, false)

RegisterCommand('clearpreview', function()
    DeletePreview()
    SimpleNotify("~y~Vorschau gelöscht")
end, false)

RegisterCommand('testpreview', function(source, args)
    if args[1] then
        ShowEmotePreview(args[1], "emotes")
    else
        DebugPrint("Usage: /testpreview <emotename>")
    end
end, false)

-- Key-Mapping für Toggle entfernt - wird jetzt über das Menü gesteuert

-- Cleanup beim Resource-Stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        DeletePreview()
    end
end)

-- Export-Funktionen für andere Scripts
exports('ShowEmotePreview', ShowEmotePreview)
exports('DeletePreview', DeletePreview)
exports('OnMenuItemHover', OnMenuItemHover)
exports('OnMenuClose', OnMenuClose)