-- ESX = nil
-- TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
ESX = exports["es_extended"]:getSharedObject()

if cfg.enableUseableItems then
    for k, v in pairs(cfg.useableItems) do
        ESX.RegisterUsableItem(v.item, function(source)
            local xPlayer = ESX.GetPlayerFromId(source)
            TriggerClientEvent('myDocuments:showDocumentItem', xPlayer.source, v.type)
        end)
    end

end

RegisterServerEvent("myDocuments:addLicense")
AddEventHandler("myDocuments:addLicense", function(src, type)

    local xPlayer = ESX.GetPlayerFromId(src)
    MySQL.Async.execute('INSERT INTO user_licenses (type, owner) VALUES (@type, @owner)', {
        ['@type'] = type,
        ['@owner'] = xPlayer.identifier,
    })

end)

RegisterServerEvent('myDocuments:updateMail')
AddEventHandler('myDocuments:updateMail', function(newmail)
    local xPlayer = ESX.GetPlayerFromId(source)
    -- print('set mail to ' )
    MySQL.Async.execute('UPDATE users SET mainMailadress = @mail WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier,
        ['@mail'] = newmail,
    })

end)

exports("GetGiveableLicenses", function()
    return cfg.giveableLicenses
end)

function GetGiveableLicenses()
    return cfg.giveableLicenses
end

local persoPhotoSessions = {}
local persoPhotoSessionCounter = 0

local function isPersoPhotoEnabled()
    return cfg.persoPhoto ~= nil and cfg.persoPhoto.enabled and cfg.persoPhoto.command ~= nil and cfg.persoPhoto.capturePosition ~= nil
end

local function isPersoPhotoGroupAllowed(group)
    if not cfg.persoPhoto or not cfg.persoPhoto.adminGroups then return false end
    local current = string.lower(group or '')
    for _, allowed in ipairs(cfg.persoPhoto.adminGroups) do
        if string.lower(allowed or '') == current then
            return true
        end
    end
    return false
end

local function notifyPlayer(target, message)
    if target and GetPlayerPing(target) > 0 then
        TriggerClientEvent('esx:showNotification', target, message)
    end
end

RegisterServerEvent('myDocuments:showDocumentToSomebody')
AddEventHandler('myDocuments:showDocumentToSomebody', function(playerID, type)
    if playerID ~= nil then
        local xPlayer = ESX.GetPlayerFromId(source)
        local xPlayerTarget = ESX.GetPlayerFromId(playerID)
        if xPlayerTarget ~= nil then
            TriggerClientEvent('myDocuments:showForeignDocument', xPlayerTarget.source, type, xPlayer.source)
        end
    end
end)

-- ESX.RegisterServerCallback('myDocuments:getPlayerLicenses', function(source, cb)
--     local xPlayer = ESX.GetPlayerFromId(source)
--     MySQL.Async.fetchAll('SELECT * FROM user_licenses WHERE owner = @owner', {
--         ['@owner'] = xPlayer.identifier
--     },
--     function(result)
--         cb(result, xPlayer.job.name)
--     end)
-- end)
ESX.RegisterServerCallback('myDocuments:getPlayerLicenses', function(source, cb, target)
    if (target) then source = target end
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll('SELECT * FROM user_licenses WHERE owner = @owner', {
        ['@owner'] = xPlayer.identifier
    },
    function(result)
        cb(result, xPlayer.job.name, xPlayer.job.grade_name)
    end)
end)

ESX.RegisterServerCallback('myDocuments:getSavedDocuments', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll('SELECT * FROM saved_documents WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    },
    function(result)
        if result ~= nil and #result > 0 then
            for k, v in pairs(result) do
                v.data = json.decode(v.data)
            end 
            cb(result)
        else
            cb(nil)
        end
    end)

end)

RegisterServerEvent('myDocuments:saveDocument')
AddEventHandler('myDocuments:saveDocument', function(type, content)
    local xPlayer = ESX.GetPlayerFromId(source)

    local dateString = os.date("%x")
	if cfg.dateFormat == 'de' then
		dateString = os.date("%d.%m.%Y | %H:%M")
	else
		dateString = os.date("%x | %H:%M")
	end

    -- remove doctype
    if content ~= nil then
        table.remove(content, 1)
    end


    MySQL.Async.execute('INSERT INTO saved_documents (identifier, type, data, timestamp) VALUES (@identifier, @type, @data, @timestamp)', {
        ['@identifier'] = xPlayer.identifier,
        ['@type'] = type,
        ['@data'] = json.encode(content),
        ['@timestamp'] = dateString,
    })

end)

RegisterServerEvent('myDocuments:removeObject')
AddEventHandler('myDocuments:removeObject', function(id)
    MySQL.Async.execute('DELETE FROM saved_documents WHERE id = @id', {
        ['@id'] = id,
    })
end)

ESX.RegisterServerCallback('myDocuments:getPlayerDataWithProperties', function(source, cb, targetIdentifier, targetSource)

    local xPlayer = ESX.GetPlayerFromId(source)
    if targetSource ~= nil then
        xPlayer = ESX.GetPlayerFromId(targetSource)
    end
    local playerIdentifier = targetIdentifier or xPlayer.identifier

    local waitingForPropertyResult = false    
    local playerPropertyName = '-'
    local playerPropertyEntering 
    local IDCardNumber = getPlayerIDCardNumber(playerIdentifier)


    MySQL.Async.fetchAll('SELECT *, perso_bild FROM users WHERE identifier = @identifier', {
        ['@identifier'] = playerIdentifier
    },
    function(result)
       
        if #result > 0 then
            -- Get the player's custom image URL
            local playerImage = result[1].perso_bild
            if playerImage == nil or playerImage == '' then
                playerImage = nil -- This will trigger the default image logic in JS
            end

            if cfg.useMyProperties then
                --
                -- IF USING MYPROPERTIES
                --
                waitingForPropertyResult = true
                MySQL.Async.fetchAll('SELECT property FROM prop_owner WHERE owner = @owner', {
                    ['@owner'] = playerIdentifier
                }, function(propResult)
                    -- print(propResult[1] )
                    if propResult[1] ~= nil or  #propResult > 0 then
            
                        -- the player does have a property
                        MySQL.Async.fetchAll('SELECT label, entering FROM prop WHERE name = @name', {
                            ['@name'] = propResult[1].property
                        }, function(labelResult)
                            if #labelResult > 0 then
                                playerPropertyName = labelResult[1].label
                                playerPropertyEntering = labelResult[1].entering
                                waitingForPropertyResult = false
                                -- print(playerPropertyName)
                            end
                        end)
                    else
                        -- the player doesn't have a property
                        playerPropertyName = 'Keine Wohnanschrift'
                        waitingForPropertyResult = false
            
                    end
                end)
            elseif cfg.useQuasarHousing then
                waitingForPropertyResult = true
                MySQL.Async.fetchAll('SELECT house FROM player_houses WHERE citizenid = @owner', {
                    ['@owner'] = playerIdentifier
                }, function(propResult)
                    -- print(propResult[1] )
                    if propResult[1] ~= nil or  #propResult > 0 then
            
                        -- the player does have a property
                        MySQL.Async.fetchAll('SELECT label, coords FROM houselocations WHERE name = @name', {
                            ['@name'] = propResult[1].house
                        }, function(labelResult)
                            if #labelResult > 0 then
                                playerPropertyName = labelResult[1].label
                                playerPropertyEntering = labelResult[1].coords
                                waitingForPropertyResult = false
                                -- print(playerPropertyName)
                            end
                        end)
                    else
                        -- the player doesn't have a property
                        playerPropertyName = 'Keine Wohnanschrift'
                        waitingForPropertyResult = false
            
                    end
                end)

            else

            end


            while (cfg.useMyProperties or cfg.useQuasarHousing) and waitingForPropertyResult do
                Citizen.Wait(50)
            end
    
            -- RESULT FOR THE CLIENT
            cb(result[1], IDCardNumber, playerPropertyName, playerPropertyEntering, playerImage)

        end
    end)

end)

ESX.RegisterServerCallback('myDocuments:getPlayerDataComplete', function(source, cb, targetIdentifier, targetSource)

    local xPlayer = ESX.GetPlayerFromId(source)
    if targetSource ~= nil then
        xPlayer = ESX.GetPlayerFromId(targetSource)
    end
    local playerIdentifier = targetIdentifier or xPlayer.identifier

    local waitingForPropertyResult = false
    local waitingForJobResult = false
    -- local waitingForOtherResults = false
    local playerPropertyName = '-'
    local playerPropertyEntering 
    local IDCardNumber = getPlayerIDCardNumber(playerIdentifier)
    local playerJobLabel = 'Job'
    local playerJobRankLabel = 'Rank'
    local playerImage = nil -- Initialize the player image variable


    MySQL.Async.fetchAll('SELECT *, perso_bild FROM users WHERE identifier = @identifier', {
        ['@identifier'] = playerIdentifier
    },
    function(result)
       
        if #result > 0 then
            -- Get the player's custom image URL
            playerImage = result[1].perso_bild
            if playerImage == nil or playerImage == '' then
                playerImage = nil -- This will trigger the default image logic in JS
            end

            waitingForJobResult = true
            -- MySQL.Async.fetchAll('SELECT label FROM jobs WHERE (name = @job_name)', {
            --     ['@job_name'] = result[1].job,
            -- },
            -- function(jobLabelResult)
            --     playerJobLabel = jobLabelResult[1].label

            --     MySQL.Async.fetchAll('SELECT label FROM job_grades WHERE (job_name = @job_name AND grade = @grade)', {
            --         ['@job_name'] = result[1].job,
            --         ['@grade'] = result[1].job_grade,
            --     },
            --     function(jobGradeResult)
            --         playerJobRankLabel = jobGradeResult[1].label
            --         waitingForJobResult = false
            --     end)
            -- end)
            playerJobLabel = xPlayer.job.label
            playerJobRankLabel = xPlayer.job.grade_label
            waitingForJobResult = false

            if cfg.useMyProperties then
                --
                -- IF USING MYPROPERTIES
                --
                waitingForPropertyResult = true
                MySQL.Async.fetchAll('SELECT property FROM prop_owner WHERE owner = @owner', {
                    ['@owner'] = playerIdentifier
                }, function(propResult)
                    -- print(propResult[1] )
                    if propResult[1] ~= nil or  #propResult > 0 then
            
                        -- the player does have a property
                        MySQL.Async.fetchAll('SELECT label, entering FROM prop WHERE name = @name', {
                            ['@name'] = propResult[1].property
                        }, function(labelResult)
                            if #labelResult > 0 then
                                playerPropertyName = labelResult[1].label
                                playerPropertyEntering = labelResult[1].entering
                                waitingForPropertyResult = false
                                -- print(playerPropertyName)
                            end
                        end)
                    else
                        -- the player doesn't have a property
                        playerPropertyName = Translation[cfg.Locale]['no_property']
                        waitingForPropertyResult = false
            
                    end
                end)
            elseif cfg.useQuasarHousing then
                waitingForPropertyResult = true
                MySQL.Async.fetchAll('SELECT house FROM player_houses WHERE citizenid = @owner', {
                    ['@owner'] = playerIdentifier
                }, function(propResult)
                    -- print(propResult[1] )
                    if propResult[1] ~= nil or  #propResult > 0 then
            
                        -- the player does have a property
                        MySQL.Async.fetchAll('SELECT label, coords FROM houselocations WHERE name = @name', {
                            ['@name'] = propResult[1].house
                        }, function(labelResult)
                            if #labelResult > 0 then
                                playerPropertyName = labelResult[1].label
                                playerPropertyEntering = labelResult[1].coords
                                waitingForPropertyResult = false
                                -- print(playerPropertyName)
                            end
                        end)
                    else
                        -- the player doesn't have a property
                        playerPropertyName = 'Keine Wohnanschrift'
                        waitingForPropertyResult = false
            
                    end
                end)

            else

            end


            while ((cfg.useMyProperties or cfg.useQuasarHousing) and waitingForPropertyResult) or waitingForJobResult do
                Citizen.Wait(50)
            end

            -- for special phones with userInfo columns
            local phoneNumber = '000'
            if cfg.useSpecialPhoneColumn then
                if result[1][cfg.specialPhoneColumn] ~= nil then
                    local decodedPhoneNumber = json.decode(result[1][cfg.specialPhoneColumn])
                    phoneNumber = decodedPhoneNumber[cfg.phoneEntry]
                end
            end

            if cfg.useQSSmartphone then
                MySQL.Async.fetchAll('SELECT defaultNumber FROM phone_numbers WHERE identifier = @identifier', {
                    ['@identifier'] = xPlayer.identifier
                }, function(p_result)
                    phoneNumber = p_result[1].defaultNumber
                    -- RESULT FOR THE CLIENT - now including playerImage
                    cb(result[1], IDCardNumber, playerPropertyName, playerJobLabel, playerJobRankLabel, playerPropertyEntering, phoneNumber, playerImage)
                end)
            else
                -- RESULT FOR THE CLIENT - now including playerImage
                cb(result[1], IDCardNumber, playerPropertyName, playerJobLabel, playerJobRankLabel, playerPropertyEntering, phoneNumber, playerImage)
            end
            

        end
    end)

end)

ESX.RegisterServerCallback('myDocuments:getPlayerDataWithJobRank', function(source, cb, targetIdentifier, targetSource)
    local xPlayer = ESX.GetPlayerFromId(source)
    if targetSource ~= nil then
        xPlayer = ESX.GetPlayerFromId(targetSource)
    end
    local playerIdentifier = targetIdentifier or xPlayer.identifier

    local IDCardNumber = getPlayerIDCardNumber(playerIdentifier)
    MySQL.Async.fetchAll('SELECT *, perso_bild FROM users WHERE identifier = @identifier', {
        ['@identifier'] = playerIdentifier
    },
    function(result)
        -- MySQL.Async.fetchAll('SELECT label FROM job_grades WHERE (job_name = @job_name AND grade = @grade)', {
        --     ['@job_name'] = result[1].job,
        --     ['@grade'] = result[1].job_grade,
        -- },
        -- function(jobGradeResult)
        --     cb(result[1], IDCardNumber, jobGradeResult[1].label)
        -- end)

        -- Pass the player image as the fourth parameter
        cb(result[1], IDCardNumber, xPlayer.job.grade_label, result[1].perso_bild)
        
    end)

end)

ESX.RegisterServerCallback('myDocuments:getPlayerDataWithLicenses', function(source, cb, targetIdentifier, targetSource)
    local xPlayer = ESX.GetPlayerFromId(source)
    if targetSource ~= nil then
        xPlayer = ESX.GetPlayerFromId(targetSource)
    end
    local playerIdentifier = targetIdentifier or xPlayer.identifier

    local IDCardNumber = getPlayerIDCardNumber(playerIdentifier)
    MySQL.Async.fetchAll('SELECT *, perso_bild FROM users WHERE identifier = @identifier', {
        ['@identifier'] = playerIdentifier
    },
    function(result)
        MySQL.Async.fetchAll('SELECT * FROM user_licenses WHERE owner = @owner', {
            ['@owner'] = playerIdentifier
        },
        function(userLicenses)
            -- Pass the player image as the fourth parameter
            cb(result[1], IDCardNumber, userLicenses, result[1].perso_bild)
        end)
        
    end)

end)

ESX.RegisterServerCallback('myDocuments:getPlayerData', function(source, cb, targetIdentifier, targetSource)
    local xPlayer = ESX.GetPlayerFromId(source)
    if targetSource ~= nil then
        xPlayer = ESX.GetPlayerFromId(targetSource)
    end
    local playerIdentifier = targetIdentifier or xPlayer.identifier

    local IDCardNumber = getPlayerIDCardNumber(playerIdentifier)
    MySQL.Async.fetchAll('SELECT *, perso_bild FROM users WHERE identifier = @identifier', {
        ['@identifier'] = playerIdentifier
    },
    function(result)
        -- Pass the player image as the third parameter
        cb(result[1], IDCardNumber, result[1].perso_bild)
    end)

end)

function getPlayerIDCardNumber(identifier)

    local identifierString = tostring(identifier)
    local shortIdentifier = string.sub(identifierString, 5, 14)
    return shortIdentifier

end

RegisterServerEvent('myDocuments:giveLicense')
AddEventHandler('myDocuments:giveLicense', function(playerid, license)



end)


RegisterServerEvent("myDocuments:addLicenses")
AddEventHandler("myDocuments:addLicenses", function(licenses, targetIdentifier)
    local src = source
    MySQL.Async.fetchAll('SELECT type FROM user_licenses WHERE owner = @identifier', {
        ['@identifier'] = targetIdentifier
    },
    function(result)
        for k, v in pairs(result) do
            local found = false
            for k2, li in pairs(licenses) do
                if (v.type == li) then
                    found = true
                    break
                end
            end
            if (not found) then 
                -- print("DELETE FROM user_licenses WHERE type='" ..  v.type .. "' AND owner='" .. targetIdentifier .. "'")
                MySQL.Async.execute("DELETE FROM user_licenses WHERE type='" ..  v.type .. "' AND owner='" .. targetIdentifier .. "'")
            end
        end

        for k, li in pairs(licenses) do
            local found = false
            for k2, v in pairs(result) do
                if (v.type == li) then
                    found = true
                    break
                end
            end
            if (not found) then 
                -- print("INSERT INTO user_licenses (rype, owner) VALUES ('" .. json.encode(li) .. "', '" .. targetIdentifier .. "')")
                MySQL.Async.execute("INSERT INTO user_licenses (type, owner) VALUES ('" .. li .. "', '" .. targetIdentifier .. "')")
            end
        end
    end)

    local xPlayer = ESX.GetPlayerFromIdentifier(targetIdentifier)
    if (xPlayer) then
        xPlayer.triggerEvent("myDocuments:showNotification", Translation[cfg.Locale]["giveLicenseTarget"])
    end
    TriggerClientEvent("myDocuments:showNotification", src, Translation[cfg.Locale]["giveLicenseSender"])
end)

if isPersoPhotoEnabled() then
    RegisterCommand(cfg.persoPhoto.command, function(source, args)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end

        if not isPersoPhotoGroupAllowed(xPlayer.getGroup()) then
            notifyPlayer(source, '~r~Du hast keine Berechtigung für diesen Befehl.')
            return
        end

        local targetId = tonumber(args[1] or '')
        if not targetId then
            notifyPlayer(source, ('~y~Verwendung: /%s [Server-ID]'):format(cfg.persoPhoto.command))
            return
        end

        if persoPhotoSessions[targetId] then
            notifyPlayer(source, '~r~Dieser Spieler erstellt bereits ein Foto.')
            return
        end

        local targetPlayer = ESX.GetPlayerFromId(targetId)
        if not targetPlayer then
            notifyPlayer(source, '~r~Spieler ist nicht online.')
            return
        end

        persoPhotoSessionCounter = persoPhotoSessionCounter + 1
        local sessionId = ('%s:%s'):format(targetId, persoPhotoSessionCounter)

        persoPhotoSessions[targetId] = {
            requester = source,
            sessionId = sessionId,
            identifier = targetPlayer.identifier
        }

        TriggerClientEvent('myDocuments:startPersoPhoto', targetId, {
            sessionId = sessionId,
            requesterName = xPlayer.getName()
        })

        notifyPlayer(source, ('~g~Foto-Prozess für %s gestartet.'):format(targetPlayer.getName()))
        notifyPlayer(targetId, '~b~Ein Admin erstellt gerade ein Ausweisfoto mit dir. Bitte folge den Anweisungen.')
    end, false)

    RegisterNetEvent('myDocuments:persoPhotoResult')
    AddEventHandler('myDocuments:persoPhotoResult', function(sessionId, success, payload)
        local src = source
        local session = persoPhotoSessions[src]
        if not session or session.sessionId ~= sessionId then
            print(('[myDocuments] Ungültige oder abgelaufene Foto-Session von %s'):format(src))
            return
        end

        persoPhotoSessions[src] = nil
        local adminSource = session.requester
        local identifier = session.identifier

        if success and payload and payload.url then
            MySQL.Async.execute('UPDATE users SET perso_bild = @image WHERE identifier = @identifier', {
                ['@image'] = payload.url,
                ['@identifier'] = identifier
            }, function(rowsChanged)
                if rowsChanged and rowsChanged > 0 then
                    notifyPlayer(src, '~g~Dein Ausweisfoto wurde aktualisiert.')
                    notifyPlayer(adminSource, ('~g~Foto gespeichert: %s'):format(GetPlayerName(src) or 'Spieler'))
                else
                    notifyPlayer(src, '~r~Das Foto konnte nicht gespeichert werden.')
                    notifyPlayer(adminSource, '~r~Fehler beim Speichern in der Datenbank.')
                end
            end)
        else
            local errorMsg = (payload and payload.error) or 'Unbekannter Fehler'
            notifyPlayer(src, ('~r~Foto fehlgeschlagen: %s'):format(errorMsg))
            notifyPlayer(adminSource, ('~r~Foto fehlgeschlagen: %s'):format(errorMsg))
        end
    end)

    AddEventHandler('playerDropped', function()
        persoPhotoSessions[source] = nil
    end)
end

RegisterCommand('setpersobild', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    -- Check if player has admin permissions
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        -- Check if required arguments are provided
        if args[1] and args[2] then
            local targetId = tonumber(args[1])
            local imageUrl = args[2]
            
            -- Get target player
            local targetPlayer = ESX.GetPlayerFromId(targetId)
            
            if targetPlayer then
                -- Update the database directly
                MySQL.Async.execute('UPDATE users SET perso_bild = @imageUrl WHERE identifier = @identifier', {
                    ['@imageUrl'] = imageUrl,
                    ['@identifier'] = targetPlayer.identifier
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        TriggerClientEvent('esx:showNotification', source, 'Player image updated successfully')
                        -- Also notify the target player
                        TriggerClientEvent('esx:showNotification', targetId, 'Your ID card image has been updated by an admin')
                    else
                        TriggerClientEvent('esx:showNotification', source, 'Failed to update player image')
                    end
                end)
            else
                -- If player ID is not online, allow updating by identifier
                if string.match(args[1], "steam:") or string.match(args[1], "license:") then
                    MySQL.Async.execute('UPDATE users SET perso_bild = @imageUrl WHERE identifier = @identifier', {
                        ['@imageUrl'] = imageUrl,
                        ['@identifier'] = args[1]
                    }, function(rowsChanged)
                        if rowsChanged > 0 then
                            TriggerClientEvent('esx:showNotification', source, 'Player image updated successfully')
                        else
                            TriggerClientEvent('esx:showNotification', source, 'Failed to update player image, player not found')
                        end
                    end)
                else
                    TriggerClientEvent('esx:showNotification', source, 'Player not found')
                end
            end
        else
            -- Show usage information
            TriggerClientEvent('esx:showNotification', source, 'Usage: /setplayerimage [id/identifier] [image_url]')
        end
    else
        TriggerClientEvent('esx:showNotification', source, 'You do not have permission to use this command')
    end
end, false)