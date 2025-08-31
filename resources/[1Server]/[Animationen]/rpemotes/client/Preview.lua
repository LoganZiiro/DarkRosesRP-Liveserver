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

-- Cleanup-Funktion für alle Preview-Elemente
function DeletePreview()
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

-- NPC für Shared Emotes erstellen
function CreatePreviewNPC()
    if previewNPC and DoesEntityExist(previewNPC) then
        DeleteEntity(previewNPC)
    end
    
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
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
        local npcDistance = Config.PreviewNPCDistance or 1.5
        local npcCoords = GetOffsetFromEntityInWorldCoords(playerPed, -npcDistance, 0.5, 0.0)
        local npcHeading = GetEntityHeading(playerPed) + 180.0
        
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
            DebugPrint("Preview NPC erstellt")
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
    
    -- Vorschau-Position (leicht versetzt vom Spieler)
    local previewDistance = Config.PreviewDistance or 2.0
    local previewCoords = GetOffsetFromEntityInWorldCoords(playerPed, previewDistance, 0.0, 0.0)
    
    previewPed = CreatePed(4, playerModel, previewCoords.x, previewCoords.y, previewCoords.z, playerHeading, false, true)
    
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
        
        -- Für shared Emotes: NPC erstellen
        if isShared then
            CreatePreviewNPC()
        end
        
        -- Animation laden und abspielen
        local dict = emoteData[1]
        local anim = emoteData[2]
        
        if dict and anim then
            RequestAnimDict(dict)
            local attempts = 0
            while not HasAnimDictLoaded(dict) and attempts < 100 do
                Wait(10)
                attempts = attempts + 1
            end
            
            if HasAnimDictLoaded(dict) then
                -- Animation-Optionen
                local animOptions = emoteData.AnimationOptions or {}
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
                
                -- Für shared Emotes: Animation auch auf NPC anwenden
                if isShared and previewNPC and DoesEntityExist(previewNPC) then
                    local npcDict = dict
                    local npcAnim = anim
                    
                    -- Falls es eine separate NPC-Animation gibt
                    if #emoteData >= 4 and emoteData[4] and emoteData[4] ~= "" then
                        -- Hier könnte separate NPC-Animation-Logik implementiert werden
                        -- Für jetzt verwenden wir die gleiche Animation
                    end
                    
                    TaskPlayAnim(previewNPC, npcDict, npcAnim, 8.0, -8.0, -1, flags, 0, false, false, false)
                    
                    -- NPC Props falls nötig
                    if animOptions.Prop then
                        CreatePreviewProp(animOptions.Prop, animOptions.PropBone or 60309,
                            animOptions.PropPlacement, previewNPC)
                    end
                    
                    if animOptions.SecondProp then
                        CreatePreviewProp(animOptions.SecondProp, animOptions.SecondPropBone or 60309,
                            animOptions.SecondPropPlacement, previewNPC)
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

-- Event-Handler für Menu-Hover (mit Verzögerung)
function OnMenuItemHover(emoteName, emoteType)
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

-- Event-Handler für Menu-Close
function OnMenuClose()
    DebugPrint("OnMenuClose called")
    if previewThread then
        previewThread = nil
    end
    DeletePreview()
end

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

-- Key-Mapping für Toggle (optional)
if Config.EnablePreviewToggleKey ~= false then
    RegisterKeyMapping('togglepreview', 'Toggle Emote Vorschau', 'keyboard', 'F11')
end

-- Debug-Funktionen
function DebugPrint(text)
    if Config.DebugEmotePreview then
        print("[RPEmotes Preview] " .. text)
    end
end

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