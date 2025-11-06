webhooks = {
    use = "",
    giveOtherPlayer = "",
    buyItem = "",
    transfer = "",
    delete = "",
    adminLog = "",
    addItem = "",
    banLog = "",
    dumpsterSearch = "",

    -- drop when die
    dropWeapon = "",
    dropMoney = "",
    dropItems = "", -- Also using throw item
    pickUpWeapon = "",
    pickUpCash = "",
    pickUpItems = "", -- Also using throw item
}

-- u can edit commands logs from server/commands.lua

function dropMoneyLog(cash, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.dropMoney, t("logDropMoney", cash), src)
end

function dropWeaponLog(val, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.dropWeapon, t("logDropWeapon", val.namecash), src)
end

function dropItemsLog(dropItemList, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.dropItems, string.format("%s: %s", t("logDropItems"), json.encode(dropItemList)), src)
end

---@param dropData WeaponDrop
---@param src number
function pickUpWeaponLog(dropData, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.pickUpWeapon, t("logGetWeapon", dropData.weapon.name), src)
end

---@param dropData CashDrop
---@param src number
function pickUpCashLog(dropData, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.pickUpCash, t("logGetMoney", dropData.cash), src)
end

---@param dropData ItemsDrop
---@param src number
function pickUpItemsLog(dropData, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.pickUpItems, string.format("%s: %s", t("logGetItems"), json.encode(dropData.items)), src)
end

function openAdminShopLog(src)
    TriggerEvent("tgiann-core:discordLog", webhooks.adminLog, "Open Admin Shop", src)
end

function giveOtherPlayer(inputVal, label, src, OtherPlayerSrc)
    TriggerEvent("tgiann-core:discordLog", webhooks.giveOtherPlayer, t("logGiveItem", inputVal, label), src, OtherPlayerSrc)
end

function buyItemLog(shopType, itemName, count, price, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.buyItem, t("logBoughtItem", shopType, count, GetItemLabel(itemName), price), src)
end

function transferLog(itemName, amount, dragDataInvKeyName, dropDataInvKeyName, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.transfer, t("logSwapItem", itemName, amount, dragDataInvKeyName, dropDataInvKeyName), src)
end

function addItemLog(src, itemName, amount, slot, invokingResource)
    TriggerEvent("tgiann-core:discordLog", webhooks.addItem, t("logAddItem", itemName, amount, slot, invokingResource), src)
end

function removeItemLog(src, itemName, amount, slot, invokingResource)
    TriggerEvent("tgiann-core:discordLog", webhooks.removeItem, t("logRemoveItem", itemName, amount, slot, invokingResource), src)
end

function deleteItemLog(data, src) --Not Using
    TriggerEvent("tgiann-core:discordLog", webhooks.delete, t("logDeleteItem", data.invKeyName, data.itemData.amount, GetItemLabel(data.itemData.name)), src)
end

function useLog(label, src)
    TriggerEvent("tgiann-core:discordLog", webhooks.use, t("logUseItem", label), src)
end

function dumpsterSearch(src, item, amount)
    TriggerEvent("tgiann-core:discordLog", webhooks.dumpsterSearch, t("logDumpsterSearch", item, amount), src)
end

function banLog(src, banLogType, msg)
    local playerName = GetPlayerName(src) or "Unknown Player Name"
    banLogType = banLogType or "Unknown Ban Type"
    msg = msg or "Unknown Reason"
    tgiCore.DebugErrorLog("^1[ANTICHEAT] ^0 [ " .. src .. " ]" .. playerName .. " Has been kicked for " .. msg .. " (" .. banLogType .. ")")
    TriggerEvent("tgiann-core:discordLog", webhooks.banLog, msg, src)
end
