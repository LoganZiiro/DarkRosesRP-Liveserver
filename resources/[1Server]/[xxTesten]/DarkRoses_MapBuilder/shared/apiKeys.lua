local apiKeys = {
    discordWebhook = "https://discord.com/api/webhooks/1433382632669974588/g-j3RTmJuThCWUiSJEaWyyizUF_3030NmKwIVEW-NEcg3cVr2Chc5croZy1_WP9Zzd6j" 
}

function getApiKey(key)
    return apiKeys[key] or nil
end