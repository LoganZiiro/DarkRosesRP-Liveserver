-- Statistik System Server-seitig

-- Export-Funktion für andere Resources
exports('sendStats', function(title, number)
    if not title or not number then
        print("^1[DarkRoses_Statistic]^7 Fehler: Titel und Nummer müssen angegeben werden!")
        return false
    end
    
    -- Sicherstellen, dass number eine Zahl ist
    number = tonumber(number) or 0
    
    -- Datenbank-Update/Insert
    MySQL.Async.execute('INSERT INTO `homelands_statistics` (`title`, `count`) VALUES (@title, @count) ON DUPLICATE KEY UPDATE `count` = `count` + @count', {
        ['@title'] = title,
        ['@count'] = number
    }, function(affectedRows)
        if affectedRows > 0 then
            print(string.format("^2[DarkRoses_Statistic]^7 Statistik aktualisiert: %s (+%d)", title, number))
        end
    end)
    
    return true
end)

-- Alternative: Verwendung über RegisterServerEvent
RegisterServerEvent('DarkRoses_Statistic:sendStats')
AddEventHandler('DarkRoses_Statistic:sendStats', function(title, number)
    exports['DarkRoses_Statistic']:sendStats(title, number)
end)

-- Funktion zum Abrufen aller Statistiken
exports('getStats', function(callback)
    MySQL.Async.fetchAll('SELECT * FROM `homelands_statistics` ORDER BY `count` DESC', {}, function(result)
        if callback then
            callback(result)
        end
    end)
end)

-- Funktion zum Abrufen einer spezifischen Statistik
exports('getStat', function(title, callback)
    MySQL.Async.fetchAll('SELECT * FROM `homelands_statistics` WHERE `title` = @title', {
        ['@title'] = title
    }, function(result)
        if callback then
            callback(result[1] or nil)
        end
    end)
end)

-- Funktion zum Zurücksetzen einer Statistik
exports('resetStat', function(title)
    if not title then
        return false
    end
    
    MySQL.Async.execute('DELETE FROM `homelands_statistics` WHERE `title` = @title', {
        ['@title'] = title
    }, function(affectedRows)
        if affectedRows > 0 then
            print(string.format("^3[DarkRoses_Statistic]^7 Statistik zurückgesetzt: %s", title))
        end
    end)
    
    return true
end)

-- Funktion zum Prüfen ob Spieler Admin ist
function IsPlayerAdmin(source)
    -- ESX Support
    if GetResourceState('es_extended') == 'started' and ESX ~= nil then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            for _, group in ipairs(Config.AdminGroups) do
                if xPlayer.getGroup() == group then
                    return true
                end
            end
        end
    end
    
    -- QBCore Support
    if GetResourceState('qb-core') == 'started' and QBCore ~= nil then
        local Player = QBCore.Functions.GetPlayer(source)
        if Player then
            local permissions = QBCore.Functions.GetPermission(source)
            if permissions then
                for _, group in ipairs(Config.AdminGroups) do
                    if permissions[group] then
                        return true
                    end
                end
            end
        end
    end
    
    -- Fallback: Admin-IDs prüfen
    for _, adminId in ipairs(Config.AdminIds) do
        if source == adminId then
            return true
        end
    end
    
    -- ACE Permission Support (empfohlen für FiveM)
    if IsPlayerAceAllowed(source, "command.exportstats") then
        return true
    end
    
    return false
end

-- Funktion zum Senden an Discord Webhook
function SendStatsToDiscord(stats)
    if not Config.DiscordWebhook or Config.DiscordWebhook == "" then
        print("^1[DarkRoses_Statistic]^7 Discord Webhook ist nicht konfiguriert!")
        return false
    end
    
    local embeds = {}
    local maxFieldsPerEmbed = 25
    local totalEmbeds = math.ceil(#stats / maxFieldsPerEmbed)
    
    -- Erstelle Embeds in Chunks von 25 Fields
    for embedIndex = 1, totalEmbeds do
        local fields = {}
        local startIndex = (embedIndex - 1) * maxFieldsPerEmbed + 1
        local endIndex = math.min(embedIndex * maxFieldsPerEmbed, #stats)
        
        for i = startIndex, endIndex do
            local stat = stats[i]
            table.insert(fields, {
                ["name"] = stat.title,
                ["value"] = "**" .. stat.count .. "**",
                ["inline"] = true
            })
        end
        
        local embedTitle = "📊 Server Statistiken Export"
        if totalEmbeds > 1 then
            embedTitle = embedTitle .. string.format(" (%d/%d)", embedIndex, totalEmbeds)
        end
        
        local embedDescription = ""
        if embedIndex == 1 then
            embedDescription = string.format("**Gesamt: %d Einträge**\n\nZeitpunkt: <t:%d:F>", #stats, os.time())
        end
        
        table.insert(embeds, {
            ["title"] = embedTitle,
            ["description"] = embedDescription,
            ["color"] = 3447003, -- Blau
            ["fields"] = fields,
            ["footer"] = {
                ["text"] = string.format("DarkRoses Statistic System • Seite %d/%d", embedIndex, totalEmbeds)
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
        })
    end
    
    local data = {
        ["embeds"] = embeds
    }
    
    PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers)
        if err == 200 or err == 204 then
            print("^2[DarkRoses_Statistic]^7 Statistiken erfolgreich an Discord gesendet!")
        else
            print("^1[DarkRoses_Statistic]^7 Fehler beim Senden an Discord: " .. tostring(err))
        end
    end, 'POST', json.encode(data), { ['Content-Type'] = 'application/json' })
    
    return true
end

-- Admin Command: Statistiken zu Discord exportieren
RegisterCommand('exportstats', function(source, args, rawCommand)
    if source == 0 then
        -- Console/Server
        print("^2[DarkRoses_Statistic]^7 Exportiere Statistiken zu Discord...")
        MySQL.Async.fetchAll('SELECT * FROM `homelands_statistics` ORDER BY `count` DESC', {}, function(result)
            if result and #result > 0 then
                SendStatsToDiscord(result)
            else
                print("^3[DarkRoses_Statistic]^7 Keine Statistiken gefunden!")
            end
        end)
    else
        -- Spieler
        if IsPlayerAdmin(source) then
            TriggerClientEvent('chat:addMessage', source, {
                color = {255, 255, 0},
                multiline = true,
                args = {"System", "Exportiere Statistiken zu Discord..."}
            })
            
            MySQL.Async.fetchAll('SELECT * FROM `homelands_statistics` ORDER BY `count` DESC', {}, function(result)
                if result and #result > 0 then
                    SendStatsToDiscord(result)
                    TriggerClientEvent('chat:addMessage', source, {
                        color = {0, 255, 0},
                        multiline = true,
                        args = {"System", "Statistiken erfolgreich an Discord gesendet!"}
                    })
                else
                    TriggerClientEvent('chat:addMessage', source, {
                        color = {255, 0, 0},
                        multiline = true,
                        args = {"System", "Keine Statistiken gefunden!"}
                    })
                end
            end)
        else
            TriggerClientEvent('chat:addMessage', source, {
                color = {255, 0, 0},
                multiline = true,
                args = {"System", "Du hast keine Berechtigung für diesen Command!"}
            })
        end
    end
end, false)

-- Export-Funktion für andere Resources
exports('exportToDiscord', function(callback)
    MySQL.Async.fetchAll('SELECT * FROM `homelands_statistics` ORDER BY `count` DESC', {}, function(result)
        if result and #result > 0 then
            SendStatsToDiscord(result)
            if callback then callback(true) end
        else
            if callback then callback(false, "Keine Statistiken gefunden") end
        end
    end)
end)

print("^2[DarkRoses_Statistic]^7 Server-Script geladen!")

