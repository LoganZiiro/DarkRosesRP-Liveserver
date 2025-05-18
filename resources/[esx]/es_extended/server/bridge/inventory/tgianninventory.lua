if Config.CustomInventory ~= "tgiann-inventory" then return end

AddEventHandler("tgiann-inventory:itemList", function(items)
    ESX.Items = items
end)

---@diagnostic disable-next-line: duplicate-set-field
ESX.GetItemLabel = function(item)
    return exports["tgiann-inventory"]:GetItemLabel(item)
end

---@diagnostic disable-next-line: duplicate-set-field
function ESX.UseItem(_, itemName, ...)
    local itemData = Core.UsableItemsCallbacks[itemName]

    if itemData then
        local callback = type(itemData) == 'table' and
            (rawget(itemData, '__cfx_functionReference') and itemData or itemData.cb or itemData.callback) or
            type(itemData) == 'function' and itemData
        if not callback then return end
        callback(...)
    end
end
