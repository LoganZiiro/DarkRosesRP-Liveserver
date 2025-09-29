Config.Shops = {
    {
        id = 'admin_shop',
        label = 'Admin Test Shop',
        price = 250000,
        position = vector3(-3480.6985, -4119.4644, 800.0090), -- admin shop position
        heading = 94.7,
        blip = {
            enabled = false,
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

