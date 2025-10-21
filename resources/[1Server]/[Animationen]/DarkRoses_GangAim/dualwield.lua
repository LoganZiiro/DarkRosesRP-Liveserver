-- ========================================
-- DUAL WIELD SYSTEM
-- 100% Original von: https://github.com/rainmad0/dual_wield
-- + Automatische Tgiann Inventory Integration
-- ========================================

dual = false
peds = {}
leftWeapon = nil
rightWeapon = nil
currentWeaponHash = nil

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

-- Original rainmad0 Helper Functions
function ScreenToWorld()
    local camRot = GetGameplayCamRot(0)
    local camPos = GetGameplayCamCoord()
    local cursor = vector2(0.5, 0.5)
    local cam3DPos, forwardDir = ScreenRelToWorld(camPos, camRot, cursor)
    local direction = camPos + forwardDir * 50.0
    local rayHandle = StartShapeTestRay(cam3DPos.x, cam3DPos.y, cam3DPos.z, direction.x, direction.y, direction.z, -1, GetPlayerPed(-1), 0)
    local _, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
    if entityHit >= 1 then
        entityType = GetEntityType(entityHit)
    end
    return endCoords
end

function ScreenRelToWorld(camPos, camRot, cursor)
    local camForward = RotationToDirection(camRot)
    local rotUp = vector3(camRot.x + 1.0, camRot.y, camRot.z)
    local rotDown = vector3(camRot.x - 1.0, camRot.y, camRot.z)
    local rotLeft = vector3(camRot.x, camRot.y, camRot.z - 1.0)
    local rotRight = vector3(camRot.x, camRot.y, camRot.z + 1.0)
    local camRight = RotationToDirection(rotRight) - RotationToDirection(rotLeft)
    local camUp = RotationToDirection(rotUp) - RotationToDirection(rotDown)
    local rollRad = -(camRot.y * math.pi / 180.0)
    local camRightRoll = camRight * math.cos(rollRad) - camUp * math.sin(rollRad)
    local camUpRoll = camRight * math.sin(rollRad) + camUp * math.cos(rollRad)
    local point3DZero = camPos + camForward * 1.0
    local point3D = point3DZero + camRightRoll + camUpRoll
    local point2D = World3DToScreen2D(point3D)
    local point2DZero = World3DToScreen2D(point3DZero)
    local scaleX = (cursor.x - point2DZero.x) / (point2D.x - point2DZero.x)
    local scaleY = (cursor.y - point2DZero.y) / (point2D.y - point2DZero.y)
    local point3Dret = point3DZero + camRightRoll * scaleX + camUpRoll * scaleY
    local forwardDir = camForward + camRightRoll * scaleX + camUpRoll * scaleY
    return point3Dret, forwardDir
end

function RotationToDirection(rotation)
    local x = rotation.x * math.pi / 180.0
    local z = rotation.z * math.pi / 180.0
    local num = math.abs(math.cos(x))
    return vector3((-math.sin(z) * num), (math.cos(z) * num), math.sin(x))
end

function World3DToScreen2D(pos)
    local _, sX, sY = GetScreenCoordFromWorldCoord(pos.x, pos.y, pos.z)
    return vector2(sX, sY)
end

function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Citizen.Wait(50)
    end
end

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

-- Aktiviert Dual-Wield (100% Original rainmad0)
function ActivateDualWield(weaponHash)
    if dual then
        return -- Schon aktiv
    end
    
    print("^2[DarkRoses_GangAim]^0 Aktiviere Dual-Wield...")
    
    local ped = PlayerPedId()
    local pedCo = GetEntityCoords(ped)
    
    -- Animationen laden (Original)
    loadAnimDict('anim@veh@armordillo@turret@base')
    loadAnimDict('anim@cover@weapon@reloads@rifle@spcarbine')
    loadModel('mp_m_freemode_01')
    
    -- 2 NPCs erstellen (100% Original Code!)
    for i = 1, 2 do
        peds[i] = CreatePed(5, GetHashKey('mp_m_freemode_01'), pedCo.x + 2.0, pedCo.y + 2.0, pedCo.z, 1.0, true, true)
        SetEntityAlpha(peds[i], 0, true)
        FreezeEntityPosition(peds[i], true)
        SetBlockingOfNonTemporaryEvents(peds[i], true)
        GiveWeaponToPed(peds[i], weaponHash, 100, true, true)
        SetPedInfiniteAmmo(peds[i], true, weaponHash)
        SetPedInfiniteAmmoClip(peds[i], true)
        SetPedCanSwitchWeapon(peds[i], false)
        SetPedDropsWeaponsWhenDead(peds[i], false)
        
        print("^3[DarkRoses_GangAim]^0 NPC " .. i .. " erstellt: " .. peds[i])
    end
    
    Wait(250)
    
    -- Waffen von NPCs holen (Original)
    leftWeapon = GetCurrentPedWeaponEntityIndex(peds[1])
    rightWeapon = GetCurrentPedWeaponEntityIndex(peds[2])
    
    print("^3[DarkRoses_GangAim]^0 Linke Waffe Entity: " .. tostring(leftWeapon))
    print("^3[DarkRoses_GangAim]^0 Rechte Waffe Entity: " .. tostring(rightWeapon))
    
    if leftWeapon == 0 or rightWeapon == 0 then
        print("^1[DarkRoses_GangAim]^0 FEHLER: NPCs haben keine Waffen!")
        DeactivateDualWield()
        return
    end
    
    DetachEntity(leftWeapon, true, true)
    DetachEntity(rightWeapon, true, true)
    
    print("^3[DarkRoses_GangAim]^0 Waffen detached von NPCs")
    
    Wait(250)
    
    -- WICHTIG: Normale GTA Waffe komplett entfernen!
    print("^3[DarkRoses_GangAim]^0 Entferne normale GTA Waffe...")
    RemoveWeaponFromPed(ped, weaponHash)
    
    Wait(100)
    
    -- Waffen an Spieler attachen (100% Original Parameter!)
    AttachEntityToEntity(leftWeapon, ped, GetPedBoneIndex(ped, 18905), 0.16, 0.031, -0.004, -90.0, 15.7399, -5.0, false, true, true, true, 0, true)
    AttachEntityToEntity(rightWeapon, ped, GetPedBoneIndex(ped, 57005), 0.15, 0.021, -0.004, -70.0, -5.0, -21.0, false, true, true, true, 0, true)
    
    print("^2[DarkRoses_GangAim]^0 Waffen attached an Spieler")
    
    dual = true
    currentWeaponHash = weaponHash
    
    print("^2[DarkRoses_GangAim]^0 ✅ Dual-Wield aktiviert!")
    ESX.ShowNotification("~g~Dual-Wield aktiviert!")
    
    -- Animation & Schuss-Loop (100% Original!)
    Citizen.CreateThread(function()
        local ammoCount = 15
        while dual do
            local endCoords = ScreenToWorld()
            
            -- Animation (wie im Original!)
            if not IsEntityPlayingAnim(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 1) then
                TaskPlayAnim(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 8.0, 8.0, -1, 48, 1, false, false, false)
            else
                SetEntityAnimCurrentTime(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 0.5)
            end
            
            -- Schießen (wie im Original - NPCs schießen!)
            if IsDisabledControlJustPressed(0, 24) then
                if ammoCount > 0 then
                    SetPedShootsAtCoord(peds[1], endCoords.x, endCoords.y, endCoords.z, 0)
                    SetPedShootsAtCoord(peds[2], endCoords.x, endCoords.y, endCoords.z, 0)
                    ammoCount = ammoCount - 1
                end
            end
            
            -- Reload (wie im Original!)
            if ammoCount <= 0 then
                print('Nachladen...')
                TaskPlayAnim(ped, "anim@cover@weapon@reloads@rifle@spcarbine", "reload_low_left", 4.0, 4.0, -1, 48, 1, false, false, false)
                Wait(2000)
                ammoCount = 15
                print('Nachgeladen!')
            end
            
            Citizen.Wait(1)
        end
    end)
end

-- Deaktiviert Dual-Wield (100% Original!)
function DeactivateDualWield()
    if not dual then return end
    
    print("^3[DarkRoses_GangAim]^0 Deaktiviere Dual-Wield...")
    
    dual = false
    
    -- NPCs löschen
    if peds[1] then DeletePed(peds[1]) end
    if peds[2] then DeletePed(peds[2]) end
    
    -- Waffen löschen
    if leftWeapon then DeleteEntity(leftWeapon) end
    if rightWeapon then DeleteEntity(rightWeapon) end
    
    -- Player clearen
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    
    -- Ursprüngliche Waffe zurückgeben (mit Munition!)
    if currentWeaponHash and currentWeaponHash ~= GetHashKey("WEAPON_UNARMED") then
        print("^3[DarkRoses_GangAim]^0 Gebe ursprüngliche Waffe zurück...")
        GiveWeaponToPed(ped, currentWeaponHash, 250, false, true)
        SetCurrentPedWeapon(ped, currentWeaponHash, true)
    end
    
    peds = {}
    leftWeapon = nil
    rightWeapon = nil
    currentWeaponHash = nil
    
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

-- Control-Handling (100% Original!)
Citizen.CreateThread(function()
    while true do
        if dual then
            DisablePlayerFiring(PlayerId(), true)
            ShowHudComponentThisFrame(14)
            DisableControlAction(0, 25, true)
        end
        Citizen.Wait(1)
    end
end)

-- Cleanup
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if dual then
            DeactivateDualWield()
        end
        ClearPedTasks(PlayerPedId())
        DetachEntity(PlayerPedId(), true, true)
    end
end)

-- Admin Commands
RegisterNetEvent('DarkRoses_GangAim:ForceDualWield')
AddEventHandler('DarkRoses_GangAim:ForceDualWield', function(enable)
    if enable then
        local weapon = GetSelectedPedWeapon(PlayerPedId())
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

print("^2[DarkRoses_GangAim]^0 Dual-Wield System geladen (100% Original rainmad0 mit NPCs)")
