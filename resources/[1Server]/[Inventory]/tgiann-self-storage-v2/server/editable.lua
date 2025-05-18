function deleteInventory(id)
    if GetResourceState("tgiann-inventory") == "started" then
        exports["tgiann-inventory"]:DeleteInventory("stash", "selftrorage" .. id)
    end
end

function upgradeInventory(id, lvl)
    local name = "selftrorage" .. id
    local lvlData = config.stash[lvl]
    if config.ox_inventory then
        local ox_inventory = exports.ox_inventory
        ox_inventory:RegisterStash(name, 'Stash', lvlData.slots, lvlData.maxweight)
    elseif GetResourceState("tgiann-inventory") == "started" then
        local Inv = exports["tgiann-inventory"]:GetInventory(name, "stash")
        if not Inv then return end
        Inv.Functions.UpdateInventoryData({
            MaxWeight = lvlData.maxweight,
            MaxSlots = lvlData.slots
        })
    end
end

function changePasswordInventory(id, password)
    if GetResourceState("tgiann-inventory") == "started" then
        local Inv = exports["tgiann-inventory"]:GetInventory("selftrorage" .. id, "stash")
        if not Inv then return end
        Inv.Functions.ChangePassword(password)
    end
end

function SendLog(src, webhook, msg)
    TriggerEvent("tgiann-core:discordLog", webhooks[webhook], msg, src)
end

--- Get Player Character Name
--- @param id string QB: citzenid, ESX: identifier
function getCharName(id)
    if config.framework == "esx" then -- ESX
        local result = MySQL.single.await('SELECT `firstname`, `lastname` FROM users WHERE identifier = ?', { id })
        if not result then return "" end
        return (result.firstname or "") .. " " .. (result.lastname or "")
    else -- QB
        local result = MySQL.single.await('SELECT `charinfo` FROM players WHERE citizenid = ?', { id })
        if not result?.charinfo then return "" end
        result.charinfo = json.decode(result.charinfo)
        return (result.charinfo.firstname or "") .. " " .. (result.charinfo.lastname or "")
    end
end
