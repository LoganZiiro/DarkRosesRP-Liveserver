local ESX = exports['es_extended']:getSharedObject()

local function HasAdminPermission(source)
    -- Prüfe Discord-ID (falls discord_perms installiert ist)
    local discordId = nil
    if GetResourceState('discord_perms') == 'started' then
        pcall(function()
            discordId = exports.discord_perms:GetDiscordId(source)
        end)
    end
    
    if discordId then
        -- Prüfe ob Discord-ID in erlaubten Admins ist
        for _, allowedId in ipairs(Config.AllowedAdmins) do
            if tostring(discordId) == tostring(allowedId) then
                return true
            end
        end
    end
    
    -- Prüfe ESX-Adminrechte
    if GetResourceState('es_extended') == 'started' then
        local player = ESX.GetPlayerFromId(source)
        if player then
            return player.getGroup() == 'admin' or player.getGroup() == 'superadmin' or player.getGroup() == 'mod'
        end
    end
    
    return false
end

-- Items laden
local function LoadItems()
    -- Lade die items.lua Datei aus dem Tgiann-Inventory Resource
    local content = LoadResourceFile('tgiann-inventory', 'items/items.lua')
    
    if not content then
        print("^1[ItemCreator] ERROR: Konnte items.lua nicht laden!^0")
        return ""
    end
    
    return content
end

-- Sende Datei an Discord Webhook
local function SendToDiscordWebhook(content, filename, isBackup)
    if not Config.DiscordWebhook or not Config.DiscordWebhook.enabled then
        return false
    end
    
    local webhookUrl = Config.DiscordWebhook.webhookUrl
    if not webhookUrl or webhookUrl == "DEIN_DISCORD_WEBHOOK_URL_HIER" then
        print("^3[ItemCreator] Discord Webhook nicht konfiguriert!^0")
        return false
    end
    
    -- Erstelle Embed
    local embed = {
        title = isBackup and "📦 Backup erstellt" or "💾 Items-Datei gespeichert",
        description = isBackup and "Automatisches Backup der items.lua Datei" or "Neue Version der items.lua Datei wurde gespeichert",
        color = isBackup and 16776960 or 65280,  -- Gelb für Backup, Grün für Save
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        fields = {
            {
                name = "📄 Dateiname",
                value = "`" .. filename .. "`",
                inline = true
            },
            {
                name = "📊 Größe",
                value = string.len(content) .. " Zeichen",
                inline = true
            }
        }
    }
    
    -- Erstelle Webhook Payload
    local payload = {
        embeds = {embed}
    }
    
    -- Füge Mentions hinzu falls konfiguriert
    local contentText = ""
    if Config.DiscordWebhook.mentionRole then
        contentText = contentText .. "<@&" .. Config.DiscordWebhook.mentionRole .. "> "
    end
    if Config.DiscordWebhook.mentionUser then
        contentText = contentText .. "<@" .. Config.DiscordWebhook.mentionUser .. "> "
    end
    if contentText ~= "" then
        payload.content = contentText
    end
    
    -- Konvertiere zu JSON
    local jsonPayload = json.encode(payload)
    
    -- Discord Webhooks unterstützen keine Datei-Anhänge direkt
    -- Wir senden den Content als Code-Block in separaten Nachrichten
    -- Discord hat ein Limit von 2000 Zeichen pro Nachricht, also teilen wir auf
    
    local contentLength = string.len(content)
    local maxChunkSize = 1900  -- Sicherheitspuffer für Code-Block-Markierung
    
    if contentLength > maxChunkSize then
        -- Für große Dateien: Sende in mehreren Nachrichten
        embed.fields[2] = {
            name = "⚠️ Hinweis",
            value = "Datei wird in mehreren Nachrichten gesendet (" .. math.ceil(contentLength / maxChunkSize) .. " Teile)",
            inline = false
        }
        
        -- Sende Embed zuerst
        PerformHttpRequest(webhookUrl, function(statusCode, response, headers)
            if statusCode == 200 or statusCode == 204 then
                print("^2[ItemCreator] Embed an Discord gesendet^0")
            end
        end, "POST", jsonPayload, {["Content-Type"] = "application/json"})
        
        -- Sende Content in Chunks
        local chunkNum = 1
        local totalChunks = math.ceil(contentLength / maxChunkSize)
        
        for i = 1, contentLength, maxChunkSize do
            local chunk = string.sub(content, i, i + maxChunkSize - 1)
            local chunkPayload = {
                content = "**" .. filename .. " - Teil " .. chunkNum .. "/" .. totalChunks .. "**\n```lua\n" .. chunk .. "\n```"
            }
            
            PerformHttpRequest(webhookUrl, function(statusCode, response, headers)
                if statusCode == 200 or statusCode == 204 then
                    print("^2[ItemCreator] Datei-Teil " .. chunkNum .. " an Discord gesendet^0")
                end
            end, "POST", json.encode(chunkPayload), {["Content-Type"] = "application/json"})
            
            chunkNum = chunkNum + 1
            Wait(500)  -- Kurze Pause zwischen Nachrichten
        end
    else
        -- Für kleine Dateien: Sende direkt im Embed
        embed.description = embed.description .. "\n\n**Datei-Inhalt:**"
        embed.fields[#embed.fields + 1] = {
            name = "📝 Inhalt",
            value = "```lua\n" .. content .. "\n```",
            inline = false
        }
        
        -- Aktualisiere Payload
        jsonPayload = json.encode(payload)
        
        -- Sende Embed mit Inhalt
        PerformHttpRequest(webhookUrl, function(statusCode, response, headers)
            if statusCode == 200 or statusCode == 204 then
                print("^2[ItemCreator] " .. (isBackup and "Backup" or "Datei") .. " erfolgreich an Discord gesendet!^0")
            else
                print("^1[ItemCreator] Fehler beim Senden an Discord: " .. tostring(statusCode) .. "^0")
                if response then
                    print("^1[ItemCreator] Response: " .. response .. "^0")
                end
            end
        end, "POST", jsonPayload, {["Content-Type"] = "application/json"})
    end
    
    return true
end

-- Items speichern (nur an Discord senden, keine lokale Speicherung)
local function SaveItems(itemsContent)
    print("^3[ItemCreator] Speichere Items...^0")
    
    if not itemsContent or itemsContent == "" then
        print("^1[ItemCreator] ERROR: Kein Content zum Speichern!^0")
        return false
    end
    
    -- Lade Original-Datei für Backup (falls aktiviert)
    if Config.DiscordWebhook and Config.DiscordWebhook.enabled and Config.DiscordWebhook.sendBackup then
        local originalContent = LoadResourceFile('tgiann-inventory', 'items/items.lua')
        if originalContent then
            local backupTime = os.date("%Y%m%d_%H%M%S")
            local backupFileName = "items_backup_" .. backupTime .. ".lua"
            print("^3[ItemCreator] Sende Backup an Discord...^0")
            SendToDiscordWebhook(originalContent, backupFileName, true)
        end
    end
    
    -- Sende neue Datei an Discord Webhook
    if Config.DiscordWebhook and Config.DiscordWebhook.enabled and Config.DiscordWebhook.sendOnSave then
        print("^3[ItemCreator] Sende Datei an Discord...^0")
        local timestamp = os.date("%Y%m%d_%H%M%S")
        local fileName = "items_" .. timestamp .. ".lua"
        SendToDiscordWebhook(itemsContent, fileName, false)
        print("^2[ItemCreator] =================================^0")
        print("^2[ItemCreator] Datei erfolgreich an Discord gesendet!^0")
        print("^2[ItemCreator] Dateiname: " .. fileName .. "^0")
        print("^2[ItemCreator] =================================^0")
        print("^3[ItemCreator] Bitte die Datei aus Discord herunterladen und manuell einfügen!^0")
        print("^3[ItemCreator] Pfad: tgiann-inventory/items/items.lua^0")
        print("^2[ItemCreator] =================================^0")
        return true
    else
        print("^1[ItemCreator] ERROR: Discord Webhook ist nicht aktiviert!^0")
        print("^1[ItemCreator] Bitte aktiviere Config.DiscordWebhook.enabled in config.lua^0")
        return false
    end
end

-- Hole Bilderliste
local function GetAvailableImages()
    local images = {}
    local imagesPath = GetResourcePath(Config.ImagesPath)
    
    if not imagesPath then
        return images
    end
    
    -- Lese Dateien aus dem Images-Ordner
    local file = io.open(imagesPath .. "/images.json", "r")
    if file then
        local content = file:read("*all")
        file:close()
        return json.decode(content) or {}
    end
    
    -- Fallback: Suche nach .png Dateien
    -- In FiveM ist direkter Dateizugriff eingeschränkt, daher verwenden wir einen anderen Ansatz
    
    return images
end

-- Events
RegisterNetEvent('itemcreator:server:getItems', function()
    local src = source
    
    if not HasAdminPermission(src) then
        TriggerClientEvent('itemcreator:client:notify', src, 'Du hast keine Berechtigung!', 'error')
        return
    end
    
    local items = LoadItems()
    TriggerClientEvent('itemcreator:client:receiveItems', src, items)
end)

RegisterNetEvent('itemcreator:server:saveItems', function(itemsContent)
    local src = source
    
    print("^3[ItemCreator] Save-Event empfangen von Source: " .. src .. "^0")
    
    if not HasAdminPermission(src) then
        print("^1[ItemCreator] Keine Berechtigung!^0")
        TriggerClientEvent('itemcreator:client:notify', src, 'Du hast keine Berechtigung!', 'error')
        return
    end
    
    print("^3[ItemCreator] Content Länge: " .. tostring(itemsContent and itemsContent:len() or 0) .. "^0")
    
    if SaveItems(itemsContent) then
        TriggerClientEvent('itemcreator:client:notify', src, 'Items erfolgreich gespeichert!', 'success')
        TriggerClientEvent('itemcreator:client:saveSuccess', src)
    else
        TriggerClientEvent('itemcreator:client:notify', src, 'Fehler beim Speichern!', 'error')
    end
end)

RegisterNetEvent('itemcreator:server:getImages', function()
    local src = source
    
    if not HasAdminPermission(src) then
        return
    end
    
    local images = GetAvailableImages()
    TriggerClientEvent('itemcreator:client:receiveImages', src, images)
end)

-- Commands
for _, cmd in ipairs(Config.Commands) do
    RegisterCommand(cmd, function(source, args, rawCommand)
        if HasAdminPermission(source) then
            TriggerClientEvent('itemcreator:client:openMenu', source)
        else
            TriggerClientEvent('itemcreator:client:notify', source, 'Du hast keine Berechtigung!', 'error')
        end
    end, false)
end

print("^2[ItemCreator] Item Creator System geladen^0")

