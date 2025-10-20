-- ========================================
-- DUAL WIELD SYSTEM - OHNE NPCs
-- Basiert auf: https://github.com/rainmad0/dual_wield
-- Komplett überarbeitet für Anti-NPC Script Kompatibilität
-- ========================================

local dual = false
local leftWeapon = nil
local rightWeapon = nil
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
    
    -- Linke Waffe erstellen
    print("^3[DarkRoses_GangAim]^0 Erstelle linke Waffe...")
    leftWeapon = CreateObject(weaponModel, pedCo.x, pedCo.y, pedCo.z, true, true, false)
    print("^3[DarkRoses_GangAim]^0 Linke Waffe Entity: " .. tostring(leftWeapon))
    
    if not DoesEntityExist(leftWeapon) then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Linke Waffe konnte nicht erstellt werden!")
        ESX.ShowNotification("~r~Fehler: Linke Waffe konnte nicht erstellt werden")
        return
    end
    print("^2[DarkRoses_GangAim]^0 Linke Waffe erstellt!")
    
    -- Rechte Waffe erstellen
    print("^3[DarkRoses_GangAim]^0 Erstelle rechte Waffe...")
    rightWeapon = CreateObject(weaponModel, pedCo.x, pedCo.y, pedCo.z, true, true, false)
    print("^3[DarkRoses_GangAim]^0 Rechte Waffe Entity: " .. tostring(rightWeapon))
    
    if not DoesEntityExist(rightWeapon) then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Rechte Waffe konnte nicht erstellt werden!")
        DeleteEntity(leftWeapon)
        ESX.ShowNotification("~r~Fehler: Rechte Waffe konnte nicht erstellt werden")
        return
    end
    print("^2[DarkRoses_GangAim]^0 Rechte Waffe erstellt!")
    
    Wait(100)
    
    -- Eigenschaften ZUERST setzen (VOR dem Attachment!)
    print("^3[DarkRoses_GangAim]^0 Setze Waffen-Eigenschaften...")
    SetEntityCollision(leftWeapon, false, false)
    SetEntityCollision(rightWeapon, false, false)
    SetEntityVisible(leftWeapon, true, false)
    SetEntityVisible(rightWeapon, true, false)
    print("^3[DarkRoses_GangAim]^0 Waffen-Eigenschaften gesetzt")
    
    -- Waffen an Hände binden
    print("^3[DarkRoses_GangAim]^0 Attache Waffen an Hände...")
    
    -- Linke Hand (18905 = SKEL_L_Hand)
    local leftBone = GetPedBoneIndex(playerPed, 18905)
    print("^3[DarkRoses_GangAim]^0 Linke Hand Bone Index: " .. leftBone)
    
    if leftBone == -1 then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Linke Hand Bone nicht gefunden!")
        DeleteEntity(leftWeapon)
        DeleteEntity(rightWeapon)
        return
    end
    
    -- Attachment (OHNE Collision Parameter - der macht Probleme!)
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
    
    -- Rechte Hand (57005 = SKEL_R_Hand) 
    local rightBone = GetPedBoneIndex(playerPed, 57005)
    print("^3[DarkRoses_GangAim]^0 Rechte Hand Bone Index: " .. rightBone)
    
    if rightBone == -1 then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Rechte Hand Bone nicht gefunden!")
        DeleteEntity(leftWeapon)
        DeleteEntity(rightWeapon)
        return
    end
    
    AttachEntityToEntity(
        rightWeapon,    -- entity1
        playerPed,      -- entity2
        rightBone,      -- boneIndex
        0.15,           -- xPos
        0.021,          -- yPos
        -0.004,         -- zPos
        -70.0,          -- xRot
        -5.0,           -- yRot
        -21.0,          -- zRot
        true,           -- p9 (softPinning)
        true,           -- useSoftPinning
        false,          -- collision (AUS!)
        true,           -- isPed
        1,              -- vertexIndex
        true            -- fixedRot
    )
    
    Wait(200)
    local rightAttached = IsEntityAttached(rightWeapon)
    print("^3[DarkRoses_GangAim]^0 Rechte Waffe attached: " .. tostring(rightAttached))
    
    -- Final Check
    if not leftAttached or not rightAttached then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Attachment fehlgeschlagen!")
        print("^1[DarkRoses_GangAim]^0 Linke Waffe: " .. tostring(leftAttached))
        print("^1[DarkRoses_GangAim]^0 Rechte Waffe: " .. tostring(rightAttached))
        ESX.ShowNotification("~r~Dual-Wield Fehler: Attachment fehlgeschlagen")
        DeleteEntity(leftWeapon)
        DeleteEntity(rightWeapon)
        return
    end
    
    print("^2[DarkRoses_GangAim]^0 Beide Waffen erfolgreich attached!")
    
    dual = true
    currentWeaponHash = weaponHash
    
    print("^2[DarkRoses_GangAim]^0 ✅ Dual-Wield aktiviert!")
    ESX.ShowNotification("~g~Dual-Wield aktiviert!")
    
    -- Schuss-Loop (mit echten Kugeln!)
    CreateThread(function()
        local ammoCount = 60
        local lastShot = GetGameTimer()
        local fireRate = 150 -- ms zwischen Schüssen
        
        -- Partikel laden
        RequestNamedPtfxAsset("core")
        while not HasNamedPtfxAssetLoaded("core") do
            Citizen.Wait(10)
        end
        
        print("^2[DarkRoses_GangAim]^0 Schuss-System gestartet")
        
        while dual do
            local ped = PlayerPedId()
            
            -- Prüfen ob Waffen noch existieren
            if not DoesEntityExist(leftWeapon) or not DoesEntityExist(rightWeapon) then
                print("^1[DarkRoses_GangAim]^0 Waffen gelöscht! Deaktiviere Dual-Wield...")
                DeactivateDualWield()
                break
            end
            
            -- Dual-Wield Animation (Original rainmad0)
            if not IsEntityPlayingAnim(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 1) then
                TaskPlayAnim(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 8.0, 8.0, -1, 48, 1, false, false, false)
            else
                SetEntityAnimCurrentTime(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 0.5)
            end
            
            -- Schießen mit linker Maustaste
            if IsControlPressed(0, 24) and (GetGameTimer() - lastShot) >= fireRate then
                if ammoCount > 0 then
                    -- Ziel berechnen
                    local camRot = GetGameplayCamRot(0)
                    local camPos = GetGameplayCamCoord()
                    local direction = RotationToDirection(camRot)
                    local destination = vector3(
                        camPos.x + direction.x * 200.0,
                        camPos.y + direction.y * 200.0,
                        camPos.z + direction.z * 200.0
                    )
                    
                    -- Positionen der Waffen
                    local leftPos = GetEntityCoords(leftWeapon)
                    local rightPos = GetEntityCoords(rightWeapon)
                    
                    -- Echte Kugeln abfeuern
                    local damageType = GetWeaponDamageType(currentWeaponHash)
                    local damage = 25 -- Schaden pro Kugel
                    
                    -- Linke Waffe schießen
                    ShootSingleBulletBetweenCoords(
                        leftPos.x, leftPos.y, leftPos.z,
                        destination.x, destination.y, destination.z,
                        damage,
                        true,
                        currentWeaponHash,
                        ped,
                        true,
                        false,
                        1000.0
                    )
                    
                    -- Rechte Waffe schießen
                    ShootSingleBulletBetweenCoords(
                        rightPos.x, rightPos.y, rightPos.z,
                        destination.x, destination.y, destination.z,
                        damage,
                        true,
                        currentWeaponHash,
                        ped,
                        true,
                        false,
                        1000.0
                    )
                    
                    -- Muzzle Flash
                    UseParticleFxAssetNextCall("core")
                    StartParticleFxNonLoopedAtCoord(
                        "muz_pistol",
                        leftPos.x, leftPos.y, leftPos.z,
                        0.0, 0.0, 0.0,
                        1.0,
                        false, false, false
                    )
                    
                    UseParticleFxAssetNextCall("core")
                    StartParticleFxNonLoopedAtCoord(
                        "muz_pistol",
                        rightPos.x, rightPos.y, rightPos.z,
                        0.0, 0.0, 0.0,
                        1.0,
                        false, false, false
                    )
                    
                    -- Schuss-Sound
                    PlaySoundFromEntity(-1, "PISTOL_COCK", ped, 0, 0, 0)
                    
                    ammoCount = ammoCount - 2 -- 2 Kugeln pro Schuss
                    lastShot = GetGameTimer()
                end
            end
            
            -- Reload
            if ammoCount <= 0 then
                print("^3[DarkRoses_GangAim]^0 Nachladen...")
                TaskPlayAnim(ped, "anim@cover@weapon@reloads@rifle@spcarbine", "reload_low_left", 4.0, 4.0, -1, 48, 1, false, false, false)
                ESX.ShowNotification("~o~Nachladen...")
                Wait(2000)
                ammoCount = 60
                print("^2[DarkRoses_GangAim]^0 Nachgeladen!")
                ESX.ShowNotification("~g~Nachgeladen!")
            end
            
            Citizen.Wait(0)
        end
        
        RemoveNamedPtfxAsset("core")
        print("^3[DarkRoses_GangAim]^0 Schuss-System beendet")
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
    
    -- Waffen löschen
    if leftWeapon and DoesEntityExist(leftWeapon) then 
        DeleteEntity(leftWeapon)
    end
    if rightWeapon and DoesEntityExist(rightWeapon) then 
        DeleteEntity(rightWeapon)
    end
    
    -- Player Tasks clearen
    if playerPed and DoesEntityExist(playerPed) then
        ClearPedTasks(playerPed)
    end
    
    leftWeapon = nil
    rightWeapon = nil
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
            -- Normales Schießen deaktivieren
            DisablePlayerFiring(PlayerId(), true)
            -- Fadenkreuz anzeigen
            ShowHudComponentThisFrame(14)
            -- Rechte Maustaste deaktivieren (Zoom)
            DisableControlAction(0, 25, true)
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
