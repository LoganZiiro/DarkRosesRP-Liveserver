ESX, QBCore = nil, nil

if Config.Framework == 'ESX' then
    Citizen.CreateThread(function()
        while ESX == nil do
            ESX = exports["es_extended"]:getSharedObject()
            Citizen.Wait(5)
        end
        function getFramework()
            return { Framework = ESX, Config = Config.Framework }
        end
        exports("getFramework", getFramework)
    end)
    RegisterNetEvent("t3_lib:triggerCallback", function(data, ...)
        ESX.TriggerServerCallback(data.cb, data.func, ...)
    end)
elseif Config.Framework == 'QB' then
    Citizen.CreateThread(function()
        while QBCore == nil do
            QBCore = exports['qb-core']:GetCoreObject()
            Citizen.Wait(5)
        end
        function getFramework()
            return { Framework = QBCore, Config = Config.Framework }
        end
        exports("getFramework", getFramework)
    end)
    RegisterNetEvent("t3_lib:triggerCallback", function(data, ...)
        QBCore.Functions.TriggerCallback(data.cb, data.func, ...)
    end)
end
exports("getInv", function() return Config.Inventory end)
RegisterNetEvent("t3_lib:showMetadata", function(data)
    if Config.Inventory == 'ox' then
        if data.metadata then
            for k,v in pairs(data.metadata) do
                exports['tgiann-inventory']:DisplayMetadata(v.name, v.label)
            end
        end
    elseif Config.Inventory == 'tgiann' then
        if data.metadata then
            for k,v in pairs(data.metadata) do
                exports['tgiann-inventory']:displayMetadata(v.name, v.label)
            end
        end
    end
end)
--Notify Event (You can add your own notification event here or use one of the provided examples)
RegisterNetEvent("t3_lib:notify", function(data)
    local n = {
        msg = data.msg,
        title = data.title or "Notification",
        duration = data.duration or 5000,
        type = data.type or "info",
        icon = data.icon or nil,
        sound = data.sound or nil,
    }
    
    -- Type Konvertierung: "info" zu "primary" für DarkRoses_Notify
    if n.type == "info" then
        n.type = "primary"
    end
    
    -- DarkRoses_Notify: exports['DarkRoses_Notify']:Notify(title, text, type, length, icon, sound)
    exports['DarkRoses_Notify']:Notify(n.title, n.msg, n.type, n.duration, n.icon, n.sound)
end)
RegisterNetEvent("t3_lib:setTarget", function(data)
    if Config.Target == 'ox_target' then
        if data.type == 'entity' then
            local ops = {}
            for k,v in pairs(data.options) do
                ops[k] = {
                    label = v.label,
                    name = v.name,
                    icon = v.icon,
                    iconColor = v.iconColor,
                    distance = data.distance,
                    bones = v.bones,
                    groups = v.groups,
                    items = (v.items or v.item),
                    anyItem = v.anyItem,
                    canInteract = v.canInteract,
                    onSelect = v.onSelect,
                    export = v.export,
                    event = v.event,
                    serverEvent = v.serverEvent,
                    command = v.command,
                }
            end
            exports['ox_target']:addLocalEntity(data.entity, ops)
        end
    elseif Config.Target == 'qb-target' then
        if data.type == 'entity' then
            local ops = {}
            for k,v in pairs(data.options) do
                ops[k] = {
                    number = v.number,
                    type = v.type,
                    event = v.QBevent,
                    icon = v.icon,
                    label = v.label,
                    targeticon = v.targeticon,
                    item = v.item,
                    action = v.action,
                    canInteract = v.canInteract,
                    job = v.job,
                    gang = v.gang,
                }
            end
            exports['qb-target']:AddTargetEntity(data.entity, {
                options = ops,
                distance = data.distance
            })
        end
    end
end)
RegisterNetEvent("t3_lib:closeInv", function()
    if Config.Inventory == 'mf' then
        exports["mf-inventory"]:closeInventory()
    elseif Config.Inventory == 'tgiann' then
        exports['tgiann-inventory']:closeInventory()
    end
end)
local function openInventory(data)
    if Config.Inventory == 'ox' then
            TriggerServerEvent("tgiann-inventory:server:openInventory", "stash", data.id)
        elseif data.type == 'shop' then
            TriggerServerEvent("tgiann-inventory:server:openInventory", "shop", data.id)
    elseif Config.Inventory == 'tgiann' then
        if data.type == 'stash' then
            TriggerServerEvent("tgiann-inventory:server:openInventory", "stash", data.id)
        elseif data.type == 'shop' then
            TriggerServerEvent("tgiann-inventory:server:openInventory", "shop", data.id)
        end
    elseif Config.Inventory == 'qs' then
        TriggerServerEvent("inventory:server:OpenInventory", "stash", data.id)
    end
end
exports("openInventory", openInventory)
RegisterNetEvent("t3_lib:openInventory", function(data)
    return openInventory(data)
end)
local function getCurrentWeapon()
    if Config.Inventory == 'ox' then
        return exports['tgiann-inventory']:getCurrentWeapon()
    elseif Config.Inventory == 'tgiann' then
        return exports['tgiann-inventory']:getCurrentWeapon()
    elseif Config.Inventory == 'qs' then
        return exports['qs-inventory']:GetCurrentWeapon()
    end
end
exports("getCurrentWeapon", getCurrentWeapon)
RegisterNetEvent("t3_lib:getCurrentWeapon", function()
    return getCurrentWeapon()
end)
local function getItemCount(data)
    if Config.Inventory == 'ox' then
        return exports['tgiann-inventory']:Search('count', data.item)
    elseif Config.Inventory == 'tgiann' then
        return exports['tgiann-inventory']:Search('count', data.item)
    elseif Config.Inventory == 'qs' then
        local Player = QBCore.Functions.GetPlayerData()
        local count = 0
        for _, item in pairs(Player.items) do
            if item.name == data.item then
                count = count + item.amount
            end
        end
        return count
    end
end
exports("getItemCount", getItemCount)
RegisterNetEvent("t3_lib:getItemCount", function(data)
    return getItemCount(data)
end)
local function inputDialog(data)
    local input
    if Config.Input == 'ox_lib' then
        input = lib.inputDialog(data.title, data.options)
    elseif Config.Input == 'qb' then
        local ops = {}
        for k,v in pairs(data.options) do
            ops[k] = {
                type = v.type == "input" and "text" or v.type,
                text = v.label,
                isRequired = v.required,
                name = k,
            }
        end
        input = exports['qb-input']:ShowInput({
            header = data.title,
            submitText = "Submit",
            inputs = ops,
        })
    end
    return input
end
exports("inputDialog", inputDialog)
RegisterNetEvent("t3_lib:inputDialog", function(data)
    return inputDialog(data)
end)