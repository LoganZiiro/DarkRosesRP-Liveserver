ESX = exports['es_extended']:getSharedObject()
local PlayerData = {}
local currentRental = nil
local rentalBlips = {}
local npcs = {}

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

-- NativeUI Pool - ENTFERNT (OX_Lib verwendet kein Pool-System)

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

-- NPCs erstellen und OX_Target einrichten
Citizen.CreateThread(function()
    Citizen.Wait(1000) -- Warte bis alles geladen ist
    
    for i, shop in ipairs(Config.Shops) do
        local npcCoords = shop.npc.coords
        
        -- NPC Modell laden
        local model = GetHashKey(shop.npc.model)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Citizen.Wait(10)
        end
        
        -- NPC spawnen (Z-Koordinate -1 damit NPC nicht schwebt)
        local npc = CreatePed(4, model, npcCoords.x, npcCoords.y, npcCoords.z - 1.0, npcCoords.w, false, true)
        FreezeEntityPosition(npc, true)
        SetEntityInvincible(npc, true)
        SetBlockingOfNonTemporaryEvents(npc, true)
        TaskStartScenarioInPlace(npc, "WORLD_HUMAN_STAND_MOBILE", 0, true)
        
        npcs[i] = npc
        
        -- OX_Target hinzufügen
        exports.ox_target:addLocalEntity(npc, {
            {
                name = 'rental_menu_' .. i,
                icon = 'fa-solid fa-car',
                label = shop.name .. ' öffnen',
                onSelect = function()
                    OpenRentalMenu(i)
                end
            },
            {
                name = 'return_vehicle_' .. i,
                icon = 'fa-solid fa-arrow-left',
                label = 'Fahrzeug zurückgeben',
                onSelect = function()
                    ReturnVehicle(i)
                end
            }
        })
        
        if Config.Debug then
            print("[DEBUG] NPC für " .. shop.name .. " gespawnt: " .. npc)
        end
    end
end)

-- Mietdauer-Menü erstellen
function CreateDaysMenu(shopIndex, vehicleIndex)
    local shop = Config.Shops[shopIndex]
    local vehicle = shop.vehicles[vehicleIndex]
    local options = {}
    
    -- Erstelle Optionen für jede verfügbare Mietdauer
    for days = 1, shop.maxRentalDays do
        local totalPrice = vehicle.price + (vehicle.dailyPrice * (days - 1))  -- Erster Tag = Grundpreis
        local totalCost = totalPrice + vehicle.deposit
        local daysText = days .. " Tag" .. (days > 1 and "e" or "")
        local description = "Preis: " .. Config.CurrencySymbol .. totalPrice .. " | Kaution: " .. Config.CurrencySymbol .. vehicle.deposit .. " | Gesamt: " .. Config.CurrencySymbol .. totalCost
        
        table.insert(options, {
            title = daysText,
            description = description,
            onSelect = function()
                -- Zahlungsmenü öffnen
                CreatePaymentMenu(shopIndex, vehicleIndex, days, totalPrice, totalCost, vehicle.name)
            end
        })
    end
    
    -- Zurück Button
    table.insert(options, {
        title = '🔙 Zurück',
        description = 'Zurück zur Fahrzeugauswahl',
        onSelect = function()
            OpenRentalMenu(shopIndex)
        end
    })
    
    lib.registerContext({
        id = 'days_menu_' .. shopIndex .. '_' .. vehicleIndex,
        title = vehicle.name .. ' - Mietdauer',
        options = options
    })
    
    lib.showContext('days_menu_' .. shopIndex .. '_' .. vehicleIndex)
end

-- Zahlungsmenü erstellen
function CreatePaymentMenu(shopIndex, vehicleIndex, days, totalPrice, totalCost, vehicleName)
    local options = {
        {
            title = '💵 Bargeld',
            description = 'Bezahle mit Bargeld: ' .. Config.CurrencySymbol .. totalCost,
            onSelect = function()
                TriggerServerEvent('darkroses_fahrzeugvermietung:requestRental', shopIndex, vehicleIndex, days, 'cash')
            end
        },
        {
            title = '💳 Bankkarte',
            description = 'Bezahle mit Bankkarte: ' .. Config.CurrencySymbol .. totalCost,
            onSelect = function()
                TriggerServerEvent('darkroses_fahrzeugvermietung:requestRental', shopIndex, vehicleIndex, days, 'bank')
            end
        },
        {
            title = '🔙 Zurück',
            description = 'Zurück zur Mietdauer-Auswahl',
            onSelect = function()
                -- Zurück zum Tagesmenü
                CreateDaysMenu(shopIndex, vehicleIndex)
            end
        }
    }
    
    lib.registerContext({
        id = 'payment_menu_' .. shopIndex .. '_' .. vehicleIndex .. '_' .. days,
        title = 'Zahlungsoptionen',
        options = options
    })
    
    lib.showContext('payment_menu_' .. shopIndex .. '_' .. vehicleIndex .. '_' .. days)
end

-- Hauptmenü öffnen Funktion
function OpenRentalMenu(shopIndex)
    local shop = Config.Shops[shopIndex]
    
    -- Prüfe ob bereits ein Fahrzeug gemietet ist
    ESX.TriggerServerCallback('darkroses_fahrzeugvermietung:getRentalStatus', function(rental)
        local options = {}
        
        if rental then
            -- Fahrzeug zurückgeben Option
            table.insert(options, {
                title = 'Fahrzeug zurückgeben',
                description = 'Gib dein gemietetes Fahrzeug zurück',
                onSelect = function()
                    ReturnVehicle()
                end
            })
            
            -- Mietinfo Option - Hole Zeitinformationen vom Server
            ESX.TriggerServerCallback('darkroses_fahrzeugvermietung:getRentalTimeLeft', function(timeInfo)
                local timeText = "Verbleibende Zeit wird geladen..."
                if timeInfo then
                    timeText = "Verbleibende Zeit: " .. timeInfo.hoursLeft .. " Stunden"
                end
                
                -- Optionen für Menü mit Info aktualisieren
                local menuOptions = {
                    {
                        title = 'Fahrzeug zurückgeben',
                        description = 'Gib dein gemietetes Fahrzeug zurück',
                        onSelect = function()
                            ReturnVehicle(shopIndex)
                        end
                    },
                    {
                        title = 'Mietinformationen',
                        description = timeText,
                        disabled = true
                    }
                }
                
                -- Menü mit Info registrieren und anzeigen
                lib.registerContext({
                    id = 'rental_menu_' .. shopIndex,
                    title = shop.name,
                    options = menuOptions
                })
                
                lib.showContext('rental_menu_' .. shopIndex)
            end)
        else
            -- Vehicle Auswahl Options - nur wenn kein Fahrzeug gemietet
            -- Jetzt nur die Fahrzeuge ohne Tagesauswahl
            for i, vehicle in ipairs(shop.vehicles) do
                local minPrice = vehicle.price
                local minCost = minPrice + vehicle.deposit
                local description = "Ab " .. Config.CurrencySymbol .. minCost .. " | Grundpreis: " .. Config.CurrencySymbol .. vehicle.price .. " | Kaution: " .. Config.CurrencySymbol .. vehicle.deposit
                
                table.insert(options, {
                    title = vehicle.name,
                    description = description,
                    onSelect = function()
                        -- Öffne Mietdauer-Menü
                        CreateDaysMenu(shopIndex, i)
                    end
                })
            end
            
            -- Menü registrieren und anzeigen
            lib.registerContext({
                id = 'rental_menu_' .. shopIndex,
                title = shop.name,
                options = options
            })
            
            lib.showContext('rental_menu_' .. shopIndex)
        end
    end)
end

-- Fahrzeug zurückgeben (Sucht im Radius)
function ReturnVehicle(shopIndex)
    ESX.TriggerServerCallback('darkroses_fahrzeugvermietung:getRentalStatus', function(rental)
        if not rental then
            exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Du hast kein gemietetes Fahrzeug!", "error", 3000, "fa-car", "error.ogg")
            return
        end
        
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local expectedPrefix = NormalizePlate(Config.PlatePrefix)
        local rentalPlate = NormalizePlate(rental.plate)
        local foundVehicle = nil
        
        -- Suche nach Fahrzeug im Radius
        local vehicles = ESX.Game.GetVehicles()
        
        for i = 1, #vehicles do
            local vehicle = vehicles[i]
            local vehicleCoords = GetEntityCoords(vehicle)
            local distance = #(playerCoords - vehicleCoords)
            
            -- Prüfe ob Fahrzeug im Radius ist
            if distance <= Config.ReturnRadius then
                local plate = GetVehicleNumberPlateText(vehicle)
                local normalizedPlate = NormalizePlate(plate)
                
                -- Prüfe ob es das gemietete Fahrzeug ist
                if normalizedPlate == rentalPlate then
                    foundVehicle = vehicle
                    
                    -- Schaden berechnen
                    local engineHealth = GetVehicleEngineHealth(vehicle)
                    local bodyHealth = GetVehicleBodyHealth(vehicle)
                    local maxHealth = 1000.0
                    
                    local engineDamage = math.max(0, (maxHealth - engineHealth) / maxHealth * 100)
                    local bodyDamage = math.max(0, (maxHealth - bodyHealth) / maxHealth * 100)
                    local totalDamage = math.min(Config.MaxDamagePercent, (engineDamage + bodyDamage) / 2)
                    
                    if Config.Debug then
                        print("[DEBUG] Fahrzeug gefunden im Radius: " .. plate)
                        print("[DEBUG] Engine Health: " .. engineHealth .. ", Body Health: " .. bodyHealth)
                        print("[DEBUG] Total Damage: " .. totalDamage .. "%")
                    end
                    
                    -- Server benachrichtigen mit normalisiertem Kennzeichen
                    TriggerServerEvent('darkroses_fahrzeugvermietung:returnVehicle', normalizedPlate, totalDamage)
                    
                    -- Fahrzeug entfernen
                    ESX.Game.DeleteVehicle(vehicle)
                    currentRental = nil
                    break
                end
            end
        end
        
        -- Wenn kein Fahrzeug gefunden wurde
        if not foundVehicle then
            exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Kein Mietfahrzeug im Umkreis von " .. Config.ReturnRadius .. "m gefunden!", "error", 3000, "fa-car", "error.ogg")
        end
    end)
end



-- Timer für Mietzeit
Citizen.CreateThread(function()
    local lastExpiredWarning = 0 -- Verhindere zu häufige Warnungen
    
    while true do
        Citizen.Wait(300000) -- Alle 5 Minuten prüfen
        
        ESX.TriggerServerCallback('darkroses_fahrzeugvermietung:checkRentalExpiry', function(expiryInfo)
            if expiryInfo then
                if expiryInfo.expired then
                    -- Mietzeit abgelaufen, aber Spieler behält Zugriff
                    -- Nur einmal pro Stunde warnen
                    local currentTime = GetGameTimer()
                    if currentTime - lastExpiredWarning > 3600000 then -- 1 Stunde
                        exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Deine Mietzeit ist abgelaufen! Bitte gib das Fahrzeug zurück. Bei verspäteter Rückgabe wird die Kaution einbehalten.", "warning", 5000, "fa-clock", "warning.ogg")
                        lastExpiredWarning = currentTime
                    end
                    -- NICHT automatisch löschen - Spieler behält Zugriff!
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
    local spawnCoords = shop.spawnPoint.coords
    
    -- Fahrzeug am Spawnpunkt spawnen
    ESX.Game.SpawnVehicle(vehicle.model, vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z), spawnCoords.w, function(spawnedVehicle)
        SetVehicleNumberPlateText(spawnedVehicle, plate)
        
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
            print("[DEBUG] Fahrzeug gespawnt bei: " .. spawnCoords.x .. ", " .. spawnCoords.y .. ", " .. spawnCoords.z)
        end
    end)
end)

RegisterNetEvent('darkroses_fahrzeugvermietung:rentalDenied')
AddEventHandler('darkroses_fahrzeugvermietung:rentalDenied', function(reason)
    exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", reason, "error", 4000, "fa-times", "error.ogg")
end)

RegisterNetEvent('darkroses_fahrzeugvermietung:returnComplete')
AddEventHandler('darkroses_fahrzeugvermietung:returnComplete', function(damagePercent, refund, isExpired)
    local message = "Fahrzeug zurückgegeben! Schaden: " .. string.format("%.1f", damagePercent) .. "%"
    
    if isExpired then
        message = message .. " | Verspätete Rückgabe: Kaution einbehalten (" .. Config.CurrencySymbol .. refund .. ")"
        exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", message, "warning", 5000, "fa-money-bill", "warning.ogg")
    else
        message = message .. " | Rückerstattung: " .. Config.CurrencySymbol .. refund
        exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", message, "success", 5000, "fa-money-bill", "money.ogg")
    end
    
    currentRental = nil
end)

RegisterNetEvent('darkroses_fahrzeugvermietung:rentalExpired')
AddEventHandler('darkroses_fahrzeugvermietung:rentalExpired', function(rental)
    -- Mietzeit abgelaufen, aber Spieler behält Zugriff
    exports['DarkRoses_Notify']:Notify("Fahrzeugvermietung", "Deine Mietzeit ist abgelaufen! Bitte gib das Fahrzeug zurück. Bei verspäteter Rückgabe wird die Kaution einbehalten.", "warning", 5000, "fa-clock", "warning.ogg")
    
    -- NICHT automatisch löschen - Spieler behält Zugriff!
    -- currentRental bleibt gesetzt, damit Spieler weiterhin Zugriff hat
end)

-- Cleanup beim Resource Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if currentRental and DoesEntityExist(currentRental.vehicle) then
            ESX.Game.DeleteVehicle(currentRental.vehicle)
        end
        
        -- Blips entfernen
        for i, blip in ipairs(rentalBlips) do
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
        end
        
        -- NPCs entfernen
        for i, npc in pairs(npcs) do
            if DoesEntityExist(npc) then
                DeleteEntity(npc)
            end
            -- OX_Target entfernen
            if exports.ox_target then
                exports.ox_target:removeLocalEntity(npc)
            end
        end
    end
end)