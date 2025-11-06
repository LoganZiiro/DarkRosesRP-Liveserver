ESX = nil

Citizen.CreateThread(function()
	while ESX == nil do
		TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
		Citizen.Wait(0)
	end
end)

local ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) 
    ESX = obj 
end)

-- Hilfsfunktion: Prüft ob der Jobgrade erlaubt ist
function HasAllowedJobGrade()
    if not ESX.PlayerData or not ESX.PlayerData.job then
        return false
    end
    
    local playerGrade = ESX.PlayerData.job.grade
    for _, allowedGrade in ipairs(Config.AllowedJobGrades) do
        if playerGrade == allowedGrade then
            return true
        end
    end
    return false
end

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerData)
    ESX.PlayerData = playerData
end)

_menuPool  = NativeUI.CreatePool()

local lockers = {}
local isNearLocker = false
local isAtLocker = false
local currentLocker 

Citizen.CreateThread(function()

    ESX.TriggerServerCallback('myLockers:requestAllLockers', function(lockers_result)
        lockers = lockers_result
    end)

    while true do

        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        isNearLocker = false
        isAtLocker = false

        local closestDistance = 10000

        for k, v in pairs(lockers) do
            if v.isSingle then
                local distance = Vdist(playerCoords, v.location.x, v.location.y, v.location.z)

                if distance < closestDistance then
                    closestDistance = distance
                    currentLocker = v
                end

                if distance < 1.25 then
                    isAtLocker = true
                    isNearLocker = true
                elseif distance <= 25.0 then
                    isNearLocker = true
                end
            end
        end

        Citizen.Wait(350)
    end

end)

RegisterNetEvent('myLockers:refreshAllLockers')
AddEventHandler('myLockers:refreshAllLockers', function()
    ESX.TriggerServerCallback('myLockers:requestAllLockers', function(lockers_result)
        lockers = lockers_result
    end)
end)

Citizen.CreateThread(function()


    while true do
        
        if _menuPool:IsAnyMenuOpen() then 
            _menuPool:ProcessMenus()
        end

        if isNearLocker then
            if currentLocker.location ~= nil then
                DrawMarker(27, currentLocker.location.x, currentLocker.location.y, currentLocker.location.z - 0.98, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*1.0, 1.0*1.0, 1.0, 6, 0, 255, 75, false, false, 2, false, false, false, false)
            end
        end

        if isAtLocker then

            showInfobar(Translation[Config.Locale]['infobar_open'])
            if IsControlJustReleased(0, 38) then
                if currentLocker.isSingle and not currentLocker.isCollector then
                -- open safe
                    if currentLocker.jobAccess ~= nil and currentLocker.jobAccess ~= '0' then
                        ESX.TriggerServerCallback('myLockers:getJobname', function(jobname)
                            if currentLocker.jobAccess == jobname then
                                openSafe(currentLocker.id)
                            else
                                ESX.TriggerServerCallback('myLockers:checkIfHaveMasterkey', function(hasMasterkey)
                                    if hasMasterkey or currentLocker.password == '0' then
                                        openSafe(currentLocker.id)
                                    else
                                        local keyboardInput = CreateDialog(Translation[Config.Locale]['insert_password'])
                                        if tostring(keyboardInput) == currentLocker.password then
                                            openSafe(currentLocker.id)
                                        else
                                            ShowNotification(Translation[Config.Locale]['wrong_password'])
                                        end
                                    end
                                end, currentLocker.masterkey)
                            end
                        end)
                    else
                        ESX.TriggerServerCallback('myLockers:checkIfHaveMasterkey', function(hasMasterkey)
                            if hasMasterkey or currentLocker.password == '0' then
                                openSafe(currentLocker.id)
                            else
                                local keyboardInput = CreateDialog(Translation[Config.Locale]['insert_password'])
                                if tostring(keyboardInput) == currentLocker.password then
                                    openSafe(currentLocker.id)
                                else
                                    ShowNotification(Translation[Config.Locale]['wrong_password'])
                                end
                            end
                        end, currentLocker.masterkey)
                    end
                    
                else
                    openCollector()
                end
            end

        end

        Citizen.Wait(1)
    end

end)

function openCollector()

    local collectorMenu = NativeUI.CreateMenu(Translation[Config.Locale]['collector_title'], Translation[Config.Locale]['locker_id'] .. currentLocker.id)
    _menuPool:Add(collectorMenu)

    local createLockerItem = NativeUI.CreateItem('Schließfach erstellen', 'Kaufe ein Schließfach für ~b~' .. Config.LockerCreatePrice .. '$')
    collectorMenu:AddItem(createLockerItem)
    createLockerItem:RightLabel('~g~→→→')

    createLockerItem.Activated = function(sender, index)
        collectorMenu:Visible(false)
    
        local coords = GetEntityCoords(PlayerPedId())
        local coordsArray = {x = math.round(coords[1], 2),
                             y = math.round(coords[2], 2),
                             z = math.round(coords[3], 2)}

        _menuPool:Remove()
        collectgarbage()

        local createMenu = NativeUI.CreateMenu(Translation[Config.Locale]['create_locker'], nil)
        _menuPool:Add(createMenu)

        local locationItem = NativeUI.CreateItem('Schließfach kaufen', 'Für Collector: ~b~'..currentLocker.id)
        createMenu:AddItem(locationItem)

        local labelName = 'Locker'
        local selectedPassword = '1234'
        local isSingleResult = false
        local isCollectorResult = false
        local belongsToCollectorResult = currentLocker.id
        local masterkeyResult = '0'
        local hasWardrobeResult = false
        local jobnameResult = nil

        local labelitem = NativeUI.CreateItem('Label', 'Default: Locker')
        labelitem:RightLabel(labelName)
        createMenu:AddItem(labelitem)

        labelitem.Activated = function(sender, index)
            local id_res = CreateDialog('Label')
            if tostring(id_res) then
                labelName = id_res
                labelitem:RightLabel('~b~' .. labelName)
            end
        end

        local passwordItem = NativeUI.CreateItem('Password', 'Default: 1234')
        passwordItem:RightLabel(selectedPassword)
        createMenu:AddItem(passwordItem)

        passwordItem.Activated = function(sender, index)
            local keyboardInput = CreateDialog('Password')
            if tostring(keyboardInput) then
                selectedPassword = keyboardInput
                passwordItem:RightLabel(selectedPassword)
            end
        end

        local belongsToCollectorItem = NativeUI.CreateItem('Collector', '')
        belongsToCollectorItem:RightLabel(belongsToCollectorResult)
        createMenu:AddItem(belongsToCollectorItem)

        local masterkeyItem = NativeUI.CreateItem('Masterkey', '~b~')
        masterkeyItem:RightLabel('None')
        createMenu:AddItem(masterkeyItem)

        masterkeyItem.Activated = function(sender, index)
            local keyboardInput = CreateDialog('Masterkey Itemname')
            if tostring(keyboardInput) then
                masterkeyResult = keyboardInput
                masterkeyItem:RightLabel(masterkeyResult)
            end
        end

        local submit = NativeUI.CreateItem('~g~Confirm', '~b~')
        createMenu:AddItem(submit)

        submit.Activated = function(sender, item)
            ESX.TriggerServerCallback('myLockers:getMoney', function(money)
                local price = Config.LockerCreatePrice
                if HasAllowedJobGrade() then
                    if price == nil or money >= price then
                        TriggerServerEvent('myLockers:removeMoney', price)
                        TriggerServerEvent('myLockers:createNewLocker', labelName, coordsArray, selectedPassword, isSingleResult, isCollectorResult, hasWardrobeResult, belongsToCollectorResult, masterkeyResult, jobnameResult)
                        createMenu:Visible(false)
                        ShowNotification('Neues Schließfach wird für ~b~' .. price .. '$ ~s~erstellt...')
                    else
                        createMenu:Visible(false)
                        ShowNotification('~r~Du hast nicht genügend Geld!')
                    end
                else
                    ShowNotification('~r~Keine Berechtigung!')
                end
            end)
        end

        createMenu:Visible(true)

        _menuPool:RefreshIndex()
        _menuPool:MouseControlsEnabled (false)
        _menuPool:MouseEdgeEnabled (false)
        _menuPool:ControlDisablingEnabled(false)
    end

    local spacer = NativeUI.CreateItem('~b~', '~b~')
	collectorMenu:AddItem(spacer)

    local availables = NativeUI.CreateItem('~b~Verfügbare Schließfächer:', '~b~')
	collectorMenu:AddItem(availables)

    for k, v in pairs(lockers) do
        if (not v.isSingle) and (tonumber(v.belongsToCollector) == currentLocker.id) then
            local lockerItem = NativeUI.CreateItem(v.label, Translation[Config.Locale]['locker_desc'])
            collectorMenu:AddItem(lockerItem)

            lockerItem.Activated = function(sender, index)
                ESX.TriggerServerCallback('myLockers:checkIfHaveMasterkey', function(hasMasterkey)

                    if hasMasterkey then
                        _menuPool:CloseAllMenus()
                        currentLocker = v
                        openSafe(currentLocker.id)
                    else
                        _menuPool:CloseAllMenus()
                        local keyboardInput = CreateDialog(Translation[Config.Locale]['insert_password'])
                        if tostring(keyboardInput) == v.password then
                            currentLocker = v
                            openSafe(currentLocker.id)
                        else
                            ShowNotification(Translation[Config.Locale]['wrong_password'])
                        end
                    end
                end, v.masterkey)
            end
        end
    end

    collectorMenu:Visible(true)
    _menuPool:RefreshIndex()
    _menuPool:MouseControlsEnabled (false)

end

function openSafe(lockerID)

    ESX.TriggerServerCallback('myLockers:requestLockerData', function(lockerData)

        local menuTitle = string.sub(lockerData.label, 1, 16)
        local safeMenu = NativeUI.CreateMenu(menuTitle, nil)
        _menuPool:Add(safeMenu)
    
        local accessSafe = _menuPool:AddSubMenu(safeMenu, Translation[Config.Locale]['access'], Translation[Config.Locale]['access_desc'])
    
        -- local money_sub = _menuPool:AddSubMenu(accessSafe, Translation[Config.Locale]['money'], Translation[Config.Locale]['money_desc'])
        -- accessSafe.Items[1]:RightLabel('~g~' .. lockerData.money .. '$')
    
        -- local depositMoney = NativeUI.CreateItem(Translation[Config.Locale]['deposit'], '~b~')
        -- money_sub:AddItem(depositMoney)

        -- local withdrawMoney = NativeUI.CreateItem(Translation[Config.Locale]['withdraw'], '~b~')
        -- money_sub:AddItem(withdrawMoney)

        -- money_sub.OnItemSelect = function(sender, item, index)
        --     if item == depositMoney then

        --         local moneyamount = CreateDialog(Translation[Config.Locale]['how_much_money_deposit'])
        --         if tonumber(moneyamount) then
        --             TriggerServerEvent('myLockers:editDeposit', false, 'deposit', tonumber(moneyamount), lockerData)
        --             --refreshMenu()
        --         end

        --     elseif item == withdrawMoney then

        --         local moneyamount = CreateDialog(Translation[Config.Locale]['how_much_money_withdraw'])
        --         if tonumber(moneyamount) then
        --             TriggerServerEvent('myLockers:editDeposit', false, 'withdraw', tonumber(moneyamount), lockerData)
        --             --refreshMenu()
        --         end

        --     end
        -- end

        -- local blackMoney_sub = _menuPool:AddSubMenu(accessSafe, Translation[Config.Locale]['blackmoney'], Translation[Config.Locale]['blackmoney_desc'])
        -- accessSafe.Items[2]:RightLabel('~o~' .. lockerData.blackMoney .. '$')

        -- local depositBlackMoney = NativeUI.CreateItem(Translation[Config.Locale]['deposit'], '~b~')
        -- blackMoney_sub:AddItem(depositBlackMoney)

        -- local withdrawBlackMoney = NativeUI.CreateItem(Translation[Config.Locale]['withdraw'], '~b~')
        -- blackMoney_sub:AddItem(withdrawBlackMoney)

        -- blackMoney_sub.OnItemSelect = function(sender, item, index)

        --     if item == depositBlackMoney then

        --         local moneyamount = CreateDialog(Translation[Config.Locale]['how_much_money_deposit'])
        --         if tonumber(moneyamount) then
        --             TriggerServerEvent('myLockers:editDeposit', true, 'deposit', tonumber(moneyamount), lockerData)
        --             --refreshMenu()
        --         end

        --     elseif item == withdrawBlackMoney then

        --         local moneyamount = CreateDialog(Translation[Config.Locale]['how_much_money_withdraw'])
        --         if tonumber(moneyamount) then
        --             TriggerServerEvent('myLockers:editDeposit', true, 'withdraw', tonumber(moneyamount), lockerData)
        --             --refreshMenu()
        --         end

        --     end
        
        -- end


        -- local spaceritem = NativeUI.CreateItem('~b~', '~b~')
        -- accessSafe:AddItem(spaceritem)
    
        local lockerItems = {}
        local lockerItem
        local lockerWeapon
        -- items
        if lockerData.items ~= nil then
            for k, v in pairs(lockerData.items) do
                lockerItem = NativeUI.CreateItem(v.label, '~b~')
                lockerItem:RightLabel(v.amount .. '~b~x')
                accessSafe:AddItem(lockerItem)
                table.insert(lockerItems, {
                    name = v.name,
                    type = 'item_standard',
                    label = v.label,
                    amount = v.amount
                })
            end
        end
    
        -- weapons
        if lockerData.weapons ~= nil then
            for k, v in pairs(lockerData.weapons) do
                lockerWeapon = NativeUI.CreateItem(v.label, '~b~')
                lockerWeapon:RightLabel('~b~' .. v.ammo .. Translation[Config.Locale]['ammo'])
                accessSafe:AddItem(lockerWeapon)
                table.insert(lockerItems, {
                    name = v.name,
                    type = 'item_weapon',
                    label = v.label,
                    amount = v.amount
                })
            end
        end

        accessSafe.OnItemSelect = function(sender, item, index)
            local selectedItemIndex = index - 3
            if lockerItems[selectedItemIndex] ~= nil and lockerItems[selectedItemIndex].type == 'item_standard' then
                
                local getAmount = CreateDialog(Translation[Config.Locale]['how_many_items'])
                if tonumber(getAmount) and tonumber(getAmount) > 0 then
                    if lockerItems[selectedItemIndex].amount >= tonumber(getAmount) then
                        -- server event
                        TriggerServerEvent('myLockers:getItem', lockerData, lockerItems[selectedItemIndex], tonumber(getAmount))
                    else
                        ShowNotification(Translation[Config.Locale]['not_enough_items_in_locker'])
                    end
                end
                
            elseif lockerItems[selectedItemIndex] ~= nil and lockerItems[selectedItemIndex].type == 'item_weapon' then
                TriggerServerEvent('myLockers:getItem', lockerData, lockerItems[selectedItemIndex], 1)
            end
        end
    
        -- local spaceritem2 = NativeUI.CreateItem('~b~', '~b~')
        -- accessSafe:AddItem(spaceritem2)
    
        		local inventory_item = NativeUI.CreateItem('Spind', '~b~')
                accessSafe:AddItem(inventory_item)
        inventory_item.Activated = function(sender, index)
            -- tgiann-inventory Integration
            exports["tgiann-inventory"]:OpenInventory("stash", "Schliessfach " .. lockerID, { maxweight = Config.MaxWeight, slots = Config.MaxSlots })
		end
        -- ESX.TriggerServerCallback('myLockers:getPlayerInventory', function(inventory) 
            
        --     local itemstoSelect = {}
    
        --     for k, itemininv in pairs(inventory.items) do
        --         if itemininv.count > 0 then
        --             local invitem = NativeUI.CreateItem(itemininv.label, '~b~')
        --             invitem:RightLabel(itemininv.count .. '~b~x')
        --             putItem:AddItem(invitem)
        --             table.insert(itemstoSelect, {
        --                 type = 'item_standard',
        --                 name = itemininv.name,
        --                 label = itemininv.label,
        --             })
        --         end
    
        --     end
    
        --     local playerPed  = GetPlayerPed(-1)
        --     local weaponList = ESX.GetWeaponList()
    
        --     for k, weaponsininv in pairs(weaponList) do
    
        --         local weaponHash = GetHashKey(weaponsininv.name)
        --         if HasPedGotWeapon(playerPed,  weaponHash,  false) and weaponsininv.name ~= 'WEAPON_UNARMED' then
        --             local ammo_ = GetAmmoInPedWeapon(playerPed, weaponHash)
        --             local weaponitem = NativeUI.CreateItem(weaponsininv.label, '~b~')
        --             weaponitem:RightLabel(ammo_ .. '~b~x ~s~' .. Translation[Config.Locale]['ammo'])
        --             putItem:AddItem(weaponitem)
    
        --             table.insert(itemstoSelect, {
        --                 type = 'item_weapon',
        --                 name = weaponsininv.name,
        --                 ammo = ammo_,
        --                 label = weaponsininv.label,
        --             })
        --         end
    
        --     end
    
        --     putItem.OnItemSelect = function(sender, item, index)
                
        --         local selectedItem = itemstoSelect[index]

        --         if selectedItem.type == 'item_weapon' then
        --             TriggerServerEvent('myLockers:putItem', lockerData, 'item_weapon', selectedItem.name, selectedItem.label, selectedItem.ammo)
        --             startAnim()
        --             --refreshMenu()

        --         elseif selectedItem.type == 'item_standard' then
    
        --             local res_amount = CreateDialog(Translation[Config.Locale]['how_much_deposit'])
        --             if tonumber(res_amount) then
        --                 local quantity = tonumber(res_amount)
        --                 TriggerServerEvent('myLockers:putItem', lockerData, 'item_standard', selectedItem.name, selectedItem.label, quantity)
        --                 startAnim()
        --                 --refreshMenu()
        --             end
    
        --         end
    
        --     end
    
        
        -- end)
    
        -- -- -- --
        if currentLocker.hasWardrobe ~= nil and currentLocker.hasWardrobe then
            local savedOutfits_sub = _menuPool:AddSubMenu(safeMenu, Translation[Config.Locale]['saved_outfits'])
            if Config.useMyClothesAPI then
                ESX.TriggerServerCallback('clothes:requestData', function(dressing)
                    for i=1, #dressing, 1 do
                        local dress = _menuPool:AddSubMenu(savedOutfits_sub, dressing[i].name)
                        local takeOn = NativeUI.CreateItem(Translation[Config.Locale]['outfit_use'], '~b~')
                        local remove = NativeUI.CreateItem(Translation[Config.Locale]['outfit_remove'], '~b~')
                        dress:AddItem(takeOn)
                        dress:AddItem(remove)
            
                        savedOutfits_sub.OnIndexChange = function(sender, index)
                            selectedIndex = index
                        end
            
                        dress.OnItemSelect = function(sender, item, index)
                            if item == takeOn then
                                TriggerEvent('skinchanger:getSkin', function(skin)
            
                                    --ESX.TriggerServerCallback('lils_properties:getPlayerOutfit', function(clothes)
                        
                                    TriggerEvent('skinchanger:loadClothes', skin, dressing[selectedIndex].clothesData)
                                    TriggerEvent('esx_skin:setLastSkin', skin)
                    
                                    TriggerEvent('skinchanger:getSkin', function(skinnew)
                                        TriggerServerEvent('esx_skin:save', skinnew)
                                        LastSkin = skinnew
                                    end)
                                    
                                    hasBought = true
                                    
                        
                                    --end, selectedIndex)
                        
                                end)
                            elseif item == remove then
                                TriggerServerEvent('clothes:removeOutfit', dressing[selectedIndex].id)
                                ShowNotification(Translation[Config.Locale]['outfit_removed'] .. dressing[selectedIndex].name .. Translation[Config.Locale]['outfit_removed2'])
                                _menuPool:CloseAllMenus()
                            end
                        end
                        _menuPool:RefreshIndex()
                        _menuPool:MouseEdgeEnabled (false)
                    end
                end)
            else
                ESX.TriggerServerCallback('myLockers:getPlayerDressing', function(dressing)
                    for i=1, #dressing, 1 do
                        local dress = _menuPool:AddSubMenu(savedOutfits_sub, dressing[i])
                        local takeOn = NativeUI.CreateItem(Translation[Config.Locale]['outfit_use'], '~b~')
                        local remove = NativeUI.CreateItem(Translation[Config.Locale]['outfit_remove'], '~b~')
                        dress:AddItem(takeOn)
                        dress:AddItem(remove)
            
                        savedOutfits_sub.OnIndexChange = function(sender, index)
                            selectedIndex = index
                        end
            
                        dress.OnItemSelect = function(sender, item, index)
                            if item == takeOn then
                                TriggerEvent('skinchanger:getSkin', function(skin)
            
                                    ESX.TriggerServerCallback('myLockers:getPlayerOutfit', function(clothes)
                        
                                        TriggerEvent('skinchanger:loadClothes', skin, clothes)
                                        TriggerEvent('esx_skin:setLastSkin', skin)
                        
                                        TriggerEvent('skinchanger:getSkin', function(skinnew)
                                            TriggerServerEvent('esx_skin:save', skinnew)
                                            LastSkin = skinnew
                                        end)
                                        
                                        hasBought = true
                                        
                        
                                    end, selectedIndex)
                        
                                end)
                            elseif item == remove then
                                TriggerServerEvent('myLockers:removeOutfit', selectedIndex)
                                ShowNotification(Translation[Config.Locale]['outfit_removed'] .. dressing[selectedIndex] .. Translation[Config.Locale]['outfit_removed2'])
                                _menuPool:CloseAllMenus()
                            end
                        end
                        _menuPool:RefreshIndex()
                        _menuPool:MouseEdgeEnabled (false)
                    end
                end) --]]
            end
        end

        local changePasswordItem = NativeUI.CreateItem(Translation[Config.Locale]['change_password'], '~b~')
        safeMenu:AddItem(changePasswordItem)
    
        changePasswordItem.Activated = function(sender, index)
    
            local keyboardInput = CreateDialog(Translation[Config.Locale]['enter_new_password'])
            if tostring(keyboardInput) and keyboardInput ~= nil and #keyboardInput > 0 then
                local randomLetter = math.random(1, #keyboardInput)
                local passwordHint = ''
                for i=1, #keyboardInput, 1 do
                    if i == randomLetter then
                        passwordHint = passwordHint .. '*'
                    else
                        passwordHint = passwordHint .. string.sub(keyboardInput, i, i)
                    end
                end
                TriggerServerEvent('myLockers:changePassword', lockerID, tostring(keyboardInput))
                ShowNotification(Translation[Config.Locale]['password_changed'] .. passwordHint .. Translation[Config.Locale]['password_changed2'])
            end
    
        end

        local changeSpindNameItem = NativeUI.CreateItem(Translation[Config.Locale]['change_spindname'], '~b~')
        safeMenu:AddItem(changeSpindNameItem)
    
        changeSpindNameItem.Activated = function(sender, index)
    
            local keyboardInput = CreateDialog(Translation[Config.Locale]['enter_new_spindname'])
            if tostring(keyboardInput) and keyboardInput ~= nil and #keyboardInput > 0 then
                local randomLetter = math.random(1, #keyboardInput)
                local passwordHint = ''
                for i=1, #keyboardInput, 1 do
                    if i == randomLetter then
                        passwordHint = passwordHint .. '*'
                    else
                        passwordHint = passwordHint .. string.sub(keyboardInput, i, i)
                    end
                end
                TriggerServerEvent('myLockers:changeSpindName', lockerID, tostring(keyboardInput))
                --ShowNotification(Translation[Config.Locale]['password_changed'] .. passwordHint .. Translation[Config.Locale]['password_changed2'])
                ShowNotification("Du hast erfolgreich die Beschriftung geändert")
            end
    
        end
    
        local closeSafe = NativeUI.CreateItem(Translation[Config.Locale]['close'], '~b~')
        safeMenu:AddItem(closeSafe)
    
        closeSafe.Activated = function(sender, index)
            _menuPool:CloseAllMenus()
        end
    
        safeMenu:Visible(true)
        _menuPool:RefreshIndex()
        _menuPool:MouseControlsEnabled (false)
        
        
    end, lockerID)

end

RegisterCommand('createLocker', function(source, args, raw)
    if Config.DebugMode then
        -- Debug Mode: Jeder kann es nutzen
        generateCreateMenu()
    elseif Config.UseAdminCheck then
        -- Admin Check
        ESX.TriggerServerCallback('myLockers:checkAdmin', function(isAdmin)
            if isAdmin then
                generateCreateMenu()
            else
                ShowNotification('~r~Du hast keine Berechtigung für diesen Befehl!')
            end
        end)
    else
        ShowNotification('~g~myLockers: ~w~Aktiviere den ~g~Config.DebugMode ~w~oder ~g~Config.UseAdminCheck~w~, um diesen Befehl zu nutzen!')
    end
end, false)

function generateCreateMenu()

	local coords = GetEntityCoords(PlayerPedId())
	local coordsArray = {x = math.round(coords[1], 2),
						 y = math.round(coords[2], 2),
						 z = math.round(coords[3], 2)}

	_menuPool:Remove()
	collectgarbage()

	local createMenu = NativeUI.CreateMenu(Translation[Config.Locale]['create_locker'], nil)
	_menuPool:Add(createMenu)

	local locationItem = NativeUI.CreateItem(coordsArray.x .. ' ' ..  coordsArray.y .. ' ' .. coordsArray.z, '~b~')
	createMenu:AddItem(locationItem)

	
	local labelName = 'Locker'
	local selectedPassword = '1234'
    local isSingleResult = true
    local isCollectorResult = false
    local hasWardrobeResult = false
    local belongsToCollectorResult = '0'
    local masterkeyResult = '0'
    local jobnameResult = nil


	local labelitem = NativeUI.CreateItem('Label', 'Default: Locker')
	labelitem:RightLabel(labelName)
	createMenu:AddItem(labelitem)

	labelitem.Activated = function(sender, index)
		local id_res = CreateDialog('Label')
		if tostring(id_res) then
			labelName = id_res
			labelitem:RightLabel('~b~' .. labelName)
		end
	end

    local passwordItem = NativeUI.CreateItem('Password', 'Default: 1234')
    passwordItem:RightLabel(selectedPassword)
    createMenu:AddItem(passwordItem)

    passwordItem.Activated = function(sender, index)
        local keyboardInput = CreateDialog('Password')
        if tostring(keyboardInput) then
            selectedPassword = keyboardInput
            passwordItem:RightLabel(selectedPassword)
        end
    end

    local isSingleCheckbox = NativeUI.CreateCheckboxItem('Is Single?', isSingleResult, '~b~')
    createMenu:AddItem(isSingleCheckbox)

    local isCollectorCheckbox = NativeUI.CreateCheckboxItem('Is Collector?', isCollectorResult, '~b~')
    createMenu:AddItem(isCollectorCheckbox)

    local hasWardrobeCheckbox = NativeUI.CreateCheckboxItem('Has wardrobe?', hasWardrobeResult, '~b~')
    createMenu:AddItem(hasWardrobeCheckbox)

    createMenu.OnCheckboxChange = function(sender, item, checked_)
        --print(checked_)
        if item == isSingleCheckbox then
            --print('isr changed')
            isSingleResult = checked_
        elseif item == isCollectorCheckbox then
            --print('icr chaned')
            isCollectorResult = checked_
        elseif item == hasWardrobeCheckbox then
            hasWardrobeResult = checked_
        end

    end

    local belongsToCollectorItem = NativeUI.CreateItem('Belongs to Collector?', '~b~')
    createMenu:AddItem(belongsToCollectorItem)

    belongsToCollectorItem.Activated = function(sender, index)
        local keyboardInput = CreateDialog('Enter Collector ID')
        if tostring(keyboardInput) then
            belongsToCollectorResult = keyboardInput
            belongsToCollectorItem:RightLabel(belongsToCollectorResult)
        end
    end

    local masterkeyItem = NativeUI.CreateItem('Masterkey', '~b~')
    masterkeyItem:RightLabel('None')
    createMenu:AddItem(masterkeyItem)

    masterkeyItem.Activated = function(sender, index)
        local keyboardInput = CreateDialog('Matserkey Itemname')
        if tostring(keyboardInput) then
            masterkeyResult = keyboardInput
            masterkeyItem:RightLabel(masterkeyResult)
        end
    end

    local jobItem = NativeUI.CreateItem('Job-Access', '~b~Which job should have access')
    jobItem:RightLabel('None')
    createMenu:AddItem(jobItem)

    jobItem.Activated = function(sender, index)
        local keyboardInput = CreateDialog('Jobname?')
        if tostring(keyboardInput) then
            jobnameResult = keyboardInput
            jobItem:RightLabel(jobnameResult)
        end
    end


	local submit = NativeUI.CreateItem('~g~Confirm', '~b~')
	createMenu:AddItem(submit)

	submit.Activated = function(sender, item)
        TriggerServerEvent('myLockers:createNewLocker', labelName, coordsArray, selectedPassword, isSingleResult, isCollectorResult, hasWardrobeResult, belongsToCollectorResult, masterkeyResult, jobnameResult)
		createMenu:Visible(false)
		ShowNotification('Create new locker...')
	end

	createMenu:Visible(true)

	_menuPool:RefreshIndex()
	_menuPool:MouseControlsEnabled (false)
	_menuPool:MouseEdgeEnabled (false)
	_menuPool:ControlDisablingEnabled(false)

end

-- function refreshMenu()
--     _menuPool:CloseAllMenus()
--     openSafe()
-- end

RegisterNetEvent('myLockers:refreshMenu')
AddEventHandler('myLockers:refreshMenu', function(lockerID)
    _menuPool:CloseAllMenus()
    openSafe(lockerID)
end)

RegisterNetEvent('myLockers:msg')
AddEventHandler('myLockers:msg', function(msg)
    ShowNotification(msg)
end)

function startAnim()
 	
	Citizen.CreateThread(function()
		
	  RequestAnimDict("mp_common")
	  
	  while not HasAnimDictLoaded("mp_common") do
	    Citizen.Wait(0)
	  end
		TaskPlayAnim(PlayerPedId(), "mp_common", "givetake1_a" ,8.0, -8.0, -1, 0, 0, false, false, false )
		Wait(1600)
	end)
end


function showInfobar(msg)

	CurrentActionMsg  = msg
	SetTextComponentFormat('STRING')
	AddTextComponentString(CurrentActionMsg)
	DisplayHelpTextFromStringLabel(0, 0, 1, -1)

end

function ShowNotification(text)
	SetNotificationTextEntry('STRING')
    AddTextComponentString(text)
	DrawNotification(false, true)
end

function CreateDialog(OnScreenDisplayTitle_shopmenu) --general OnScreenDisplay for KeyboardInput
	AddTextEntry(OnScreenDisplayTitle_shopmenu, OnScreenDisplayTitle_shopmenu)
	DisplayOnscreenKeyboard(1, OnScreenDisplayTitle_shopmenu, "", "", "", "", "", 32)
	while (UpdateOnscreenKeyboard() == 0) do
		DisableAllControlActions(0);
		Wait(0);
	end
	if (GetOnscreenKeyboardResult()) then
		local displayResult = GetOnscreenKeyboardResult()
		return displayResult
	end
end