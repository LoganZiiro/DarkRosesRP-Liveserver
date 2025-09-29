Config.Shops = {
    {
        id = 'vespucci_liquor',
        label = 'Vespucci Liquor',
        price = 150000,
        position = vector3(-1221.16, -906.09, 12.33),
        heading = 123.4,
        blip = {
            enabled = true,
            sprite = 52,
            color = 46,
            scale = 0.8
        },
        target = {
            model = { `mp_f_boatstaff_01`, `mp_m_boatstaff_01` },
            distance = 2.5
        }
    },
    {
        id = 'paleto_247',
        label = 'Paleto 24/7',
        price = 250000,
        position = vector3(1728.27, 6415.52, 35.04),
        heading = 157.8,
        blip = {
            enabled = true,
            sprite = 52,
            color = 2,
            scale = 0.8
        },
        target = {
            model = { `mp_m_shopkeep_01` },
            distance = 2.5
        }
    }
}

Config.NPCTaskLoop = {
    interval = 10000,
    scenario = 'WORLD_HUMAN_STAND_IMPATIENT'
}

