local ShopClient = {}

local oxTarget = exports[Config.TargetResource]
local cachedShops = {}
local playerData = {}

local function loadPlayerData()
    if ESX == nil then return end
    playerData = ESX.GetPlayerData() or {}
end

local function openShopNui(shopId)
    SendNUIMessage({ action = 'open', shopId = shopId })
    Wait(0)
    SetNuiFocus(true, true)
end

local function closeShopNui()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    playerData = xPlayer
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    playerData = {}
    closeShopNui()
end)

RegisterNUICallback('darkroses_shop:close', function(_, cb)
    closeShopNui()
    cb(true)
end)

RegisterNUICallback('darkroses_shop:escaped', function(_, cb)
    closeShopNui()
    cb(true)
end)

RegisterNUICallback('darkroses_shop:requestShopData', function(data, cb)
    local shopId = data.shopId
    if not shopId then
        cb({ success = false })
        return
    end

    ESX.TriggerServerCallback('darkroses_shop:getShopData', function(response)
        cb(response)
    end, shopId)
end)

RegisterNUICallback('darkroses_shop:updateListing', function(data, cb)
    TriggerServerEvent('darkroses_shop:updateListing', data)
    cb(true)
end)

RegisterNUICallback('darkroses_shop:claimShop', function(data, cb)
    TriggerServerEvent('darkroses_shop:claimShop', data.shopId)
    cb(true)
end)

RegisterNUICallback('darkroses_shop:purchaseUpgrade', function(data, cb)
    TriggerServerEvent('darkroses_shop:purchaseUpgrade', data.shopId, data.upgradeId)
    cb(true)
end)

RegisterNUICallback('darkroses_shop:withdrawBalance', function(data, cb)
    TriggerServerEvent('darkroses_shop:withdrawBalance', data.shopId)
    cb(true)
end)

RegisterNUICallback('darkroses_shop:purchaseItem', function(data, cb)
    TriggerServerEvent('darkroses_shop:purchaseItem', data.shopId, data.slotId)
    cb(true)
end)

RegisterNetEvent('darkroses_shop:updateCache', function(shopData)
    cachedShops[shopData.id] = shopData
end)

RegisterNetEvent('darkroses_shop:openShop', function(shopId)
    openShopNui(shopId)
end)

RegisterCommand('closeshopui', function()
    closeShopNui()
end, false)

function ShopClient:CreateTargets()
    for _, shop in ipairs(Config.Shops) do
        if shop.target then
            oxTarget:addModel(shop.target.model, {
                {
                    label = ('%s verwalten'):format(shop.label),
                    icon = 'fa-solid fa-store',
                    distance = shop.target.distance or 2.5,
                    onSelect = function()
                        openShopNui(shop.id)
                    end
                }
            })
        end
    end
end

function ShopClient:SpawnNPCs()
    for _, shop in ipairs(Config.Shops) do
        if shop.target and shop.target.model then
            local model = type(shop.target.model) == 'table' and shop.target.model[1] or shop.target.model
            local pedModel = type(model) == 'number' and model or joaat(model)
            RequestModel(pedModel)
            while not HasModelLoaded(pedModel) do
                Wait(10)
            end

            local npc = CreatePed(0, pedModel, shop.position.x, shop.position.y, shop.position.z, shop.heading or 0.0, false, true)
            SetEntityInvincible(npc, true)
            FreezeEntityPosition(npc, true)
            SetBlockingOfNonTemporaryEvents(npc, true)

            if Config.NPCTaskLoop and Config.NPCTaskLoop.scenario then
                TaskStartScenarioInPlace(npc, Config.NPCTaskLoop.scenario, 0, true)
            end
        end
    end
end

CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj)
            ESX = obj
        end)
        Wait(200)
    end

    loadPlayerData()
    ShopClient:CreateTargets()
    ShopClient:SpawnNPCs()
end)

return ShopClient

