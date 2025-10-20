-- ========================================
-- DUAL WIELD TEST SCRIPT
-- Nur für Entwicklung/Testing verwenden!
-- ========================================

-- WICHTIG: Diese Datei ist standardmäßig NICHT aktiv!
-- Um sie zu aktivieren, füge in fxmanifest.lua unter client_scripts hinzu: "test_dualwield.lua"

-- Test Command: Gibt Spieler 2 Pistolen (Client-Side)
RegisterCommand('givedualweapon', function(source, args, rawCommand)
    -- Standardmäßig kleingeschrieben für Tgiann Inventory
    local weaponName = args[1] or "weapon_pistol"
    local amount = tonumber(args[2]) or 2
    
    -- Info anzeigen
    print("^3[TEST]^0 Versuche " .. amount .. "x " .. weaponName .. " zu geben...")
    
    TriggerServerEvent('DarkRoses_GangAim:TestGiveWeapon', weaponName, amount)
end, false)

-- Server-Side Test Event
if IsDuplicityVersion() then
    RegisterNetEvent('DarkRoses_GangAim:TestGiveWeapon')
    AddEventHandler('DarkRoses_GangAim:TestGiveWeapon', function(weaponName, amount)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        -- Prüfen ob Admin
        if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
            -- Tgiann Inventory Integration
            if exports['tgiann-inventory'] then
                for i = 1, amount do
                    exports['tgiann-inventory']:AddItem(source, weaponName, 1)
                end
                
                TriggerClientEvent('chat:addMessage', source, {
                    color = {0, 255, 0},
                    multiline = true,
                    args = {"TEST", amount .. "x " .. weaponName .. " hinzugefügt!"}
                })
            else
                TriggerClientEvent('chat:addMessage', source, {
                    color = {255, 0, 0},
                    multiline = true,
                    args = {"TEST", "Tgiann Inventory nicht gefunden!"}
                })
            end
        else
            TriggerClientEvent('chat:addMessage', source, {
                color = {255, 0, 0},
                multiline = true,
                args = {"TEST", "Keine Berechtigung!"}
            })
        end
    end)
end

-- Test Command: Zeigt Inventar-Count
RegisterCommand('checkdualweapon', function(source, args, rawCommand)
    local weaponName = args[1] or "weapon_pistol"
    
    print("^3[TEST]^0 Prüfe Inventar für: " .. weaponName)
    
    ESX.TriggerServerCallback('DarkRoses_GangAim:CheckDualWieldCount', function(count, hasEnough)
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"TEST", "Du hast " .. count .. "x " .. weaponName .. " | Dual-Wield: " .. (hasEnough and "✅ JA" or "❌ NEIN")}
        })
        print("^3[TEST]^0 Ergebnis: " .. count .. " Waffen gefunden")
    end, weaponName)
end, false)

-- Test Command: Force Spawn zweite Waffe
RegisterCommand('forcedualwield', function(source, args, rawCommand)
    local ped = PlayerPedId()
    local weapon = GetSelectedPedWeapon(ped)
    
    if weapon ~= GetHashKey("WEAPON_UNARMED") then
        -- Waffen-Name ermitteln
        local weaponName = nil
        for _, w in ipairs(Config.DualWieldWeapons) do
            if GetHashKey(w) == weapon then
                weaponName = w
                break
            end
        end
        
        if weaponName then
            TriggerEvent('DarkRoses_GangAim:ForceDualWield', true)
            TriggerEvent('chat:addMessage', {
                color = {0, 255, 0},
                multiline = true,
                args = {"TEST", "Dual-Wield für " .. weaponName .. " erzwungen!"}
            })
        else
            TriggerEvent('chat:addMessage', {
                color = {255, 0, 0},
                multiline = true,
                args = {"TEST", "Diese Waffe ist nicht Dual-Wield fähig!"}
            })
        end
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"TEST", "Keine Waffe ausgewählt!"}
        })
    end
end, false)

-- Test Command: Debug Info
RegisterCommand('dualweapondebug', function(source, args, rawCommand)
    local ped = PlayerPedId()
    local weapon = GetSelectedPedWeapon(ped)
    
    -- Waffen-Info
    print("==================== DUAL WIELD DEBUG ====================")
    print("Current Weapon Hash: " .. weapon)
    print("Current Weapon Model: " .. GetWeapontypeModel(weapon))
    print("Is Armed: " .. tostring(IsPedArmed(ped, 7)))
    print("Is Dual-Wield Weapon: " .. tostring(IsDualWieldWeapon(weapon)))
    print("Is Currently Dual-Wielding: " .. tostring(isDualWielding))
    print("Can Use Dual-Wield: " .. tostring(canUseDualWield))
    
    -- Waffen-Name
    local weaponName = "UNKNOWN"
    for _, w in ipairs(Config.DualWieldWeapons) do
        if GetHashKey(w) == weapon then
            weaponName = w
            break
        end
    end
    print("Weapon Name: " .. weaponName)
    
    -- Inventory Check
    ESX.TriggerServerCallback('DarkRoses_GangAim:CheckDualWieldCount', function(count, hasEnough)
        print("Inventory Count: " .. count)
        print("Has Enough for Dual-Wield: " .. tostring(hasEnough))
        print("==========================================================")
        
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"DEBUG", "Check Console (F8) für Details"}
        })
    end, weaponName)
end, false)

-- Hilfe anzeigen
RegisterCommand('dualweaponhelp', function(source, args, rawCommand)
    print("==================== DUAL WIELD TEST COMMANDS ====================")
    print("/givedualweapon [waffe] [anzahl] - Gibt Waffen (Admin)")
    print("  Beispiel: /givedualweapon weapon_pistol 2")
    print("  Hinweis: Waffen kleingeschrieben für Tgiann Inventory!")
    print("")
    print("/checkdualweapon [waffe] - Prüft Inventar-Count")
    print("  Beispiel: /checkdualweapon weapon_pistol")
    print("")
    print("/forcedualwield - Erzwingt Dual-Wield für aktuelle Waffe")
    print("")
    print("/adjustdualwield [x] [y] [z] [rx] [ry] [rz] - Position anpassen")
    print("  Beispiel: /adjustdualwield 0.12 0.03 0.02 0 -90 0")
    print("  Tipp: Finde die perfekte Position durch Experimentieren!")
    print("")
    print("/dualweapondebug - Zeigt alle Debug-Informationen")
    print("")
    print("/toggledualwield [true/false] - Aktiviert/Deaktiviert Dual-Wield (Admin)")
    print("")
    print("ITEM-NAMEN für Tgiann Inventory:")
    print("  - weapon_pistol, weapon_combatpistol, weapon_appistol, etc.")
    print("  (kleingeschrieben, mit underscore)")
    print("")
    print("POSITION FINDEN:")
    print("  1. Aktiviere Dual-Wield: /forcedualwield")
    print("  2. Teste verschiedene Werte: /adjustdualwield 0.1 0.0 0.0 0 -90 0")
    print("  3. Erhöhe X um nach vorne zu gehen, Y für Seite, Z für Höhe")
    print("===================================================================")
    
    TriggerEvent('chat:addMessage', {
        color = {0, 255, 255},
        multiline = true,
        args = {"HELP", "Check Console (F8) für alle Test-Commands"}
    })
end, false)

-- Test Command: Animation ändern
RegisterCommand('adjustdualanimation', function(source, args, rawCommand)
    local animDict = args[1] or "missminuteman_1ig_2"
    local animName = args[2] or "handsup_base"
    
    print("^3[TEST]^0 Teste Animation: " .. animDict .. " -> " .. animName)
    TriggerEvent('DarkRoses_GangAim:ChangeAnimation', animDict, animName)
end, false)

-- Test Command: Position der zweiten Waffe anpassen
RegisterCommand('adjustdualwield', function(source, args, rawCommand)
    local xOffset = tonumber(args[1]) or 0.12
    local yOffset = tonumber(args[2]) or 0.03
    local zOffset = tonumber(args[3]) or 0.02
    local xRot = tonumber(args[4]) or 0.0
    local yRot = tonumber(args[5]) or -90.0
    local zRot = tonumber(args[6]) or 0.0
    
    print("^3[TEST]^0 Neue Position: X=" .. xOffset .. " Y=" .. yOffset .. " Z=" .. zOffset)
    print("^3[TEST]^0 Rotation: X=" .. xRot .. " Y=" .. yRot .. " Z=" .. zRot)
    
    -- Trigger zum Neuspawnen mit neuen Parametern
    TriggerEvent('DarkRoses_GangAim:UpdateAttachment', xOffset, yOffset, zOffset, xRot, yRot, zRot)
    
    TriggerEvent('chat:addMessage', {
        color = {0, 255, 255},
        multiline = true,
        args = {"TEST", "Position angepasst! Check Console (F8)"}
    })
end, false)

-- Automatisch beim Laden anzeigen
Citizen.CreateThread(function()
    Citizen.Wait(5000)
    print("==================== DUAL WIELD TEST MODE ====================")
    print("⚠️ WARNUNG: Test-Script ist aktiv!")
    print("Tippe /dualweaponhelp für alle Test-Commands")
    print("")
    print("NEUE COMMANDS:")
    print("/adjustdualwield [x] [y] [z] [rx] [ry] [rz]")
    print("  Beispiel: /adjustdualwield 0.12 0.03 0.02 0 -90 0")
    print("")
    print("/adjustdualanimation [dict] [anim]")
    print("  Beispiel: /adjustdualanimation missminuteman_1ig_2 handsup_base")
    print("  Teste verschiedene Animationen!")
    print("==============================================================")
end)

