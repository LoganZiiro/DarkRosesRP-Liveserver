
ESX = exports["es_extended"]:getSharedObject()

local function usingTgiann()
    return Config.useTgiannInventory and Config.TgiannInventoryResource ~= nil and Config.TgiannInventoryResource ~= ''
end

local function getTranslation(key, fallback)
    if Translation[Config.Locale] ~= nil and Translation[Config.Locale][key] ~= nil then
        return Translation[Config.Locale][key]
    end
    return fallback
end

local function notifyPlayer(target, key, fallback)
    local message = getTranslation(key, fallback)
    if not message then return end

    if type(target) == 'table' and target.showNotification ~= nil then
        target.showNotification(message)
    elseif type(target) == 'number' then
        TriggerClientEvent('esx:showNotification', target, message)
    end
end

local function canCarryItem(src, item, amount)
    if usingTgiann() then
        local ok, result = pcall(function()
            return exports[Config.TgiannInventoryResource]:CanCarryItem(src, item, amount)
        end)
        if ok and result ~= nil then
            return result
        end
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer ~= nil and xPlayer.canCarryItem ~= nil then
        return xPlayer.canCarryItem(item, amount)
    end

    return true
end

local function loadPlayerInventory(src)
    if usingTgiann() then
        local ok, result = pcall(function()
            return exports[Config.TgiannInventoryResource]:LoadInventory(src)
        end)
        if ok and type(result) == 'table' then
            local itemsTable = result.items or result
            local formatted = {}
            for _, item in pairs(itemsTable) do
                if item ~= nil and item.name ~= nil then
                    local count = item.count or item.amount or item.quantity
                    if not count and item.info and item.info.count then
                        count = item.info.count
                    end
                    if count and count > 0 and not isItemBlacklisted(item.name) then
                        table.insert(formatted, {
                            name = item.name,
                            label = item.label or item.name,
                            count = count
                        })
                    end
                end
            end

            return formatted
        end
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer ~= nil then
        local inventory = xPlayer.getInventory(false) or {}
        if #inventory > 0 then
            local filtered = {}
            for _, item in pairs(inventory) do
                if item and item.name and item.count and item.count > 0 then
                    if not isItemBlacklisted(item.name) then
                        table.insert(filtered, item)
                    end
                end
            end
            return filtered
        end
        return inventory
    end

    return {}
end

local function isItemBlacklisted(itemname)
    if Config.BlacklistedItems == nil then
        return false
    end

    for _, blacklisted in ipairs(Config.BlacklistedItems) do
        if blacklisted == itemname then
            return true
        end
    end

    return false
end

local function shouldUseLogCleanup()
    return Config.useLog and Config.LogRetentionDays ~= nil and Config.LogRetentionDays > 0
end

local function deleteOldLogs()
    if not shouldUseLogCleanup() then
        return
    end

    local retentionSeconds = Config.LogRetentionDays * 86400
    local threshold = os.time() - retentionSeconds

    MySQL.Async.execute('DELETE FROM vending_log WHERE logCreatedAt IS NOT NULL AND logCreatedAt < @threshold', {
        ['@threshold'] = threshold
    })
end

local logCleanupInitialized = false

local function startLogCleanup()
    if logCleanupInitialized or not shouldUseLogCleanup() then
        return
    end

    logCleanupInitialized = true

    MySQL.Async.execute('ALTER TABLE `vending_log` ADD COLUMN IF NOT EXISTS `logCreatedAt` INT(11) NULL DEFAULT NULL', {}, function()
        MySQL.Async.execute('UPDATE vending_log SET logCreatedAt = UNIX_TIMESTAMP() WHERE logCreatedAt IS NULL', {}, function()
            deleteOldLogs()
        end)
    end)
end

if MySQL and MySQL.ready then
    MySQL.ready(function()
        startLogCleanup()
    end)
else
    Citizen.CreateThread(function()
        while MySQL == nil or MySQL.ready == nil do
            Citizen.Wait(100)
        end
        MySQL.ready(function()
            startLogCleanup()
        end)
    end)
end

ESX.RegisterServerCallback('myVending:getPlayerLicenses', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll('SELECT * FROM user_licenses WHERE owner = @owner', {
        ['@owner'] = xPlayer.identifier
    },
    function(result)
        cb(result)
    end)
end)

RegisterServerEvent('myVending:sellMachine')
AddEventHandler('myVending:sellMachine', function(vendingID, money)

    local xPlayer = ESX.GetPlayerFromId(source)
    
    MySQL.Async.execute('DELETE FROM vending_owned WHERE id = @vendingID', {
        ['@vendingID'] = vendingID
    })

    xPlayer.addAccountMoney('money', money)

end)

RegisterServerEvent('myVending:getRevenue')
AddEventHandler('myVending:getRevenue', function(vendingID, currProfit, amount)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.execute('UPDATE vending_owned SET currentProfit = @newProfit WHERE id = @vendingID', {
        ['@newProfit'] = currProfit - amount,
        ['@vendingID'] = vendingID,
    })
    xPlayer.addAccountMoney('money', amount)

end)

RegisterServerEvent('myVending:buyItemFromDefault')
AddEventHandler('myVending:buyItemFromDefault', function(itemname, itemlabel, amount, price)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer == nil then
        return
    end

    if not canCarryItem(source, itemname, amount) then
        notifyPlayer(xPlayer, 'inventory_full', '~r~Inventory full')
        return
    end
    
    local totalPrice = amount * price
    xPlayer.removeMoney(totalPrice)
    xPlayer.addInventoryItem(itemname, amount)

    if Config.useVAT then
        local VATAmount = (totalPrice / 100) * Config.VATPercentage
        TriggerEvent('esx_addonaccount:getSharedAccount', Config.VATSociety, function(account)
            if account ~= nil then
                account.addMoney(math.floor(VATAmount))
            end
        end)
    end

end)


RegisterServerEvent('myVending:buyItem')
AddEventHandler('myVending:buyItem', function(vendingID, itemname, itemlabel, amount, price)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer == nil then
        return
    end

    if not canCarryItem(source, itemname, amount) then
        notifyPlayer(xPlayer, 'inventory_full', '~r~Inventory full')
        return
    end
    
    local totalPrice = amount * price

    MySQL.Async.fetchAll('SELECT amount FROM vending_items WHERE vendingID = @vendingID LIMIT 1', {
        ['@vendingID'] = vendingID,
    }, function(result)
        if result ~= nil and result[1].amount ~= nil and result[1].amount > amount then

            MySQL.Async.execute('UPDATE vending_items SET amount = @newamount WHERE (vendingID = @vendingID AND itemname = @itemname)', {
            ['@newamount'] = result[1].amount - amount,
            ['@vendingID'] = vendingID,
            ['@itemname'] = itemname
            })

            xPlayer.removeMoney(totalPrice)
            xPlayer.addInventoryItem(itemname, amount)
            addRevenue(vendingID, totalPrice)
            addLogEntry(vendingID, itemlabel, amount, totalPrice, xPlayer.identifier)

        elseif result[1].amount < amount then

            -- not enough anymore // sync protection
            xPlayer.showNotification(Translation[Config.Locale]['not_enough_sync'])

        elseif result[1].amount == amount then

            MySQL.Async.execute('DELETE FROM vending_items WHERE (vendingID = @vendingID AND itemname = @itemname)', {
            ['@vendingID'] = vendingID,
            ['@itemname'] = itemname})

            xPlayer.removeMoney(totalPrice)
            xPlayer.addInventoryItem(itemname, amount)
            addRevenue(vendingID, totalPrice)
            addLogEntry(vendingID, itemlabel, amount, totalPrice, xPlayer.identifier)
        end
    
    end)


end)

ESX.RegisterServerCallback('myVending:getLog', function(source, cb, vendingID)

    MySQL.Async.fetchAll('SELECT * FROM vending_log WHERE vendingID = @vendingID', {
        ['@vendingID'] = vendingID,
    }, function(logResult)
    
        cb(logResult)

    end)

end)

function addLogEntry(vendingID, itemlabel, amount, revenue, purchaser)

	local dateString = os.date("%x")
	if Config.dateFormat == 'de' then
		dateString = os.date("%d.%m.%Y | %H:%M")
	else
		dateString = os.date("%x | %H:%M")
	end
    local createdAt = os.time()

    MySQL.Async.execute('INSERT INTO vending_log (vendingID, timeStamp, itemlabel, amount, revenue, buyer, logCreatedAt) VALUES (@vendingID, @timeStamp, @itemlabel, @amount, @revenue, @buyer, @logCreatedAt)', {
        ['@vendingID'] = vendingID,
        ['@timeStamp'] = dateString,
        ['@itemlabel'] = itemlabel,
        ['@amount'] = amount,
        ['@revenue'] = revenue,
        ['@buyer'] = purchaser,
        ['@logCreatedAt'] = createdAt,
    })

end

function addRevenue(vendingID, amount)
    if Config.useVAT then
        local VATAmount = (amount / 100) * Config.VATPercentage
        TriggerEvent('esx_addonaccount:getSharedAccount', Config.VATSociety, function(account)
            if account ~= nil then
                account.addMoney(math.floor(VATAmount))
            end
        end)

        amount = math.floor(amount - VATAmount)
    end

    MySQL.Async.fetchAll('SELECT totalProfit, currentProfit FROM vending_owned WHERE id = @vendingID LIMIT 1', {
        ['@vendingID'] = vendingID,
    }, function(result)
        if result ~= nil then
            local lastTotalProfit = result[1].totalProfit
            local lastCurrProfit = result[1].currentProfit

            MySQL.Async.execute('UPDATE vending_owned SET totalProfit = @totalProfit, currentProfit = @currentProfit WHERE id = @vendingID', {
                ['@totalProfit'] = lastTotalProfit + amount,
                ['@currentProfit'] = lastCurrProfit + amount,
                ['@vendingID'] = vendingID,
            })
        end
    end)
    

end

ESX.RegisterServerCallback('myVending:hasEnoughMoney', function(source, cb, price)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getAccount('money').money >= price then
        cb(true)
    else
        cb(false)
    end

end)

RegisterServerEvent('myVending:buyLicense')
AddEventHandler('myVending:buyLicense', function(vendingID, license, price, nolicenses)
    local xPlayer = ESX.GetPlayerFromId(source)

    xPlayer.removeMoney(price)
    if Config.useSociety then
        TriggerEvent('esx_addonaccount:getSharedAccount', Config.society, function(account)
            if account ~= nil then
                account.addMoney(fine)
            end
        end)
    end

    local licenseTable = {}

    if nolicenses then
        licenseTable = { license }
        MySQL.Async.execute('UPDATE vending_owned SET licenses = @licenses WHERE (id = @id) LIMIT 1', {
            ['@id'] = vendingID,
            ['@licenses'] = json.encode(licenseTable),
        })
    else
        MySQL.Async.fetchAll('SELECT licenses FROM vending_owned WHERE id = @vendingID LIMIT 1', {
            ['@vendingID'] = vendingID
        }, function(licenses_sql)
            local oldlicenses = json.decode(licenses_sql[1].licenses)
            table.insert(oldlicenses, license)

            MySQL.Async.execute('UPDATE vending_owned SET licenses = @licenses WHERE (id = @id) LIMIT 1', {
                ['@id'] = vendingID,
                ['@licenses'] = json.encode(oldlicenses),
            })
        
        end)

    end

end)

RegisterServerEvent('myVending:giveItemBack')
AddEventHandler('myVending:giveItemBack', function(vendingID, itemname, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer == nil then
        return
    end

    if not canCarryItem(source, itemname, amount) then
        notifyPlayer(xPlayer, 'inventory_full', '~r~Inventory full')
        return
    end

    MySQL.Async.execute('DELETE FROM vending_items WHERE vendingID = @vendingID AND itemname = @itemname LIMIT 1', {
        ['@vendingID'] = vendingID,
        ['@itemname'] = itemname,
    })

    xPlayer.addInventoryItem(itemname, amount)

end)

RegisterServerEvent('myVending:addItemToVending')
AddEventHandler('myVending:addItemToVending', function(vendingID, itemname, itemlabel, amount, price)

    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer == nil then
        return
    end

    if isItemBlacklisted(itemname) then
        notifyPlayer(xPlayer, 'blacklisted_item', '~r~This item can not be sold.')
        return
    end

    xPlayer.removeInventoryItem(itemname, amount)

        MySQL.Async.fetchAll('SELECT amount FROM vending_items WHERE (vendingID = @vendingID AND itemname = @itemname) LIMIT 1', {
            ['@vendingID'] = vendingID, 
            ['@itemname'] = itemname,
        }, function(result)
            
            if result ~= nil and result[1] ~= nil then
                -- add item already exists
                MySQL.Async.execute('UPDATE vending_items SET amount = @newamount WHERE (vendingID = @vendingID AND itemname = @itemname) LIMIT 1', {
                    ['@vendingID'] = vendingID,
                    ['@itemname'] = itemname,
                    ['@newamount'] = result[1].amount + amount,
                })
            else
                -- add new item
                MySQL.Async.execute('INSERT INTO vending_items (vendingID, itemname, itemlabel, amount, price) VALUES (@vendingID, @itemname, @itemlabel, @amount, @price)', {
                    ['@vendingID'] = vendingID,
                    ['@itemname'] = itemname,
                    ['@itemlabel'] = itemlabel,
                    ['@amount'] = amount,
                    ['@price'] = price,
                })
            end
        
        end)
end)

ESX.RegisterServerCallback('myVending:getPlayerInventory', function(source, cb)
    cb(loadPlayerInventory(source))

end)

ESX.RegisterServerCallback('myVending:getVendingItems', function(source, cb, vendingID)
    MySQL.Async.fetchAll('SELECT * FROM vending_items WHERE vendingID = @id', {
        ['@id'] = vendingID,
    }, function(vendingData)
        cb(vendingData)
    end)

end)

ESX.RegisterServerCallback('myVending:getVendingData', function(source, cb, vendingID)
    local gotResultTask = false
    local vendingData_res
    local vendingItems_res
    local licensesDecoded

    MySQL.Async.fetchAll('SELECT * FROM vending_owned WHERE id = @id LIMIT 1', {
        ['@id'] = vendingID,
    }, function(vendingData)
        if vendingData[1].licenses ~= nil and vendingData[1].licenses ~= '' then
            licensesDecoded = json.decode(vendingData[1].licenses)
        end
        vendingData[1].licenses = licensesDecoded
        vendingData_res = vendingData[1]
    end)

    MySQL.Async.fetchAll('SELECT * FROM vending_items WHERE vendingID = @id', {
        ['@id'] = vendingID,
    }, function(vendingItems)
        vendingItems_res = vendingItems
        gotResultTask = true
    end)

    while not gotResultTask or (vendingData_res == nil) do
        Wait(10)
    end

    cb(vendingData_res, vendingItems_res)
end)

ESX.RegisterServerCallback('myVending:checkIsOwned', function(source, cb, prop, coords)
    local results = MySQL.Sync.fetchScalar("SELECT COUNT(`id`) FROM `vending_owned` WHERE `vendingProp` = @vendingProp AND `vendingCoordsX` LIKE @vendingCoordsX AND `vendingCoordsY` LIKE @vendingCoordsY AND `vendingCoordsZ` LIKE @vendingCoordsZ", {['@vendingProp'] = prop, ['@vendingCoordsX'] = coords.x, ['@vendingCoordsY'] = coords.y, ['@vendingCoordsZ'] = coords.z})
    if results > 0 then
        -- is owned
        cb(true)
    else
        -- not owned
        cb(false)
    end
end)

ESX.RegisterServerCallback('myVending:checkIsOwner', function(source, cb, prop, coords)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll("SELECT owner, id FROM `vending_owned` WHERE `vendingProp` = @vendingProp AND `vendingCoordsX` LIKE @vendingCoordsX AND `vendingCoordsY` LIKE @vendingCoordsY AND `vendingCoordsZ` LIKE @vendingCoordsZ LIMIT 1",
    {
        ['@vendingProp'] = prop,
        ['@vendingCoordsX'] = coords.x,
        ['@vendingCoordsY'] = coords.y,
        ['@vendingCoordsZ'] = coords.z
    }, function(result)
        if result ~= nil and #result > 0 then
            if result[1].owner ~= nil and result[1].owner == xPlayer.identifier then
                cb(true, result[1].id)
            else
                cb(false, result[1].id)
            end
        else
            cb(false)
        end
    
    end)

end)


-- Config.maximumOwnedVendingMachines = 3 .. als Idee
RegisterServerEvent('myVending:buyMachine')
AddEventHandler('myVending:buyMachine', function(prop, coords, price)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer.getMoney() >= price then

        xPlayer.removeMoney(price)
        setVendingOwned(prop, coords, xPlayer.identifier)

    else
        print('not enough money')
    end
end)

function setVendingOwned(prop, coords, owner)
    MySQL.Async.execute('INSERT INTO vending_owned (vendingProp, vendingCoordsX, vendingCoordsY, vendingCoordsZ, owner) VALUES (@vendingProp, @vendingCoordsX, @vendingCoordsY, @vendingCoordsZ, @owner)', {
        ['@vendingProp'] = prop,
        ['@vendingCoordsX'] = coords.x,
        ['@vendingCoordsY'] = coords.y,
        ['@vendingCoordsZ'] = coords.z,
        ['@owner'] = owner,
    })
end