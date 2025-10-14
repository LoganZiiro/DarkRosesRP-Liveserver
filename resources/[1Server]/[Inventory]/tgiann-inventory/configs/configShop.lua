config.shopMoneyType = "cash"

config.ShopLocations = {
    {
        --job = "police",           -- job name or null (delete this line if you want everyone to be able to open it)
        productsName = "weapons", -- config.Products object key name
        text = "Waffenladen",
        maxDistance = 3,
        pressDistance = 2,
        blip = {
            sprite = 16,
            scale = 0.7,
            color = 2,
            label = "Waffenladen"
        },
        locations = {
            {
                ped = `ig_terry`,
                coords = vector4(16.6227, -1110.8431, 29.7970, 243.8756),
                blipDisable = false

            },
        }
    },
    {
        productsName = "dev_freizeit",
        text = "Dev Freizeit",
        maxDistance = 3,
        pressDistance = 2,
        blip = {
            sprite = 16,
            scale = 0.7,
            color = 2,
            label = "Dev Freizeit"
        },
        locations = {
            {
                ped = `ig_terry`,
                coords = vector4(-3480.8044, -4116.9683, 801.0091, 93.5163),
                blipDisable = true

            },
        }
    },
    {
        productsName = "freizeit",
        text = "Freizeitladen",
        maxDistance = 3,
        pressDistance = 2,
        blip = {
            sprite = 729,
            scale = 0.7,
            color = 2,
            label = "Freizeitladen"
        },
        locations = {
            {
                ped = `ig_terry`,
                coords = vector4(-1319.1262, -1521.3108, 4.4247, 184.8229),
                blipDisable = false

            },
        }
    },
}

--[[
requiredJob Example:
    { name = 'weapon_bat',     price = 250,  amount = 250, type = 'weapon', requiredJob = { 'mechanic', 'police' } },
    { name = 'weapon_bat',     price = 250,  amount = 250, type = 'weapon', requiredJob = 'mechanic' },

requiredGrade Example:
    { name = 'weapon_bat',     price = 250,  amount = 250, type = 'weapon', requiredGrade = 3 },

requiredLicense Example: (QB - playerData.metadata.licences, ESX: esx_licanse)
    { name = 'weapon_bat',     price = 250,  amount = 250, type = 'weapon', requiredLicense = { 'weapon', 'air' } },
    { name = 'weapon_bat',     price = 250,  amount = 250, type = 'weapon', requiredLicense = 'weapon' },

requiredGang Example (Onyl For QB - playerData.gang.name)
    { name = 'weapon_bat',     price = 250,  amount = 250, type = 'weapon', requiredGang = { 'mechanic', 'police' } },
    { name = 'weapon_bat',     price = 250,  amount = 250, type = 'weapon', requiredGang = 'mechanic' },

]]

config.Products = {
    ['weapons'] = {
        { name = 'weapon_knife',         price = 250,  amount = 250, type = 'weapon', requiredLicense = 'weapon' },
        { name = 'weapon_bat',           price = 250,  amount = 250, type = 'weapon', requiredLicense = 'weapon' },
        { name = 'weapon_hatchet',       price = 250,  amount = 250, type = 'weapon', requiredLicense = 'weapon' },
        { name = 'pistol_ammo',          price = 250,  amount = 250, type = 'item', requiredLicense = 'weapon' },
        { name = 'weapon_pistol',        price = 2500, amount = 5,   type = 'weapon', requiredLicense = 'weapon' },
        { name = 'weapon_snspistol',     price = 1500, amount = 5,   type = 'weapon', requiredLicense = 'weapon' },
        { name = 'weapon_vintagepistol', price = 4000, amount = 5,   type = 'weapon', requiredLicense = 'weapon' },
    },
    ['dev_freizeit'] = {
        { name = 'beerpong_cups',          price = 1,  amount = 250, type = 'item'},
        { name = 'basketball',          price = 1,  amount = 250, type = 'item'},
        { name = 'basketball_hoop',          price = 1,  amount = 250, type = 'item'},
    },
    ['freizeit'] = {
        { name = 'beerpong_cups',          price = 99999,  amount = 250, type = 'item'},
        { name = 'basketball',          price = 99999,  amount = 250, type = 'item'},
        { name = 'basketball_hoop',          price = 99999,  amount = 250, type = 'item'},
    }
}
