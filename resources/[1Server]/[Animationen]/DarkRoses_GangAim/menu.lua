local MenuOri = 0
if Config.MenuOrientation == 0 then
    MenuOri = 0
elseif Config.MenuOrientation == 1 then
    MenuOri = 1320
else
    MenuOri = 0
end

_MenuPool = NativeUI.CreatePool()
MainMenu = NativeUI.CreateMenu()

-- Waffenschein-Status
local hasWeaponLicense = false

function Menu()
    local MenuTitle = ""
    if Config.MenuTitle == 0 then
        MenuTitle = "Aim Animationen"
    elseif Config.MenuTitle == 1 then
        MenuTitle = GetPlayerName(source)
    elseif Config.MenuTitle == 2 then
        MenuTitle = Config.MenuTitleCustom
    else
        MenuTitle = "Aim Animationen"
    end

	_MenuPool:Remove()
	_MenuPool = NativeUI.CreatePool()
	MainMenu = NativeUI.CreateMenu(MenuTitle, GetResourceMetadata(GetCurrentResourceName(), "title", 0), MenuOri)
	_MenuPool:Add(MainMenu)
	MainMenu:SetMenuWidthOffset(Config.MenuWidth)
	collectgarbage()
	
	MainMenu:SetMenuWidthOffset(Config.MenuWidth)	
	_MenuPool:ControlDisablingEnabled(false)
	_MenuPool:MouseControlsEnabled(false)


    local AimStyleMenu = _MenuPool:AddSubMenu(MainMenu, "Aim Animation", "", true)
    AimStyleMenu:SetMenuWidthOffset(Config.MenuWidth)
    
    -- Normal Animation nur hinzufügen wenn Waffenschein vorhanden
    local NormalAimstyle = nil
    if hasWeaponLicense then
        NormalAimstyle = NativeUI.CreateItem("Normal", "Normale Ziel-Animation")
        AimStyleMenu:AddItem(NormalAimstyle)
    else
        NormalAimstyle = NativeUI.CreateItem("~r~Normal", "~r~Waffenschein benötigt")
        NormalAimstyle:Enabled(false)
        AimStyleMenu:AddItem(NormalAimstyle)
    end
    
    local HillbillyAimstyle = NativeUI.CreateItem("Hillbilly", "Hillbilly Ziel-Animation")
    local GangsterAimstyle = NativeUI.CreateItem("Gangster", "Gangster Ziel-Animation")
    AimStyleMenu:AddItem(HillbillyAimstyle)
    AimStyleMenu:AddItem(GangsterAimstyle)
    
    NormalAimstyle.Activated = function(ParentMenu, SelectedItem)
        if hasWeaponLicense then
            HillbillyAS = false
            GangsterAS = false
            TriggerServerEvent('DarkRoses_GangAim:SaveAnimation', 0)
            ESX.ShowNotification("~g~Normal-Animation ausgewählt")
        end
    end
    HillbillyAimstyle.Activated = function(ParentMenu, SelectedItem)
        HillbillyAS = true
        GangsterAS = false
        TriggerServerEvent('DarkRoses_GangAim:SaveAnimation', 2)
        ESX.ShowNotification("~g~Hillbilly-Animation ausgewählt")
    end
    GangsterAimstyle.Activated = function(ParentMenu, SelectedItem)
        HillbillyAS = false
        GangsterAS = true
        TriggerServerEvent('DarkRoses_GangAim:SaveAnimation', 1)
        ESX.ShowNotification("~g~Gangster-Animation ausgewählt")
    end

    local ToggleClose = NativeUI.CreateItem("Schliessen", "Das Menü schliessen")
    MainMenu:AddItem(ToggleClose)
    ToggleClose.Activated = function(ParentMenu, SelectedItem)
        _MenuPool:CloseAllMenus()
    end

    _MenuPool:RefreshIndex()
end

-- ESX initialisieren
ESX = exports["es_extended"]:getSharedObject()

-- Standard-Werte
HillbillyAS = false
GangsterAS = false

-- Animation vom Server laden wenn Spieler joined
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    Citizen.Wait(2000) -- Kurz warten damit alles geladen ist
    TriggerServerEvent('DarkRoses_GangAim:PlayerLoaded')
end)

-- Animation setzen (vom Server empfangen)
RegisterNetEvent('DarkRoses_GangAim:SetAnimation')
AddEventHandler('DarkRoses_GangAim:SetAnimation', function(animation, weaponLicense)
    hasWeaponLicense = weaponLicense
    
    if animation == 1 then
        -- Gangster
        HillbillyAS = false
        GangsterAS = true
    elseif animation == 2 then
        -- Hillbilly
        HillbillyAS = true
        GangsterAS = false
    else
        -- Normal
        HillbillyAS = false
        GangsterAS = false
    end
end)

-- aim style
CreateThread(function()
    while true do
        Citizen.Wait(80)

        -- Prüfen ob Dual-Wield aktiv ist - wenn ja, Custom-Animationen überspringen
        local isDualWieldActive = exports['DarkRoses_GangAim']:IsDualWieldActive()
        
        if isDualWieldActive then
            -- Dual-Wield hat Vorrang - keine Custom Aim-Animationen
            goto continue
        end

        inVeh = IsPedInVehicle(PlayerPedId(-1), GetVehiclePedIsIn(PlayerPedId(-1), false), false)
        
        if GangsterAS == true then
            local ped = PlayerPedId(), DecorGetInt(PlayerPedId())
            local _, hash = GetCurrentPedWeapon(ped, 1)
            if not inVeh then
                loadAnimDict2("combat@aim_variations@1h@gang")
                if IsPlayerFreeAiming(PlayerId()) or (IsControlPressed(0, 24) and GetAmmoInClip(ped, hash) > 0) then
                    if not IsEntityPlayingAnim(ped, "combat@aim_variations@1h@gang", "aim_variation_a", 3) then
                        TaskPlayAnim(ped, "combat@aim_variations@1h@gang", "aim_variation_a", 8.0, -8.0, -1, 49, 0, 0, 0, 0)
                        SetEnableHandcuffs(ped, true)
                    end
                elseif IsEntityPlayingAnim(ped, "combat@aim_variations@1h@gang", "aim_variation_a", 3) then
                    ClearPedTasks(ped)
                    SetEnableHandcuffs(ped, false)
                end
            end
        elseif HillbillyAS == true then
            local ped = PlayerPedId(), DecorGetInt(PlayerPedId())
            local _, hash = GetCurrentPedWeapon(ped, 1)
            if not inVeh then
                loadAnimDict2("combat@aim_variations@1h@hillbilly")
                if IsPlayerFreeAiming(PlayerId()) or (IsControlPressed(0, 24) and GetAmmoInClip(ped, hash) > 0) then
                    if not IsEntityPlayingAnim(ped, "combat@aim_variations@1h@hillbilly", "aim_variation_a", 3) then
                        TaskPlayAnim(ped, "combat@aim_variations@1h@hillbilly", "aim_variation_a", 8.0, -8.0, -1, 49, 0, 0, 0, 0)
                        SetEnableHandcuffs(ped, true)
                    end
                elseif IsEntityPlayingAnim(ped, "combat@aim_variations@1h@hillbilly", "aim_variation_a", 3) then
                    ClearPedTasks(ped)
                    SetEnableHandcuffs(ped, false)
                end
            end
        end
        
        ::continue::
    end
end)

-- Block
CreateThread(function()
    while true do
        Citizen.Wait(0)

        if blocked then
            DisableControlAction(1, 25, true )
            DisableControlAction(1, 140, true)
            DisableControlAction(1, 141, true)
            DisableControlAction(1, 142, true)
            DisableControlAction(1, 23, true)
            DisableControlAction(1, 37, true) -- Disables INPUT_SELECT_WEAPON (TAB)
            DisablePlayerFiring(ped, true) -- Disable weapon firing
        end
    end
end)


Citizen.CreateThread(function()
	while true do
		Citizen.Wait(0)
		
		_MenuPool:ProcessMenus()	
		_MenuPool:ControlDisablingEnabled(false)
		_MenuPool:MouseControlsEnabled(false)
		
		if Config.OpenMenu == 0 and IsControlJustPressed(1, Config.MenuButton) and GetLastInputMethod(2) then
			if not menuOpen then
				Menu()
                MainMenu:Visible(true)
            else
                _MenuPool:CloseAllMenus()
			end
		end
	end
end)

if Config.OpenMenu == 1 then
    RegisterCommand(Config.Command, function(source, args, rawCommands)
        Menu()
        MainMenu:Visible(true)
    end)
end

if Config.OpenMenu == 1 then
    Citizen.CreateThread(function()
        TriggerEvent("chat:addSuggestion", "/" .. Config.Command, "Öffne das Aim-Animations Menü")
    end)
end

RegisterNetEvent('aim:menu:open')
AddEventHandler('aim:menu:open', function()

    _MenuPool:ProcessMenus()	
	_MenuPool:ControlDisablingEnabled(false)
	_MenuPool:MouseControlsEnabled(false)

    if not menuOpen then
        Menu()
        MainMenu:Visible(true)
    else
        _MenuPool:CloseAllMenus()
        end
end)