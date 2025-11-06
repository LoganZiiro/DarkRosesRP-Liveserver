Config = {}

-- Kleiderschrank Standorte
Config.Wardrobes = {
    {
        coords = vector3(169.61, -1719.47, 29.30), -- Beispiel Koordinaten (kannst du anpassen)
        heading = 50.0,
        label = "Kleiderschrank",
        blip = {
            enabled = true,
            sprite = 73,
            color = 4,
            scale = 0.8,
            name = "Kleiderschrank"
        }
    },
    -- Du kannst hier weitere Standorte hinzufügen
    -- {
    --     coords = vector3(x, y, z),
    --     heading = 0.0,
    --     label = "Kleiderschrank",
    --     blip = {
    --         enabled = true,
    --         sprite = 73,
    --         color = 4,
    --         scale = 0.8,
    --         name = "Kleiderschrank"
    --     }
    -- },
}

-- Interaktions-Einstellungen
Config.InteractionDistance = 4.0 -- Distanz in Metern
Config.Use3DText = true -- 3D Text über dem Kleiderschrank
Config.UseTarget = false -- ox_target verwenden (falls installiert)

-- Outfit Einstellungen
Config.MaxOutfits = 20 -- Maximale Anzahl gespeicherter Outfits pro Spieler
Config.DefaultOutfitName = "Outfit" -- Standard Name für neue Outfits

