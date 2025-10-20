-- ========================================
-- DUAL WIELD SYSTEM
-- Basierend auf: https://github.com/rainmad0/dual_wield
-- Angepasst für Tgiann Inventory Integration
-- ========================================

local isDualWielding = false
local secondWeapon = nil
local currentWeaponHash = nil
local canUseDualWield = false

-- Attachment-Parameter (können live angepasst werden)
local attachmentX = 0.12
local attachmentY = 0.03
local attachmentZ = 0.02
local rotationX = 0.0
local rotationY = -90.0
local rotationZ = 0.0

-- Verschiedene Bone-IDs für linke Hand (verschiedene Methoden)
local leftHandBones = {
    18905,  -- SKEL_L_Hand (Standard)
    60309,  -- IK_L_Hand 
    36029,  -- SKEL_L_Finger00 (Daumen)
}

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
    
    -- Versuche verschiedene Bone-IDs bis eine funktioniert
    local boneIndex = nil
    for _, boneId in ipairs(leftHandBones) do
        local testIndex = GetPedBoneIndex(ped, boneId)
        if testIndex ~= -1 then
            boneIndex = testIndex
            print("^2[DarkRoses_GangAim]^0 Verwende Bone ID: " .. boneId .. " (Index: " .. boneIndex .. ")")
            break
        end
    end
    
    if not boneIndex or boneIndex == -1 then
        print("^1[DarkRoses_GangAim]^0 FEHLER: Konnte keinen gültigen Bone-Index finden!")
        DeleteEntity(secondWeapon)
        return
    end
    
    -- Waffe an die linke Hand binden
    AttachEntityToEntity(
        secondWeapon,
        ped,
        boneIndex,
        attachmentX,   -- X Offset
        attachmentY,   -- Y Offset
        attachmentZ,   -- Z Offset
        rotationX,     -- X Rotation
        rotationY,     -- Y Rotation
        rotationZ,     -- Z Rotation
        true,          -- softPinning
        false,         -- collision (deaktiviert)
        false,         -- isPed
        true,          -- vertexIndex
        1,             -- fixedRot
        true           -- p12
    )
    
    print("^2[DarkRoses_GangAim]^0 Waffe an Hand befestigt mit Offset: X=" .. attachmentX .. " Y=" .. attachmentY .. " Z=" .. attachmentZ)
    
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

-- Event um Attachment-Parameter live anzupassen
RegisterNetEvent('DarkRoses_GangAim:UpdateAttachment')
AddEventHandler('DarkRoses_GangAim:UpdateAttachment', function(x, y, z, rx, ry, rz)
    attachmentX = x
    attachmentY = y
    attachmentZ = z
    rotationX = rx
    rotationY = ry
    rotationZ = rz
    
    print("^3[DarkRoses_GangAim]^0 Neue Attachment-Parameter gesetzt!")
    print("^3[DarkRoses_GangAim]^0 Position: X=" .. x .. " Y=" .. y .. " Z=" .. z)
    print("^3[DarkRoses_GangAim]^0 Rotation: X=" .. rx .. " Y=" .. ry .. " Z=" .. rz)
    
    -- Wenn dual wielding aktiv ist, neu spawnen
    if isDualWielding and currentWeaponHash then
        RemoveSecondWeapon()
        Citizen.Wait(100)
        SpawnSecondWeapon(currentWeaponHash)
        print("^2[DarkRoses_GangAim]^0 Waffe neu gespawnt mit neuen Parametern!")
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

