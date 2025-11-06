Config = {}

-- Erlaubte Administratoren (Discord IDs oder CitizenFX IDs)
Config.AllowedAdmins = {
    "348766314585915404",  -- Beispiel: "123456789012345678"
    "INSERT_ANOTHER_DISCORD_ID_HERE"
}

-- Pfad zum Tgiann-Inventory Items Ordner
Config.InventoryPath = "tgiann-inventory/items/items.lua"

-- Pfad zum Inventory Bilder Ordner (inventory_images Resource)
Config.ImagesPath = "inventory_images/images"

-- Name der inventory_images Resource
Config.ImagesResource = "inventory_images"

-- Commands zum Öffnen des Item-Managers
Config.Commands = {
    "itemcreator"
}

-- NUI Position und Größe
Config.NUIOptions = {
    enabled = true,
    onlyMenu = false
}

-- Discord Webhook Integration (für Datei-Versand)
-- WICHTIG: Dateien werden NUR an Discord gesendet, NICHT auf dem Server gespeichert!
Config.DiscordWebhook = {
    enabled = true,  -- Aktiviere Discord Webhook Integration
    webhookUrl = "https://discord.com/api/webhooks/1435973699852435487/8vknvFRSSjDvByrBsNAs-pPBlYX2CGqnUGEgjntY-bG6mhvXmm3-xXsooFY8x1mJGetN",  -- Discord Webhook URL (aus Discord Channel Settings > Integrations > Webhooks)
    sendOnSave = true,  -- Sende Datei an Discord beim Speichern
    sendBackup = true,  -- Sende auch Backup der Original-Datei an Discord (wird NICHT lokal gespeichert)
    mentionRole = nil,  -- Optional: Role ID zum Erwähnen (z.B. "123456789012345678") oder nil
    mentionUser = nil  -- Optional: User ID zum Erwähnen (z.B. "123456789012345678") oder nil
}