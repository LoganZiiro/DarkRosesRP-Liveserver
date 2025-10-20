ESX = exports["es_extended"]:getSharedObject()

-- Tabelle erstellen falls sie nicht existiert
MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS `player_aim_animation` (
            `identifier` VARCHAR(50) NOT NULL,
            `animation` INT(11) NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]], {})
end)

-- Animation aus der Datenbank laden
ESX.RegisterServerCallback('DarkRoses_GangAim:LoadAnimation', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(0) end
    
    local identifier = xPlayer.identifier
    
    MySQL.Async.fetchScalar('SELECT animation FROM player_aim_animation WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(animation)
        if animation then
            cb(animation)
        else
            -- Wenn keine Animation gespeichert ist, Standard setzen
            cb(nil)
        end
    end)
end)

-- Animation in der Datenbank speichern
RegisterNetEvent('DarkRoses_GangAim:SaveAnimation')
AddEventHandler('DarkRoses_GangAim:SaveAnimation', function(animation)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    
    MySQL.Async.execute('INSERT INTO player_aim_animation (identifier, animation) VALUES (@identifier, @animation) ON DUPLICATE KEY UPDATE animation = @animation', {
        ['@identifier'] = identifier,
        ['@animation'] = animation
    }, function(rowsChanged)
        -- Animation wurde gespeichert
    end)
end)

-- Waffenschein-Status prüfen
ESX.RegisterServerCallback('DarkRoses_GangAim:HasWeaponLicense', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end
    
    TriggerEvent('esx_license:checkLicense', source, 'weapon', function(hasWeaponLicense)
        cb(hasWeaponLicense)
    end)
end)

-- Beim Joinen: Prüfen ob Waffenschein vorhanden und entsprechend Animation setzen
RegisterNetEvent('DarkRoses_GangAim:PlayerLoaded')
AddEventHandler('DarkRoses_GangAim:PlayerLoaded', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    
    -- Waffenschein prüfen
    TriggerEvent('esx_license:checkLicense', _source, 'weapon', function(hasWeaponLicense)
        -- Gespeicherte Animation laden
        MySQL.Async.fetchScalar('SELECT animation FROM player_aim_animation WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(savedAnimation)
            if savedAnimation then
                -- Spieler hat eine gespeicherte Animation
                -- Prüfen ob er Waffenschein hat
                if not hasWeaponLicense and savedAnimation == 0 then
                    -- Kein Waffenschein aber Default Animation -> auf Gangster setzen
                    MySQL.Async.execute('UPDATE player_aim_animation SET animation = 1 WHERE identifier = @identifier', {
                        ['@identifier'] = identifier
                    }, function()
                        TriggerClientEvent('DarkRoses_GangAim:SetAnimation', _source, 1, hasWeaponLicense)
                    end)
                else
                    -- Animation laden
                    TriggerClientEvent('DarkRoses_GangAim:SetAnimation', _source, savedAnimation, hasWeaponLicense)
                end
            else
                -- Keine gespeicherte Animation
                local defaultAnimation = 0
                if not hasWeaponLicense then
                    -- Kein Waffenschein -> Gangster Animation (1)
                    defaultAnimation = 1
                end
                
                -- In Datenbank speichern
                MySQL.Async.execute('INSERT INTO player_aim_animation (identifier, animation) VALUES (@identifier, @animation)', {
                    ['@identifier'] = identifier,
                    ['@animation'] = defaultAnimation
                }, function()
                    TriggerClientEvent('DarkRoses_GangAim:SetAnimation', _source, defaultAnimation, hasWeaponLicense)
                end)
            end
        end)
    end)
end)

-- ========================================
-- DUAL WIELD SYSTEM - TGIANN INVENTORY
-- ========================================

-- Callback zum Prüfen ob Spieler genug Waffen für Dual-Wield hat
ESX.RegisterServerCallback('DarkRoses_GangAim:CheckDualWieldCount', function(source, cb, weaponName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(0, false) end
    
    -- Tgiann Inventory Integration
    -- Prüfen ob die Funktion existiert
    if exports['tgiann-inventory'] and exports['tgiann-inventory'].GetItemCount then
        -- Tgiann Inventory nutzen - versuche beide Schreibweisen
        local count = 0
        
        -- Versuche GROSSGESCHRIEBEN (WEAPON_PISTOL)
        count = exports['tgiann-inventory']:GetItemCount(source, weaponName)
        
        -- Falls nicht gefunden, versuche kleingeschrieben (weapon_pistol)
        if not count or count == 0 then
            count = exports['tgiann-inventory']:GetItemCount(source, string.lower(weaponName))
        end
        
        -- Falls immer noch nicht gefunden, versuche mit WEAPON_ prefix entfernt
        if not count or count == 0 then
            local itemName = string.gsub(string.lower(weaponName), "weapon_", "")
            count = exports['tgiann-inventory']:GetItemCount(source, itemName)
        end
        
        print("^3[DarkRoses_GangAim]^0 Inventory Check für " .. weaponName .. ": " .. (count or 0) .. " Stück")
        
        if count and count >= Config.MinWeaponsForDualWield then
            cb(count, true)
        else
            cb(count or 0, false)
        end
    else
        -- Fallback: ESX Standard Inventory
        local items = xPlayer.getInventoryItem(weaponName)
        if items then
            local count = items.count or 0
            cb(count, count >= Config.MinWeaponsForDualWield)
        else
            cb(0, false)
        end
    end
end)

-- Admin Command zum Testen von Dual-Wield
RegisterCommand('toggledualwield', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    -- Prüfen ob Admin (optional - kannst du anpassen)
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        local enable = args[1] == 'true' or args[1] == '1'
        TriggerClientEvent('DarkRoses_GangAim:ForceDualWield', source, enable)
        TriggerClientEvent('chat:addMessage', source, {
            color = {0, 255, 0},
            multiline = true,
            args = {"System", "Dual-Wield " .. (enable and "aktiviert" or "deaktiviert")}
        })
    else
        TriggerClientEvent('chat:addMessage', source, {
            color = {255, 0, 0},
            multiline = true,
            args = {"System", "Keine Berechtigung!"}
        })
    end
end, false)

