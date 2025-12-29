ESX = exports["es_extended"]:getSharedObject()

-- DEBUG COMMAND: Zeigt Meta-Daten eines Items im Inventar an
RegisterCommand('checkitemdata', function(source, args, rawCommand)
    local src = source
    local itemName = args[1]
    
    if not itemName then
        TriggerClientEvent('chat:addMessage', src, {
            args = {"^1[SHOP]", "Benutzung: /checkitemdata <itemname>"}
        })
        return
    end
    
    local playerItems = exports["tgiann-inventory"]:GetPlayerItems(src)
    
    print("=== CHECKITEMDATA DEBUG ===")
    print("Suche nach Item: " .. itemName)
    
    if playerItems then
        for slot, item in pairs(playerItems) do
            if item and item.name == itemName and item.amount > 0 then
                print("Item gefunden in Slot: " .. slot)
                print("Item Struktur: " .. json.encode(item))
                
                local infoText = "^2[SHOP DEBUG] Item gefunden: ^7" .. item.name .. " ^2(Slot: " .. slot .. ")"
                TriggerClientEvent('chat:addMessage', src, {args = {"", infoText}})
                
                -- Prüfe verschiedene mögliche Metadata-Keys
                local metadataKey = item.info or item.metadata or item.meta or item.data
                
                if metadataKey and type(metadataKey) == "table" then
                    TriggerClientEvent('chat:addMessage', src, {args = {"", "^3Meta-Daten gefunden:"}})
                    for key, value in pairs(metadataKey) do
                        TriggerClientEvent('chat:addMessage', src, {
                            args = {"", "^7  - " .. key .. ": ^5" .. tostring(value)}
                        })
                        print("  Meta: " .. key .. " = " .. tostring(value))
                    end
                else
                    TriggerClientEvent('chat:addMessage', src, {
                        args = {"", "^1Keine Meta-Daten vorhanden oder falsche Struktur!"}
                    })
                    print("Keine Metadata gefunden. Item Keys:")
                    for k, v in pairs(item) do
                        print("  - " .. k .. " = " .. tostring(v))
                    end
                end
                return
            end
        end
        TriggerClientEvent('chat:addMessage', src, {
            args = {"^1[SHOP]", "Item '" .. itemName .. "' nicht im Inventar gefunden!"}
        })
    else
        print("playerItems ist nil!")
    end
end, false)

-- DEBUG COMMAND: Gibt einem Spieler ein Test-Item mit Meta-Daten
RegisterCommand('giveitemtest', function(source, args, rawCommand)
    local src = source
    local itemName = args[1] or 'boosterpack_p01'
    
    print("=== GIVEITEMTEST DEBUG ===")
    print("Versuche Item hinzuzufügen: " .. itemName)
    
    local metadata = getItemMetadata(itemName)
    
    if metadata then
        print("Metadata gefunden: " .. json.encode(metadata))
        TriggerClientEvent('chat:addMessage', src, {
            args = {"^2[SHOP]", "Füge " .. itemName .. " mit Meta-Daten hinzu..."}
        })
        
        -- Versuche verschiedene Syntax-Varianten für tgiann-inventory
        local success = exports["tgiann-inventory"]:AddItem(src, itemName, 1, false, metadata)
        print("AddItem Ergebnis: " .. tostring(success))
        
        TriggerClientEvent('chat:addMessage', src, {
            args = {"^2[SHOP]", "Item hinzugefügt! Prüfe mit /checkitemdata " .. itemName}
        })
    else
        print("Keine Metadata in Config gefunden!")
        TriggerClientEvent('chat:addMessage', src, {
            args = {"^1[SHOP]", "Keine Meta-Daten für " .. itemName .. " in Config gefunden!"}
        })
    end
end, false)

local function resolveMetadataEntry(itemName, itemId)
    if not Config.itemMetadata then
        return nil
    end

    if itemId ~= nil and Config.itemMetadata[itemId] then
        return Config.itemMetadata[itemId]
    end

    if itemName and Config.itemMetadata[itemName] then
        return Config.itemMetadata[itemName]
    end

    return nil
end

-- Hilfsfunktion um Meta-Daten für ein Item zu holen
function getItemMetadata(itemName, itemId)
    local metadataEntry = resolveMetadataEntry(itemName, itemId)

    if metadataEntry then
        local metaConfig = metadataEntry.metadata
        
        -- Prüfe ob es eine Funktion ist (für dynamische/zufällige Werte)
        if type(metaConfig) == "function" then
            return metaConfig()
        else
            -- Statische Meta-Daten (kopiere die Tabelle um Referenzprobleme zu vermeiden)
            local metaCopy = {}
            for k, v in pairs(metaConfig) do
                metaCopy[k] = v
            end
            return metaCopy
        end
    end
    return nil
end

ESX.RegisterServerCallback('my247:getPlayerInventory', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    -- Tgiann-Inventory: Verwende GetPlayerItems Export
    local inventoryRes = {}
    local playerItems = exports["tgiann-inventory"]:GetPlayerItems(source)
    
    if playerItems then
        -- Prüfe verschiedene mögliche Datenstrukturen
        if type(playerItems) == "table" then
            for slot, item in pairs(playerItems) do
                -- Tgiann-Inventory verwendet 'amount' statt 'count'
                if item and item.amount and item.amount > 0 then
                    -- Prüfe ob das Item auf der Blacklist steht
                    local isBlacklisted = false
                    for _, blacklistedItem in ipairs(Config.shopItemBlacklist) do
                        if item.name == blacklistedItem then
                            isBlacklisted = true
                            break
                        end
                    end
                    
                    -- Nur hinzufügen wenn nicht auf der Blacklist
                    if not isBlacklisted then
                        table.insert(inventoryRes, {
                            name = item.name,
                            label = item.label or item.name,
                            count = item.amount,
                        })
                    end
                end
            end
        end
    end
    
    cb(inventoryRes)
end)

ESX.RegisterServerCallback('my247:isSomewhereEmployee', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer ~= nil then
        MySQL.Async.fetchAll('SELECT playername FROM my247_employees WHERE (identifier = @identifier) LIMIT 1', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            if result ~= nil and #result > 0 then
                cb(true)
            else
                cb(false)
            end
        end)
    end

end)


RegisterServerEvent('my247:setadmin')
AddEventHandler('my247:setadmin', function(shopid, coords)

    MySQL.Async.execute('UPDATE my247_stores SET admin_posX = @posX, admin_posY = @posY, admin_posZ = @posZ WHERE id = @id', {
        ['@id'] = shopid,
        ['@posX'] = coords.x,
        ['@posY'] = coords.y,
        ['@posZ'] = coords.z,

    })
end)

RegisterServerEvent('my247:addshop')
AddEventHandler('my247:addshop', function(coords)

    MySQL.Async.execute('INSERT INTO my247_stores (posX, posY, posZ) VALUES (@posX, @posY, @posZ)', {
        ['@posX'] = coords.x,
        ['@posY'] = coords.y,
        ['@posZ'] = coords.z,

    })
end)

RegisterServerEvent('my247:buyItemSystemShop')
AddEventHandler('my247:buyItemSystemShop', function(itemlist, moneyType, price_res, shopID)
    local src = source
    print('[SHOP DEBUG] ============================================')
    print('[SHOP DEBUG] EVENT: my247:buyItemSystemShop wurde aufgerufen!')
    print('[SHOP DEBUG] ShopID: ' .. tostring(shopID))
    print('[SHOP DEBUG] Items: ' .. json.encode(itemlist))
    print('[SHOP DEBUG] ============================================')
    
    if moneyType == 'cash' then -- only for ESX
        moneyType = 'money'
    end
    local price = tonumber(price_res)

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer.getAccount(moneyType).money >= price then
        -- Prüfe zuerst, ob es sich um einen Shop mit DB-Items handelt
        -- Wenn shopID > 0, schaue in der DB nach Items und hole den shop_type
        if shopID and shopID > 0 then
            print('[SHOP DEBUG] ShopID > 0, hole Shop-Daten aus DB...')
            -- Hole Shop-Daten aus der Datenbank
            MySQL.Async.fetchAll('SELECT default_shop_type, (SELECT COUNT(*) FROM my247_shopitems WHERE shopID = @shopID) as itemCount FROM my247_stores WHERE id = @shopID', {
                ['@shopID'] = shopID
            }, function(result)
                if result and result[1] then
                    local itemCount = result[1].itemCount
                    local shopType = result[1].default_shop_type
                    
                    print('[SHOP DEBUG] Shop-Type: ' .. tostring(shopType) .. ' | Items in DB: ' .. itemCount)
                    
                    if itemCount > 0 then
                        print('[SHOP DEBUG] Shop hat ' .. itemCount .. ' Items in der DB - verwende DB-Logik!')
                        -- Shop hat Items in der DB - verwende DB-Logik (Spieler-Shop)
                        handlePlayerShopPurchase(src, shopID, itemlist, moneyType, price, xPlayer)
                    else
                        print('[SHOP DEBUG] Shop hat keine Items in der DB - verwende Config-Logik!')
                        -- Shop hat keine Items in der DB - verwende Config-Logik (SpecialShopType oder Standard-Shop)
                        handleConfigShopPurchase(src, itemlist, moneyType, price, xPlayer, shopType)
                    end
                else
                    print('[SHOP DEBUG] Shop nicht in DB gefunden - verwende Standard Config-Logik!')
                    handleConfigShopPurchase(src, itemlist, moneyType, price, xPlayer, nil)
                end
            end)
        else
            print('[SHOP DEBUG] ShopID = 0 oder nil - verwende Config-Logik!')
            -- Corporate Market oder Standard-Shop ohne Owner
            handleConfigShopPurchase(src, itemlist, moneyType, price, xPlayer, nil)
        end
    else
        TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['not_enough_money'])
    end
end)

function handleConfigShopPurchase(src, itemlist, moneyType, price, xPlayer, shopType)
    print('[SHOP DEBUG] handleConfigShopPurchase gestartet mit shopType: ' .. tostring(shopType))
    
    local canCarryAll = true
    local itemsToAdd = {}
    
    for k, v in pairs(itemlist) do
        local foundItem = false
        print('[SHOP DEBUG] Suche Item mit ID: ' .. v.id)
        
        -- PRIORITÄT 1: Wenn ein spezifischer shopType angegeben ist, suche ZUERST dort
        if shopType and shopType ~= '' and shopType ~= 'default' and Config.specialShopTypes[shopType] then
            print('[SHOP DEBUG] Suche in specialShopTypes[' .. shopType .. ']...')
            for k2, v2 in pairs(Config.specialShopTypes[shopType]) do
                if v.id == v2.id then
                    local canCarry = exports["tgiann-inventory"]:CanCarryItem(src, v2.Item, v.quantity)
                    print('[SHOP DEBUG] Gefunden in specialShopTypes[' .. shopType .. '] - Item: ' .. v2.Item .. ' | Kann tragen: ' .. tostring(canCarry))
                    if not canCarry then
                        canCarryAll = false
                        break
                    end
                    local resolvedId = v2.id or v.id
                    table.insert(itemsToAdd, {item = v2.Item, quantity = v.quantity, label = v2.label, configItemId = resolvedId})
                    v.name = v2.label
                    foundItem = true
                    break
                end
            end
        end
        
        -- PRIORITÄT 2: Suche in ALLEN specialShopTypes (wichtig wenn shopID nicht mitgesendet wurde!)
        if not foundItem then
            print('[SHOP DEBUG] Suche in allen specialShopTypes...')
            for specialType, items in pairs(Config.specialShopTypes) do
                for k2, v2 in pairs(items) do
                    if v.id == v2.id then
                        local canCarry = exports["tgiann-inventory"]:CanCarryItem(src, v2.Item, v.quantity)
                        print('[SHOP DEBUG] Gefunden in specialShopTypes[' .. specialType .. '] - Item: ' .. v2.Item .. ' | Kann tragen: ' .. tostring(canCarry))
                        if not canCarry then
                            canCarryAll = false
                            break
                        end
                        local resolvedId = v2.id or v.id
                        table.insert(itemsToAdd, {item = v2.Item, quantity = v.quantity, label = v2.label, configItemId = resolvedId})
                        v.name = v2.label
                        foundItem = true
                        break
                    end
                end
                if foundItem or not canCarryAll then
                    break
                end
            end
        end
        
        -- PRIORITÄT 3: Suche in corporateMarketItems
        if not foundItem then
            print('[SHOP DEBUG] Suche in corporateMarketItems...')
            for marketType, items in pairs(Config.corporateMarketItems) do
                for k2, v2 in pairs(items) do
                    if v.id == v2.id then
                        local canCarry = exports["tgiann-inventory"]:CanCarryItem(src, v2.Item, v.quantity)
                        print('[SHOP DEBUG] Gefunden in corporateMarketItems[' .. marketType .. '] - Item: ' .. v2.Item .. ' | Kann tragen: ' .. tostring(canCarry))
                        if not canCarry then
                            canCarryAll = false
                            break
                        end
                        local resolvedId = v2.id or v.id
                        table.insert(itemsToAdd, {item = v2.Item, quantity = v.quantity, label = v2.label, configItemId = resolvedId})
                        v.name = v2.label
                        foundItem = true
                        break
                    end
                end
                if foundItem or not canCarryAll then
                    break
                end
            end
        end
        
        -- PRIORITÄT 4: Suche in defaultItems (als letztes!)
        if not foundItem then
            print('[SHOP DEBUG] Suche in defaultItems...')
            for k2, v2 in pairs(Config.defaultItems) do
                if v.id == v2.id then
                    local canCarry = exports["tgiann-inventory"]:CanCarryItem(src, v2.Item, v.quantity)
                    print('[SHOP DEBUG] Gefunden in defaultItems - Item: ' .. v2.Item .. ' | Kann tragen: ' .. tostring(canCarry))
                    if not canCarry then
                        canCarryAll = false
                        break
                    end
                    local resolvedId = v2.id or v.id
                    table.insert(itemsToAdd, {item = v2.Item, quantity = v.quantity, label = v2.label, configItemId = resolvedId})
                    v.name = v2.label
                    foundItem = true
                    break
                end
            end
        end
        
        if not foundItem then
            print('[SHOP DEBUG] WARNUNG: Item mit ID ' .. v.id .. ' wurde NIRGENDS gefunden!')
        end
        
        if not canCarryAll then
            break
        end
    end

    if canCarryAll then
        print('[SHOP DEBUG] Alle Items können getragen werden - füge ' .. #itemsToAdd .. ' Items hinzu')
        payMoney(src, moneyType, price)
        
        for k, v in pairs(itemsToAdd) do
            -- Prüfe ob das Item Meta-Daten haben soll
            local metadata = getItemMetadata(v.item, v.configItemId)
            
            if metadata then
                -- Syntax: AddItem(source, itemName, amount, slot, info)
                exports["tgiann-inventory"]:AddItem(src, v.item, v.quantity, false, metadata)
                print('[SHOP DEBUG] Item mit Metadata hinzugefügt: ' .. v.item .. ' x' .. v.quantity .. ' | Meta: ' .. json.encode(metadata))
            else
                exports["tgiann-inventory"]:AddItem(src, v.item, v.quantity)
                print('[SHOP DEBUG] Item hinzugefügt: ' .. v.item .. ' x' .. v.quantity)
            end
        end
        
        Citizen.Wait(50)
        TriggerClientEvent('my247:msg', src, Translations[Config.Locale]['buy_item'] .. price .. Translations[Config.Locale]['buy_item2'])
    else
        print('[SHOP DEBUG] Kann Items nicht tragen!')
        TriggerClientEvent('my247:msg', src, Translations[Config.Locale]['cannot_carry'])
    end
end

function handlePlayerShopPurchase(src, shopID, itemlist, moneyType, price, xPlayer)
    print('[SHOP DEBUG] handlePlayerShopPurchase gestartet')
    
    local itemsData = {}
    local itemsChecked = 0
    local totalItems = 0
    local canCarryAll = true
    local shouldAbort = false
    
    for k, v in pairs(itemlist) do
        totalItems = totalItems + 1
    end
    
    for k, v in pairs(itemlist) do
        MySQL.Async.fetchAll('SELECT amount, Item, label FROM my247_shopitems WHERE (id = @id) LIMIT 1', {
            ['@id'] = v.id
        }, function(result)
            if result and result[1] then
                local oldamount = result[1].amount
                local newamount = oldamount - v.quantity

                if oldamount >= v.quantity then
                    local canCarry = exports["tgiann-inventory"]:CanCarryItem(src, result[1].Item, v.quantity)
                    print('[SHOP DEBUG] DB Item Check - Item: ' .. result[1].Item .. ' | Menge: ' .. v.quantity .. ' | Kann tragen: ' .. tostring(canCarry))
                    if not canCarry then
                        canCarryAll = false
                        shouldAbort = true
                    else
                        table.insert(itemsData, {
                            id = v.id,
                            itemName = result[1].Item,
                            label = result[1].label,
                            quantity = v.quantity,
                            newamount = newamount
                        })
                    end
                else
                    shouldAbort = true
                    print('[SHOP DEBUG] Nicht genug Items im Shop!')
                end
            else
                shouldAbort = true
                print('[SHOP DEBUG] Item nicht in DB gefunden!')
            end
            
            itemsChecked = itemsChecked + 1
        end)
    end

    while itemsChecked < totalItems do
        Citizen.Wait(10)
    end
    
    print('[SHOP DEBUG] DB Check abgeschlossen. shouldAbort: ' .. tostring(shouldAbort) .. ' | canCarryAll: ' .. tostring(canCarryAll))

    if not shouldAbort and canCarryAll then
        print('[SHOP DEBUG] Füge DB Items hinzu...')
        for k, v in pairs(itemsData) do
            -- Prüfe ob das Item Meta-Daten haben soll
            local metadata = getItemMetadata(v.itemName, v.id)
            
            if metadata then
                -- Syntax: AddItem(source, itemName, amount, slot, info)
                exports["tgiann-inventory"]:AddItem(src, v.itemName, v.quantity, false, metadata)
                print('[SHOP DEBUG] DB Item mit Metadata hinzugefügt: ' .. v.itemName .. ' x' .. v.quantity .. ' | Meta: ' .. json.encode(metadata))
            else
                exports["tgiann-inventory"]:AddItem(src, v.itemName, v.quantity)
                print('[SHOP DEBUG] DB Item hinzugefügt: ' .. v.itemName .. ' x' .. v.quantity)
            end
            
            MySQL.Async.execute('UPDATE my247_shopitems SET amount = @newamount WHERE id = @id', {
                ['@newamount'] = v.newamount,
                ['@id'] = v.id
            })
            
            for k2, v2 in pairs(itemlist) do
                if v2.id == v.id then
                    v2.name = v.label
                    break
                end
            end
        end
        
        payMoney(src, moneyType, price)
        addRevenue(shopID, price)
        addLogEntry(shopID, itemlist, price, xPlayer.identifier)
        TriggerClientEvent('my247:msg', src, Translations[Config.Locale]['buy_item'] .. price .. Translations[Config.Locale]['buy_item2'])
        print('[SHOP DEBUG] Spieler-Shop Kauf erfolgreich!')
    elseif not canCarryAll then
        print('[SHOP DEBUG] Spieler kann Items nicht tragen!')
        TriggerClientEvent('my247:msg', src, Translations[Config.Locale]['cannot_carry'])
    end
end

-- buy item
RegisterServerEvent('my247:buyItem')
AddEventHandler('my247:buyItem', function(shopID, itemlist, moneyType, price_res)
    print('[SHOP DEBUG] ============================================')
    print('[SHOP DEBUG] EVENT: my247:buyItem wurde aufgerufen!')
    print('[SHOP DEBUG] ShopID: ' .. tostring(shopID))
    print('[SHOP DEBUG] ============================================')
    local src = source
    local shouldAbort = false
    if moneyType == 'cash' then -- only for ESX
        moneyType = 'money'
    end
    local price = tonumber(price_res)

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer.getAccount(moneyType).money >= price then
        -- Erst alle Items aus der DB holen und CanCarry prüfen
        local itemsData = {}
        local itemsChecked = 0
        local totalItems = 0
        local canCarryAll = true
        
        -- Zähle wie viele Items wir haben
        for k, v in pairs(itemlist) do
            totalItems = totalItems + 1
        end
        
        for k, v in pairs(itemlist) do
            MySQL.Async.fetchAll('SELECT amount, Item, label FROM my247_shopitems WHERE (id = @id) LIMIT 1', {
                ['@id'] = v.id
            }, function(result)
                if result and result[1] then
                    local oldamount = result[1].amount
                    local newamount = oldamount - v.quantity

                    if oldamount >= v.quantity then
                        -- Prüfe ob der Spieler das Item tragen kann
                        local canCarry = exports["tgiann-inventory"]:CanCarryItem(src, result[1].Item, v.quantity)
                        print('[SHOP DEBUG] CanCarry Check - Item: ' .. result[1].Item .. ' | Menge: ' .. v.quantity .. ' | Kann tragen: ' .. tostring(canCarry))
                        if not canCarry then
                            canCarryAll = false
                            shouldAbort = true
                            print('[SHOP DEBUG] Spieler kann Item nicht tragen!')
                        else
                            table.insert(itemsData, {
                                id = v.id,
                                itemName = result[1].Item,
                                label = result[1].label,
                                quantity = v.quantity,
                                newamount = newamount
                            })
                            print('[SHOP DEBUG] Item zu itemsData hinzugefügt: ' .. result[1].Item)
                        end
                    else
                        shouldAbort = true
                        print('[SHOP DEBUG] Nicht genug Items im Shop vorrätig!')
                    end
                else
                    shouldAbort = true
                    print('[SHOP DEBUG] Item nicht in DB gefunden!')
                end
                
                itemsChecked = itemsChecked + 1
            end)
        end

        -- Warte bis alle Items gecheckt wurden
        while itemsChecked < totalItems do
            Citizen.Wait(10)
        end
        
        print('[SHOP DEBUG] Alle Items gecheckt. shouldAbort: ' .. tostring(shouldAbort) .. ' | canCarryAll: ' .. tostring(canCarryAll) .. ' | itemsData Count: ' .. #itemsData)

        if not shouldAbort and canCarryAll then
            print('[SHOP DEBUG] Starte Item-Vergabe...')
            -- Jetzt alle Items hinzufügen und DB updaten
            for k, v in pairs(itemsData) do
                -- Prüfe ob das Item Meta-Daten haben soll
                local metadata = getItemMetadata(v.itemName, v.id)
                
                if metadata then
                    -- Syntax: AddItem(source, itemName, amount, slot, info)
                    exports["tgiann-inventory"]:AddItem(src, v.itemName, v.quantity, false, metadata)
                    print('[SHOP DEBUG] Item mit Metadata hinzugefügt: ' .. v.itemName .. ' x' .. v.quantity .. ' | Meta: ' .. json.encode(metadata))
                else
                    exports["tgiann-inventory"]:AddItem(src, v.itemName, v.quantity)
                    print('[SHOP DEBUG] Item hinzugefügt: ' .. v.itemName .. ' x' .. v.quantity)
                end
                
                MySQL.Async.execute('UPDATE my247_shopitems SET amount = @newamount WHERE id = @id', {
                    ['@newamount'] = v.newamount,
                    ['@id'] = v.id
                })
                
                -- edit data for the log
                for k2, v2 in pairs(itemlist) do
                    if v2.id == v.id then
                        v2.name = v.label
                        break
                    end
                end
            end
            
            payMoney(src, moneyType, price)
            addRevenue(shopID, price)

            addLogEntry(shopID, itemlist, price, xPlayer.identifier)
            TriggerClientEvent('my247:msg', src, Translations[Config.Locale]['buy_item'] .. price .. Translations[Config.Locale]['buy_item2'])
            print('[SHOP DEBUG] Kauf erfolgreich abgeschlossen!')
        elseif not canCarryAll then
            print('[SHOP DEBUG] Kauf abgebrochen - Kann Items nicht tragen')
            TriggerClientEvent('my247:msg', src, Translations[Config.Locale]['cannot_carry'])
        elseif shouldAbort then
            print('[SHOP DEBUG] Kauf abgebrochen - shouldAbort ist true')
        end
    else
        TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['not_enough_money'])
    end
end)

-- fetch stores
ESX.RegisterServerCallback('my247:fetchAllStores', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local allStores = {}
    if xPlayer ~= nil then
        MySQL.Async.fetchAll('SELECT * FROM my247_stores', {}, 
        function(result)
            
            for k, v in pairs(result) do
                if v.owner ~= nil and v.owner == xPlayer.identifier then
                    -- print(v.owner)
                    -- print(xPlayer.identifier)
                    v.isOwner = true
                    table.insert(allStores, v)
                else
                    table.insert(allStores, v)
                end
            end

            cb(allStores)

        end)
    end


end)

-- fetch current store data
ESX.RegisterServerCallback('my247:fetchItemsFromShop_Customer', function(source, cb, shopID)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll('SELECT * FROM my247_shopitems WHERE shopID = @shopID', {
        ['@shopID'] = shopID,
    }, function(result)
        
        cb(result)
    
    end)

end)


-- function sortByKey()
--     return function(a, b)
--         return a > b
--     end
-- end

--  currently unused
-- ESX.RegisterServerCallback('my247:fetchRevenueData', function(source, cb, shopID)
--     local xPlayer = ESX.GetPlayerFromId(source)

--     local _currentRevenue = 0
--     local _totalRevenue = 0
--     MySQL.Async.fetchAll('SELECT currentRevenue, totalRevenue FROM my247_stores WHERE id = @shopID', {
--         ['@shopID'] = shopID,
--     }, function(result)
        
--         _currentRevenue = result[1].currentRevenue
--         _totalRevenue = result[1].totalRevenue
--         cb(_currentRevenue, _totalRevenue)

--     end)

-- end)

ESX.RegisterServerCallback('my247:fetchStoreData', function(source, cb, shopID)

    local xPlayer = ESX.GetPlayerFromId(source)

    local _currentRevenue = 0
    local _totalRevenue = 0
    local receivedRevenue = false
    MySQL.Async.fetchAll('SELECT currentRevenue, totalRevenue FROM my247_stores WHERE id = @shopID', {
        ['@shopID'] = shopID,
    }, function(result)
        
        _currentRevenue = result[1].currentRevenue
        -- print(_currentRevenue)
        _totalRevenue = result[1].totalRevenue
        receivedRevenue = true

    end)

    local shopItems = {}
    local receivedShopItems = false
    MySQL.Async.fetchAll('SELECT * FROM my247_shopitems WHERE shopID = @shopID', {
        ['@shopID'] = shopID,
    }, function(result)
        
        shopItems = result
        receivedShopItems = true
    
    end)

    local employees = {}
    local receivedEmployees = false
    MySQL.Async.fetchAll('SELECT * FROM my247_employees WHERE shopID = @shopID', {
        ['@shopID'] = shopID,
    }, function(result)
        for k, v in pairs(result) do
            -- print('check p from id')
            -- print(ESX.GetPlayerFromIdentifier(v.identifier))
            if ESX.GetPlayerFromIdentifier(v.identifier) ~= '' then
                v.status = 'Online'
            else
                v.status = 'Offline'
            end
        end

        employees = result
        receivedEmployees = true
    
    end)

    local logEntries = {}
    local receivedLog = false
    MySQL.Async.fetchAll('SELECT * FROM my247_log WHERE shopID = @shopID ORDER BY id DESC LIMIT 20', {
        ['@shopID'] = shopID,
    }, function(result)
        for k, v in pairs(result) do
            local decodedItems = json.decode(v.itemsPurchased)
            v.itemsPurchased = decodedItems
        end
        logEntries = result
        receivedLog = true
    end)

    local receivedTopProducts = false
    local popularItemsTop3 = {}
    local lastPurchases = {}
    MySQL.Async.fetchAll('SELECT * FROM my247_log WHERE shopID = @shopID ORDER BY id DESC LIMIT 20', {
        ['@shopID'] = shopID
    }, function(result)
        
        if result ~= nil and #result > 0 then
            local totalItems = 0
            local popularItems = {}


            for k, v in pairs(result) do
                local itemList = json.decode(v.itemsPurchased)
                for k2, v2 in pairs(itemList) do
                    totalItems = totalItems + v2.quantity
                    if popularItems[v2.name] == nil then

                        popularItems[v2.name] = v2.quantity
                    else

                        popularItems[v2.name] = popularItems[v2.name] + v2.quantity
                    end
                    
                end
                table.insert(lastPurchases, v)
            end

            local keys = {}
            for key in pairs(popularItems) do
                table.insert(keys, key)
            end

            table.sort(keys, function(a, b)
                return popularItems[a] > popularItems[b]
            end)

            local finalList = {}
            -- print('prepare final list')
            -- print(#popularItems)
            for i=1, 3, 1 do
                if keys[i] ~= nil and popularItems[keys[i]] ~= nil then
                    finalList[keys[i]] = popularItems[keys[i]]
                -- else
                --     finalList[1] = nil
                --     finalList[2] = nil
                --     finalList[3] = nil
                end
            end
            -- if #popularItems >= 3 then
            --     print('case 1')
            --     for i=1, 3, 1 do
            --         finalList[keys[i]] = popularItems[keys[i]]
            --     end
            -- else
            --     print('case 2')
            --     for i=1, #popularItems, 1 do
            --         finalList[keys[i]] = popularItems[keys[i]]
            --     end  
            -- end

            for k, v in pairs(finalList) do
                local percentage = (v/totalItems) * 100
                local percentageRound = math.round(percentage, 2)
                table.insert(popularItemsTop3, {itemName = k, popularity = percentageRound})
                -- print(k ..' ' .. v)
            end

            local lastPopularity
            for k, v in pairs(popularItemsTop3) do
                if lastPopularity == nil or v.popularity > lastPopularity then
                    -- bigger one
                end
            end


            -- for i=1, 3, 1 do
            --     table.insert(popularItemsTop3, {itemName = v2.name, popularity = math.floor(po)})
            -- end
            -- table.sort(popularItemsTop3, sortByKey())
            Citizen.Wait(50)
            -- print(json.encode(popularItemsTop3))
            -- print(#popularItemsTop3)
            -- print('total: ' .. totalItems)
        end
        receivedTopProducts = true
    end)


    local availablePlayers = {}
    local xPlayers = ESX.GetPlayers()
    for i=1, #xPlayers, 1 do
        local xPlayerTarget = ESX.GetPlayerFromId(xPlayers[i])

       if xPlayerTarget ~= nil and xPlayerTarget.source ~= xPlayer.source then  
            table.insert(availablePlayers, {
                source = xPlayerTarget.source,
                -- name = xPlayerTarget.firstname .. ' ' .. xPlayerTarget.lastname,
                name = xPlayerTarget.name,
                identifier = xPlayerTarget.identifier,
            })
       end
   end

    while not receivedShopItems or not receivedEmployees or not receivedLog or not receivedRevenue or not receivedTopProducts do
        Wait(15)
    end
    local inventoryRes = {}
    if Config.useOxInventory then
        local oxInv = exports.ox_inventory:GetInventoryItems(source)
        -- print(inventoryRes)
        -- print(json.encode(inventoryRes))
        for k, v in pairs(oxInv) do
            table.insert(inventoryRes, {
                name = v.name,
                label = v.label,
                count = v.count,
            })
            -- print(k .. '  ' .. v.name) 

        end
    else
        -- Tgiann-Inventory: Verwende GetPlayerItems Export
        local playerItems = exports["tgiann-inventory"]:GetPlayerItems(source)
        
        if playerItems then
            -- Prüfe verschiedene mögliche Datenstrukturen
            if type(playerItems) == "table" then
                for slot, item in pairs(playerItems) do
                    -- Tgiann-Inventory verwendet 'amount' statt 'count'
                    if item and item.amount and item.amount > 0 then
                        -- Prüfe ob das Item auf der Blacklist steht
                        local isBlacklisted = false
                        for _, blacklistedItem in ipairs(Config.shopItemBlacklist) do
                            if item.name == blacklistedItem then
                                isBlacklisted = true
                                break
                            end
                        end
                        
                        -- Nur hinzufügen wenn nicht auf der Blacklist
                        if not isBlacklisted then
                            table.insert(inventoryRes, {
                                name = item.name,
                                label = item.label or item.name,
                                count = item.amount,
                            })
                        end
                    end
                end
            end
        end
        
    end

    cb(shopItems, employees, logEntries, _currentRevenue, _totalRevenue, inventoryRes, availablePlayers, popularItemsTop3, xPlayer.name)


end)


RegisterServerEvent('my247:buyStore')
AddEventHandler('my247:buyStore', function(shopID, price)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer.getMoney() >= price then

        payMoney(source, 'cash', price)

        MySQL.Async.execute('UPDATE my247_stores SET owner = @owner, ownerName = @ownerName WHERE id = @id', {
            ['@owner'] = xPlayer.identifier,
            ['@ownerName'] = xPlayer.name,
            ['@id'] = shopID,
        })

        MySQL.Async.execute('INSERT INTO my247_employees (shopID, identifier, playername, rank, rankOrder) VALUES (@shopID, @identifier, @playername, @rank, @rankOrder) ', {
            ['@shopID'] = shopID,
            ['@identifier'] = xPlayer.identifier,
            ['@playername'] = xPlayer.name,
            ['@rank'] = 'Owner',
            ['@rankOrder'] = 1,
        })
        
        TriggerClientEvent('my247:refresh', -1)
        TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['shop_purchased'] .. price .. Translations[Config.Locale]['shop_purchased2'])
    else
        TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['not_enough_money'])
    end
end)



RegisterServerEvent('my247:sellStore')
AddEventHandler('my247:sellStore', function(shopID, price)
    local xPlayer = ESX.GetPlayerFromId(source)
    xPlayer.addMoney(price)

    MySQL.Async.execute('UPDATE my247_stores SET owner = @owner, ownerName = @ownerName WHERE id = @id', {
        ['@owner'] = '',
        ['@ownerName'] = '',
        ['@id'] = shopID,
    })

    -- do full cleanup
    cleanUpDelete(shopID)
    TriggerClientEvent('my247:refresh', -1)
    TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['shop_sold'] .. price .. Translations[Config.Locale]['shop_sold2'])

end)


-- employee management
ESX.RegisterServerCallback('my247:isEmployee', function(source, cb, shopID)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll('SELECT playername FROM my247_employees WHERE (shopID = @shopID AND identifier = @identifier) LIMIT 1', {
        ['@shopID'] = shopID, 
        ['@identifier'] = xPlayer.identifier
    }, function(result)
        print(json.encode(result))
        if result ~= nil and #result > 0 then
            cb(true)
        else
            cb(false)
        end
    end)

end)

RegisterServerEvent('my247:hireEmployee')
AddEventHandler('my247:hireEmployee', function(shopID, targetSource, rank)
    local targetPlayer = ESX.GetPlayerFromId(targetSource)
    local targetPlayerName = targetPlayer.name
    
    MySQL.Async.execute('INSERT INTO my247_employees (shopID, identifier, playername, rank) VALUES (@shopID, @identifier, @playername, @rank)', {
        ['@shopID'] = shopID,
        ['@identifier'] = targetPlayer.identifier,
        ['@playername'] = targetPlayerName,
        ['@rank'] = 'Starter', -- default rank here
    })

    TriggerClientEvent('my247:msg', targetPlayer.source, Translations[Config.Locale]['hired'])
end)

RegisterServerEvent('my247:fireEmployee')
AddEventHandler('my247:fireEmployee', function(shopID, targetIdentifier)
    MySQL.Async.execute('DELETE FROM my247_employees WHERE (shopID = @shopID AND identifier = @identifier) LIMIT 1', {
        ['@shopID'] = shopID,
        ['@identifier'] = targetIdentifier,
    })

end)

RegisterServerEvent('my247:editEmployee')
AddEventHandler('my247:editEmployee', function(shopID, targetIdentifier, newRank, newRankID)
    MySQL.Async.execute('UPDATE my247_employees SET rank = @rank, rankOrder = @rankOrder WHERE shopID = @shopID AND identifier = @identifier LIMIT 1', {
        ['@shopID'] = shopID,
        ['@identifier'] = targetIdentifier,
        ['@rank'] = newRank,
        ['@rankOrder'] = newRankID,
    })
end)
-- employee management end


--deposit/withdraw
RegisterNetEvent('my247:deposit')
AddEventHandler('my247:deposit', function(shopID, amount)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer.getMoney() >= amount then
        MySQL.Async.fetchAll('SELECT currentRevenue FROM my247_stores WHERE id = @shopID LIMIT 1', {
            ['@shopID'] = shopID,
        },
        function(result)
            local currentAmount = result[1].currentRevenue
            local newAmount = currentAmount + amount

            xPlayer.removeMoney(amount)

            -- print('should change to ' .. newAmount)
            MySQL.Async.execute('UPDATE my247_stores SET currentRevenue = @newRevenue WHERE id = @shopID', {
                ['@shopID'] = shopID,
                ['@newRevenue'] = newAmount,
            })
        end)
    else
        TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['not_enough_money'])
    end

end)

function addRevenue(shopID, amount)
    MySQL.Async.fetchAll('SELECT currentRevenue, totalRevenue FROM my247_stores WHERE id = @shopID LIMIT 1', {
        ['@shopID'] = shopID,
    },
    function(result)
        local currentAmount = result[1].currentRevenue
        local totalAmount = result[1].totalRevenue
        local newAmount = currentAmount + amount
        local newTotalAmount = totalAmount + amount


        MySQL.Async.execute('UPDATE my247_stores SET currentRevenue = @newRevenue, totalRevenue = @newTotal WHERE id = @shopID', {
            ['@shopID'] = shopID,
            ['@newRevenue'] = newAmount,
            ['@newTotal'] = newTotalAmount,
        })
    end)

end

RegisterNetEvent('my247:withdraw')
AddEventHandler('my247:withdraw', function(shopID, amount)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll('SELECT currentRevenue FROM my247_stores WHERE id = @shopID LIMIT 1', {
        ['@shopID'] = shopID,
    },
    function(result)
        local currentAmount = result[1].currentRevenue
        if currentAmount >= amount then -- double check to avoid bug-abuse
            local newAmount = currentAmount - amount

            print('should change to ' .. newAmount)
            MySQL.Async.execute('UPDATE my247_stores SET currentRevenue = @newRevenue WHERE id = @shopID', {
                ['@shopID'] = shopID,
                ['@newRevenue'] = newAmount,
            })

            xPlayer.addMoney(amount)
        end
    end)

end)

-- deposit/withdraw end

-- store items
RegisterServerEvent('my247:addStoreItem')
AddEventHandler('my247:addStoreItem', function(shopID, itemName, itemLabel, itemDescription, itemCategory, itemsInStock, itemPrice)


    local xPlayer = ESX.GetPlayerFromId(source)

    -- xPlayer.removeInventoryItem(itemname, itemsInStock)
    -- print('TRIGGERED EVENT')

    -- print(shopID)
    -- print(itemName)
    -- print(itemLabel)
    -- print(itemsInStock)
    -- print(itemPrice)

    -- Tgiann-Inventory: Prüfe Itemanzahl
    local playerItemCount = exports["tgiann-inventory"]:GetItemCount(source, itemName)
    
    if playerItemCount and playerItemCount >= itemsInStock then

        MySQL.Async.fetchAll('SELECT * FROM my247_shopitems WHERE shopID = @shopID', {
            ['@shopID'] = shopID
        }, function(result)
            if result ~= nil and #result > 0 then
                for k, v in pairs(result) do
                    -- print(v.Item .. ' c to ' .. itemName)
                    if tostring(v.Item) == tostring(itemName) then
                        -- print('change amount')
                        -- change amount
                        local newAmount = v.amount + itemsInStock
                        MySQL.Async.execute('UPDATE my247_shopitems SET amount = @newamount WHERE (shopID = @shopID AND item = @itemname)', {
                            ['@shopID'] = shopID,
                            ['@itemname'] = itemName,
                            ['@newamount'] = newAmount,
                        })
                    elseif k == #result then
                        -- print('creare new #2')
                        -- create new
                        MySQL.Async.execute('INSERT INTO my247_shopitems (shopID, item, label, amount, price, description, category) VALUES (@shopID, @item, @label, @amount, @price, @description, @category)', {
                            ['@shopID'] = shopID,
                            ['@item'] = itemName,
                            ['@label'] = itemLabel,
                            ['@amount'] = itemsInStock,
                            ['@price'] = itemPrice,
                            ['@description'] = itemDescription,
                            ['@category'] = itemCategory,
                        })
                    end
                end
            else
                -- print('try to create new')
                -- create new
                MySQL.Async.execute('INSERT INTO my247_shopitems (shopID, item, label, amount, price, description, category) VALUES (@shopID, @item, @label, @amount, @price, @description, @category)', {
                    ['@shopID'] = shopID,
                    ['@item'] = itemName,
                    ['@label'] = itemLabel,
                    ['@amount'] = itemsInStock,
                    ['@price'] = itemPrice,
                    ['@description'] = itemDescription,
                    ['@category'] = itemCategory,
                })
            end
        end)
        -- Tgiann-Inventory: Entferne Items
        exports["tgiann-inventory"]:RemoveItem(source, itemName, itemsInStock)
        TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['item_stored'])
    else
        TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['item_notenough'])
    end

end)

RegisterServerEvent('my247:changeItemPrice')
AddEventHandler('my247:changeItemPrice', function(shopID, itemname, newprice)
    MySQL.Async.execute('UPDATE my247_shopitems SET price = @newprice WHERE (shopID = @shopID AND item = @itemname)', {
        ['@shopID'] = shopID,
        ['@itemname'] = itemname,
        ['@newprice'] = newprice,
    })
    -- print('price changed.')
end)

RegisterServerEvent('my247:updateItem')
AddEventHandler('my247:updateItem', function(shopID, itemName, itemLabel, itemDescription, itemPrice, itemsInStock)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll('SELECT amount FROM my247_shopitems WHERE (shopID = @shopID AND item = @itemname) LIMIT 1', {
        ['@shopID'] = shopID,
        ['@itemname'] = itemName,
    }, function(result)
        if result ~= nil and result[1].amount ~= nil then
            if result[1].amount == itemsInStock then
                MySQL.Async.execute('UPDATE my247_shopitems SET label = @newlabel, description = @newdescription, price = @newprice, amount = @newiteminstock WHERE (shopID = @shopID AND item = @itemname)', {
                    ['@shopID'] = shopID,
                    ['@itemname'] = itemName,
                    ['@newlabel'] = itemLabel,
                    ['@newdescription'] = itemDescription,
                    ['@newprice'] = itemPrice,
                    ['@newiteminstock'] = itemsInStock,
                })
            elseif itemsInStock > result[1].amount then
                local missingItemCount = itemsInStock - result[1].amount
                -- Tgiann-Inventory: Prüfe Itemanzahl
                local playerItemCount = exports["tgiann-inventory"]:GetItemCount(source, itemName)
                if playerItemCount and playerItemCount >= missingItemCount then
                    -- Tgiann-Inventory: Entferne Items
                    exports["tgiann-inventory"]:RemoveItem(source, itemName, missingItemCount)
                    MySQL.Async.execute('UPDATE my247_shopitems SET label = @newlabel, description = @newdescription, price = @newprice, amount = @newiteminstock WHERE (shopID = @shopID AND item = @itemname)', {
                        ['@shopID'] = shopID,
                        ['@itemname'] = itemName,
                        ['@newlabel'] = itemLabel,
                        ['@newdescription'] = itemDescription,
                        ['@newprice'] = itemPrice,
                        ['@newiteminstock'] = itemsInStock,
                    })
                else
                    TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['item_notenough'])
                end
            elseif itemsInStock < result[1].amount then
                local toomuchItemCount = result[1].amount - itemsInStock
                -- Prüfe ob der Spieler die Items tragen kann
                local canCarry = exports["tgiann-inventory"]:CanCarryItem(source, itemName, toomuchItemCount)
                if canCarry then
                    exports["tgiann-inventory"]:AddItem(source, itemName, toomuchItemCount)
                    MySQL.Async.execute('UPDATE my247_shopitems SET label = @newlabel, description = @newdescription, price = @newprice, amount = @newiteminstock WHERE (shopID = @shopID AND item = @itemname)', {
                        ['@shopID'] = shopID,
                        ['@itemname'] = itemName,
                        ['@newlabel'] = itemLabel,
                        ['@newdescription'] = itemDescription,
                        ['@newprice'] = itemPrice,
                        ['@newiteminstock'] = itemsInStock,
                    })
                else
                    TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['cannot_carry'])
                end
            end


        end
    
    end)

end)

RegisterServerEvent('my247:removeItemFromShop')
AddEventHandler('my247:removeItemFromShop', function(shopID, itemName, amountLeft)
    local xPlayer = ESX.GetPlayerFromId(source)
    print('remove ' .. itemName)
    
    -- Prüfe ob der Spieler die Items tragen kann
    local canCarry = exports["tgiann-inventory"]:CanCarryItem(source, itemName, amountLeft)
    if canCarry then
        MySQL.Async.execute('DELETE FROM my247_shopitems WHERE (shopID = @shopID AND label = @itemname)', {
            ['@shopID'] = shopID,
            ['@itemname'] = itemName,
        })
        exports["tgiann-inventory"]:AddItem(source, itemName, amountLeft)
        TriggerClientEvent('my247:msg', xPlayer.source, '~g~Item removed from shop and you got your items back!')
    else
        TriggerClientEvent('my247:msg', xPlayer.source, Translations[Config.Locale]['cannot_carry'])
    end
end)

--

-- log
ESX.RegisterServerCallback('my247:fetchLastLogEntries', function(source, cb, shopID)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll('SELECT * FROM my247_log WHERE shopID = @shopID LIMIT 20', {
        ['@shopID'] = shopID,
    }, function(result)
        cb(result)
    end)

end)


-- log end


function payMoney(_source, account, amount)
    local xPlayer = ESX.GetPlayerFromId(_source)
    if account == 'money' then
        xPlayer.removeMoney(amount)
    elseif account == 'bank' then
        xPlayer.removeAccountMoney('bank', amount)
    elseif account == 'black_money' then
        xPlayer.removeAccountMoney('black_money', amount)
    end

end 