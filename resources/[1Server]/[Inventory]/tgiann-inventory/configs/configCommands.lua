config.commands = {
    admin = {
        giveitem = "giveitem",
        setitem = "setitem",
        clearinv = "clearinv",
        backpack = "backpack",
        deleteinv = "deleteinv",
        openinv = "openinv",
        checkitem = "checkitem",
        items = "items"
    },
    player = {
        givecash = {
            active = true,
            command = "givecash"
        },
        rob = { -- You can edit canRobTarget function in tgiann-inventory/client/editable.lua
            active = true,
            command = "rob",
            progressTime = {
                min = 5000,
                max = 7000
            },
            animation = {
                animDict = 'random@shop_robbery',
                anim = 'robbery_action_b',
                flags = 16,
            }
        }
    },
    convert = {
        convertqb = "convertqb",
        convertox = "convertox",
        convertqsinv = "convertqsinv",
        convertcodeminv = "convertcodeminv",
    }
}
