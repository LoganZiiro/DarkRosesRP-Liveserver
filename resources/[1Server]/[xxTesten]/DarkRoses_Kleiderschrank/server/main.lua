local ESX = exports["es_extended"]:getSharedObject()

-- Aktuelles Skin vom Spieler abrufen
-- Die Skin-Daten werden direkt vom Client gesendet, da tgiann-clothing die Daten lokal verwaltet
RegisterNetEvent('DarkRoses:Wardrobe:RequestSaveOutfit')
AddEventHandler('DarkRoses:Wardrobe:RequestSaveOutfit', function(outfitName, skinData)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        TriggerClientEvent('esx:showNotification', source, '~r~Fehler: Spieler nicht gefunden')
        return
    end
    
    local identifier = xPlayer.identifier
    
    -- Prüfen ob maximale Anzahl erreicht
    MySQL.query('SELECT COUNT(*) as count FROM darkroses_wardrobe WHERE identifier = ?', {identifier}, function(result)
        if result and result[1] and result[1].count >= Config.MaxOutfits then
            TriggerClientEvent('esx:showNotification', source, '~r~Du hast bereits die maximale Anzahl von ' .. Config.MaxOutfits .. ' Outfits erreicht')
            return
        end
        
        -- Outfit speichern
        local skinJson = json.encode(skinData)
        MySQL.insert('INSERT INTO darkroses_wardrobe (identifier, name, skin_data, created_at) VALUES (?, ?, ?, NOW())', {
            identifier,
            outfitName,
            skinJson
        }, function(insertId)
            if insertId then
                TriggerClientEvent('esx:showNotification', source, '~g~Outfit "' .. outfitName .. '" wurde gespeichert')
            else
                TriggerClientEvent('esx:showNotification', source, '~r~Fehler beim Speichern in der Datenbank')
            end
        end)
    end)
end)

-- Outfit speichern (Legacy Callback - wird nicht mehr verwendet, aber für Kompatibilität behalten)
ESX.RegisterServerCallback('DarkRoses:Wardrobe:SaveOutfit', function(source, cb, outfitName, skinData)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false, 'Spieler nicht gefunden')
        return
    end
    
    local identifier = xPlayer.identifier
    
    -- Prüfen ob maximale Anzahl erreicht
    MySQL.query('SELECT COUNT(*) as count FROM darkroses_wardrobe WHERE identifier = ?', {identifier}, function(result)
        if result and result[1] and result[1].count >= Config.MaxOutfits then
            cb(false, 'Du hast bereits die maximale Anzahl von ' .. Config.MaxOutfits .. ' Outfits erreicht')
            return
        end
        
        -- Outfit speichern
        local skinJson = json.encode(skinData)
        MySQL.insert('INSERT INTO darkroses_wardrobe (identifier, name, skin_data, created_at) VALUES (?, ?, ?, NOW())', {
            identifier,
            outfitName,
            skinJson
        }, function(insertId)
            if insertId then
                cb(true, 'Outfit gespeichert')
            else
                cb(false, 'Fehler beim Speichern in der Datenbank')
            end
        end)
    end)
end)

-- Aktuelles Skin vom Spieler abrufen
-- tgiann-clothing speichert die Skin-Daten in der users Tabelle
ESX.RegisterServerCallback('DarkRoses:Wardrobe:GetPlayerSkin', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        print('^1[Wardrobe Server] Spieler nicht gefunden')
        cb(nil)
        return
    end
    
    print('^2[Wardrobe Server] Suche Skin für Identifier:', xPlayer.identifier)
    
    -- tgiann-clothing speichert die Skin-Daten in der users Tabelle in der Spalte "skin"
    MySQL.query('SELECT skin FROM users WHERE identifier = ?', {xPlayer.identifier}, function(result)
        if result and result[1] and result[1].skin and result[1].skin ~= '' then
            print('^2[Wardrobe Server] Skin-Daten gefunden')
            
            local success, decoded = pcall(function() return json.decode(result[1].skin) end)
            if success and decoded then
                print('^2[Wardrobe Server] Skin-Daten erfolgreich dekodiert')
                cb(decoded)
            else
                print('^1[Wardrobe Server] Fehler beim Dekodieren der Skin-Daten')
                cb(nil)
            end
        else
            print('^1[Wardrobe Server] Keine Skin-Daten in Datenbank gefunden')
            print('^3[Wardrobe Server] Hinweis: Bitte speichere dein Outfit zuerst im Kleidungsgeschäft')
            cb(nil)
        end
    end)
end)

-- Alle Outfits eines Spielers abrufen
ESX.RegisterServerCallback('DarkRoses:Wardrobe:GetOutfits', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb({})
        return
    end
    
    local identifier = xPlayer.identifier
    
    MySQL.query('SELECT id, name, created_at FROM darkroses_wardrobe WHERE identifier = ? ORDER BY created_at DESC', {identifier}, function(result)
        if result then
            cb(result)
        else
            cb({})
        end
    end)
end)

-- Einzelnes Outfit abrufen
ESX.RegisterServerCallback('DarkRoses:Wardrobe:GetOutfit', function(source, cb, outfitId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(nil)
        return
    end
    
    local identifier = xPlayer.identifier
    
    MySQL.query('SELECT * FROM darkroses_wardrobe WHERE id = ? AND identifier = ?', {outfitId, identifier}, function(result)
        if result and result[1] then
            cb(result[1])
        else
            cb(nil)
        end
    end)
end)

-- Outfit löschen
RegisterNetEvent('DarkRoses:Wardrobe:DeleteOutfit')
AddEventHandler('DarkRoses:Wardrobe:DeleteOutfit', function(outfitId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return
    end
    
    local identifier = xPlayer.identifier
    
    MySQL.query('DELETE FROM darkroses_wardrobe WHERE id = ? AND identifier = ?', {outfitId, identifier}, function(result)
        if result then
            TriggerClientEvent('esx:showNotification', source, 'Outfit wurde gelöscht')
        end
    end)
end)

-- Beim Löschen eines Charakters alle Outfits löschen
AddEventHandler('esx:playerDropped', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local identifier = xPlayer.identifier
        MySQL.query('DELETE FROM darkroses_wardrobe WHERE identifier = ?', {identifier})
    end
end)

