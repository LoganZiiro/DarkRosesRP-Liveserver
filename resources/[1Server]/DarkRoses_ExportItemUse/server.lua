-- server-side
local ESX = exports['es_extended']:getSharedObject()

-- Item Config (muss mit msk_handcuffs/config.lua übereinstimmen)
local ItemConfig = {
    ankletracker = {
        item = 'ankletracker',
        removeItem = 'ankletracker_key'
    },
    headbag = {
        item = 'headbag',
        removeItem = 'headbag_key'
    },
    tape = {
        item = 'tape',
        removeItem = 'tape_key'
    }
}

-- Hilfsfunktion: Prüft, ob Spieler Item hat
local function hasItem(xPlayer, itemName)
    if not xPlayer then return false end
    local item = xPlayer.getInventoryItem(itemName)
    return item and item.count > 0
end

RegisterServerEvent('msk_handcuffs:server:cuff')
AddEventHandler('msk_handcuffs:server:cuff', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:cuff', source, nil, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:hardcuff')
AddEventHandler('msk_handcuffs:server:hardcuff', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:hardcuff', source, nil, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:uncuff')
AddEventHandler('msk_handcuffs:server:uncuff', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:uncuff', source, nil, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:setAnkletracker')
AddEventHandler('msk_handcuffs:server:setAnkletracker', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then return end
    
    -- Prüfen ob Spieler bereits Ankletracker hat
    local hasAnkletracker = exports.msk_handcuffs:gethasPlayerAnkleTracker({source = targetId})
    
    if hasAnkletracker then
        -- Entfernen - braucht removeItem
        if hasItem(xPlayer, ItemConfig.ankletracker.removeItem) then
            TriggerClientEvent('msk_handcuffs:setAnkletracker', src, targetId)
        else
            TriggerClientEvent('esx:showNotification', src, 'Du brauchst einen ~r~Ankletracker-Schlüssel~s~ um den Tracker zu entfernen!')
        end
    else
        -- Anlegen - braucht item
        if hasItem(xPlayer, ItemConfig.ankletracker.item) then
            TriggerClientEvent('msk_handcuffs:setAnkletracker', src, targetId)
        else
            TriggerClientEvent('esx:showNotification', src, 'Du brauchst einen ~r~Ankletracker~s~!')
        end
    end
end)

RegisterServerEvent('msk_handcuffs:server:setHeadbag')
AddEventHandler('msk_handcuffs:server:setHeadbag', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then return end
    
    -- Prüfen ob Spieler bereits Headbag hat
    local hasHeadbag = exports.msk_handcuffs:gethasPlayerHeadbag({source = targetId})
    
    if hasHeadbag then
        -- Entfernen - braucht removeItem
        if hasItem(xPlayer, ItemConfig.headbag.removeItem) then
            TriggerClientEvent('msk_handcuffs:setHeadbag', src, targetId)
        else
            TriggerClientEvent('esx:showNotification', src, 'Du brauchst einen ~r~Headbag-Schlüssel~s~ um den Sack zu entfernen!')
        end
    else
        -- Anlegen - braucht item
        if hasItem(xPlayer, ItemConfig.headbag.item) then
            TriggerClientEvent('msk_handcuffs:setHeadbag', src, targetId)
        else
            TriggerClientEvent('esx:showNotification', src, 'Du brauchst einen ~r~Headbag~s~!')
        end
    end
end)

RegisterServerEvent('msk_handcuffs:server:setTape')
AddEventHandler('msk_handcuffs:server:setTape', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then return end
    
    -- Prüfen ob Spieler bereits Tape hat
    local hasTape = exports.msk_handcuffs:gethasPlayerTape({source = targetId})
    
    if hasTape then
        -- Entfernen - braucht removeItem
        if hasItem(xPlayer, ItemConfig.tape.removeItem) then
            TriggerClientEvent('msk_handcuffs:setTape', src, targetId)
        else
            TriggerClientEvent('esx:showNotification', src, 'Du brauchst einen ~r~Tape-Schlüssel~s~ um das Klebeband zu entfernen!')
        end
    else
        -- Anlegen - braucht item
        if hasItem(xPlayer, ItemConfig.tape.item) then
            TriggerClientEvent('msk_handcuffs:setTape', src, targetId)
        else
            TriggerClientEvent('esx:showNotification', src, 'Du brauchst ~r~Klebeband~s~!')
        end
    end
end)


