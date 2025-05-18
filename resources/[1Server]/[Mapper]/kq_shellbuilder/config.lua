Config = {}

-- Enabling this will add additional prints and debug systems
Config.debug = false

--
Config.locale = 'en'

Config.sql = {
    driver = 'oxmysql', -- oxmysql or ghmattimysql or mysql
    -- If you're using an older version of oxmysql set this to false
    newOxMysql = true,
}

-- The command used to open the shell creator menu
Config.command = 'shellcreator'

Config.thumbnails = {
    -- Whether to save thumbnails for the shells (Requires screenshot-basic. A CFX resource)
    -- https://github.com/citizenfx/screenshot-basic
    enabled = false,
}

-- Prop limit per shell. (100 - 1100)
Config.propLimit = 900

-- Whether to freeze vehicles inside shells upon the shells de-spawning (to prevent them from falling down)
-- (You may want to disable this option when using advanced-parking)
Config.freezeVehiclesOnDespawn = true

-- Type, Scale, Color and alpha of the teleport markers
-- https://docs.fivem.net/docs/game-references/markers/
Config.markers = {
    type = 1, -- The scale of the marker
    scale = 1.0, -- The size of the marker
    r = 0,
    g = 255,
    b = 100,
    a = 100,
}

Config.permissions = {
    -- Whether users are able to see (and possibly edit) shells made by others (In the menu)
    showShellsOfOtherUsers = false
}
