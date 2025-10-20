-- ========================================
-- DUAL WIELD SYSTEM
-- Original von: https://github.com/rainmad0/dual_wield
-- Angepasst für automatische Tgiann Inventory Integration
-- ========================================

local dual = false
local peds = {}
local leftWeapon = nil
local rightWeapon = nil
local currentWeaponHash = nil
local playerPed = nil

-- ESX initialisieren
ESX = exports["es_extended"]:getSharedObject()

-- Export für andere Scripts um zu prüfen ob Dual-Wield aktiv ist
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

-- Lädt Animation Dictionary
function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Citizen.Wait(50)
    end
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

-- Screen to World für Zielen
function ScreenToWorld()
    local camRot = GetGameplayCamRot(0)
    local camPos = GetGameplayCamCoord()
    local cursor = vector2(0.5, 0.5)
    local cam3DPos, forwardDir = ScreenRelToWorld(camPos, camRot, cursor)
    local direction = camPos + forwardDir * 50.0
    local rayHandle = StartShapeTestRay(cam3DPos.x, cam3DPos.y, cam3DPos.z, direction.x, direction.y, direction.z, -1, PlayerPedId(), 0)
    local _, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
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

-- Aktiviert Dual-Wield
function ActivateDualWield(weaponHash)
    if dual then
        DeactivateDualWield()
    end
    
    print("^2[DarkRoses_GangAim]^0 Aktiviere Dual-Wield...")
    
    playerPed = PlayerPedId()
    local pedCo = GetEntityCoords(playerPed)
    
    -- Animationen laden
    loadAnimDict('anim@veh@armordillo@turret@base')
    loadAnimDict('anim@cover@weapon@reloads@rifle@spcarbine')
    loadModel('mp_m_freemode_01')
    
    -- 2 unsichtbare NPCs erstellen
    for i = 1, 2 do
        peds[i] = CreatePed(5, GetHashKey('mp_m_freemode_01'), pedCo.x + 2.0, pedCo.y + 2.0, pedCo.z, 1.0, true, true)
        SetEntityAlpha(peds[i], 0, true)
        FreezeEntityPosition(peds[i], true)
        SetBlockingOfNonTemporaryEvents(peds[i], true)
        GiveWeaponToPed(peds[i], weaponHash, 9999, false, true)
        SetPedInfiniteAmmo(peds[i], true, weaponHash)
        SetPedInfiniteAmmoClip(peds[i], true)
        SetPedCanSwitchWeapon(peds[i], false)
        SetPedDropsWeaponsWhenDead(peds[i], false)
    end
    
    Wait(250)
    
    -- Waffen von NPCs holen und detachen
    leftWeapon = GetCurrentPedWeaponEntityIndex(peds[1])
    rightWeapon = GetCurrentPedWeaponEntityIndex(peds[2])
    
    DetachEntity(leftWeapon, true, true)
    DetachEntity(rightWeapon, true, true)
    
    Wait(250)
    
    -- Waffen an Spieler-Hände binden
    -- Linke Hand
    AttachEntityToEntity(
        leftWeapon, 
        playerPed, 
        GetPedBoneIndex(playerPed, 18905), 
        0.16, 0.031, -0.004, 
        -90.0, 15.7399, -5.0, 
        false, true, true, true, 0, true
    )
    
    -- Rechte Hand
    AttachEntityToEntity(
        rightWeapon, 
        playerPed, 
        GetPedBoneIndex(playerPed, 57005), 
        0.15, 0.021, -0.004, 
        -70.0, -5.0, -21.0, 
        false, true, true, true, 0, true
    )
    
    dual = true
    currentWeaponHash = weaponHash
    
    print("^2[DarkRoses_GangAim]^0 ✅ Dual-Wield aktiviert!")
    ESX.ShowNotification("~g~Dual-Wield aktiviert!")
    
    -- Schuss-Loop starten
    CreateThread(function()
        local ammoCount = 30
        while dual do
            local ped = PlayerPedId()
            local endCoords = ScreenToWorld()
            
            -- Aim-Animation
            if not IsEntityPlayingAnim(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 1) then
                TaskPlayAnim(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 8.0, 8.0, -1, 48, 1, false, false, false)
            else
                SetEntityAnimCurrentTime(ped, "anim@veh@armordillo@turret@base", "sit_aim_down", 0.5)
            end
            
            -- Schießen
            if IsDisabledControlJustPressed(0, 24) then
                if ammoCount > 0 then
                    SetPedShootsAtCoord(peds[1], endCoords.x, endCoords.y, endCoords.z, 0)
                    SetPedShootsAtCoord(peds[2], endCoords.x, endCoords.y, endCoords.z, 0)
                    ammoCount = ammoCount - 1
                end
            end
            
            -- Reload
            if ammoCount <= 0 then
                TaskPlayAnim(ped, "anim@cover@weapon@reloads@rifle@spcarbine", "reload_low_left", 4.0, 4.0, -1, 48, 1, false, false, false)
                Wait(2000)
                ammoCount = 30
            end
            
            Citizen.Wait(1)
        end
    end)
end

-- Deaktiviert Dual-Wield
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
    
    -- Player Tasks clearen
    if playerPed then
        ClearPedTasks(playerPed)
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
    -- Waffen-Name ermitteln
    local weaponName = nil
    for _, w in ipairs(Config.DualWieldWeapons) do
        if GetHashKey(w) == weaponHash then
            weaponName = w
            break
        end
    end
    
    if not weaponName then return end
    
    print("^3[DarkRoses_GangAim]^0 Prüfe Inventar für: " .. weaponName)
    
    ESX.TriggerServerCallback('DarkRoses_GangAim:CheckDualWieldCount', function(count, hasEnough)
        print("^3[DarkRoses_GangAim]^0 Inventar-Ergebnis: " .. count .. " Waffen | Dual-Wield möglich: " .. tostring(hasEnough))
        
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
            
            -- Waffenwechsel erkannt
            if weapon ~= currentWeaponHash then
                -- Altes Dual-Wield deaktivieren
                if dual then
                    DeactivateDualWield()
                end
                
                -- Prüfen ob neue Waffe Dual-Wield fähig ist
                if weapon ~= GetHashKey("WEAPON_UNARMED") and IsDualWieldWeapon(weapon) then
                    CheckDualWieldAvailability(weapon)
                end
                
                if not dual then
                    currentWeaponHash = weapon
                end
            end
            
            -- Bei Tod deaktivieren
            if dual and IsEntityDead(ped) then
                DeactivateDualWield()
            end
        end
    end
end)

-- Kontroll-Deaktivierung wenn Dual-Wield aktiv
CreateThread(function()
    while true do
        if dual then
            DisablePlayerFiring(PlayerId(), true)
            ShowHudComponentThisFrame(14)
            DisableControlAction(0, 25, true)
        end
        Citizen.Wait(1)
    end
end)

-- Cleanup beim Resource-Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if dual then
            DeactivateDualWield()
        end
        ClearPedTasks(PlayerPedId())
        DetachEntity(PlayerPedId(), true, true)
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

-- Periodische Inventar-Prüfung (alle 5 Sekunden)
CreateThread(function()
    while true do
        Citizen.Wait(5000)
        
        if dual and currentWeaponHash then
            -- Waffen-Name ermitteln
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

print("^2[DarkRoses_GangAim]^0 Dual-Wield System geladen (Original von rainmad0)")
