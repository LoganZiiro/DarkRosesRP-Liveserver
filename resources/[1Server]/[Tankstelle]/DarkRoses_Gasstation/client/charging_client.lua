-- ========================================
-- DARKROSES ELEKTROFAHRZEUG LADESYSTEM
-- Client-Side Script
-- Nutzt das bestehende VehicleFuel System!
-- ========================================

ESX = exports['es_extended']:getSharedObject()

-- Lokale Variablen
local isCharging = false
local currentChargingVehicle = nil
local currentChargingStation = nil
local chargingStartTime = nil
local chargingStartBattery = 0
local BatteryMileageBuffer = {}

-- WICHTIG: VehicleFuel wird von client.lua als GLOBAL bereitgestellt!
-- Wir nutzen das GLEICHE Array wie das Tanksystem!

-- Prüfe ob VehicleFuel verfügbar ist
CreateThread(function()
    Wait(100)
    if not VehicleFuel then
        print('[CHARGING] ^1FEHLER: VehicleFuel Array nicht verfügbar!^7')
    end
end)

-- ========================================
-- HILFSFUNKTIONEN
-- ========================================

-- Funktion um den echten Spawn-Namen des Fahrzeugs zu erhalten
local function GetVehicleSpawnName(vehicle)
    if not DoesEntityExist(vehicle) then return nil end
    
    local model = GetEntityModel(vehicle)
    
    -- Prüfe Vehicle Config
    for name, data in pairs(VehicleConfig.Settings) do
        if GetHashKey(name) == model then
            return name
        end
    end
    
    -- Fallback: Display Name
    local displayName = string.lower(GetDisplayNameFromVehicleModel(model))
    if VehicleConfig.Settings[displayName] then
        return displayName
    end
    
    return nil
end

-- Prüft ob Fahrzeug elektrisch ist
local function IsElectricVehicle(vehicle)
    if not DoesEntityExist(vehicle) then return false end
    
    local spawnName = GetVehicleSpawnName(vehicle)
    if not spawnName then return false end
    
    -- Prüfe ob in der Liste der E-Fahrzeuge
    for _, electricVehicle in ipairs(ChargingConfig.ElectricVehicles) do
        if spawnName == electricVehicle then
            return true
        end
    end
    
    return false
end

local function GetElectricVehicleStats(vehicle)
    local defaultMultiplier = Config.DefaultConsumptionMultiplier or 1.0
    local defaultPer100 = (Config.FuelConsumption and Config.FuelConsumption.FuelPer100Km) or 0.0
    local fuelCapacity = Config.MaxFuel
    local consumptionPer100 = defaultPer100 * defaultMultiplier

    local spawnName = GetVehicleSpawnName(vehicle)
    if spawnName and VehicleConfig.Settings[spawnName] then
        local settings = VehicleConfig.Settings[spawnName]
        fuelCapacity = settings.fuelCapacity or fuelCapacity

        if settings.consumptionPer100Km then
            consumptionPer100 = settings.consumptionPer100Km
        else
            local mult = settings.consumptionMultiplier or defaultMultiplier
            consumptionPer100 = defaultPer100 * mult
        end
    end

    return fuelCapacity, consumptionPer100
end

-- Holt Batteriestand (nutzt GetFuel Export!)
local function GetVehicleBattery(vehicle)
    if not DoesEntityExist(vehicle) then return 100 end
    
    -- Benutze die GetFuel Export Funktion (rechnet Liter → % korrekt um!)
    if exports and exports['DarkRoses_Gasstation'] then
        return exports['DarkRoses_Gasstation']:GetFuel(vehicle)
    else
        print('[CHARGING] ^1ERROR: GetFuel Export nicht verfügbar!^7')
        return 100
    end
end

-- Setzt Batteriestand (nutzt SetFuel Export!)
local function SetVehicleBattery(vehicle, level)
    if not DoesEntityExist(vehicle) then return end
    
    -- Benutze die SetFuel Export Funktion (rechnet % → Liter korrekt um!)
    if exports and exports['DarkRoses_Gasstation'] then
        exports['DarkRoses_Gasstation']:SetFuel(vehicle, level)
    else
        print('[CHARGING] ^1ERROR: SetFuel Export nicht verfügbar!^7')
    end
end

-- ========================================
-- LADESYSTEM FUNKTIONEN
-- ========================================

-- Startet Ladevorgang
local function StartCharging(vehicle, station, paymentMethod)
    if isCharging then
        lib.notify({
            title = 'Ladestation',
            description = ChargingConfig.UI.Notifications.AlreadyCharging,
            type = 'error'
        })
        return
    end
    
    if not IsElectricVehicle(vehicle) then
        lib.notify({
            title = 'Ladestation',
            description = ChargingConfig.UI.Notifications.NotElectricVehicle,
            type = 'error'
        })
        return
    end
    
    -- Prüfe Distanz
    local vehicleCoords = GetEntityCoords(vehicle)
    local distance = #(vehicleCoords - station.coords)
    
    if distance > ChargingConfig.MaxChargingDistance then
        lib.notify({
            title = 'Ladestation',
            description = ChargingConfig.UI.Notifications.VehicleTooFar,
            type = 'error'
        })
        return
    end
    
    -- Fortschrittsbalken
    if lib.progressBar({
        duration = ChargingConfig.UI.ProgressBar.duration,
        label = ChargingConfig.UI.ProgressBar.label,
        useWhileDead = ChargingConfig.UI.ProgressBar.useWhileDead,
        canCancel = ChargingConfig.UI.ProgressBar.canCancel,
        disable = ChargingConfig.UI.ProgressBar.disable,
    }) then
        local currentBattery = GetVehicleBattery(vehicle)
        local plate = string.gsub(GetVehicleNumberPlateText(vehicle), "%s+", "") -- Entferne Leerzeichen!
        
        isCharging = true
        currentChargingVehicle = vehicle
        currentChargingStation = station
        chargingStartTime = GetGameTimer()
        chargingStartBattery = currentBattery
        
        -- Markiere Fahrzeug als "lädt gerade" (damit Verbrauch deaktiviert wird)
        ChargingVehicles[plate] = true
        
        lib.notify({
            title = 'Ladestation',
            description = ChargingConfig.UI.Notifications.ChargingStarted,
            type = 'success'
        })
    end
end

-- Stoppt Ladevorgang und berechnet Kosten
local function StopCharging(paymentMethod)
    if not isCharging then return end
    
    local currentBattery = GetVehicleBattery(currentChargingVehicle)
    local chargedAmount = currentBattery - chargingStartBattery
    
    -- Berechne Kosten nur wenn etwas geladen wurde
    if chargedAmount > 0.1 then -- Mindestens 0.1% geladen
        local baseCost = math.ceil(chargedAmount * ChargingConfig.PricePerPercent)
        local finalCost = baseCost
        
        -- Kartenaufschlag
        if paymentMethod == 'bank' then
            finalCost = math.ceil(baseCost * ChargingConfig.CardSurcharge)
        end
        
        if finalCost > 0 then
            -- Prüfe ob Spieler genug Geld hat
            ESX.TriggerServerCallback('darkroses_gasstation:checkPayment', function(canPay)
                if canPay then
                    -- Zahlung durchführen
                    TriggerServerEvent('darkroses_gasstation:payFuel', paymentMethod, finalCost)
                    
                    lib.notify({
                        title = 'Ladestation',
                        description = string.format('Geladen: %.1f%% | Bezahlt: $%d', chargedAmount, finalCost),
                        type = 'success'
                    })
                else
                    lib.notify({
                        title = 'Ladestation',
                        description = ChargingConfig.UI.Notifications.NotEnoughMoney,
                        type = 'error'
                    })
                    
                    -- Setze Batterie zurück auf Startwert wenn nicht bezahlt werden kann
                    SetVehicleBattery(currentChargingVehicle, chargingStartBattery)
                    
                    lib.notify({
                        title = 'Ladestation',
                        description = 'Ladestand wurde zurückgesetzt (keine Bezahlung)',
                        type = 'warning'
                    })
                end
            end, paymentMethod, finalCost)
        else
            lib.notify({
                title = 'Ladestation',
                description = 'Ladevorgang beendet (keine Kosten)',
                type = 'info'
            })
        end
    else
        lib.notify({
            title = 'Ladestation',
            description = 'Ladevorgang beendet (keine Ladung erfolgt)',
            type = 'info'
        })
        
        if ChargingConfig.DebugMode then
            print(string.format('[CHARGING DEBUG] Ladevorgang beendet - Geladen: 0%%'))
        end
    end
    
    -- Entferne Fahrzeug aus "lädt gerade" Liste
    if currentChargingVehicle and DoesEntityExist(currentChargingVehicle) then
        local plate = string.gsub(GetVehicleNumberPlateText(currentChargingVehicle), "%s+", "")
        ChargingVehicles[plate] = nil
    end
    
    isCharging = false
    currentChargingVehicle = nil
    currentChargingStation = nil
    chargingStartTime = nil
    chargingStartBattery = 0
    
    if ChargingConfig.DebugMode then
        print(string.format('[CHARGING DEBUG] Ladevorgang beendet - Geladen: %.1f%%', chargedAmount))
    end
end

-- Zeigt Lademenü
local function ShowChargingMenu(vehicle, station)
    local currentBattery = GetVehicleBattery(vehicle)
    local spawnName = GetVehicleSpawnName(vehicle)
    
    -- Hole Fahrzeug-Settings aus vehicle_config
    local vehicleSettings = VehicleConfig.Settings[spawnName]
    local displayName = vehicleSettings and vehicleSettings.displayName or GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    
    -- Prüfe ob Batterie bereits voll ist (und nicht gerade am Laden)
    if currentBattery >= 99.9 and not (isCharging and currentChargingVehicle == vehicle) then
        lib.notify({
            title = 'Ladestation',
            description = 'Die Batterie ist bereits vollständig geladen!',
            type = 'info'
        })
        return
    end
    
    local options = {
        {
            title = displayName,
            description = string.format('Aktueller Ladestand: %.1f%%', currentBattery),
            icon = 'battery-three-quarters',
            readOnly = true
        },
        {
            title = station.data.label,
            description = string.format('Laderate: %.1f%% pro Minute', station.data.chargeRate),
            icon = station.data.icon,
            readOnly = true
        }
    }
    
    -- Wenn bereits am Laden, zeige Stopp-Option
    if isCharging and currentChargingVehicle == vehicle then
        local chargedSoFar = currentBattery - chargingStartBattery
        local estimatedCost = math.ceil(chargedSoFar * ChargingConfig.PricePerPercent)
        local estimatedCostCard = math.ceil(estimatedCost * ChargingConfig.CardSurcharge)
        
        table.insert(options, {
            title = 'Ladevorgang beenden (Bargeld)',
            description = string.format('Geladen: %.1f%% | Kosten: ~$%d', chargedSoFar, estimatedCost),
            icon = 'money-bill',
            onSelect = function()
                StopCharging('cash')
            end
        })
        table.insert(options, {
            title = 'Ladevorgang beenden (Karte)',
            description = string.format('Geladen: %.1f%% | Kosten: ~$%d (+%.0f%% Gebühr)', 
                chargedSoFar, estimatedCostCard, (ChargingConfig.CardSurcharge - 1) * 100),
            icon = 'credit-card',
            onSelect = function()
                StopCharging('bank')
            end
        })
    else
        -- Berechne benötigte Ladung
        local neededCharge = 100 - currentBattery
        local estimatedTime = neededCharge / station.data.chargeRate -- Minuten
        
        -- Sonst zeige Start-Optionen
        table.insert(options, {
            title = 'Ladevorgang starten',
            description = string.format('Benötigt: %.1f%% | Dauer: ~%.0f Min', neededCharge, estimatedTime),
            icon = 'bolt',
            onSelect = function()
                StartCharging(vehicle, station, 'cash')
            end
        })
    end
    
    lib.registerContext({
        id = 'charging_menu',
        title = '🔋 Ladestation',
        options = options
    })
    
    lib.showContext('charging_menu')
end

-- ========================================
-- OX_TARGET INTEGRATION
-- ========================================

-- Findet nächstes E-Fahrzeug im Radius
local function FindNearestElectricVehicle(coords, radius)
    local vehicles = GetGamePool('CVehicle')
    local nearestVehicle = nil
    local nearestDistance = radius
    
    for _, vehicle in ipairs(vehicles) do
        if DoesEntityExist(vehicle) then
            local vehCoords = GetEntityCoords(vehicle)
            local distance = #(coords - vehCoords)
            
            if distance < nearestDistance then
                if IsElectricVehicle(vehicle) then
                    nearestDistance = distance
                    nearestVehicle = vehicle
                end
            end
        end
    end
    
    return nearestVehicle, nearestDistance
end

local function SetupChargingStations()
    -- Erstelle Target-Zonen für alle Ladesäulen-Props
    print('[CHARGING] Registriere Ladesäulen-Props...')
    
    for index, stationData in ipairs(ChargingConfig.ChargingStationProps) do
        local propModel = stationData.prop
        
        exports.ox_target:addModel(propModel, {
            {
                name = 'charging_station_' .. index,
                icon = 'fa-solid fa-charging-station',
                label = 'Fahrzeug laden',
                distance = 3.0,
                canInteract = function(entity, distance, coords, name, bone)
                    local playerPed = PlayerPedId()
                    local playerCoords = GetEntityCoords(playerPed)
                    
                    -- Spieler darf NICHT im Fahrzeug sein
                    if IsPedInAnyVehicle(playerPed, false) then
                        return false
                    end
                    
                    -- Suche nach E-Fahrzeug im Radius
                    local vehicle, vehDistance = FindNearestElectricVehicle(playerCoords, ChargingConfig.MaxChargingDistance)
                    
                    return vehicle ~= nil
                end,
                onSelect = function(data)
                    local playerPed = PlayerPedId()
                    local playerCoords = GetEntityCoords(playerPed)
                    
                    -- Prüfe ob Spieler im Fahrzeug sitzt
                    if IsPedInAnyVehicle(playerPed, false) then
                        lib.notify({
                            title = 'Ladestation',
                            description = 'Du kannst nicht laden während du im Fahrzeug sitzt!',
                            type = 'error'
                        })
                        return
                    end
                    
                    -- Finde nächstes E-Fahrzeug
                    local vehicle, vehDistance = FindNearestElectricVehicle(playerCoords, ChargingConfig.MaxChargingDistance)
                    
                    if not vehicle then
                        lib.notify({
                            title = 'Ladestation',
                            description = string.format('Kein Elektrofahrzeug in der Nähe! (Max. %.0fm)', ChargingConfig.MaxChargingDistance),
                            type = 'error'
                        })
                        return
                    end
                    
                    local station = {
                        entity = data.entity,
                        coords = GetEntityCoords(data.entity),
                        data = stationData
                    }
                    
                    ShowChargingMenu(vehicle, station)
                end
            }
        })
    end
end

-- ========================================
-- LADE-LOOP (läuft während des Ladens)
-- ========================================

CreateThread(function()
    while true do
        Wait(1000) -- Jede Sekunde
        
        if isCharging and currentChargingVehicle and DoesEntityExist(currentChargingVehicle) then
            local currentBattery = GetVehicleBattery(currentChargingVehicle)
            
            -- Prüfe ob schon voll
            if currentBattery >= 100 then
                local plate = string.gsub(GetVehicleNumberPlateText(currentChargingVehicle), "%s+", "")
                ChargingVehicles[plate] = nil -- Entferne aus Lade-Liste
                
                lib.notify({
                    title = 'Ladestation',
                    description = ChargingConfig.UI.Notifications.ChargingCompleted,
                    type = 'success'
                })
                isCharging = false
                currentChargingVehicle = nil
                currentChargingStation = nil
                goto continue
            end
            
            -- Berechne Ladefortschritt
            -- chargeRate ist in % pro Minute, also teilen durch 60 für pro Sekunde
            local chargePerSecond = (currentChargingStation.data.chargeRate / 60) * ChargingConfig.ChargeSpeed
            local newBattery = math.min(100, currentBattery + chargePerSecond)
            
            SetVehicleBattery(currentChargingVehicle, newBattery)
            
            -- Prüfe Distanz zur Ladesäule
            local vehicleCoords = GetEntityCoords(currentChargingVehicle)
            local distance = #(vehicleCoords - currentChargingStation.coords)
            
            if distance > ChargingConfig.MaxChargingDistance then
                local plate = string.gsub(GetVehicleNumberPlateText(currentChargingVehicle), "%s+", "")
                ChargingVehicles[plate] = nil -- Entferne aus Lade-Liste
                
                lib.notify({
                    title = 'Ladestation',
                    description = ChargingConfig.UI.Notifications.VehicleTooFar,
                    type = 'error'
                })
                isCharging = false
                currentChargingVehicle = nil
                currentChargingStation = nil
            end
        end
        
        ::continue::
    end
end)

-- ========================================
-- BATTERIEVERBRAUCH (nutzt Fuel System)
-- ========================================

CreateThread(function()
    while ChargingConfig.EnableChargingSystem do
        Wait(1000) -- Jede Sekunde

        if Config.EnableFuelSystem then
            goto continue
        end

        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)

        if vehicle ~= 0 and IsElectricVehicle(vehicle) then
            if isCharging and currentChargingVehicle == vehicle then
                goto continue
            end

            if GetIsVehicleEngineRunning(vehicle) then
                local currentBattery = GetVehicleBattery(vehicle)
                local speed = GetEntitySpeed(vehicle) * 3.6 -- km/h
                local minSpeed = ChargingConfig.BatteryConsumption.MinSpeedForMileage or 0.0
                local distanceKm = speed / 3600.0

                if speed < minSpeed then
                    distanceKm = 0.0
                end

                local fuelCapacity, litersPer100 = GetElectricVehicleStats(vehicle)
                local percentPer100 = ChargingConfig.BatteryConsumption.DefaultPercentPer100Km or 0.0

                if ChargingConfig.BatteryConsumption.UseVehicleSettings and fuelCapacity and fuelCapacity > 0 then
                    percentPer100 = (litersPer100 / fuelCapacity) * 100.0
                end

                local percentConsumption = 0.0

                if distanceKm > 0 and percentPer100 > 0 then
                    percentConsumption = percentConsumption + ((distanceKm / 100.0) * percentPer100)

                    local rawPlate = GetVehicleNumberPlateText(vehicle)
                    if rawPlate and rawPlate ~= '' then
                        BatteryMileageBuffer[rawPlate] = (BatteryMileageBuffer[rawPlate] or 0) + distanceKm
                        local syncDistance = ChargingConfig.BatteryConsumption.MileageSyncDistance or 1.0
                        if BatteryMileageBuffer[rawPlate] >= syncDistance then
                            TriggerServerEvent('darkroses_gasstation:addMileage', rawPlate, BatteryMileageBuffer[rawPlate])
                            BatteryMileageBuffer[rawPlate] = 0
                        end
                    end
                end

                local idlePercent = ChargingConfig.BatteryConsumption.IdlePercentPerHour or 0.0
                if idlePercent > 0 and speed < math.max(minSpeed, 1.0) then
                    percentConsumption = percentConsumption + (idlePercent / 3600.0)
                end

                if percentConsumption > 0 then
                    local newBattery = math.max(0.0, currentBattery - percentConsumption)
                    SetVehicleBattery(vehicle, newBattery)

                    if newBattery <= ChargingConfig.LowBatteryWarning and currentBattery > ChargingConfig.LowBatteryWarning then
                        lib.notify({
                            title = 'Batterie',
                            description = ChargingConfig.UI.Notifications.LowBattery,
                            type = 'warning'
                        })
                    end

                    if newBattery <= ChargingConfig.MinBatteryLevel then
                        SetVehicleEngineOn(vehicle, false, true, true)
                        SetVehicleUndriveable(vehicle, true)
                    end
                end
            end
        end

        ::continue::
    end
end)

-- ========================================
-- HINWEIS: UI/HUD ANZEIGE
-- ========================================
-- Die Batterieanzeige wird über das gleiche System wie die Tankanzeige gehandhabt.
-- Da die Batterie in VehicleFuel gespeichert wird, zeigt das HUD automatisch
-- den korrekten Wert für E-Fahrzeuge an (z.B. über ESX_HUD oder ähnliches).

-- ========================================
-- TEST-COMMAND (Temporär zum Debuggen)
-- ========================================

RegisterCommand('testcharge', function()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle == 0 then
        print('[TEST] Nicht im Fahrzeug!')
        lib.notify({title = 'Test', description = 'Du musst in einem Fahrzeug sitzen!', type = 'error'})
        return
    end
    
    print('========================================')
    print('[TEST] Lade-Test gestartet...')
    
    local spawnName = GetVehicleSpawnName(vehicle)
    print(string.format('[TEST] SpawnName: %s', tostring(spawnName)))
    
    local isElectric = IsElectricVehicle(vehicle)
    print(string.format('[TEST] Ist elektrisch: %s', tostring(isElectric)))
    
    if isElectric then
        print('[TEST] ✓ Fahrzeug ist elektrisch! Lade-Menü würde funktionieren.')
        lib.notify({title = 'Test', description = 'Fahrzeug ist elektrisch! ✓', type = 'success'})
        
        -- Test: Öffne Menü direkt
        local station = {
            coords = GetEntityCoords(vehicle),
            data = ChargingConfig.ChargingStationProps[1]
        }
        ShowChargingMenu(vehicle, station)
    else
        print('[TEST] ✗ Fahrzeug ist NICHT elektrisch!')
        lib.notify({title = 'Test', description = 'Fahrzeug ist NICHT elektrisch! ✗', type = 'error'})
    end
    
    print('========================================')
end, false)

-- ========================================
-- INITIALISIERUNG
-- ========================================

CreateThread(function()
    if not ChargingConfig.EnableChargingSystem then
        print('[CHARGING] Ladesystem ist deaktiviert')
        return
    end
    
    print('[CHARGING] Warte auf Initialisierung...')
    Wait(3000) -- Warte länger auf ox_target und andere Resources
    
    print('[CHARGING] Initialisiere Ladesystem...')
    print(string.format('[CHARGING] Debug-Modus: %s', tostring(ChargingConfig.DebugMode)))
    print(string.format('[CHARGING] Anzahl Ladesäulen-Props: %d', #ChargingConfig.ChargingStationProps))
    print(string.format('[CHARGING] Anzahl E-Fahrzeuge: %d', #ChargingConfig.ElectricVehicles))
    
    -- Liste E-Fahrzeuge
    print('[CHARGING] Registrierte E-Fahrzeuge:')
    for _, veh in ipairs(ChargingConfig.ElectricVehicles) do
        print(string.format('  - %s', veh))
    end
    
    -- Setup
    SetupChargingStations()
    
    print('[CHARGING] ========================================')
    print('[CHARGING] Ladesystem erfolgreich initialisiert!')
    print('[CHARGING] Nutzt VehicleFuel System für Batterie-Speicherung')
    print('[CHARGING] ========================================')
end)
