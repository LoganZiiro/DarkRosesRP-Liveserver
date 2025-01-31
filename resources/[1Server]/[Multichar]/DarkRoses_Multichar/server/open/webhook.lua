function webhook_SendToWebhook(message, webhooktype, name)
    -- Check if webhooktype or message is nil
    if webhooktype == nil then
        return
    end

    -- Check if the webhook URL is provided and not empty
    if Webhook.WebhookURL and Webhook.WebhookURL ~= "" then
        -- Check for certainpeople type
        -- DebugPrint(webhooktype .. " " .. name)
        if webhooktype == "certainpeople" and webhook_CertainPeopleNameInTable(Webhook.CertainPeople, name) and name ~= nil then
            -- Include mentioning pinged roles for certainpeople type
            local embed = {
                {
                    ["color"] = Webhook.Color or 16711680,
                    ["title"] = "**" .. Webhook.WebhookName .. "**",
                    ["description"] = message,
                    ["footer"] = {
                        ["text"] = "myMulticharV3 by Ludaro -- " .. os.date("%c"),
                    },
                }
            }

            -- Mention pinged roles
            if #Webhook.PingRoles > 0 then
                for k, v in pairs(Webhook.PingRoles) do
                    embed[1]["description"] = embed[1]["description"] .. " <@&" .. v .. ">"
                end
            end

            -- Perform HTTP request to send the message to the webhook
            PerformHttpRequest(
                Webhook.WebhookURL,
                function(err, text, headers) end,
                'POST',
                json.encode({
                    username = Webhook.WebhookName,
                    embeds = embed,
                    avatar_url = Webhook.avatar_url or
                        "https://cdn.discordapp.com/attachments/774394000000000000/774394000000000000/unknown.png"
                }),
                { ['Content-Type'] = 'application/json' }
            )
            return -- Return early for certainpeople type
        end

        -- Check if the specified webhooktype is enabled
        if Webhook.types[webhooktype] and Webhook.types[webhooktype] == true and webhooktype ~= "certainpeople" then
            local embed = {
                {
                    ["color"] = Webhook.Color or 16711680,
                    ["title"] = "**" .. Webhook.WebhookName .. "**",
                    ["description"] = message,
                    ["footer"] = {
                        ["text"] = "myMulticharV3 by Ludaro -- " .. os.date("%c"),
                    },
                }
            }

            -- Mention pinged roles
            if #Webhook.PingRoles > 0 then
                for k, v in pairs(Webhook.PingRoles) do
                    embed[1]["description"] = embed[1]["description"] .. " <@&" .. v .. ">"
                end
            end

            -- Perform HTTP request to send the message to the webhook
            PerformHttpRequest(
                Webhook.WebhookURL,
                function(err, text, headers) end,
                'POST',
                json.encode({
                    username = Webhook.WebhookName,
                    embeds = embed,
                    avatar_url = Webhook.avatar_url or
                        "https://cdn.discordapp.com/attachments/774394000000000000/774394000000000000/unknown.png"
                }),
                { ['Content-Type'] = 'application/json' }
            )
        end
    end
end

function webhook_Locale(msg)
    return Webhook.Locale[Config.Locale][msg] or msg
end

function webhook_CertainPeopleNameInTable(table, name)
    if name == nil then return false end
    for k, v in pairs(table) do
        local lowerName = string.lower(name)
        local lowerTableValue = string.lower(v)

        if string.find(lowerTableValue, lowerName) or string.find(lowerName, lowerTableValue) then
            DebugPrint("Name found in certainpeople table" .. name .. " " .. v)
            return true
        end
    end
    return false
end
