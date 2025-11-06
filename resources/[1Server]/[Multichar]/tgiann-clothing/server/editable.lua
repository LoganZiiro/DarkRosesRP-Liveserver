local adminPerm = config.tgiannServer and { "tgi" } or config.framework == "qb" and "god" or "admin"

tgiCore.CommandsAdd("skin", "Admin Skin Menu", { { name = "id", help = "Player Server Id" } }, false, function(source, args)
    local src = args[1] and tonumber(args[1]) or source
    local xPlayer = tgiCore.getPlayer(src)
    if not xPlayer then return end
    TriggerClientEvent("tgiann-clothing:client:openMenu", src)
end, adminPerm)

tgiCore.CommandsAdd("ped", "Change Player Ped", { { name = "id", help = "Player Server Id" }, { name = "hash", help = "Pad Name or Hash" } }, false, function(_, args)
    local xPlayer = tgiCore.getPlayer(tonumber(args[1]))
    if not xPlayer then return end
    TriggerClientEvent("tgiann-clothing:client:changePed", tgiCore.getSource(xPlayer), args[2])
end, adminPerm)

tgiCore.CommandsAdd("pskin", "Take Yourself the Skin Data of a Different Player", { { name = "citizenid/licanceId", help = "QB: Citizenid | ESX: licance Id" } }, false, function(source, args)
    if not args[1] then return end
    TriggerClientEvent("tgiann-clothing:loadOtherPlayerSkin", source, args[1])
end, adminPerm)

tgiCore.CommandsAdd("pcopy", "Creates a copy of you that only appears in your client", {}, false, function(source)
    TriggerClientEvent("tgiann-clothing:copyped", source)
end, adminPerm)

RegisterNetEvent('tgiann-clothing:giveClotheItems')
AddEventHandler('tgiann-clothing:giveClotheItems', function(giveClotheItems, isClotheSlot)
    local src = source
    for i = 1, #giveClotheItems.clotheItems do
        local clotheItem = giveClotheItems.clotheItems[i]
        exports["tgiann-inventory"]:GiveClotheItem(src, giveClotheItems.model, clotheItem.item, clotheItem.data, isClotheSlot)
    end
end)

---@param src number
---@param webhook "changePlayerModel" | "logBoughtClothe" | "boughtClothe"
---@param msg string
function log(src, webhook, msg)
    TriggerEvent("tgiann-core:discordLog", config.webhooks[webhook], msg, src)
end

RegisterNetEvent('tgiann-clothing:server:openWardobeMenu')
AddEventHandler('tgiann-clothing:server:openWardobeMenu', function(name)
    local src = source

    tgiCore.OpenStash(src, {
        stashName = name,
        isPlayer = true,
        maxWeight = 100,
        slots = 500,
        label = "Wardrobe",
        whitelist = {
            "c_necklace", "c_bproof", "c_decal", "c_torso", "c_mask", "c_helmet", "c_glasses", "c_bag", "c_pants", "c_shoes", "c_bracelet", "c_watch", "c_ear", "kposet", "bkposet", "clothe_set"
        }
    })
end)
