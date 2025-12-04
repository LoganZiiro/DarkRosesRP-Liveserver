_menuPool = NativeUI.CreatePool()
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1)
        if _menuPool:IsAnyMenuOpen() then
            _menuPool:ProcessMenus()
        else
            Citizen.Wait(150) -- this small line
        end
    end
end)
--TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
local debug = true
RegisterNetEvent('OpenSetupMenu')
AddEventHandler('OpenSetupMenu', function()
    if not _menuPool:IsAnyMenuOpen() then
        buyablee = false
        uniquee = false
        garage = false
        pname = "Hotel Babidibu"
        ic = '{ "x" = 0, "y" = 0, "z" = 0 }'
        ec = '{ "x" = 0, "y" = 0, "z" = 0 }'
        roommenucoordss = '{ "x" = 0, "y" = 0, "z" = 0 }'
        IPLS = "NONE"
        typee = "House"
        pricee = 0
        GarageSlotss = 0
        depends = 0
        is_single = false
        local GarageCoordss = '{ "x" = 0, "y" = 0, "z" = 0 }'
        mainmenu = NativeUI.CreateMenu("Property-Create Menu", nil)
        _menuPool:Add(mainmenu)
        _menuPool:RefreshIndex()
        _menuPool:MouseControlsEnabled(false)
        _menuPool:MouseEdgeEnabled(false)
        _menuPool:ControlDisablingEnabled(false)
        mainmenu:Visible(true)
        local name = NativeUI.CreateItem("Name der Wohnung", "Made by Ludaro :)")
        local entrycoords = NativeUI.CreateItem("Eingang-Koordinaten", "")
        local insidecoords = NativeUI.CreateItem("Inside Koordinaten", "")
        local roommenucoords = NativeUI.CreateItem("Room Menu Koordinaten", "")
        local ipl = NativeUI.CreateItem("IPL", "IPL-Name")
        local type = NativeUI.CreateItem("Type", "Der Typ der Wohung (zb. Hotel)")
        local buyable = NativeUI.CreateItem("kaufbar?", "ist es kaufbar?")
        local price = NativeUI.CreateItem("Preis", "Preis der Wohnung")
        local dependss = NativeUI.CreateItem("Benötigt", "Ob es etwas benötigt?")
        local is_singlee = NativeUI.CreateItem("Ist es ein Einzel-Apartment?",
            "Wenn du nichts Drückst ist das nicht der fall..")
        local unique = NativeUI.CreateItem("ist einzigartig?", "")
        local HasGarage = NativeUI.CreateItem("Hat garage?", "")
        local GarageSlots = NativeUI.CreateItem("GarageSlots", "")
        local GarageCoords = NativeUI.CreateItem("GarageCoords", "")
        local finish = NativeUI.CreateItem("Fertig!", "")
        mainmenu:AddItem(name)
        mainmenu:AddItem(entrycoords)
        mainmenu:AddItem(insidecoords)
        mainmenu:AddItem(roommenucoords)
        mainmenu:AddItem(ipl)
        mainmenu:AddItem(type)
        mainmenu:AddItem(buyable)
        mainmenu:AddItem(price)
        mainmenu:AddItem(dependss)
        mainmenu:AddItem(unique)
        mainmenu:AddItem(HasGarage)
        mainmenu:AddItem(GarageSlots)
        mainmenu:AddItem(GarageCoords)
        mainmenu:AddItem(finish)
        name.Activated = function(sender, index)
            pname = KeyboardInput("Namen der Wohnung eingeben", "", 30)
            name:SetRightBadge(BadgeStyle.Tick)
        end
        entrycoords.Activated = function(sender, index)
            coords = GetEntityCoords(PlayerPedId())
            ec = string.format("x = %s, y = %s, z = %s", coords.x, coords.y, coords.z)
            print(ec)
            entrycoords:SetRightBadge(BadgeStyle.Tick)
        end
        insidecoords.Activated = function(sender, index)
            coords = GetEntityCoords(PlayerPedId())
            ic = string.format("x = %s, y = %s, z = %s", coords.x, coords.y, coords.z)
            insidecoords:SetRightBadge(BadgeStyle.Tick)
        end
        roommenucoords.Activated = function(sender, index)
            coords = GetEntityCoords(PlayerPedId())
            roommenucoordss = string.format("x = %s, y = %s, z = %s", coords.x, coords.y, coords.z)
            roommenucoords:SetRightBadge(BadgeStyle.Tick)
        end
        ipl.Activated = function(sender, index)
            IPLS = KeyboardInput("IPL eingeben", "", 30)
            ipl:SetRightBadge(BadgeStyle.Tick)
        end
        type.Activated = function(sender, index)
            typee = KeyboardInput("Typ eingeben", "", 30)
            type:SetRightBadge(BadgeStyle.Tick)
        end

        buyable.Activated = function(sender, index)
            if buyablee then
                buyablee = false
                buyable:SetRightBadge(BadgeStyle.Lock)
            else
                buyablee = true
                buyable:SetRightBadge(BadgeStyle.Tick)
            end
        end
        dependss.Activated = function(sender, index)
            if depends then
                depends = false
                dependss:SetRightBadge(BadgeStyle.Lock)
            else
                depends = true
                dependss:SetRightBadge(BadgeStyle.Tick)
            end
        end

        is_singlee.Activated = function(sender, index)
            if is_singlee then
                is_single = false
                is_singlee:SetRightBadge(BadgeStyle.Lock)
            else
                is_single = true
                is_singlee:SetRightBadge(BadgeStyle.Tick)
            end
        end
        price.Activated = function(sender, index)
            pricee = KeyboardInput("Preis eingeben", "", 10)
            price:SetRightBadge(BadgeStyle.Tick)
        end


        unique.Activated = function(sender, index)
            if uniquee then
                uniquee = false
                unique:SetRightBadge(BadgeStyle.Lock)
            else
                uniquee = true
                unique:SetRightBadge(BadgeStyle.Tick)
            end
        end

        HasGarage.Activated = function(sender, index)
            if garage then
                garage = false
                HasGarage:SetRightBadge(BadgeStyle.Lock)
            else
                garage = true
                HasGarage:SetRightBadge(BadgeStyle.Tick)
            end
        end

        GarageCoords.Activated = function(sender, index)
            coords = GetEntityCoords(PlayerPedId())
            GarageCoordss = string.format("x = %s, y = %s, z = %s", coords.x, coords.y, coords.z)
            GarageCoords:SetRightBadge(BadgeStyle.Tick)
        end

        GarageSlots.Activated = function(sender, index)
            GarageSlotss = KeyboardInput("Wieviele Slots?", "", 10)
            GarageSlots:SetRightBadge(BadgeStyle.Tick)
        end

        finish.Activated = function(sender, index)
            print(ic, ec, pname, roommenucoordss, IPLS, typee, buyablee, pricee, uniquee, garage, garageSlotss,
                GarageCoordss)
            TriggerServerEvent("test", ic, ec, pname, roommenucoordss, IPLS, typee, buyablee, pricee, uniquee, garage,
                GarageSlotss, GarageCoordss, depends, is_single)
            _menuPool:CloseAllMenus()
            if debug then
                print(garage)
                print(ic ..
                    " " ..
                    ec ..
                    " " ..
                    pname ..
                    " " ..
                    roommenucoordss ..
                    " " ..
                    IPLS ..
                    " " ..
                    typee ..
                    " " ..
                    pricee .. "" .. GarageSlotss .. " " .. GarageCoordss)
                print(buyablee)
                print(garage)
                print(uniquee)
                --   TriggerServeEvent("test")
            end
        end
    end
end)
function KeyboardInput(TextEntry, ExampleText, MaxStringLenght)

    AddTextEntry('FMMC_KEY_TIP1', TextEntry)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", ExampleText, "", "", "", MaxStringLenght)
    blockinput = true

    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Citizen.Wait(0)
    end

    if UpdateOnscreenKeyboard() ~= 2 then
        local result = GetOnscreenKeyboardResult()
        Citizen.Wait(500)
        blockinput = false
        return result
    else
        Citizen.Wait(500)
        blockinput = false
        return nil
    end
end
