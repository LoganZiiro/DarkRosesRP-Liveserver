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
