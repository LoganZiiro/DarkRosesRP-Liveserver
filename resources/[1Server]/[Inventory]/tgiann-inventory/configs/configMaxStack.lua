-- Update Vide: https://youtu.be/BmUAN9OFQhY

-- 0 = no limit

config.defaultMaxStackAmount = 100 -- Sets the max limit for each item not in the config.maxStacks table

config.weaponMaxStack = {
    active = true, -- if true, the max stack of all weapons will be set to maxStack value.
    amount = 1,    -- if you add the weapon to the config.maxStacks table, this setting will be invalid for the weapon you added
}

-- If you have hundreds of thousands of an item, set the max stack to 0, otherwise your server may crash. (Example: money items)
config.maxStacks = {
    -- item name / max stack amount
    album            = 1,
    boosterpack      = 1,
    tradingcard      = 1,

    c_necklace       = 1,
    c_bproof         = 1,
    c_decal          = 1,
    c_torso          = 1,
    c_mask           = 1,
    c_helmet         = 1,
    c_glasses        = 1,
    c_bag            = 1,
    c_pants          = 1,
    c_shoes          = 1,
    c_bracelet       = 1,
    c_watch          = 1,
    c_ear            = 1,
    kposet           = 1,
    bkposet          = 1,
    clothe_set       = 1,
}

config.maxStackControl = {
    active = true,       -- If true, the script checks the metadata of the items when adding them. If something goes wrong, it sends a log to the server.
    minStackAmount = 50, -- If there are more than this number of items, they are checked.
}

-- Add money item to max stack config if money as item is active
if config.moneyAsItem.active then
    for item, _ in pairs(config.moneyAsItem.items.qb) do
        config.maxStacks[item] = 0
    end
    for item, _ in pairs(config.moneyAsItem.items.esx) do
        config.maxStacks[item] = 10000
    end
end
