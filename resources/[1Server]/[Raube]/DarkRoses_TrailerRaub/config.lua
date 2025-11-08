Config = {}

Config.Debug = false

-- Mindestabstand zwischen zwei Raubstarts am gleichen Spot (Sekunden)
Config.DefaultCooldown = 600

-- Standardwerte für Benachrichtigungen und Progress
Config.Notifications = {
    confirmTitle = 'Trailerraub starten?',
    confirmMessage = 'Möchtest du den Raub an diesem Trailer beginnen?',
    confirmType = 'warning',
    confirmOptions = {
        { text = 'Starten', value = 'accept', style = 'confirm', key = 'Y' },
        { text = 'Abbrechen', value = 'decline', style = 'secondary', key = 'N' }
    },
    startTitle = 'Trailerraub',
    startMessage = 'Du hast den Raub gestartet. Bleibe in der Nähe, bis der Timer endet.',
    startType = 'info',
    cooldownTitle = 'Trailerraub',
    cooldownMessage = 'Dieser Trailer wird derzeit bereits ausgeraubt oder befindet sich in Abklingzeit.',
    cooldownType = 'error',
    requirementsTitle = 'Trailerraub',
    requirementsMessage = 'Dir fehlen die benötigten Gegenstände oder Waffen.',
    requirementsType = 'error',
    weaponMissingMessage = 'Du musst die benötigte Waffe ausgerüstet haben, um den Raub zu beginnen.',
    cancelTitle = 'Trailerraub',
    cancelMessage = 'Du hast den Raub abgebrochen.',
    cancelType = 'warning',
    rewardTitle = 'Trailerraub',
    rewardType = 'success',
    noRewardMessage = 'Diesmal konntest du nichts Wertvolles finden.'
}

Config.Progress = {
    title = 'Trailer wird geplündert',
    message = 'Sichere die Beute…',
    type = 'warning'
}

Config.Cancel = {
    enabled = true,
    key = 73, -- INPUT_VEH_DUCK / X auf Tastatur
    label = 'X'
}

-- Dispatch-Konfiguration. Passe resource/export nach deinem Dispatch-System an.
Config.Dispatch = {
    enabled = false,
    resource = 'ps-dispatch',         -- Name der Dispatch-Resource
    export = 'CustomAlert',           -- Name des Exports
    -- Entweder statische Argumentliste oder eine Funktion, die eine Tabelle zurückgibt.
    args = { 'Trailerraub gemeldet' },
    -- optional: function(source, locationData) return {...} end
    payloadBuilder = nil
}

-- Definition der Raubstellen
Config.RobberyLocations = {
    {
        id = 'trailer_dock_1',
        label = 'Dock-Trailer',
        models = { `prop_truktrailer_01a`, `prop_trailer_b` }, -- Beispiel-Prop-Modelle
        icon = 'fa-solid fa-box-open',
        duration = 150,            -- Sekunden für den Raub
        cooldown = 900,            -- individuelle Abklingzeit
        targetDistance = 2.5,
        rewardPool = 'dock_rewards', -- nutzt den Reward-Pool aus Config.Rewards.dock_rewards
        noRewardChance = {           -- Chance auf "hier ist nichts zu holen"
            default = 20,            -- 20% unabhängig von Sternen
            perStars = {
                [0] = 35,            -- bei 0 Sternen 35% Chance
                [2] = 10             -- bei 2 Sternen nur 10% Chance
            }
        },
        requirements = {
            weapons = {
                { name = 'weapon_crowbar', requireEquipped = true, removeOnUse = false }
            }
        },
        rewardFallback = {           -- optionaler Fallback nur für diesen Spot
            type = 'money',
            account = 'cash',
            min = 200,
            max = 350,
            chance = 100
        }
    },
    {
        id = 'industrial_trailer_2',
        label = 'Industrie-Trailer',
        models = { `prop_trailer_01`, `prop_trailer_02` },
        icon = 'fa-solid fa-truck-ramp-box',
        duration = 90,
        cooldown = 600,
        targetDistance = 2.0,
        noRewardChance = {
            default = 15
        },
        rewards = {                 -- lokaler Reward-Pool nur für diesen Spot
            [0] = {
                { type = 'item', name = 'metalscrap', min = 2, max = 4, chance = 60 },
                { type = 'money', account = 'cash', min = 80, max = 120, chance = 30 }
            },
            [1] = {
                { type = 'item', name = 'aluminum', min = 1, max = 2, chance = 50 },
                { type = 'item', name = 'metalscrap', min = 3, max = 5, chance = 70 },
                { type = 'money', account = 'black_money', min = 200, max = 350, chance = 40 }
            },
            [2] = {
                { type = 'item', name = 'aluminum', min = 2, max = 3, chance = 65 },
                { type = 'item', name = 'diamond', min = 1, max = 1, chance = 25 },
                { type = 'money', account = 'black_money', min = 400, max = 550, chance = 50 }
            }
        }
    }
}

-- Definition der möglichen Belohnungen je Sternenstufe.
-- Index entspricht der Anzahl der Sterne aus DarkRoses_Sternenanzeigen.
-- Jeder Eintrag ist eine Liste möglicher Belohnungen mit Chance in Prozent.
Config.Rewards = {
    dock_rewards = {
        [0] = {
            { type = 'item', name = 'bread', min = 1, max = 2, chance = 50 },
            { type = 'money', account = 'cash', min = 50, max = 120, chance = 35 }
        },
        [1] = {
            { type = 'item', name = 'bread', min = 1, max = 2, chance = 60 },
            { type = 'money', account = 'black_money', min = 150, max = 250, chance = 45 }
        },
        [2] = {
            { type = 'item', name = 'diamond', min = 1, max = 1, chance = 25 },
            { type = 'money', account = 'black_money', min = 300, max = 450, chance = 65 }
        }
    },
    default = {
        [0] = {
            { type = 'item', name = 'bread', min = 1, max = 2, chance = 50 },
            { type = 'money', account = 'cash', min = 50, max = 100, chance = 25 }
        },
        [1] = {
            { type = 'item', name = 'bread', min = 1, max = 2, chance = 60 },
            { type = 'money', account = 'black_money', min = 150, max = 250, chance = 40 }
        },
        [2] = {
            { type = 'item', name = 'diamond', min = 1, max = 1, chance = 20 },
            { type = 'money', account = 'black_money', min = 250, max = 400, chance = 60 }
        }
    }
}

-- Globale Chance auf "keine Beute", falls Location keine eigene Angabe besitzt
Config.NoRewardChance = {
    default = 0,        -- 0% Chance wenn nichts überschrieben wird
    perStars = {
        [0] = 15        -- bei 0 Sternen standardmäßig 15% Chance auf leere Beute
    }
}

-- Fallback-Werte, wenn eine Sternenstufe nicht definiert ist
Config.RewardFallback = {
    type = 'money',
    account = 'cash',
    min = 100,
    max = 200,
    chance = 100
}

-- Optional: Spieleranimation während des Raubs
Config.Animation = {
    enabled = true,
    dict = 'mini@repair',
    anim = 'fixing_a_ped',
    flag = 49
}

