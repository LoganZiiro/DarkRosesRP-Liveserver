local ESX
local callbacksRegistered = false
local shops = {}

local function ensureESX()
    if ESX then return ESX end

    local ok, shared = pcall(function()
        return exports['es_extended']:getSharedObject()
    end)

    if ok and shared then
        ESX = shared
    else
        TriggerEvent('esx:getSharedObject', function(obj)
            ESX = obj
        end)
    end

    return ESX
end

ShopServer = ShopServer or {}

local function registerCallbacks()
    if callbacksRegistered then return true end
    if not ensureESX() then return false end

    callbacksRegistered = true
    ESX.RegisterServerCallback('darkroses_shop:getShopData', function(source, cb, shopId)
        cb(ShopServer:GetShopDataResponse(shopId))
    end)

    return true
end

local function getShopConfig(shopId)
    for _, cfg in ipairs(Config.Shops) do
        if cfg.id == shopId then
            return cfg
        end
    end

    return nil
end

local function copyDefaultListing(shop, preset, isDefault, slot)
    if not shop.listings[slot] then
        shop.listings[slot] = {}
    end

    local target = shop.listings[slot]
    target.item = preset.item
    target.label = preset.label or preset.item
    target.price = tonumber(preset.price) or 0
    target.quantity = preset.infinite and -1 or tonumber(preset.quantity) or Config.ShopDefaults.baseMaxStock
    target.infinite = preset.infinite == true
    target.metadata = preset.metadata or {}
    target.isDefault = isDefault or false
    target.slot = slot

    return target
end

local function applyDefaultListings(shopConfig, shop)
    if not Config.ShopDefaults.allowDefaultListings then return end
    if shop.owner then return end

    shop.listings = shop.listings or {}

    local defaults = (shopConfig and shopConfig.defaultListings) or Config.ShopDefaults.defaultListings
    if not defaults then return end

    for index, preset in ipairs(defaults) do
        local targetSlot = tonumber(preset.slot) or index
        if targetSlot >= 1 and targetSlot <= (shop.slots or Config.ShopDefaults.baseSlots) then
            local existing = shop.listings[targetSlot]
            if existing == nil or existing.isDefault then
                copyDefaultListing(shop, preset, true, targetSlot)
            end
        end
    end
end

local function normaliseShopData(shopConfig, shop)
    shop.id = shop.id or (shopConfig and shopConfig.id) or 'unknown'
    shop.name = shop.name or (shopConfig and shopConfig.label) or 'Shop'
    shop.level = shop.level or 1
    shop.xp = shop.xp or 0
    shop.slots = shop.slots or Config.ShopDefaults.baseSlots
    shop.maxStock = shop.maxStock or Config.ShopDefaults.baseMaxStock
    shop.cardPayment = shop.cardPayment or false
    shop.balance = shop.balance or 0
    shop.upgrades = shop.upgrades or {}
    shop.listings = shop.listings or {}

    for slot, listing in pairs(shop.listings) do
        if type(listing) ~= 'table' then
            shop.listings[slot] = nil
        else
            listing.metadata = listing.metadata or {}
            if listing.infinite == nil and tonumber(listing.quantity) == -1 then
                listing.infinite = true
            end

            if listing.infinite then
                listing.quantity = -1
            else
                local qty = tonumber(listing.quantity) or 0
                if qty < 0 then qty = 0 end
                if qty > shop.maxStock then qty = shop.maxStock end
                listing.quantity = qty
            end

            listing.isDefault = listing.isDefault == true
            listing.slot = slot
        end
    end

    applyDefaultListings(shopConfig, shop)
end

local function loadShopsFromDB()
    local results = MySQL.query.await('SELECT * FROM darkroses_shops', {})
    if not results then return end

    for _, row in ipairs(results) do
        local decoded = json.decode(row.data)
        if decoded then
            local cfg = getShopConfig(row.shop_id)
            normaliseShopData(cfg, decoded)
            shops[row.shop_id] = decoded
        else
            local cfg = getShopConfig(row.shop_id)
            if cfg then
                ensureShopExists(cfg)
            end
        end
    end
end

local function ensureShopExists(shopConfig)
    if shops[shopConfig.id] then return end

    local shopData = {
        id = shopConfig.id,
        owner = nil,
        name = shopConfig.label,
        level = 1,
        xp = 0,
        slots = Config.ShopDefaults.baseSlots,
        maxStock = Config.ShopDefaults.baseMaxStock,
        cardPayment = false,
        balance = 0,
        listings = {},
        upgrades = {},
        createdAt = os.time()
    }

    applyDefaultListings(shopConfig, shopData)

    shops[shopConfig.id] = shopData

    MySQL.insert.await('INSERT INTO darkroses_shops (shop_id, data) VALUES (?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data)', {
        shopConfig.id,
        json.encode(shopData)
    })
end

local function saveShop(shopId)
    local shop = shops[shopId]
    if not shop then return end

    if not shop.owner then
        local cfg = getShopConfig(shopId)
        applyDefaultListings(cfg, shop)
    end

    MySQL.update.await('UPDATE darkroses_shops SET data = ? WHERE shop_id = ?', {
        json.encode(shop),
        shopId
    })
end

local function notify(source, message, messageType)
    Config.Notify(source or 0, message, messageType)
end

local function getPlayerIdentifier(source)
    local framework = ensureESX()
    if not framework then return nil end

    local xPlayer = framework.GetPlayerFromId(source)
    if not xPlayer then return nil end
    return xPlayer.getIdentifier()
end

local function getShopById(shopId)
    return shops[shopId]
end

local function addXP(shop, amount)
    shop.xp = shop.xp + amount

    for level, data in pairs(Config.Levels) do
        if shop.xp >= data.xpRequired and level > shop.level then
            shop.level = level
            -- Optionale Benachrichtigung an Besitzer
        end
    end
end

local function getXPRewardForItem(listing)
    return listing and listing.quantity and listing.quantity * Config.ShopDefaults.xpPerItem or 0
end

function ShopServer:Initialize()
    ensureESX()
    Wait(500)
    loadShopsFromDB()

    for _, cfg in ipairs(Config.Shops) do
        ensureShopExists(cfg)
    end
end

function ShopServer:GetShopData(shopId)
    local shop = getShopById(shopId)
    if not shop then return nil end

    if not shop.owner then
        local cfg = getShopConfig(shopId)
        applyDefaultListings(cfg, shop)
        shops[shopId] = shop
        saveShop(shopId)
    end

    return shop
end

function ShopServer:GetShopDataRaw(shopId)
    return getShopById(shopId)
end

function ShopServer:GetShopDataResponse(shopId)
    local shop = self:GetShopData(shopId)
    return {
        success = shop ~= nil,
        shop = shop,
        timestamp = os.time()
    }
end

function ShopServer:ClaimShop(source, shopId)
    local framework = ensureESX()
    if not framework then
        notify(source, 'ESX nicht verfügbar.', 'error')
        return
    end

    local shopCfg
    for _, cfg in ipairs(Config.Shops) do
        if cfg.id == shopId then
            shopCfg = cfg
            break
        end
    end

    if not shopCfg then
        notify(source, 'Shop nicht gefunden.', 'error')
        return
    end

    local shop = getShopById(shopId)
    if not shop then
        ensureShopExists(shopCfg)
        shop = getShopById(shopId)
    end

    if shop.owner then
        notify(source, Config.LocaleStrings.alreadyOwned, 'error')
        return
    end

    local xPlayer = framework.GetPlayerFromId(source)
    if not xPlayer then
        return
    end

    if xPlayer.getAccount(Config.Accounts.purchase).money < shopCfg.price then
        notify(source, Config.LocaleStrings.noFunds, 'error')
        return
    end

    xPlayer.removeAccountMoney(Config.Accounts.purchase, shopCfg.price)
    shop.owner = xPlayer.getIdentifier()
    shop.ownerName = xPlayer.getName()
    shop.claimedAt = os.time()
    saveShop(shopId)
    notify(source, Config.LocaleStrings.purchaseSuccess, 'success')
end

function ShopServer:UpdateListing(source, data)
    local framework = ensureESX()
    if not framework then
        notify(source, 'ESX nicht verfügbar.', 'error')
        return
    end

    local shop = getShopById(data.shopId)
    if not shop then
        notify(source, 'Shopdaten nicht gefunden.', 'error')
        return
    end

    local identifier = getPlayerIdentifier(source)
    if shop.owner ~= identifier then
        notify(source, Config.LocaleStrings.notOwner, 'error')
        return
    end

    local slot = data.slotId
    if slot < 1 or slot > shop.slots then
        notify(source, 'Ungültiger Slot.', 'error')
        return
    end

    if not data.item or data.quantity <= 0 then
        local existing = shop.listings[slot]
        if existing and existing.isDefault then
            local cfg = getShopConfig(data.shopId)
            applyDefaultListings(cfg, shop)
        else
            shop.listings[slot] = nil
        end
        saveShop(data.shopId)
        notify(source, Config.LocaleStrings.listingRemoved, 'success')
        return
    end

    if data.quantity > shop.maxStock then
        data.quantity = shop.maxStock
    end

    shop.listings[slot] = {
        item = data.item,
        label = data.label,
        price = data.price,
        quantity = data.quantity,
        metadata = data.metadata or {},
        isDefault = false
    }

    saveShop(data.shopId)
    notify(source, Config.LocaleStrings.listingUpdated, 'success')
end

function ShopServer:PurchaseItem(source, shopId, slotId)
    local framework = ensureESX()
    if not framework then
        notify(source, 'ESX nicht verfügbar.', 'error')
        return
    end

    local shop = getShopById(shopId)
    if not shop then return end

    local listing = shop.listings[slotId]
    if not listing or listing.quantity <= 0 then
        notify(source, Config.LocaleStrings.insufficientStock, 'error')
        return
    end

    local xPlayer = framework.GetPlayerFromId(source)
    if not xPlayer then return end

    if xPlayer.getAccount(Config.Accounts.purchase).money < listing.price then
        notify(source, Config.LocaleStrings.noFunds, 'error')
        return
    end

    xPlayer.removeAccountMoney(Config.Accounts.purchase, listing.price)
    shop.balance = shop.balance + listing.price

    listing.quantity = listing.quantity - 1
    if listing.quantity <= 0 then
        shop.listings[slotId] = nil
    end

    addXP(shop, Config.ShopDefaults.xpPerItem)
    saveShop(shopId)

    notify(source, Config.LocaleStrings.purchaseItem, 'success')
end

function ShopServer:PurchaseUpgrade(source, shopId, upgradeId)
    local framework = ensureESX()
    if not framework then
        notify(source, 'ESX nicht verfügbar.', 'error')
        return
    end

    local shop = getShopById(shopId)
    if not shop then return end

    local identifier = getPlayerIdentifier(source)
    if shop.owner ~= identifier then
        notify(source, Config.LocaleStrings.notOwner, 'error')
        return
    end

    local upgrade = Config.Upgrades[upgradeId]
    if not upgrade then
        notify(source, Config.LocaleStrings.upgradeUnavailable, 'error')
        return
    end

    if (upgrade.levelRequired or 1) > shop.level then
        notify(source, 'Level zu niedrig.', 'error')
        return
    end

    local purchases = shop.upgrades[upgradeId] or 0
    if upgrade.maxPurchases and purchases >= upgrade.maxPurchases then
        notify(source, Config.LocaleStrings.upgradeUnavailable, 'error')
        return
    end

    local xPlayer = framework.GetPlayerFromId(source)
    if not xPlayer then return end

    if xPlayer.getAccount(Config.Accounts.upgrade).money < upgrade.cost then
        notify(source, Config.LocaleStrings.noFunds, 'error')
        return
    end

    xPlayer.removeAccountMoney(Config.Accounts.upgrade, upgrade.cost)
    shop.upgrades[upgradeId] = purchases + 1

    if upgrade.addSlots then
        shop.slots = shop.slots + upgrade.addSlots
    end

    if upgrade.addCapacity then
        shop.maxStock = shop.maxStock + upgrade.addCapacity
    end

    if upgradeId == 'card' then
        shop.cardPayment = true
    end

    saveShop(shopId)
    notify(source, Config.LocaleStrings.upgradePurchased, 'success')
end

function ShopServer:WithdrawBalance(source, shopId)
    local framework = ensureESX()
    if not framework then
        notify(source, 'ESX nicht verfügbar.', 'error')
        return
    end

    local shop = getShopById(shopId)
    if not shop then return end

    local identifier = getPlayerIdentifier(source)
    if shop.owner ~= identifier then
        notify(source, Config.LocaleStrings.notOwner, 'error')
        return
    end

    local balance = shop.balance or 0
    if balance <= 0 then
        notify(source, 'Kein Guthaben verfügbar.', 'error')
        return
    end

    local xPlayer = framework.GetPlayerFromId(source)
    if not xPlayer then return end

    xPlayer.addAccountMoney(Config.Accounts.saleDeposit, balance)
    shop.balance = 0
    saveShop(shopId)
    notify(source, Config.LocaleStrings.balanceWithdrawn, 'success')
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    if ensureESX() then
        ShopServer:Initialize()
        registerCallbacks()
    else
        print('[DarkRoses_Shop] ESX konnte beim Start nicht geladen werden. Warte auf ESX…')
        CreateThread(function()
            while not ensureESX() do
                Wait(250)
            end
            ShopServer:Initialize()
            registerCallbacks()
        end)
    end
end)

exports('getShopData', function(shopId)
    return ShopServer:GetShopDataResponse(shopId)
end)

RegisterNetEvent('darkroses_shop:claimShop', function(shopId)
    ShopServer:ClaimShop(source, shopId)
end)

RegisterNetEvent('darkroses_shop:updateListing', function(data)
    ShopServer:UpdateListing(source, data)
end)

RegisterNetEvent('darkroses_shop:purchaseItem', function(shopId, slotId)
    ShopServer:PurchaseItem(source, shopId, slotId)
end)

RegisterNetEvent('darkroses_shop:purchaseUpgrade', function(shopId, upgradeId)
    ShopServer:PurchaseUpgrade(source, shopId, upgradeId)
end)

RegisterNetEvent('darkroses_shop:withdrawBalance', function(shopId)
    ShopServer:WithdrawBalance(source, shopId)
end)

return ShopServer

