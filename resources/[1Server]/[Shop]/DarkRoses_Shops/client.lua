ESX = exports["es_extended"]:getSharedObject()

local stores = {}
local isNearStore = false
local isAtStore = false
local isNearAdminSpot = false
local isAtAdminSpot = false
local currentStore
local isAtCorporateMarket = false
local isNearCorporateMarket = false
local currentCorporateMarket
local isCorporateAllowed = false

local function shallowCopyTable(tbl)
    if type(tbl) ~= "table" then
        return tbl
    end

    local copy = {}
    for key, value in pairs(tbl) do
        copy[key] = value
    end

    return copy
end

local function resolveClientMetadataEntry(itemData)
    if not Config.itemMetadata or type(itemData) ~= "table" then
        return nil
    end

    if itemData.id ~= nil and Config.itemMetadata[itemData.id] then
        return Config.itemMetadata[itemData.id]
    end

    if itemData.Item and Config.itemMetadata[itemData.Item] then
        return Config.itemMetadata[itemData.Item]
    end

    return nil
end

local function enrichItemWithCustomImage(itemData)
    if type(itemData) ~= "table" then
        return itemData
    end

    local clonedItem = shallowCopyTable(itemData)

    if not clonedItem.customImage then
        local metadataEntry = resolveClientMetadataEntry(clonedItem)
        if metadataEntry and metadataEntry.customImage then
            clonedItem.customImage = metadataEntry.customImage
        end
    end

    return clonedItem
end

local function prepareItemsForUI(items)
    if type(items) ~= "table" then
        return items
    end

    local prepared = {}

    if #items > 0 then
        for index, item in ipairs(items) do
            prepared[index] = enrichItemWithCustomImage(item)
        end
    else
        for key, item in pairs(items) do
            prepared[key] = enrichItemWithCustomImage(item)
        end
    end

    return prepared
end

RegisterNetEvent('my247:msg')
AddEventHandler('my247:msg', function(msg)
	ShowNotification(msg)
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    -- get all data again at this point
    refreshStores()
    isEmployee()

    Citizen.Wait(1500)

    for k, v in pairs(stores) do

        if Config.SpecialBlips[v.id] == nil then

            local name = Config.Blip.label
            
            local blip = AddBlipForCoord(v.posX, v.posY, v.posZ)
            SetBlipSprite (blip, Config.Blip.sprite)
            SetBlipScale  (blip, Config.Blip.scale)
            SetBlipDisplay(blip, 4)
            SetBlipColour (blip, Config.Blip.color)
            SetBlipAsShortRange(blip, Config.Blip.shortRange)
            BeginTextCommandSetBlipName('STRING') 
            AddTextComponentString(name)
            EndTextCommandSetBlipName(blip)
        else
            local name = Config.SpecialBlips[v.id].label
            
            local blip = AddBlipForCoord(v.posX, v.posY, v.posZ)
            SetBlipSprite (blip, Config.SpecialBlips[v.id].sprite)
            SetBlipScale  (blip, Config.Blip.scale)
            SetBlipDisplay(blip, 4)
            SetBlipColour (blip, Config.SpecialBlips[v.id].color)
            SetBlipAsShortRange(blip, Config.Blip.shortRange)
            BeginTextCommandSetBlipName('STRING') 
            AddTextComponentString(name)
            EndTextCommandSetBlipName(blip)
        end
    end

    if Config.enableCorporateMarket and #Config.corporateMarket > 0 then
        if isCorporateAllowed then
            for k, v in pairs(Config.corporateMarket) do
                local name = v.name
                    
                local blip = AddBlipForCoord(v.vec3.x, v.vec3.y, v.vec3.z)
                SetBlipSprite (blip, Config.Blip.sprite)
                SetBlipScale  (blip, Config.Blip.scale)
                SetBlipDisplay(blip, 4)
                SetBlipColour (blip, Config.Blip.corporateBlipColor)
                SetBlipAsShortRange(blip, Config.Blip.shortRange)
                BeginTextCommandSetBlipName('STRING') 
                AddTextComponentString(name)
                EndTextCommandSetBlipName(blip)
            end
        end
    end
end)

-- DEBUG COMMANDS

RegisterCommand('registershop', function(source, args, rawCommand)
    local playerCoords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('my247:addshop', playerCoords)
end, false)

RegisterCommand('setadmin', function(source, args, rawCommand)
    local playerCoords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('my247:setadmin', args[1], playerCoords)
end, false)

--

function isEmployee()
    ESX.TriggerServerCallback('my247:isSomewhereEmployee', function(isEmployee)
        if isEmployee then
            isCorporateAllowed = true
        elseif stores ~= nil then
            for k, v in pairs(stores) do
                if v.isOwner then
                    isCorporateAllowed = true
                    break
                end
            end
        end
    
    end)
end


Citizen.CreateThread(function()
    Citizen.Wait(1500)

    for k, v in pairs(stores) do

        if Config.SpecialBlips[v.id] == nil then

            local name = Config.Blip.label
            
            local blip = AddBlipForCoord(v.posX, v.posY, v.posZ)
            SetBlipSprite (blip, Config.Blip.sprite)
            SetBlipScale  (blip, Config.Blip.scale)
            SetBlipDisplay(blip, 4)
            SetBlipColour (blip, Config.Blip.color)
            SetBlipAsShortRange(blip, Config.Blip.shortRange)
            BeginTextCommandSetBlipName('STRING') 
            AddTextComponentString(name)
            EndTextCommandSetBlipName(blip)
        else
            local name = Config.SpecialBlips[v.id].label
            
            local blip = AddBlipForCoord(v.posX, v.posY, v.posZ)
            SetBlipSprite (blip, Config.SpecialBlips[v.id].sprite)
            SetBlipScale  (blip, Config.Blip.scale)
            SetBlipDisplay(blip, 4)
            SetBlipColour (blip, Config.SpecialBlips[v.id].color)
            SetBlipAsShortRange(blip, Config.Blip.shortRange)
            BeginTextCommandSetBlipName('STRING') 
            AddTextComponentString(name)
            EndTextCommandSetBlipName(blip)
        end
    end

    if Config.enableCorporateMarket and #Config.corporateMarket > 0 then
        if isCorporateAllowed then
            for k, v in pairs(Config.corporateMarket) do
                local name = v.name
                    
                local blip = AddBlipForCoord(v.vec3.x, v.vec3.y, v.vec3.z)
                SetBlipSprite (blip, Config.Blip.sprite)
                SetBlipScale  (blip, Config.Blip.scale)
                SetBlipDisplay(blip, 4)
                SetBlipColour (blip, Config.Blip.corporateBlipColor)
                SetBlipAsShortRange(blip, Config.Blip.shortRange)
                BeginTextCommandSetBlipName('STRING') 
                AddTextComponentString(name)
                EndTextCommandSetBlipName(blip)
            end
        end
    end

end)

Citizen.CreateThread(function()

    Citizen.Wait(200)
    refreshStores()
    isEmployee()

    while true do
        local playerPos = GetEntityCoords(PlayerPedId())

        isNearStore = false
        isAtStore = false
        isNearAdminSpot = false
        isAtAdminSpot = false
        isNearCorporateMarket = false
        isAtCorporateMarket = false

        for k, v in pairs(stores) do
            local dist = #(playerPos - v.vec3Pos)
            if dist < 1.5 then
                currentStore = v
                isAtStore = true
                isNearStore = true
            elseif dist < 25.0 then
                currentStore = v
                isNearStore = true
            end

            
            -- if v.isOwner or v.owner == nil or v.owner == '' then
            local distAdmin = #(playerPos - v.vec3PosAdmin)

            if distAdmin < 1.5 then
                currentStore = v
                
                isAtAdminSpot = true
                isNearAdminSpot = true
            elseif distAdmin < 25.0 then
                currentStore = v
                isNearAdminSpot = true
            end
            -- end
        end

        if Config.enableCorporateMarket and #Config.corporateMarket > 0 then
            if isCorporateAllowed then
                for k, v in pairs(Config.corporateMarket) do
                    local distMarket = #(playerPos - v.vec3)
                    if distMarket < 1.5 then
                        currentCorporateMarket = v
                        isAtCorporateMarket = true
                        isNearCorporateMarket = true

                    elseif distMarket < 25.0 then
                        isNearCorporateMarket = true
                    end
                end
            end
        end

        Citizen.Wait(350)
    end


end)



Citizen.CreateThread(function()
    while true do
        if isNearStore and currentStore ~= nil then
            DrawMarker(27, currentStore.posX, currentStore.posY, currentStore.posZ - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*1.5, 1.0*1.5, 1.0, Config.Marker.color.r, Config.Marker.color.g, Config.Marker.color.b, Config.Marker.color.a, false, false, 2, false, false, false, false)
        end

        if isNearAdminSpot and currentStore ~= nil then

            DrawMarker(27, currentStore.admin_posX, currentStore.admin_posY, currentStore.admin_posZ - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*1.5, 1.0*1.5, 1.0, Config.Marker.color.r, Config.Marker.color.g, Config.Marker.color.b, Config.Marker.color.a, false, false, 2, false, false, false, false)
        end

        if isNearCorporateMarket and currentCorporateMarket ~= nil then
            DrawMarker(27, currentCorporateMarket.vec3.x, currentCorporateMarket.vec3.y, currentCorporateMarket.vec3.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*1.5, 1.0*1.5, 1.0, Config.Marker.color.r, Config.Marker.color.g, Config.Marker.color.b, Config.Marker.color.a, false, false, 2, false, false, false, false)
        end

        if isAtCorporateMarket then
            showInfobar(Translations[Config.Locale]['infobar_buyitems'])
            if IsControlJustReleased(0, 38) then
                local itemsForUi = prepareItemsForUI(Config.corporateMarketItems[currentCorporateMarket.content])
                SendNUIMessage({ 
                    action = "show", 
                    itemsToSell = itemsForUi,
                    -- categories = currentStore.categories,
                    shopID = 0,
                    shopOwnerName = currentCorporateMarket.name
                })
                SetNuiFocus(true, true)
            end
        end

        if isAtStore then
            showInfobar(Translations[Config.Locale]['infobar_buyitems'])
            if IsControlJustReleased(0, 38) then
                if currentStore.owner ~= nil and currentStore.owner ~= '' then
                    ESX.TriggerServerCallback('my247:fetchItemsFromShop_Customer', function(shopItems)
                        -- 
                        -- OPEN UI HERE FOR THE CUSTOMER
                        -- shopItems = 
                        --  {
                        --     id
                        --     shopID
                        --     Item
                        --     label
                        --     amount
                        --     price
                        --  } 
                        --
                        --  print('Open UI at ' .. currentStore.id)
                        --  print('Item count at this shop: ' .. #shopItems)
                        local itemsForUi = prepareItemsForUI(shopItems)
                        SendNUIMessage({ 
                            action = "show", 
                            itemsToSell = itemsForUi,
                            -- categories = currentStore.categories,
                            shopID = currentStore.id,
                            shopOwnerName = currentStore.ownerName
                        })
                        SetNuiFocus(true, true)

                    end, currentStore.id)
                elseif Config.enableDefaultShops == true then
                    -- open default shop
                    -- print('default shop')
                    if currentStore.default_shop_type == nil or currentStore.default_shop_type == '' or currentStore.default_shop_type == 'default' or Config.specialShopTypes[currentStore.default_shop_type] == nil then
                        local itemsForUi = prepareItemsForUI(Config.defaultItems)
                        SendNUIMessage({ 
                            action = "show", 
                            itemsToSell = itemsForUi,
                            -- categories = currentStore.categories,
                            shopID = 0,
                            shopOwnerName = Translations[Config.Locale]['no_owner']
                        })
                        SetNuiFocus(true, true)
                    else
                        -- special default shop type
                        local itemsForUi = prepareItemsForUI(Config.specialShopTypes[currentStore.default_shop_type])
                        SendNUIMessage({ 
                            action = "show", 
                            itemsToSell = itemsForUi,
                            -- categories = currentStore.categories,
                            shopID = 0,
                            shopOwnerName = Translations[Config.Locale]['no_owner']
                        })
                        SetNuiFocus(true, true)
                    end
                else
                    ShowNotification(Translations[Config.Locale]['shop_not_owned'])
                end
            end
        end

        if isAtAdminSpot then
            if currentStore.owner ~= nil and currentStore.owner ~= '' then
                if currentStore.isOwner then
                    showInfobar(Translations[Config.Locale]['infobar_manage'])
                    if IsControlJustReleased(0, 38) then

                        ESX.TriggerServerCallback('my247:fetchStoreData', function(shopItems, employees, logEntries, _currentRevenue, _totalRevenue, _inventory, _availablePlayers, _topProducts, _playerName)
                            -- 
                            -- OPEN UI HERE FOR THE OWNER --
                            --
                            local itemsForUi = prepareItemsForUI(shopItems)
                            SendNUIMessage({ 
                                action = "management", 
                                totalRevenue = _totalRevenue,
                                currentRevenue = _currentRevenue,
                                revenueLog = logEntries,
                                itemsList = itemsForUi,
                                employees = employees,
                                -- marketItems = Config.MarketItems,
                                rankList = Config.RankList,
                                isShopOwner = true, -- when this is true the player can access the wallet and employees management
                                shopID = currentStore.id,
                                shopOwnerName = _playerName,
                                inventoryItems = _inventory,
                                availablePlayers = _availablePlayers,
                                sellPrice = Config.SellPrice,
                                topProducts = _topProducts,
                            })
                            SetNuiFocus(true, true)
        
                        end, currentStore.id)
                    end
                else
                    showInfobar(Translations[Config.Locale]['infobar_work'])
                    if IsControlJustReleased(0, 38) then
                        ESX.TriggerServerCallback('my247:isEmployee', function(isEmployee)
                            if isEmployee then
                                ESX.TriggerServerCallback('my247:fetchStoreData', function(shopItems, employees, logEntries, _currentRevenue, _totalRevenue, _inventory, _availablePlayers, _topProducts, _playerName)
                                    -- 
                                    -- OPEN UI HERE FOR THE EMPLOYEE --
                                    --
                                    local itemsForUi = prepareItemsForUI(shopItems)
                                    SendNUIMessage({ 
                                        action = "management", 
                                        totalRevenue = _totalRevenue,
                                        currentRevenue = _currentRevenue,
                                        revenueLog = logEntries,
                                        itemsList = itemsForUi,
                                        employees = employees,
                                        -- marketItems = Config.MarketItems,
                                        rankList = Config.RankList,
                                        isShopOwner = false, -- when this is true the player can access the wallet and employees management
                                        shopID = currentStore.id,
                                        shopOwnerName = _playerName,
                                        inventoryItems = _inventory,
                                        availablePlayers = _availablePlayers,
                                        sellPrice = Config.SellPrice,
                                        topProducts = _topProducts,
                                    })
                                    SetNuiFocus(true, true)
                
                                end, currentStore.id)
                            else
                                ShowNotification(Translations[Config.Locale]['no_access'])
                            end
                        
                        end, currentStore.id)
                    end
                end
            elseif currentStore.is_buyable == nil or currentStore.is_buyable == 1 then
                -- available to be purchased
                showInfobar(Translations[Config.Locale]['info_buy'] .. Config.BuyPrice .. Translations[Config.Locale]['info_buy2'])
                if IsControlJustReleased(0, 38) then
                    tryBuyShop(currentStore.id)
                end
            else
                showInfobar(Translations[Config.Locale]['info_buy_not_possible'])
            end

        end 

        Citizen.Wait(1)
    end
end)

RegisterNetEvent('my247:refresh')
AddEventHandler('my247:refresh', function()

    refreshStores()

end)

function tryBuyShop(shopID)
    local tryBuy = true
    local buyCountdown = 250
    Citizen.CreateThread(function()
        while tryBuy do
            if isAtAdminSpot then
                if IsControlPressed(0, 191) then
                    showInfobar(Translations[Config.Locale]['info_confirm'] .. Config.BuyPrice .. Translations[Config.Locale]['info_confirm2'])
                    buyCountdown = buyCountdown - 1
                    if buyCountdown <= 0 then
                        TriggerServerEvent('my247:buyStore', shopID, Config.BuyPrice)
                        tryBuy = false
                        break
                    end
                else
                    showInfobar(Translations[Config.Locale]['info_confirm_hold'] .. Config.BuyPrice .. Translations[Config.Locale]['info_confirm_hold2'])
                end
            else
                ShowNotification(Translations[Config.Locale]['buy_abort'])
                tryBuy = false
                break
            end
            Citizen.Wait(1)
        end
    end)
end

-- NUI Events


-- local Log = {
--     {shopID = 1, itemsPurchased = {quantity = 2, name = Water, id = 2}, itemsPurchasedAmount = 1, revenue = 120, timeStamp = '03.10.2024 - 14:30'},
--     {shopID = 1, itemsPurchased = {quantity = 2, name = Water, id = 2}, itemsPurchasedAmount = 2, revenue = 90, timeStamp = '03.10.2024 - 14:30'},
--     {shopID = 1, itemsPurchased = {quantity = 2, name = Water, id = 2}, itemsPurchasedAmount = 1, revenue = 120, timeStamp = '03.10.2024 - 14:30'},
--     {shopID = 1, itemsPurchased = {quantity = 2, name = Water, id = 2}, itemsPurchasedAmount = 4, revenue = 123, timeStamp = '03.10.2024 - 14:30'},
-- }

RegisterNUICallback("withdrawFromWallet", function(result)
    local shopID = result.shopID
    local amount = result.amount

    TriggerServerEvent('my247:withdraw', shopID, amount)

    Wait(250)

    ESX.TriggerServerCallback('my247:fetchStoreData', function(shopItems, employees, logEntries, _currentRevenue, _totalRevenue)
        -- print('got new data: ' .. _currentRevenue)
        -- print('2nd: ' .. _totalRevenue)
        SendNUIMessage({
            action = 'refreshData',
            totalRevenue = _totalRevenue,
            currentRevenue = _currentRevenue,
            revenueLog = logEntries
        })
        -- print('updated the wallet list')
    end, shopID)
end)

RegisterNUICallback("depositToWallet", function(result)
    local shopID = result.shopID
    local amount = result.amount

    TriggerServerEvent('my247:deposit', shopID, amount)
    -- print('refreshed data')
    Wait(250)

    ESX.TriggerServerCallback('my247:fetchStoreData', function(shopItems, employees, logEntries, _currentRevenue, _totalRevenue)
        -- print('got new data: ' .. _currentRevenue)
        -- print('2nd: ' .. _totalRevenue)
        SendNUIMessage({
            action = 'refreshData',
            totalRevenue = _totalRevenue,
            currentRevenue = _currentRevenue,
            revenueLog = logEntries
        })
        -- print('updated the wallet list')
    end, shopID)

end)

RegisterNUICallback("fireEmployee", function(result) 
    local shopID = result.shopID
    local targetIdentifier = result.targetIdentifier
    -- print('SHOULD FIRE ' .. targetIdentifier)
    TriggerServerEvent('my247:fireEmployee', shopID, targetIdentifier)

    Citizen.Wait(250)

    ESX.TriggerServerCallback('my247:fetchStoreData', function(shopItems, employees, logEntries, currentRevenue, totalRevenue)
        updatedEmployees = employees
        SendNUIMessage({
            action = 'refreshData',
            employees = updatedEmployees
        })
        print('updated the employee list')
    end, shopID)
end)

RegisterNUICallback("hireEmployee", function(result)
    local shopID = result.shopID 
    local targetSource = result.targetSource

    -- print('SHOULD HIRE ' .. targetSource)

    TriggerServerEvent('my247:hireEmployee', shopID, targetSource)

    Citizen.Wait(250)

    ESX.TriggerServerCallback('my247:fetchStoreData', function(shopItems, employees, logEntries, currentRevenue, totalRevenue)
        updatedEmployees = employees
        SendNUIMessage({
            action = 'refreshData',
            employees = updatedEmployees
        })
        print('updated the employee list')
    end, shopID)
end)

RegisterNUICallback("editEmployee", function(result) 
    local shopID = result.shopID
    local targetIdentifier = result.targetIdentifier
    local newRank = result.newRank
    -- print('CHANGE TO NEW RANK ' .. newRank .. ' for ' .. targetIdentifier)
    -- print(json.encode(result))
    for k, v in pairs(Config.RankList) do
        if v.id == newRank then
            TriggerServerEvent('my247:editEmployee', shopID, targetIdentifier, v.name, v.id)

            break
        end
    end

    Citizen.Wait(250)

    ESX.TriggerServerCallback('my247:fetchStoreData', function(shopItems, employees, logEntries, currentRevenue, totalRevenue)
        updatedEmployees = employees
        SendNUIMessage({
            action = 'refreshData',
            employees = updatedEmployees
        })
        -- print('updated the employee list')
    end, shopID)

    
end)




RegisterNUICallback("getUpdatedItemsList", function(result)
    -- print('updated items list')
    -- print(json.encode(result))
    local shopID = result.shopID
    local updatedItemList = nil

    -- local updatedItemList = {
    --     {id = 1, shopID = 1, category = 'food', Item = 'sandwich', label = 'Sandwich_CHANGED', description = 'This is a sandwich BLA BLA', amount = 68, price = 5},
    --     {id = 2, shopID = 1, category = 'food', Item = 'water', label = 'Water', description = 'This is a water', amount = 68, price = 800},
    --     {id = 3, shopID = 1, category = 'food', Item = 'cola', label = 'cola', description = 'This is a cola', amount = 68, price = 700},
    --     {id = 4, shopID = 1, category = 'food', Item = 'pepsi', label = 'pepsi', description = 'This is a pepsi', amount = 68, price = 1},
    -- }

    -- SendNUIMessage({
    -- action = 'refreshData',
    -- itemList = updatedItemList})
    -- print('REFRESHED THE ITEM LIST NOW. New table was sent.')
    Citizen.Wait(200)
    -- final, for testing we will use a debug table
    ESX.TriggerServerCallback('my247:fetchStoreData', function(shopItems, employees, logEntries, currentRevenue, totalRevenue)
        updatedItemList = shopItems
        SendNUIMessage({
            action = 'refreshData',
            itemsList = prepareItemsForUI(updatedItemList)
        })
        -- print('updated the item list')
    end, shopID)


end)




function refreshStores()
    ESX.TriggerServerCallback('my247:fetchAllStores', function(stores_result)
        -- print('fetched ' .. #stores_result .. ' stores')
        stores = stores_result
        for k, v in pairs(stores) do
            local vector3Coords = vector3(v.posX, v.posY, v.posZ)
            local vector3Coords_admin = vector3(v.admin_posX, v.admin_posY, v.admin_posZ)
            v.vec3Pos = vector3Coords
            v.vec3PosAdmin = vector3Coords_admin
        end
    end)
end


function ShowNotification(text)
	SetNotificationTextEntry('STRING')
    AddTextComponentString(text)
	DrawNotification(false, true)
end

function showInfobar(msg)

	CurrentActionMsg  = msg
	SetTextComponentFormat('STRING')
	AddTextComponentString(CurrentActionMsg)
	DisplayHelpTextFromStringLabel(0, 0, 1, -1)

end