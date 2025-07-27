ESX = exports['es_extended']:getSharedObject()
local PlayerData = {}
local currentRental = nil
local rentalBlips = {}
local rentalMenus = {}

-- Warte bis Spielerdaten geladen sind
Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end
    
    PlayerData = ESX.GetPlayerData()
end)

-- Registriere ESX Events
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
end)

-- NativeUI Pool
_menuPool = NativeUI.CreatePool()

-- Bessere Kennzeichen-Normalisierung
function NormalizePlate(plateText)
    if not plateText then return "" end
    -- Entferne alle Leerzeichen und konvertiere zu Uppercase
    local normalized = string.upper(plateText)
    normalized = string.gsub(normalized, "%s", "")
    return normalized
end

-- Blips erstellen
Citizen.CreateThread(function()
    for i, shop in ipairs(Config.Shops) do
        local blip = AddBlipForCoord(shop.coords.x, shop.coords.y, shop.coords.z)
        SetBlipSprite(blip, shop.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, shop.blip.scale)
        SetBlipColour(blip, shop.blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(shop.name)
        EndTextCommandSetBlipName(blip)
        
        rentalBlips[i] = blip
    end
end)

-- Zahlungsmenü erstellen
function CreatePaymentMenu(shopIndex, vehicleIndex, days, totalPrice, totalCost, vehicleName)
    local paymentMenu = NativeUI.CreateMenu("Zahlungsoptionen", vehicleName .. " - " .. days .. " Tag(e)")
    _menuPool:Add(paymentMenu)
    
    -- Bargeld Option
    local cashItem = NativeUI.CreateItem("💵 Bargeld", "Bezahle mit Bargeld: " .. Config.CurrencySymbol .. totalCost)
    cashItem.Activated = function(sender, item)
        TriggerServerEvent('darkroses_fahrzeugvermietung:requestRental', shopIndex, vehicleIndex, days, 'cash')
        paymentMenu:Visible(false)
    end
    paymentMenu:AddItem(cashItem)
    
    -- Karte Option
    local cardItem = NativeUI.CreateItem("💳 Bankkarte", "Bezahle mit Bankkarte: " .. Config.CurrencySymbol .. totalCost)
    cardItem.Activated = function(sender, item)
        TriggerServerEvent('darkroses_fahrzeugvermietung:requestRental', shopIndex, vehicleIndex, days, 'bank')
        paymentMenu:Visible(false)
    end
    paymentMenu:AddItem(cardItem)
    
    -- Zurück Button
    local backItem = NativeUI.CreateItem("🔙 Zurück", "Zurück zur Fahrzeugauswahl")
    backItem.Activated = function(sender, item)
        paymentMenu:Visible(false)
        -- Hauptmenü wieder öffnen
        if rentalMenus[shopIndex] then
            rentalMenus[shopIndex]:Visible(true)
        end
    end
    paymentMenu:AddItem(backItem)
    
    return paymentMenu
end

-- Menü erstellen Funktion
function CreateRentalMenu(shopIndex)
    local shop = Config.Shops[shopIndex]
    local mainMenu = NativeUI.CreateMenu(shop.name, "Fahrzeugvermietung")
    _menuPool:Add(mainMenu)
    
    -- Prüfe ob bereits ein Fahrzeug gemietet ist
    ESX.TriggerServerCallback('darkroses_fahrzeugvermietung:getRentalStatus', function(rental)
        -- Menu Items leeren
        mainMenu:Clear()
        
        if rental then
            -- Fahrzeug ausparken Item
            local spawnItem = NativeUI.CreateItem("Fahrzeug ausparken", "Parke dein gemietetes Fahrzeug aus")
            spawnItem.Activated = function(sender, item)
                TriggerServerEvent('darkroses_fahrzeugvermietung:spawnRentedVehicle', shopIndex)
                mainMenu:Visible(false)
            end
            mainMenu:AddItem(spawnItem)
            
            -- Fahrzeug zurückgeben Item
            local returnItem = NativeUI.CreateItem("Fahrzeug zurückgeben", "Gib dein gemietetes Fahrzeug zurück")
            returnItem.Activated = function(sender, item)
                ReturnVehicle()
                mainMenu:Visible(false)
            end
            mainMenu:AddItem(returnItem)
            
            -- Mietinfo Item - Hole Zeitinformationen vom Server
            ESX.TriggerServerCallback('darkroses_fahrzeugvermietung:getRentalTimeLeft', function(timeInfo)
                local timeText = "Verbleibende Zeit wird geladen..."
                if timeInfo then
                    timeText = "Verbleibende Zeit: " .. timeInfo.hoursLeft .. " Stunden"
                end
                
                local infoItem = NativeUI.CreateItem("Mietinformationen", timeText)
                mainMenu:AddItem(infoItem)
                mainMenu:RefreshIndex()
            end)
        else
            -- Vehicle Auswahl Items - nur wenn kein Fahrzeug gemietet
            for i, vehicle in ipairs(shop.vehicles) do
                -- Erstelle ein einfaches Item für jedes Fahrzeug mit direkter Tage-Auswahl
                for days = 1, shop.maxRentalDays do
                    local totalPrice = vehicle.price + (vehicle.dailyPrice * (days - 1))  -- Erster Tag = Grundpreis
                    local totalCost = totalPrice + vehicle.deposit
                    local itemName = vehicle.name .. " (" .. days .. " Tag" .. (days > 1 and "e" or "") .. ")"
                    local description = "Preis: " .. Config.CurrencySymbol .. totalPrice .. " | Kaution: " .. Config.CurrencySymbol .. vehicle.deposit .. " | Gesamt: " .. Config.CurrencySymbol .. totalCost
                    
                    local vehicleItem = NativeUI.CreateItem(itemName, description)
                    vehicleItem.Activated = function(sender, item)
                        -- Zahlungsmenü öffnen
                        local paymentMenu = CreatePaymentMenu(shopIndex, i, days, totalPrice, totalCost, vehicle.name)
                        mainMenu:Visible(false)
                        paymentMenu:Visible(true)
                    end
                    mainMenu:AddItem(vehicleItem)
                end
            end
            
            -- Menu neu laden
            mainMenu:RefreshIndex()
        end
    end)
    
    return mainMenu
end

-- Fahrzeug zurückgeben (Verbesserte Version)
function ReturnVehicle()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle == 0 then
        exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Du musst in einem Fahrzeug sitzen!", "error", 3000, "fa-car", "error.ogg")
        return
    end
    
    -- Prüfe ob es ein Mietfahrzeug ist (MV Kennzeichen)
    local plate = GetVehicleNumberPlateText(vehicle)
    local normalizedPlate = NormalizePlate(plate)
    local expectedPrefix = NormalizePlate(Config.PlatePrefix)
    
    if Config.Debug then
        print("[DEBUG] Original Kennzeichen: '" .. plate .. "'")
        print("[DEBUG] Normalisiertes Kennzeichen: '" .. normalizedPlate .. "'")
        print("[DEBUG] Erwartet Prefix: '" .. expectedPrefix .. "'")
        print("[DEBUG] Hat Prefix: " .. tostring(string.sub(normalizedPlate, 1, #expectedPrefix) == expectedPrefix))
    end
    
    -- Prüfe ob das normalisierte Kennzeichen mit dem Prefix beginnt
    if string.sub(normalizedPlate, 1, #expectedPrefix) ~= expectedPrefix then
        exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Das ist kein Mietfahrzeug!", "error", 3000, "fa-car", "error.ogg")
        return
    end
    
    -- Schaden berechnen
    local engineHealth = GetVehicleEngineHealth(vehicle)
    local bodyHealth = GetVehicleBodyHealth(vehicle)
    local maxHealth = 1000.0
    
    local engineDamage = math.max(0, (maxHealth - engineHealth) / maxHealth * 100)
    local bodyDamage = math.max(0, (maxHealth - bodyHealth) / maxHealth * 100)
    local totalDamage = math.min(Config.MaxDamagePercent, (engineDamage + bodyDamage) / 2)
    
    if Config.Debug then
        print("[DEBUG] Engine Health: " .. engineHealth .. ", Body Health: " .. bodyHealth)
        print("[DEBUG] Total Damage: " .. totalDamage .. "%")
        print("[DEBUG] Sende Rückgabe-Request mit normalisiertem Kennzeichen: '" .. normalizedPlate .. "'")
    end
    
    -- Server benachrichtigen mit normalisiertem Kennzeichen
    TriggerServerEvent('darkroses_fahrzeugvermietung:returnVehicle', normalizedPlate, totalDamage)
    
    -- Fahrzeug entfernen
    ESX.Game.DeleteVehicle(vehicle)
    currentRental = nil
end

-- Rental Menüs erstellen
Citizen.CreateThread(function()
    Citizen.Wait(1000) -- Warte bis ESX geladen ist
    for i, shop in ipairs(Config.Shops) do
        rentalMenus[i] = CreateRentalMenu(i)
    end
end)

-- Haupt-Thread für Menü-Interaktion
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        _menuPool:ProcessMenus()
        
        local playerCoords = GetEntityCoords(PlayerPedId())
        
        for i, shop in ipairs(Config.Shops) do
            local distance = #(playerCoords - shop.coords)
            
            if distance < Config.DrawDistance then
                -- 3D Text anzeigen
                ESX.Game.Utils.DrawText3D(shop.coords, "[E] " .. shop.name, 0.4)
                
                if distance < Config.InteractionDistance and IsControlJustPressed(0, 38) then -- E Taste
                    -- Menü neu erstellen um aktuelle Daten zu laden
                    rentalMenus[i] = CreateRentalMenu(i)
                    if rentalMenus[i] then
                        rentalMenus[i]:Visible(true)
                    end
                end
            end
        end
    end
end)

-- Timer für Mietzeit
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(300000) -- Alle 5 Minuten prüfen
        
        ESX.TriggerServerCallback('darkroses_fahrzeugvermietung:checkRentalExpiry', function(expiryInfo)
            if expiryInfo then
                if expiryInfo.expired then
                    exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Deine Mietzeit ist abgelaufen!", "warning", 5000, "fa-clock", "warning.ogg")
                    
                    -- Prüfe ob Spieler in Mietfahrzeug sitzt
                    local playerPed = PlayerPedId()
                    local vehicle = GetVehiclePedIsIn(playerPed, false)
                    
                    if vehicle ~= 0 then
                        local plate = GetVehicleNumberPlateText(vehicle)
                        local normalizedPlate = NormalizePlate(plate)
                        local expectedPrefix = NormalizePlate(Config.PlatePrefix)
                        
                        if string.sub(normalizedPlate, 1, #expectedPrefix) == expectedPrefix then
                            TaskLeaveVehicle(playerPed, vehicle, 0)
                            Citizen.Wait(2000)
                            ESX.Game.DeleteVehicle(vehicle)
                        end
                    end
                    
                    currentRental = nil
                elseif expiryInfo.warning then
                    local hoursLeft = expiryInfo.hoursLeft
                    exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Warnung: Deine Mietzeit läuft in " .. hoursLeft .. " Stunden ab!", "warning", 4000, "fa-clock", "warning.ogg")
                end
            end
        end)
    end
end)

-- Server Events
RegisterNetEvent('darkroses_fahrzeugvermietung:rentalApproved')
AddEventHandler('darkroses_fahrzeugvermietung:rentalApproved', function(shopIndex, vehicleIndex, plate, days, paymentMethod)
    local shop = Config.Shops[shopIndex]
    local vehicle = shop.vehicles[vehicleIndex]
    
    -- Fahrzeug spawnen
    ESX.Game.SpawnVehicle(vehicle.model, shop.coords, shop.heading, function(spawnedVehicle)
        SetVehicleNumberPlateText(spawnedVehicle, plate)
        TaskWarpPedIntoVehicle(PlayerPedId(), spawnedVehicle, -1)
        
        -- Rental Info speichern
        currentRental = {
            vehicle = spawnedVehicle,
            model = vehicle.model,
            plate = plate,
            shop = shopIndex,
            vehicleIndex = vehicleIndex,
            days = days,
            paymentMethod = paymentMethod
        }
        
        local paymentText = paymentMethod == 'cash' and "Bargeld" or "Bankkarte"
        exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Fahrzeug für " .. days .. " Tag(e) gemietet! Bezahlt mit: " .. paymentText, "success", 4000, "fa-car", "money.ogg")
        
        if Config.Debug then
            print("[DEBUG] Fahrzeug gemietet: " .. vehicle.name .. " (" .. plate .. ") für " .. days .. " Tage. Bezahlung: " .. paymentText)
        end
    end)
end)

RegisterNetEvent('darkroses_fahrzeugvermietung:vehicleSpawned')
AddEventHandler('darkroses_fahrzeugvermietung:vehicleSpawned', function(shopIndex, vehicleIndex, plate)
    local shop = Config.Shops[shopIndex]
    local vehicle = shop.vehicles[vehicleIndex]
    
    -- Fahrzeug spawnen
    ESX.Game.SpawnVehicle(vehicle.model, shop.coords, shop.heading, function(spawnedVehicle)
        SetVehicleNumberPlateText(spawnedVehicle, plate)
        TaskWarpPedIntoVehicle(PlayerPedId(), spawnedVehicle, -1)
        
        exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Fahrzeug ausgeparkt!", "success", 3000, "fa-car", "chime.ogg")
        
        if Config.Debug then
            print("[DEBUG] Fahrzeug ausgeparkt: " .. vehicle.name .. " (" .. plate .. ")")
        end
    end)
end)

RegisterNetEvent('darkroses_fahrzeugvermietung:rentalDenied')
AddEventHandler('darkroses_fahrzeugvermietung:rentalDenied', function(reason)
    exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", reason, "error", 4000, "fa-times", "error.ogg")
end)

RegisterNetEvent('darkroses_fahrzeugvermietung:returnComplete')
AddEventHandler('darkroses_fahrzeugvermietung:returnComplete', function(damagePercent, refund)
    exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Fahrzeug zurückgegeben! Schaden: " .. string.format("%.1f", damagePercent) .. "% | Rückerstattung: " .. Config.CurrencySymbol .. refund, "success", 5000, "fa-money-bill", "money.ogg")
    currentRental = nil
end)

RegisterNetEvent('darkroses_fahrzeugvermietung:spawnDenied')
AddEventHandler('darkroses_fahrzeugvermietung:spawnDenied', function(reason)
    exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", reason, "error", 4000, "fa-times", "error.ogg")
end)

RegisterNetEvent('darkroses_fahrzeugvermietung:rentalExpired')
AddEventHandler('darkroses_fahrzeugvermietung:rentalExpired', function(rental)
    exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Deine Mietzeit ist abgelaufen!", "warning", 5000, "fa-clock", "warning.ogg")
    
    -- Prüfe ob Spieler in Mietfahrzeug sitzt
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle ~= 0 then
        local plate = GetVehicleNumberPlateText(vehicle)
        local normalizedPlate = NormalizePlate(plate)
        local expectedPrefix = NormalizePlate(Config.PlatePrefix)
        
        if string.sub(normalizedPlate, 1, #expectedPrefix) == expectedPrefix then
            TaskLeaveVehicle(playerPed, vehicle, 0)
            Citizen.Wait(2000)
            ESX.Game.DeleteVehicle(vehicle)
        end
    end
    
    currentRental = nil
end)

-- Cleanup beim Resource Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if currentRental and DoesEntityExist(currentRental.vehicle) then
            ESX.Game.DeleteVehicle(currentRental.vehicle)
        end
        
        for i, blip in ipairs(rentalBlips) do
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
        end
    end
end)