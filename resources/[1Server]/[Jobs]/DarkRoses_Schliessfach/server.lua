local ESX = nil

ESX = exports['es_extended']:getSharedObject()

-- Hilfsfunktion für JD_Logs
function createJDLog(logData)
    if Config.UseJDLogs then
        local success, error = pcall(function()
            exports.JD_logsV3:createLog(logData)
        end)
        if not success then
            print("^1[DarkRoses_Schliessfach]^7 JD_Logs Fehler: " .. tostring(error))
        end
    end
end 

ESX.RegisterServerCallback('myLockers:requestAllLockers', function(source, cb)

    MySQL.Async.fetchAll('SELECT id, label, location, password, isSingle, isCollector, hasWardrobe, belongsToCollector, masterkey, jobAccess from lockers', {},
    function(result)
        for k, v in pairs(result) do

            local decodedLocation = json.decode(v.location)
            v.location = decodedLocation

        end

		cb(result)
	end)

end)

ESX.RegisterServerCallback('myLockers:requestLockerData', function(source, cb, lockerID)

    MySQL.Async.fetchAll('SELECT id, label, items, weapons, money, blackMoney from lockers WHERE id = @id', {
        ['@id'] = lockerID,
    },
    function(result)

        local decodedItems = json.decode(result[1].items)
        result[1].items = decodedItems

        local decodedWeapons = json.decode(result[1].weapons)
        result[1].weapons = decodedWeapons

		cb(result[1])
	end)

end)

ESX.RegisterServerCallback('myLockers:checkIfHaveMasterkey', function(source, cb, masterkey)
    local xPlayer = ESX.GetPlayerFromId(source)

    if masterkey ~= nil or masterkey ~= 0 then
        if xPlayer.getInventoryItem(masterkey) ~= nil and xPlayer.getInventoryItem(masterkey).count > 0 then
            cb(true)
        else
            cb(false)
        end

    else
        cb(false)
    end

end)



function createLocker(source, label, location, password, isSingle, isCollector, hasWardrobe, belongsToCollector, masterkey, jobname)

    MySQL.Async.execute('INSERT INTO lockers (label, location, password, items, weapons, money, blackMoney, isSingle, isCollector, hasWardrobe, belongsToCollector, masterkey, jobAccess) VALUES (@label, @location, @password, @items, @weapons, @money, @blackMoney, @isSingle, @isCollector, @hasWardrobe, @belongsToCollector, @masterkey, @jobAccess)',
    {
        ['@label'] = label,
        ['@location'] = json.encode(location),
        ['@password'] = password,
        ['@items'] = '[]',
        ['@weapons'] = '[]',
        ['@money'] = '0',
        ['@blackMoney'] = '0',
        ['@isSingle'] = isSingle,
        ['@isCollector'] = isCollector,
        ['@hasWardrobe'] = hasWardrobe,
        ['@belongsToCollector'] = belongsToCollector,
        ['@masterkey'] = masterkey,
        ['@jobAccess'] = jobname,

        }
    )

    if source then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            local playerIdentifier = xPlayer.identifier
            createJDLog({
                EmbedMessage = "Schliessfach Erstellung | " .. playerIdentifier .. " Hat ein neues Schliessfach erstellt mit dem Namen: " .. label .. "  ",
                player_id = SERVER_ID_PLAYER_ONE,
                channel = "schliessfach",
                screenshot = false,
                screenshot_2 = false,
                title = 'Schliessfach',
                color = '#A1A1A1',
                icon = '🗄'
            })
        end
    end

    TriggerClientEvent('myLockers:refreshAllLockers', -1)
end

RegisterServerEvent('myLockers:createNewLocker')
AddEventHandler('myLockers:createNewLocker', function(label, location, password, isSingle, isCollector, hasWardrobe, belongsToCollector, masterkey, jobname)
    createLocker(source, label, location, password, isSingle, isCollector, hasWardrobe, belongsToCollector, masterkey, jobname)
end)

function changePassword(lockerID, newPassword)
    MySQL.Async.execute('UPDATE lockers SET password = @password WHERE id = @lockerID',
        {
            ['@lockerID'] = lockerID,
            ['@password'] = newPassword,
        }
    )

    --print('Password of safe #' .. lockerID .. ' was changed to ' .. newPassword)
    TriggerClientEvent('myLockers:refreshAllLockers', -1)

    local xPlayer    = ESX.GetPlayerFromId(source)
    local playerIdentifier = xPlayer.identifier
    createJDLog({
        EmbedMessage = "Passwort Change | " .. playerIdentifier .. " änderte sein Passwort vom Schliessfach: " .. lockerID .. " - Das Passwort lautet: " .. newPassword .. "  ",
        player_id = SERVER_ID_PLAYER_ONE,
        channel = "schliessfach",
        screenshot = false,
        screenshot_2 = false,
        title = 'Schliessfach',
        color = '#A1A1A1',
        icon = '🗄'
    })

end


function changeSpindName(lockerID, newName)
    MySQL.Async.execute('UPDATE lockers SET label = @label WHERE id = @lockerID',
        {
            ['@lockerID'] = lockerID,
            ['@label'] = newName,
        }
    )
    TriggerClientEvent('myLockers:refreshAllLockers', -1)

    local xPlayer    = ESX.GetPlayerFromId(source)
    local playerIdentifier = xPlayer.identifier
    createJDLog({
        EmbedMessage = "Beschriftung geändert | " .. playerIdentifier .. " änderte seine Beschriftung vom Schliessfach: " .. lockerID .. " - Die Beschriftung lautet: " .. newName .. "  ",
        player_id = SERVER_ID_PLAYER_ONE,
        channel = "schliessfach",
        screenshot = false,
        screenshot_2 = false,
        title = 'Schliessfach',
        color = '#A1A1A1',
        icon = '🗄'
    })

end

RegisterServerEvent('myLockers:changeSpindName')
AddEventHandler('myLockers:changeSpindName', function(lockerID, newName)
    changeSpindName(lockerID, newName)
end)


ESX.RegisterServerCallback('myLockers:getPlayerInventory', function(source, cb)

    local xPlayer    = ESX.GetPlayerFromId(source)
    local items      = xPlayer.inventory

    cb({
        items = items
    })

end)

RegisterServerEvent('myLockers:putItem')
AddEventHandler('myLockers:putItem', function(currentLocker, type, itemname, itemlabel, itemamount)

    local xPlayer = ESX.GetPlayerFromId(source)

    if type == 'item_standard' then

        local sourceItem = xPlayer.getInventoryItem(itemname)
        if sourceItem.count >= itemamount then

            if #currentLocker.items > 0 then
                for k, v in pairs(currentLocker.items) do
                    if v.name == itemname then
                        v.amount = v.amount + itemamount
                        --print('case 1')
                        break
                    elseif k == #currentLocker.items then
                        --print('insert ' .. itemamount .. ' items')
                        table.insert(currentLocker.items, {
                            name = itemname,
                            label = itemlabel,
                            amount = itemamount,
                        })
                        break
                        
                        --print('itemamount set is: ' .. currentLocker.items[#currentLocker.items].amount)
                    end
                end
            else
                table.insert(currentLocker.items, {
                    name = itemname,
                    label = itemlabel,
                    amount = itemamount,
                })
                --print('case 2')
                
            end

            xPlayer.removeInventoryItem(itemname, itemamount)

            MySQL.Async.execute('UPDATE lockers SET items = @items WHERE id = @id',
            {
                ['@items'] = json.encode(currentLocker.items),
                ['@id'] = currentLocker.id,
            }
            )
            TriggerClientEvent('myLockers:refreshMenu', source, currentLocker.id)

            local playerIdentifier = xPlayer.identifier
            createJDLog({
                EmbedMessage = "Item reingelegt | " .. playerIdentifier .. " legte: " .. itemamount .. " Stück: " .. itemname .. " in ein Schliessfach rein. Schliessfach ID: " .. currentLocker.id .. ".",
                player_id = SERVER_ID_PLAYER_ONE,
                channel = "schliessfach",
                screenshot = false,
                  screenshot_2 = false,
                  title = 'Schliessfach',
                  color = '#A1A1A1',
                  icon = '🗄'
              })

        else
            TriggerClientEvent('myLockers:msg', source, Translation[Config.Locale]['not_enough_items'])
        end

    elseif type == 'item_weapon' then

        xPlayer.removeWeapon(itemname)

        table.insert(currentLocker.weapons, {
            name = itemname,
            label = itemlabel,
            ammo = itemamount,
        })

        MySQL.Async.execute('UPDATE lockers SET weapons = @weapons WHERE id = @id',
            {
                ['@weapons'] = json.encode(currentLocker.weapons),
                ['@id'] = currentLocker.id
            }
        )

        TriggerClientEvent('myLockers:refreshMenu', source, currentLocker.id)

        local playerIdentifier = xPlayer.identifier
            createJDLog({
                EmbedMessage = "Waffe reingelegt | " .. playerIdentifier .. " legte die Waffe: " .. itemname .. " mit " .. itemamount .. " Schuss in ein Schliessfach rein. Schliessfach ID: " .. currentLocker.id .. ".",
                player_id = SERVER_ID_PLAYER_ONE,
                channel = "schliessfach",
                screenshot = false,
                  screenshot_2 = false,
                  title = 'Schliessfach',
                  color = '#A1A1A1',
                  icon = '🗄'
              })
    end

end)

RegisterServerEvent('myLockers:getItem')
AddEventHandler('myLockers:getItem', function(lockerData, itemdata, amount)

    local xPlayer = ESX.GetPlayerFromId(source)

    if itemdata.type == 'item_standard' then

        local sourceItem = xPlayer.getInventoryItem(itemdata.name)

        if Config.useESXWeightSystem then
            if xPlayer.canCarryItem(sourceItem.name, amount) then
                xPlayer.addInventoryItem(sourceItem.name, amount)
                if #lockerData.items > 0 then 
                    for k, v in pairs(lockerData.items) do
                        if v.name == itemdata.name then
                            v.amount = v.amount - amount
                            if v.amount == 0 then
                                table.remove(lockerData.items, k)
                            end
                            MySQL.Async.execute('UPDATE lockers SET items = @items WHERE id = @id',
                                {
                                    ['@items'] = json.encode(lockerData.items),
                                    ['@id'] = lockerData.id
                                }
                            )

                            local playerIdentifier = xPlayer.identifier
                            createJDLog({
                            EmbedMessage = "Item rausgenommen | " .. playerIdentifier .. " nahm: " .. amount .. " Stück: " .. sourceItem.name .. " aus einem Schliessfach raus. Schliessfach ID: " .. lockerData.id .. ".",
                            player_id = SERVER_ID_PLAYER_ONE,
                            channel = "schliessfach",
                            screenshot = false,
                            screenshot_2 = false,
                            title = 'Schliessfach',
                            color = '#A1A1A1',
                            icon = '🗄'
                            })

                            TriggerClientEvent('myLockers:refreshMenu', source, lockerData.id)
                            break
                        end
                    end
                else
                    print('myLockers: There are not any items in the locker, but trying to remove one')
                end
            else
                TriggerClientEvent('esx:showNotification', xPlayer.source, Translation[Config.Locale]['too_heavy'])
            end
        else
            if sourceItem.limit ~= -1 and (sourceItem.count + amount) > sourceItem.limit then
                TriggerClientEvent('esx:showNotification', xPlayer.source, Translation[Config.Locale]['too_heavy'])
            else
                xPlayer.addInventoryItem(sourceItem.name, amount)
                if #lockerData.items > 0 then 
                    for k, v in pairs(lockerData.items) do
                        if v.name == itemdata.name then
                            v.amount = v.amount - amount
                            if v.amount == 0 then
                                table.remove(lockerData.items, k)
                            end
                            MySQL.Async.execute('UPDATE lockers SET items = @items WHERE id = @id',
                                {
                                    ['@items'] = json.encode(lockerData.items),
                                    ['@id'] = lockerData.id
                                }
                            )
                            TriggerClientEvent('myLockers:refreshMenu', source, lockerData.id)
                            break
                        end
                    end
                else
                    print('myLockers: There are not any items in the locker, but trying to remove one')
                end
            end
        end

    elseif itemdata.type == 'item_weapon' then
        for k, v in pairs(lockerData.weapons) do
            if v.name == itemdata.name then
                table.remove(lockerData.weapons, k)

                MySQL.Async.execute('UPDATE lockers SET weapons = @weapons WHERE id = @id',
                    {
                        ['@weapons'] = json.encode(lockerData.weapons),
                        ['@id'] = lockerData.id
                    }
                )

                local playerIdentifier = xPlayer.identifier
                createJDLog({
                EmbedMessage = "Waffe rausgenommen | " .. playerIdentifier .. " nahm die Waffe: " .. itemdata.name .. " mit " .. v.ammo .. " Schuss aus einem Schliessfach raus. Schliessfach ID: " .. lockerData.id .. ".",
                player_id = SERVER_ID_PLAYER_ONE,
                channel = "schliessfach",
                screenshot = false,
                screenshot_2 = false,
                title = 'Schliessfach',
                color = '#A1A1A1',
                icon = '🗄'
                })

                TriggerClientEvent('myLockers:refreshMenu', source, lockerData.id)

                xPlayer.addWeapon(itemdata.name, v.ammo)
                break
            end
        end
    end

end)

RegisterServerEvent('myLockers:editDeposit')
AddEventHandler('myLockers:editDeposit', function(blackmoney, type, amount, lockerData)

    local xPlayer = ESX.GetPlayerFromId(source)

    if type == 'deposit' then
        if blackmoney then
            local playerAccountMoney = xPlayer.getAccount('black_money').money
            if amount > 0 and playerAccountMoney >= amount then
                xPlayer.removeAccountMoney('black_money', amount)

                MySQL.Async.execute('UPDATE lockers SET blackMoney = @blackMoney WHERE id = @id',
                    {
                        ['@blackMoney'] = lockerData.blackMoney + amount,
                        ['@id'] = lockerData.id
                    }
                )

                TriggerClientEvent('myLockers:refreshMenu', source, lockerData.id)

                local playerIdentifier = xPlayer.identifier
                createJDLog({
                EmbedMessage = "Geld reingelegt | " .. playerIdentifier .. " legte " .. amount .. "$ Schwarzgeld in ein Schliessfach rein. Schliessfach ID: " .. lockerData.id .. ".",
                player_id = SERVER_ID_PLAYER_ONE,
                channel = "schliessfach",
                screenshot = false,
                screenshot_2 = false,
                title = 'Schliessfach',
                color = '#A1A1A1',
                icon = '🗄'
                })

                TriggerClientEvent('esx:showNotification', xPlayer.source, '~w~' .. amount .. Translation[Config.Locale]['money_added_to_locker'])
            else
                TriggerClientEvent('esx:showNotification', xPlayer.source, Translation[Config.Locale]['not_enough_money'])
            end
        else
            local playerMoney = xPlayer.getMoney()
            if amount > 0 and playerMoney >= amount then
                xPlayer.removeMoney(amount)

                MySQL.Async.execute('UPDATE lockers SET money = @money WHERE id = @id',
                    {
                        ['@money'] = lockerData.money + amount,
                        ['@id'] = lockerData.id
                    }
                )

                TriggerClientEvent('myLockers:refreshMenu', source, lockerData.id)

                local playerIdentifier = xPlayer.identifier
                createJDLog({
                EmbedMessage = "Geld reingelegt | " .. playerIdentifier .. " legte " .. amount .. "$ in ein Schliessfach rein. Schliessfach ID: " .. lockerData.id .. ".",
                player_id = SERVER_ID_PLAYER_ONE,
                channel = "schliessfach",
                screenshot = false,
                screenshot_2 = false,
                title = 'Schliessfach',
                color = '#A1A1A1',
                icon = '🗄'
                })

                TriggerClientEvent('esx:showNotification', xPlayer.source, '~w~' .. amount .. Translation[Config.Locale]['money_added_to_locker'])
            else
                TriggerClientEvent('esx:showNotification', xPlayer.source, Translation[Config.Locale]['not_enough_money'])
            end
        end
    elseif type == 'withdraw' then

        if blackmoney then
            if amount > 0 and tonumber(lockerData.blackMoney) >= amount then
                MySQL.Async.fetchAll('SELECT blackMoney FROM lockers WHERE id = @id LIMIT 1', {
                    ['@id'] = lockerData.id
                }, function(result)
                    local sqlDeposit = result[1].blackMoney
                    if sqlDeposit ~= nil and tonumber(sqlDeposit) >= amount then
                        MySQL.Async.execute('UPDATE lockers SET blackMoney=@blackMoney WHERE id=@id LIMIT 1',
                        {
                            ['@blackMoney'] = lockerData.blackMoney - amount,
                            ['@id'] = lockerData.id
                        })
                        xPlayer.addAccountMoney('black_money', amount)
                        TriggerClientEvent('myLockers:refreshMenu', source, lockerData.id)

                        local playerIdentifier = xPlayer.identifier
                        createJDLog({
                        EmbedMessage = "Geld rausgenommen | " .. playerIdentifier .. " nahm " .. amount .. "$ Schwarzgeld aus einem Schliessfach raus. Schliessfach ID: " .. lockerData.id .. ".",
                        player_id = SERVER_ID_PLAYER_ONE,
                        channel = "schliessfach",
                        screenshot = false,
                        screenshot_2 = false,
                        title = 'Schliessfach',
                        color = '#A1A1A1',
                        icon = '🗄'
                        })

                        TriggerClientEvent('esx:showNotification', xPlayer.source, '~w~' .. amount .. Translation[Config.Locale]['money_withdraw_from_locker'])
                    else
                        TriggerClientEvent('esx:showNotification', xPlayer.source, Translation[Config.Locale]['not_enough_money_in_locker'])
                    end
                end)
                
            else
                TriggerClientEvent('esx:showNotification', xPlayer.source, Translation[Config.Locale]['not_enough_money_in_locker'])
            end
        else
            if amount > 0 and tonumber(lockerData.money) >= amount then
                MySQL.Async.fetchAll('SELECT money FROM lockers WHERE id = @id LIMIT 1', {
                    ['@id'] = lockerData.id
                }, function(result)
                    local sqlDeposit = result[1].money
                    if sqlDeposit ~= nil and tonumber(sqlDeposit) >= amount then
                        MySQL.Async.execute('UPDATE lockers SET money=@money WHERE id=@id LIMIT 1',
                        {
                            ['@money'] = lockerData.money - amount,
                            ['@id'] = lockerData.id
                        })
                        xPlayer.addMoney(amount)
                        TriggerClientEvent('myLockers:refreshMenu', source, lockerData.id)

                        local playerIdentifier = xPlayer.identifier
                        createJDLog({
                        EmbedMessage = "Geld rausgenommen | " .. playerIdentifier .. " nahm " .. amount .. "$ aus einem Schliessfach raus. Schliessfach ID: " .. lockerData.id .. ".",
                        player_id = SERVER_ID_PLAYER_ONE,
                        channel = "schliessfach",
                        screenshot = false,
                        screenshot_2 = false,
                        title = 'Schliessfach',
                        color = '#A1A1A1',
                        icon = '🗄'
                        })

                        TriggerClientEvent('esx:showNotification', xPlayer.source, '~w~' .. amount .. Translation[Config.Locale]['money_withdraw_from_locker'])
                    else
                        TriggerClientEvent('esx:showNotification', xPlayer.source, Translation[Config.Locale]['not_enough_money_in_locker'])
                    end

                end)
                
            else
                TriggerClientEvent('esx:showNotification', xPlayer.source, Translation[Config.Locale]['not_enough_money_in_locker'])
            end
        end

    end
end)


ESX.RegisterServerCallback('myLockers:getJobname', function(source, cb)

    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer ~= nil then
        cb(xPlayer.job.name)
    end
end)

ESX.RegisterServerCallback('myLockers:getPlayerDressing', function(source, cb)

    local xPlayer  = ESX.GetPlayerFromId(source)
  
    TriggerEvent('esx_datastore:getDataStore', 'property', xPlayer.identifier, function(store)
  
      local count    = store.count('dressing')
      local labels   = {}
  
      for i=1, count, 1 do
        local entry = store.get('dressing', i)
        table.insert(labels, entry.label)
      end
  
      cb(labels)
  
    end)
  
end)

ESX.RegisterServerCallback('myLockers:getPlayerOutfit', function(source, cb, num)

  local xPlayer  = ESX.GetPlayerFromId(source)

  TriggerEvent('esx_datastore:getDataStore', 'property', xPlayer.identifier, function(store)
    local outfit = store.get('dressing', num)
    cb(outfit.skin)
  end)

end)

RegisterServerEvent('myLockers:removeOutfit')
AddEventHandler('myLockers:removeOutfit', function(index)

    local xPlayer = ESX.GetPlayerFromId(source)

    TriggerEvent('esx_datastore:getDataStore', 'property', xPlayer.identifier, function(store)

        local dressing = store.get('dressing')

        if dressing == nil then
            dressing = {}
        end

        index = index
        
        table.remove(dressing, index)

        store.set('dressing', dressing)

    end)

end)

RegisterServerEvent('myLockers:removeMoney')
AddEventHandler('myLockers:removeMoney', function(amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    xPlayer.removeMoney(amount)
end)

ESX.RegisterServerCallback('myLockers:getMoney', function(source, cb)

    local xPlayer = ESX.GetPlayerFromId(source)
    cb(xPlayer.getMoney())
  
end)

ESX.RegisterServerCallback('myLockers:checkAdmin', function(source, cb)
    if not Config.UseAdminCheck then
        cb(false)
        return
    end

    if Config.AdminCheckType == 'ace' then
        -- ACE Permission Check
        if IsPlayerAceAllowed(source, Config.AdminAcePermission) then
            cb(true)
        else
            cb(false)
        end
    elseif Config.AdminCheckType == 'group' then
        -- ESX Group Check
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            local playerGroup = xPlayer.getGroup()
            for _, group in pairs(Config.AdminGroups) do
                if playerGroup == group then
                    cb(true)
                    return
                end
            end
        end
        cb(false)
    else
        cb(false)
    end
end)