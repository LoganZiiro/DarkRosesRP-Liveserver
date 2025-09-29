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
    
    ESX.RegisterServerCallback('darkroses_shop:getPlayerItems', function(source, cb)
        cb(ShopServer:GetPlayerItems(source))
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
            shops[row.shop_id].cost = cfg and cfg.price or 0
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
        createdAt = os.time(),
        cost = shopConfig.price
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
        return
    end

    local payload = json.encode(shop)
    if not payload or payload == 'null' then
        if Config.Debug then
            print(('[DarkRoses_Shop] Warnung: saveShop -> leere Daten für %s'):format(shopId))
        end
        return
    end

    MySQL.update.await('UPDATE darkroses_shops SET data = ? WHERE shop_id = ?', {
        payload,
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
    local cfg = getShopConfig(shopId)
    
    -- Filtere Standard-Listings wenn Shop einen Besitzer hat
    local filteredListings = {}
    if shop and shop.listings then
        for slot, listing in pairs(shop.listings) do
            -- Zeige Standard-Listings nur wenn Shop keinen Besitzer hat
            if not shop.owner or not listing.isDefault then
                filteredListings[slot] = listing
            end
        end
    end
    
    return {
        success = shop ~= nil,
        shop = {
            id = shop and shop.id or shopId,
            owner = shop and shop.owner or nil,
            ownerName = shop and shop.ownerName or nil,
            level = shop and shop.level or 1,
            xp = shop and shop.xp or 0,
            slots = shop and shop.slots or Config.ShopDefaults.baseSlots,
            maxStock = shop and shop.maxStock or Config.ShopDefaults.baseMaxStock,
            cardPayment = shop and shop.cardPayment or false,
            balance = shop and shop.balance or 0,
            listings = filteredListings,
            config = cfg and {
                id = cfg.id,
                label = cfg.label,
                price = cfg.price
            } or nil,
            cost = shop and shop.cost or (cfg and cfg.price or 0)
        },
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
    
    -- Entferne alle Standard-Listings wenn Shop gekauft wird
    for slot, listing in pairs(shop.listings) do
        if listing.isDefault then
            shop.listings[slot] = nil
        end
    end
    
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

function ShopServer:PurchaseItem(source, shopId, slotId, paymentMethod)
    local framework = ensureESX()
    if not framework then
        notify(source, 'ESX nicht verfügbar.', 'error')
        return
    end

    local shop = getShopById(shopId)
    if not shop then return end

    local listing = shop.listings[slotId]
    if not listing then
        notify(source, Config.LocaleStrings.insufficientStock, 'error')
        return
    end

    local isInfinite = listing.infinite or (listing.quantity and listing.quantity < 0)

    if not isInfinite and listing.quantity <= 0 then
        notify(source, Config.LocaleStrings.insufficientStock, 'error')
        return
    end

    local xPlayer = framework.GetPlayerFromId(source)
    if not xPlayer then return end

    -- Geld prüfen und abbuchen
    local chargedFrom = nil

    -- Bargeld bevorzugen, wenn konfiguriert oder Shop noch keinen Besitzer hat
    if paymentMethod == 'cash' or (Config.UseCashForPurchases or not shop.owner) then
        local cash = xPlayer.getMoney and xPlayer.getMoney() or 0
        if cash >= listing.price then
            xPlayer.removeMoney(listing.price)
            chargedFrom = 'cash'
        end
    end

    if not chargedFrom then
        local account = paymentMethod == 'bank' and (Config.Accounts.purchase or 'bank') or (Config.Accounts.purchase or 'bank')
        local accountData = xPlayer.getAccount and xPlayer.getAccount(account)
        local balance = accountData and accountData.money or 0

        if balance >= listing.price then
            xPlayer.removeAccountMoney(account, listing.price)
            chargedFrom = account
        end
    end

    if not chargedFrom then
        notify(source, Config.LocaleStrings.noFunds, 'error')
        return
    end

    shop.balance = shop.balance + listing.price

    -- Item vergeben
    local giveSuccess = true

    if Config.InventoryBridge and Config.InventoryBridge.GiveItem then
        local ok, err = pcall(function()
            Config.InventoryBridge.GiveItem(source, listing.item, 1, listing.metadata)
        end)
        if not ok then
            giveSuccess = false
            if Config.Debug then
                print(('[DarkRoses_Shop] InventoryBridge Fehler: %s'):format(err))
            end
        end
    else
        local success = pcall(function()
            xPlayer.addInventoryItem(listing.item, 1)
        end)

        if not success then
            giveSuccess = false
            if Config.Debug then
                print('[DarkRoses_Shop] addInventoryItem fehlgeschlagen.')
            end
        end
    end

    if not giveSuccess then
        if chargedFrom == 'cash' then
            xPlayer.addMoney(listing.price)
        else
            xPlayer.addAccountMoney(chargedFrom, listing.price)
        end
        shop.balance = shop.balance - listing.price
        notify(source, Config.LocaleStrings.inventoryMissing or 'Item konnte nicht ausgegeben werden.', 'error')
        return
    end

    if not isInfinite then
        listing.quantity = listing.quantity - 1
        if listing.quantity <= 0 then
            shop.listings[slotId] = nil
        end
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

function ShopServer:GetPlayerItems(source)
    print('DEBUG: GetPlayerItems called for source:', source)
    
    local framework = ensureESX()
    if not framework then 
        print('DEBUG: ESX not available in GetPlayerItems')
        return {} 
    end
    
    local xPlayer = framework.GetPlayerFromId(source)
    if not xPlayer then 
        print('DEBUG: xPlayer not found in GetPlayerItems for source:', source)
        return {} 
    end
    
    local items = {}
    
    -- Verwende tgiann-inventory anstatt Standard-ESX Inventory
    if Config.InventoryResource == 'tgiann-inventory' then
        print('DEBUG: Using tgiann-inventory system')
        
        -- Teste verschiedene mögliche tgiann-inventory Exports
        local inventory = nil
        local exportUsed = nil
        
        -- Versuche getPlayerInventory
        local success1, result1 = pcall(function()
            return exports[Config.InventoryResource]:getPlayerInventory(source)
        end)
        
        if success1 and result1 then
            inventory = result1
            exportUsed = 'getPlayerInventory'
        else
            -- Versuche getInventory
            local success2, result2 = pcall(function()
                return exports[Config.InventoryResource]:getInventory(source)
            end)
            
            if success2 and result2 then
                inventory = result2
                exportUsed = 'getInventory'
            else
                -- Versuche getPlayerItems
                local success3, result3 = pcall(function()
                    return exports[Config.InventoryResource]:getPlayerItems(source)
                end)
                
                if success3 and result3 then
                    inventory = result3
                    exportUsed = 'getPlayerItems'
                else
                    -- Versuche getItems
                    local success4, result4 = pcall(function()
                        return exports[Config.InventoryResource]:getItems(source)
                    end)
                    
                    if success4 and result4 then
                        inventory = result4
                        exportUsed = 'getItems'
                    end
                end
            end
        end
        
        if inventory and exportUsed then
            print('DEBUG: Successfully got inventory using export:', exportUsed)
            print('DEBUG: tgiann-inventory returned:', json.encode(inventory))
            
            -- Verarbeite das Inventar je nach Format
            if type(inventory) == 'table' then
                for itemName, itemData in pairs(inventory) do
                    if type(itemData) == 'table' and itemData.count and itemData.count > 0 then
                        print('DEBUG: Found item:', itemName, 'count:', itemData.count)
                        table.insert(items, {
                            name = itemName,
                            label = itemData.label or itemName,
                            count = itemData.count,
                            metadata = itemData.metadata or {}
                        })
                    elseif type(itemData) == 'number' and itemData > 0 then
                        print('DEBUG: Found item (count only):', itemName, 'count:', itemData)
                        table.insert(items, {
                            name = itemName,
                            label = itemName,
                            count = itemData,
                            metadata = {}
                        })
                    end
                end
            elseif type(inventory) == 'array' then
                -- Falls es ein Array ist
                for _, item in ipairs(inventory) do
                    if item.count and item.count > 0 then
                        print('DEBUG: Found item (array format):', item.name, 'count:', item.count)
                        table.insert(items, {
                            name = item.name,
                            label = item.label or item.name,
                            count = item.count,
                            metadata = item.metadata or {}
                        })
                    end
                end
            end
        else
            print('DEBUG: No working tgiann-inventory export found, trying ESX fallback')
            print('DEBUG: This means tgiann-inventory exports are not working as expected')
            
            -- Fallback zu ESX Inventory
            local esxInventory = xPlayer.getInventory()
            print('DEBUG: ESX inventory has', #esxInventory, 'items')
            for _, item in ipairs(esxInventory) do
                if item.count > 0 then
                    print('DEBUG: Found item (ESX fallback):', item.name, 'count:', item.count)
                    table.insert(items, {
                        name = item.name,
                        label = item.label,
                        count = item.count,
                        metadata = item.metadata or {}
                    })
                end
            end
        end
    else
        -- Fallback für Standard-ESX Inventory
        print('DEBUG: Using standard ESX inventory')
        local inventory = xPlayer.getInventory()
        print('DEBUG: Player inventory has', #inventory, 'items')
        
        for _, item in ipairs(inventory) do
            if item.count > 0 then
                print('DEBUG: Found item:', item.name, 'count:', item.count)
                table.insert(items, {
                    name = item.name,
                    label = item.label,
                    count = item.count,
                    metadata = item.metadata or {}
                })
            end
        end
    end
    
    print('DEBUG: Returning', #items, 'items to client')
    return items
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

RegisterNetEvent('darkroses_shop:openShopTarget', function(shopId)
    local framework = ensureESX()
    if not framework then return end

    local shop = ShopServer:GetShopData(shopId)
    if not shop then
        notify(source, 'Shop nicht gefunden.', 'error')
        return
    end

    local identifier = getPlayerIdentifier(source)
    if shop.owner == identifier then
        TriggerClientEvent('darkroses_shop:openShop', source, shopId)
        return
    end

    if not shop.owner then
        TriggerClientEvent('darkroses_shop:openShop', source, shopId)
        return
    end

    notify(source, Config.LocaleStrings.notOwner, 'error')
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

RegisterNetEvent('darkroses_shop:addItemToSlot', function(shopId, slotId, item)
    print('DEBUG: addItemToSlot called with shopId:', shopId, 'slotId:', slotId, 'item:', json.encode(item))
    
    local framework = ensureESX()
    if not framework then 
        print('DEBUG: ESX not available')
        return 
    end

    local shop = getShopById(shopId)
    if not shop then
        print('DEBUG: Shop not found:', shopId)
        notify(source, 'Shop nicht gefunden.', 'error')
        return
    end

    local identifier = getPlayerIdentifier(source)
    if shop.owner ~= identifier then
        print('DEBUG: Player is not owner. Player:', identifier, 'Owner:', shop.owner)
        notify(source, Config.LocaleStrings.notOwner, 'error')
        return
    end

    local xPlayer = framework.GetPlayerFromId(source)
    if not xPlayer then 
        print('DEBUG: xPlayer not found for source:', source)
        return 
    end

    -- Prüfe ob Spieler das Item hat (je nach Inventory-System)
    local playerItem = nil
    local itemCount = 0
    
    if Config.InventoryResource == 'tgiann-inventory' then
        print('DEBUG: Checking item - tgiann-inventory exports not working, using ESX')
        -- Da tgiann-inventory Exports nicht funktionieren, verwende ESX
        playerItem = xPlayer.getInventoryItem(item.name)
        itemCount = playerItem and playerItem.count or 0
        print('DEBUG: Item found via ESX:', item.name, 'count:', itemCount)
    else
        print('DEBUG: Checking item in standard ESX inventory')
        playerItem = xPlayer.getInventoryItem(item.name)
        itemCount = playerItem and playerItem.count or 0
    end
    
    if itemCount < 1 then
        print('DEBUG: Player does not have item:', item.name, 'count:', itemCount)
        notify(source, 'Du hast dieses Item nicht.', 'error')
        return
    end

    print('DEBUG: Adding item to shop. Item:', item.name, 'Count:', itemCount)

    -- Entferne Item vom Spieler (je nach Inventory-System)
    if Config.InventoryResource == 'tgiann-inventory' then
        print('DEBUG: Removing item - tgiann-inventory exports not working, using ESX')
        -- Da tgiann-inventory Exports nicht funktionieren, verwende ESX
        xPlayer.removeInventoryItem(item.name, 1)
        print('DEBUG: Successfully removed item via ESX fallback')
    else
        print('DEBUG: Removing item via standard ESX')
        xPlayer.removeInventoryItem(item.name, 1)
    end

    -- Füge Item zum Shop hinzu
    shop.listings[slotId] = {
        item = item.name,
        label = item.label,
        price = 10, -- Standard-Preis, könnte konfigurierbar gemacht werden
        quantity = 1,
        metadata = item.metadata or {},
        isDefault = false,
        slot = slotId
    }

    saveShop(shopId)
    notify(source, 'Item wurde zum Shop hinzugefügt.', 'success')
    print('DEBUG: Item successfully added to shop')
end)

RegisterNetEvent('darkroses_shop:openManagement', function(shopId)
    local framework = ensureESX()
    if not framework then return end

    local shop = ShopServer:GetShopData(shopId)
    if not shop then
        notify(source, 'Shop nicht gefunden.', 'error')
        return
    end

    local identifier = getPlayerIdentifier(source)
    if shop.owner ~= identifier then
        notify(source, Config.LocaleStrings.notOwner, 'error')
        return
    end

    -- Öffne Management-Interface statt normalen Shop
    TriggerClientEvent('darkroses_shop:openManagement', source, shopId)
end)

return ShopServer

