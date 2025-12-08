Config = {}

-- Allgemeine Einstellungen
Config.Debug = false
Config.NotificationDuration = 8000
Config.PayoutAccount = 'black_money' -- Konto auf das der Gewinn gebucht wird

-- NPC für Anmeldung
Config.EntryPed = {
    model = 'g_m_m_chicold_01',
    coords = vec4(-1172.22, -1570.46, 4.495, 32.0),
    scenario = 'WORLD_HUMAN_DRUG_DEALER',
    blip = {
        enabled = true,
        sprite = 501,
        colour = 25,
        scale = 0.8
    }
}

-- Verkaufskunden
Config.Customer = {
    defaultModel = 'a_m_m_business_01',
    fleeRadius = 25.0,
    despawnDelay = 120000, -- 2 Minuten
    keepTask = true
}

-- Produkte & Preise
Config.Products = {
    {
        item = 'weed_pooch',
        label = 'Marihuana-Päckchen',
        min = 2,
        max = 5,
        price = 450
    },
    {
        item = 'coke_pooch',
        label = 'Kokain-Päckchen',
        min = 1,
        max = 3,
        price = 750
    },
    {
        item = 'meth_pooch',
        label = 'Meth-Päckchen',
        min = 1,
        max = 2,
        price = 680
    }
}

-- Auftrags- und SMS-Einstellungen
Config.Assignment = {
    deadline = 10 * 60,          -- 10 Minuten bis zum Timeout
    baseInterval = 8 * 60,       -- Basisintervall bis zur nächsten SMS
    minInterval = 4 * 60,
    maxInterval = 15 * 60,
    positiveStep = 20,           -- Sekunden die pro positivem Rep-Punkt abgezogen werden
    negativeStep = 30,           -- Sekunden die pro negativem Rep-Punkt addiert werden
    gpsBlip = {
        sprite = 496,
        colour = 46,
        scale = 0.85
    }
}

-- Reputation
Config.Reputation = {
    default = 0,
    min = -20,
    max = 40,
    successGain = 2,
    failPenalty = 2,
    abandonPenalty = 3
}

-- Admin-Einstellungen
Config.Admin = {
    command = 'dealeradmin',
    groups = { 'admin', 'superadmin' },
    minLabelLength = 3
}

return Config

