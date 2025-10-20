-- ========================================
-- DUAL WIELD SYSTEM
-- Basierend auf: https://github.com/rainmad0/dual_wield
-- Angepasst für Tgiann Inventory Integration
-- ========================================

local isDualWielding = false
local secondWeapon = nil
local currentWeaponHash = nil
local canUseDualWield = false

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

-- Prüft ob der Spieler genug Waffen für Dual-Wield hat
function CheckDualWieldAvailability(weaponName)
    print("^3[DarkRoses_GangAim]^0 Client prüft Dual-Wield für: " .. weaponName)
    
    ESX.TriggerServerCallback('DarkRoses_GangAim:CheckDualWieldCount', function(count, hasEnough)
        print("^3[DarkRoses_GangAim]^0 Server Antwort: " .. count .. " Waffen | Dual-Wield: " .. tostring(hasEnough))
        
        if hasEnough then
            canUseDualWield = true
            -- Zweite Waffe spawnen wenn nicht bereits dual wielding
            if not isDualWielding and currentWeaponHash then
                print("^2[DarkRoses_GangAim]^0 Spawne zweite Waffe!")
                SpawnSecondWeapon(currentWeaponHash)
            end
        else
            canUseDualWield = false
            print("^1[DarkRoses_GangAim]^0 Nicht genug Waffen für Dual-Wield (" .. count .. "/" .. Config.MinWeaponsForDualWield .. ")")
            -- Zweite Waffe entfernen wenn vorhanden
            if isDualWielding then
                RemoveSecondWeapon()
            end
        end
    end, weaponName)
end

-- Spawnt die zweite Waffe in der linken Hand
function SpawnSecondWeapon(weaponHash)
    local ped = PlayerPedId()
    
    if isDualWielding then
        RemoveSecondWeapon()
    end
    
    print("^2[DarkRoses_GangAim]^0 Spawne Waffe mit Hash: " .. weaponHash)
    
    -- Zweite Waffe als Objekt spawnen und an die linke Hand binden
    local weaponModel = GetWeapontypeModel(weaponHash)
    
    if weaponModel == 0 then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Konnte Model für Waffe nicht finden!")
        return
    end
    
    RequestModel(weaponModel)
    
    local timeout = 0
    while not HasModelLoaded(weaponModel) and timeout < 100 do
        Citizen.Wait(10)
        timeout = timeout + 1
    end
    
    if not HasModelLoaded(weaponModel) then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Model konnte nicht geladen werden!")
        return
    end
    
    local coords = GetEntityCoords(ped)
    secondWeapon = CreateObject(weaponModel, coords.x, coords.y, coords.z, true, true, false)
    
    if not DoesEntityExist(secondWeapon) then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Waffe konnte nicht erstellt werden!")
        return
    end
    
    -- An die linke Hand binden (Bone 18905 = Left Hand)
    AttachEntityToEntity(
        secondWeapon,
        ped,
        GetPedBoneIndex(ped, 18905),
        0.08,   -- X Offset
        0.00,   -- Y Offset
        -0.04,  -- Z Offset
        -90.0,  -- X Rotation
        0.0,    -- Y Rotation
        0.0,    -- Z Rotation
        true,   -- softPinning
        true,   -- collision
        false,  -- isPed
        true,   -- vertexIndex
        1,      -- fixedRot
        true    -- p12
    )
    
    SetEntityCollision(secondWeapon, false, false)
    SetEntityCompletelyDisableCollision(secondWeapon, false, false)
    
    isDualWielding = true
    print("^2[DarkRoses_GangAim]^0 ✅ Dual-Wield aktiviert!")
    
    -- Mündungsfeuer-Effekt für zweite Waffe
    CreateThread(function()
        -- Partikel-Asset laden
        RequestNamedPtfxAsset("core")
        while not HasNamedPtfxAssetLoaded("core") do
            Citizen.Wait(10)
        end
        
        while isDualWielding and DoesEntityExist(secondWeapon) do
            Citizen.Wait(0)
            local currentPed = PlayerPedId()
            
            if IsPedShooting(currentPed) then
                -- Muzzle Flash Effect an der zweiten Waffe
                UseParticleFxAssetNextCall("core")
                StartParticleFxNonLoopedOnEntity(
                    "muz_pistol",
                    secondWeapon,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    1.0,
                    false, false, false
                )
                
                Citizen.Wait(50)
            end
        end
        
        RemoveNamedPtfxAsset("core")
    end)
end

-- Entfernt die zweite Waffe
function RemoveSecondWeapon()
    if secondWeapon then
        DeleteEntity(secondWeapon)
        secondWeapon = nil
    end
    isDualWielding = false
end

-- Hauptschleife für Dual-Wield System
CreateThread(function()
    while true do
        Citizen.Wait(500)
        
        if Config.EnableDualWield then
            local ped = PlayerPedId()
            local weapon = GetSelectedPedWeapon(ped)
            
            if weapon ~= currentWeaponHash then
                currentWeaponHash = weapon
                
                -- Alte Dual-Wield Waffe entfernen
                if isDualWielding then
                    RemoveSecondWeapon()
                end
                
                -- Prüfen ob neue Waffe Dual-Wield fähig ist
                if IsDualWieldWeapon(weapon) and weapon ~= GetHashKey("WEAPON_UNARMED") then
                    -- Weapon Name für Server-Check ermitteln
                    local weaponName = nil
                    for _, w in ipairs(Config.DualWieldWeapons) do
                        if GetHashKey(w) == weapon then
                            weaponName = w
                            break
                        end
                    end
                    
                    if weaponName then
                        CheckDualWieldAvailability(weaponName)
                    end
                end
            end
            
            -- Zweite Waffe entfernen wenn Spieler die Waffe wegsteckt
            if isDualWielding and (weapon == GetHashKey("WEAPON_UNARMED") or not IsDualWieldWeapon(weapon)) then
                RemoveSecondWeapon()
            end
            
            -- Prüfen ob Spieler tot ist
            if isDualWielding and IsEntityDead(ped) then
                RemoveSecondWeapon()
            end
        end
    end
end)

-- Cleanup bei Resource Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if isDualWielding then
            RemoveSecondWeapon()
        end
    end
end)

-- Event um Dual-Wield zu forcieren (für Debug/Admin)
RegisterNetEvent('DarkRoses_GangAim:ForceDualWield')
AddEventHandler('DarkRoses_GangAim:ForceDualWield', function(enable)
    if enable then
        local ped = PlayerPedId()
        local weapon = GetSelectedPedWeapon(ped)
        if IsDualWieldWeapon(weapon) then
            SpawnSecondWeapon(weapon)
        end
    else
        RemoveSecondWeapon()
    end
end)

-- Periodische Überprüfung des Inventars (alle 5 Sekunden)
CreateThread(function()
    while true do
        Citizen.Wait(5000)
        
        if isDualWielding and currentWeaponHash then
            -- Weapon Name ermitteln
            local weaponName = nil
            for _, w in ipairs(Config.DualWieldWeapons) do
                if GetHashKey(w) == currentWeaponHash then
                    weaponName = w
                    break
                end
            end
            
            if weaponName then
                -- Erneut prüfen ob Spieler noch genug Waffen hat
                ESX.TriggerServerCallback('DarkRoses_GangAim:CheckDualWieldCount', function(count, hasEnough)
                    if not hasEnough and isDualWielding then
                        RemoveSecondWeapon()
                        ESX.ShowNotification("~r~Nicht genug Waffen für Dual-Wield!")
                    end
                end, weaponName)
            end
        end
    end
end)

