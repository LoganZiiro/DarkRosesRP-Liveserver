-- ========================================
-- DUAL WIELD SYSTEM - OHNE NPCs
-- Basiert auf: https://github.com/rainmad0/dual_wield
-- Komplett überarbeitet für Anti-NPC Script Kompatibilität
-- ========================================

local dual = false
local leftWeapon = nil  -- Nur linke Hand - rechts ist die normale GTA Waffe
local currentWeaponHash = nil
local playerPed = nil

-- ESX initialisieren
ESX = exports["es_extended"]:getSharedObject()

-- Export für andere Scripts
function IsDualWieldActive()
    return dual
end

exports('IsDualWieldActive', IsDualWieldActive)

-- Prüft ob eine Waffe Dual-Wield fähig ist
function IsDualWieldWeapon(weaponHash)
    if not Config.EnableDualWield then return false end
    
    for _, weapon in ipairs(Config.DualWieldWeapons) do
        if GetHashKey(weapon) == weaponHash then
            return true
        end
    end
    return false
end

-- Lädt Animation Dictionary (mit Timeout)
function loadAnimDict(dict)
    local timeout = 0
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) and timeout < 100 do
        RequestAnimDict(dict)
        Citizen.Wait(50)
        timeout = timeout + 1
    end
    
    if timeout >= 100 then
        print("^1[DarkRoses_GangAim]^0 WARNUNG: Animation " .. dict .. " konnte nicht geladen werden!")
        return false
    end
    return true
end

-- Lädt Model
function loadModel(model)
    if type(model) == 'number' then
        model = model
    else
        model = GetHashKey(model)
    end
    while not HasModelLoaded(model) do
        RequestModel(model)
        Citizen.Wait(0)
    end
end

-- Aktiviert Dual-Wield (OHNE NPCs!)
function ActivateDualWield(weaponHash)
    if dual then
        DeactivateDualWield()
    end
    
    print("^2[DarkRoses_GangAim]^0 Aktiviere Dual-Wield (NPC-freies System)...")
    print("^3[DarkRoses_GangAim]^0 Waffen-Hash: " .. weaponHash)
    
    playerPed = PlayerPedId()
    local pedCo = GetEntityCoords(playerPed)
    print("^3[DarkRoses_GangAim]^0 Spieler Ped: " .. playerPed)
    print("^3[DarkRoses_GangAim]^0 Position: " .. pedCo.x .. ", " .. pedCo.y .. ", " .. pedCo.z)
    
    -- Animationen laden (Original rainmad0 Animationen)
    print("^3[DarkRoses_GangAim]^0 Lade Animationen...")
    loadAnimDict('anim@veh@armordillo@turret@base')
    print("^3[DarkRoses_GangAim]^0 Aim-Animation geladen")
    loadAnimDict('anim@cover@weapon@reloads@rifle@spcarbine')
    print("^3[DarkRoses_GangAim]^0 Reload-Animation geladen")
    print("^2[DarkRoses_GangAim]^0 Alle Animationen geladen")
    
    -- Waffen-Model laden
    print("^3[DarkRoses_GangAim]^0 Hole Waffen-Model...")
    local weaponModel = GetWeapontypeModel(weaponHash)
    print("^3[DarkRoses_GangAim]^0 Waffen-Model: " .. weaponModel)
    
    if weaponModel == 0 then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Waffen-Model nicht gefunden!")
        ESX.ShowNotification("~r~Dual-Wield Fehler: Waffe nicht unterstützt")
        return
    end
    
    print("^3[DarkRoses_GangAim]^0 Lade Waffen-Model...")
    loadModel(weaponModel)
    print("^2[DarkRoses_GangAim]^0 Waffen-Model geladen!")
    
    Wait(100)
    
    -- Nur EINE Waffe für die linke Hand erstellen (rechts ist die normale GTA Waffe!)
    print("^3[DarkRoses_GangAim]^0 Erstelle linke Waffe...")
    leftWeapon = CreateObject(weaponModel, pedCo.x, pedCo.y, pedCo.z, true, true, false)
    print("^3[DarkRoses_GangAim]^0 Linke Waffe Entity: " .. tostring(leftWeapon))
    
    if not DoesEntityExist(leftWeapon) then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Linke Waffe konnte nicht erstellt werden!")
        ESX.ShowNotification("~r~Fehler: Linke Waffe konnte nicht erstellt werden")
        return
    end
    print("^2[DarkRoses_GangAim]^0 Linke Waffe erstellt!")
    print("^3[DarkRoses_GangAim]^0 Rechte Hand nutzt normale GTA Waffe")
    
    Wait(100)
    
    -- Eigenschaften setzen (VOR dem Attachment!)
    print("^3[DarkRoses_GangAim]^0 Setze Waffen-Eigenschaften...")
    SetEntityCollision(leftWeapon, false, false)
    SetEntityVisible(leftWeapon, true, false)
    print("^3[DarkRoses_GangAim]^0 Waffen-Eigenschaften gesetzt")
    
    -- Nur linke Hand attachen
    print("^3[DarkRoses_GangAim]^0 Attache linke Waffe...")
    
    -- Linke Hand (18905 = SKEL_L_Hand)
    local leftBone = GetPedBoneIndex(playerPed, 18905)
    print("^3[DarkRoses_GangAim]^0 Linke Hand Bone Index: " .. leftBone)
    
    if leftBone == -1 then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Linke Hand Bone nicht gefunden!")
        DeleteEntity(leftWeapon)
        return
    end
    
    -- Attachment an linke Hand
    AttachEntityToEntity(
        leftWeapon,     -- entity1
        playerPed,      -- entity2
        leftBone,       -- boneIndex
        0.16,           -- xPos
        0.031,          -- yPos
        -0.004,         -- zPos
        -90.0,          -- xRot
        15.7399,        -- yRot
        -5.0,           -- zRot
        true,           -- p9 (softPinning)
        true,           -- useSoftPinning
        false,          -- collision (AUS!)
        true,           -- isPed
        1,              -- vertexIndex
        true            -- fixedRot
    )
    
    Wait(200)
    local leftAttached = IsEntityAttached(leftWeapon)
    print("^3[DarkRoses_GangAim]^0 Linke Waffe attached: " .. tostring(leftAttached))
    
    -- Final Check
    if not leftAttached then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Attachment fehlgeschlagen!")
        ESX.ShowNotification("~r~Dual-Wield Fehler: Attachment fehlgeschlagen")
        DeleteEntity(leftWeapon)
        return
    end
    
    print("^2[DarkRoses_GangAim]^0 Linke Waffe erfolgreich attached!")
    print("^2[DarkRoses_GangAim]^0 Rechte Hand nutzt normale GTA Waffe")
    
    dual = true
    currentWeaponHash = weaponHash
    
    print("^2[DarkRoses_GangAim]^0 ✅ Dual-Wield aktiviert!")
    ESX.ShowNotification("~g~Dual-Wield aktiviert!")
    
    -- Animation & Muzzle-Flash Loop
    CreateThread(function()
        -- Partikel laden
        RequestNamedPtfxAsset("core")
        while not HasNamedPtfxAssetLoaded("core") do
            Citizen.Wait(10)
        end
        
        print("^2[DarkRoses_GangAim]^0 Animation & Muzzle-Flash System gestartet")
        
        while dual do
            local ped = PlayerPedId()
            
            -- Prüfen ob linke Waffe noch existiert
            if not DoesEntityExist(leftWeapon) then
                print("^1[DarkRoses_GangAim]^0 Linke Waffe gelöscht! Deaktiviere Dual-Wield...")
                DeactivateDualWield()
                break
            end
            
            -- DUAL-WIELD ANIMATION (wichtig!)
            if not IsEntityPlayingAnim(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 1) then
                TaskPlayAnim(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 8.0, 8.0, -1, 48, 1, false, false, false)
            else
                SetEntityAnimCurrentTime(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 0.5)
            end
            
            -- Wenn Spieler schießt (rechte Hand mit GTA System), auch Muzzle Flash an linker Waffe
            if IsPedShooting(ped) then
                local leftPos = GetEntityCoords(leftWeapon)
                
                -- Muzzle Flash für linke Waffe
                UseParticleFxAssetNextCall("core")
                StartParticleFxNonLoopedAtCoord(
                    "muz_pistol",
                    leftPos.x, leftPos.y, leftPos.z,
                    0.0, 0.0, 0.0,
                    1.0,
                    false, false, false
                )
                
                Citizen.Wait(50)
            end
            
            Citizen.Wait(0)
        end
        
        RemoveNamedPtfxAsset("core")
        print("^3[DarkRoses_GangAim]^0 Animation & Muzzle-Flash System beendet")
    end)
end

function RotationToDirection(rotation)
    local adjustedRotation = vector3(
        (math.pi / 180) * rotation.x,
        (math.pi / 180) * rotation.y,
        (math.pi / 180) * rotation.z
    )
    local direction = vector3(
        -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.sin(adjustedRotation.x)
    )
    return direction
end

-- Deaktiviert Dual-Wield
function DeactivateDualWield()
    if not dual then return end
    
    print("^3[DarkRoses_GangAim]^0 Deaktiviere Dual-Wield...")
    
    dual = false
    
    -- Nur linke Waffe löschen (rechts ist normale GTA Waffe)
    if leftWeapon and DoesEntityExist(leftWeapon) then 
        DeleteEntity(leftWeapon)
        print("^3[DarkRoses_GangAim]^0 Linke Waffe gelöscht")
    end
    
    -- Player Tasks clearen
    if playerPed and DoesEntityExist(playerPed) then
        ClearPedTasks(playerPed)
    end
    
    leftWeapon = nil
    currentWeaponHash = nil
    playerPed = nil
    
    print("^3[DarkRoses_GangAim]^0 Dual-Wield deaktiviert")
    ESX.ShowNotification("~o~Dual-Wield deaktiviert")
end

-- Prüft Inventar und aktiviert/deaktiviert Dual-Wield
function CheckDualWieldAvailability(weaponHash)
    local weaponName = nil
    for _, w in ipairs(Config.DualWieldWeapons) do
        if GetHashKey(w) == weaponHash then
            weaponName = w
            break
        end
    end
    
    if not weaponName then return end
    
    ESX.TriggerServerCallback('DarkRoses_GangAim:CheckDualWieldCount', function(count, hasEnough)
        if hasEnough and not dual then
            ActivateDualWield(weaponHash)
        elseif not hasEnough and dual then
            DeactivateDualWield()
            ESX.ShowNotification("~r~Nicht genug Waffen für Dual-Wield!")
        end
    end, weaponName)
end

-- Haupt-Loop: Überwacht Waffenwechsel
CreateThread(function()
    while true do
        Citizen.Wait(500)
        
        if Config.EnableDualWield then
            local ped = PlayerPedId()
            local weapon = GetSelectedPedWeapon(ped)
            
            if weapon ~= currentWeaponHash then
                if dual then
                    DeactivateDualWield()
                end
                
                if weapon ~= GetHashKey("WEAPON_UNARMED") and IsDualWieldWeapon(weapon) then
                    CheckDualWieldAvailability(weapon)
                end
                
                if not dual then
                    currentWeaponHash = weapon
                end
            end
            
            if dual and IsEntityDead(ped) then
                DeactivateDualWield()
            end
        end
    end
end)

-- Kontroll-Handling
CreateThread(function()
    while true do
        if dual then
            -- NICHT DisablePlayerFiring - damit die rechte Hand (GTA Waffe) normal schießen kann!
            -- Nur Fadenkreuz anzeigen
            ShowHudComponentThisFrame(14)
        end
        Citizen.Wait(0)
    end
end)

-- Cleanup beim Resource-Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if dual then
            DeactivateDualWield()
        end
        ClearPedTasks(PlayerPedId())
    end
end)

-- Admin/Test Commands
RegisterNetEvent('DarkRoses_GangAim:ForceDualWield')
AddEventHandler('DarkRoses_GangAim:ForceDualWield', function(enable)
    if enable then
        local ped = PlayerPedId()
        local weapon = GetSelectedPedWeapon(ped)
        if IsDualWieldWeapon(weapon) and weapon ~= GetHashKey("WEAPON_UNARMED") then
            ActivateDualWield(weapon)
        end
    else
        DeactivateDualWield()
    end
end)

-- Periodische Inventar-Prüfung
CreateThread(function()
    while true do
        Citizen.Wait(5000)
        
        if dual and currentWeaponHash then
            local weaponName = nil
            for _, w in ipairs(Config.DualWieldWeapons) do
                if GetHashKey(w) == currentWeaponHash then
                    weaponName = w
                    break
                end
            end
            
            if weaponName then
                ESX.TriggerServerCallback('DarkRoses_GangAim:CheckDualWieldCount', function(count, hasEnough)
                    if not hasEnough then
                        DeactivateDualWield()
                        ESX.ShowNotification("~r~Nicht mehr genug Waffen für Dual-Wield!")
                    end
                end, weaponName)
            end
        end
    end
end)

print("^2[DarkRoses_GangAim]^0 Dual-Wield System geladen (NPC-frei, Anti-NPC kompatibel)")
