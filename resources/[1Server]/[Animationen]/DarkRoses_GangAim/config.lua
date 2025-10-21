Config = {}

-- Button = 0 |  Command = 1
Config.OpenMenu = 1

-- Button to open menu (if chosen in Config.OpenMenu) https://docs.fivem.net/game-references/controls/
Config.MenuButton = 0

-- This is the command that will open the menu (If chosen at Config.OpenMenu)
Config.Command = "AimAnimation"

-- This is the width of the menu when open
-- Default = 80
Config.MenuWidth = 80

-- Default = 0 |  Player Name = 1  |  Custom = 2
Config.MenuTitle = 0

--This is the custom title you can set for the menu (If chosen at Config.MenuTitle)
Config.MenuTitleCustom = "Aim Animation"

-- Aim animation every player has by default when joining the server.
-- Default = 0 | Gangster = 1 | Hillbilly = 2
Config.StartingAimAnimation = 1

-- ========================================
-- DUAL WIELD SYSTEM
-- ========================================

-- Aktiviere Dual-Wield System
Config.EnableDualWield = true

-- WICHTIG: Dual-Wield überschreibt die Spieler-Aim-Animationen!
-- Wenn ein Spieler 2+ gleiche Waffen hat, wird automatisch die
-- Dual-Wield Animation abgespielt (Original von rainmad0)
-- Die Normal/Gangster/Hillbilly Animationen werden dann NICHT benutzt

-- Waffen die für Dual-Wield erlaubt sind (nur Pistolen empfohlen)
Config.DualWieldWeapons = {
    -- Pistolen
    "WEAPON_PISTOL",
    "WEAPON_PISTOL_MK2",
    "WEAPON_COMBATPISTOL",
    "WEAPON_APPISTOL",
    "WEAPON_PISTOL50",
    "WEAPON_SNSPISTOL",
    "WEAPON_SNSPISTOL_MK2",
    "WEAPON_HEAVYPISTOL",
    "WEAPON_VINTAGEPISTOL",
    "WEAPON_MARKSMANPISTOL",
    "WEAPON_REVOLVER",
    "WEAPON_REVOLVER_MK2",
    "WEAPON_DOUBLEACTION",
    "WEAPON_CERAMICPISTOL",
    "WEAPON_NAVYREVOLVER",
    "WEAPON_GADGETPISTOL",
    "WEAPON_STUNGUN",
    "WEAPON_FLAREGUN",
    "WEAPON_RAYPISTOL"
}

-- Benötigte Anzahl von Waffen für Dual-Wield (mindestens 2)
Config.MinWeaponsForDualWield = 2

-- ========================================
-- WICHTIG: Tgiann Inventory Item-Namen
-- ========================================
-- Falls dein Tgiann Inventory andere Item-Namen nutzt,
-- kannst du hier eine Zuordnung definieren:
--
-- Beispiel: Im Inventory heißt es "pistol" statt "WEAPON_PISTOL"
-- Dann würde das System automatisch alle Varianten testen:
-- 1. WEAPON_PISTOL (Original)
-- 2. weapon_pistol (kleingeschrieben)
-- 3. pistol (ohne WEAPON_ prefix)
--
-- Das System versucht automatisch alle 3 Varianten!