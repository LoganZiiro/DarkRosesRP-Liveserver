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

-- WICHTIG: VehicleFuel wird von client.lua als GLOBAL bereitgestellt!
-- Wir nutzen das GLEICHE Array wie das Tanksystem!

-- Debug: Prüfe ob VehicleFuel verfügbar ist
CreateThread(function()
    Wait(100)
    if VehicleFuel then
        print('[CHARGING] ✓ VehicleFuel Array erfolgreich vom Hauptscript geladen')
    else
        print('[CHARGING] ✗ FEHLER: VehicleFuel Array nicht verfügbar!')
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
            if ChargingConfig.DebugMode then
                print(string.format('[CHARGING DEBUG] Fahrzeug erkannt: %s (über VehicleConfig)', name))
            end
            return name
        end
    end
    
    -- Fallback: Display Name
    local displayName = string.lower(GetDisplayNameFromVehicleModel(model))
    if VehicleConfig.Settings[displayName] then
        if ChargingConfig.DebugMode then
            print(string.format('[CHARGING DEBUG] Fahrzeug erkannt: %s (über DisplayName)', displayName))
        end
        return displayName
    end
    
    if ChargingConfig.DebugMode then
        print(string.format('[CHARGING DEBUG] Fahrzeug NICHT erkannt - Model Hash: %s | DisplayName: %s', model, displayName))
    end
    
    return nil
end

-- Prüft ob Fahrzeug elektrisch ist
local function IsElectricVehicle(vehicle)
    if not DoesEntityExist(vehicle) then 
        if ChargingConfig.DebugMode then
            print('[CHARGING DEBUG] IsElectricVehicle: Fahrzeug existiert nicht')
        end
        return false 
    end
    
    local spawnName = GetVehicleSpawnName(vehicle)
    
    if ChargingConfig.DebugMode then
        print(string.format('[CHARGING DEBUG] IsElectricVehicle Check - SpawnName: %s', tostring(spawnName)))
    end
    
    if not spawnName then 
        if ChargingConfig.DebugMode then
            print('[CHARGING DEBUG] IsElectricVehicle: Kein SpawnName gefunden')
        end
        return false 
    end
    
    -- Prüfe ob in der Liste der E-Fahrzeuge
    for _, electricVehicle in ipairs(ChargingConfig.ElectricVehicles) do
        if ChargingConfig.DebugMode then
            print(string.format('[CHARGING DEBUG] Vergleiche: "%s" == "%s"', spawnName, electricVehicle))
        end
        
        if spawnName == electricVehicle then
            if ChargingConfig.DebugMode then
                print(string.format('[CHARGING DEBUG] ✓ Fahrzeug ist elektrisch: %s', spawnName))
            end
            return true
        end
    end
    
    if ChargingConfig.DebugMode then
        print(string.format('[CHARGING DEBUG] ✗ Fahrzeug ist NICHT elektrisch: %s', spawnName))
    end
    
    return false
end

-- Holt Batteriestand (nutzt GetFuel Export!)
local function GetVehicleBattery(vehicle)
    if not DoesEntityExist(vehicle) then return 100 end
    
    local plate = string.gsub(GetVehicleNumberPlateText(vehicle), "%s+", "")
    
    -- Benutze die GetFuel Export Funktion (rechnet Liter → % korrekt um!)
    if exports and exports['DarkRoses_Gasstation'] then
        local percentage = exports['DarkRoses_Gasstation']:GetFuel(vehicle)
        
        if ChargingConfig.DebugMode then
            print(string.format('[CHARGING DEBUG] ⚡ GetVehicleBattery(%s) = %.1f%% (über GetFuel Export)', plate, percentage))
        end
        
        return percentage
    else
        print('[CHARGING ERROR] GetFuel Export nicht verfügbar!')
        return 100
    end
end

-- Setzt Batteriestand (nutzt SetFuel Export!)
local function SetVehicleBattery(vehicle, level)
    if not DoesEntityExist(vehicle) then return end
    
    -- Benutze die SetFuel Export Funktion (rechnet % → Liter korrekt um!)
    if exports and exports['DarkRoses_Gasstation'] then
        exports['DarkRoses_Gasstation']:SetFuel(vehicle, level)
        
        if ChargingConfig.DebugMode then
            local plate = string.gsub(GetVehicleNumberPlateText(vehicle), "%s+", "")
            print(string.format('[CHARGING DEBUG] ⚡ SetVehicleBattery(%s) = %.1f%% (über SetFuel Export)', plate, level))
        end
    else
        print('[CHARGING ERROR] SetFuel Export nicht verfügbar!')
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
        
        if ChargingConfig.DebugMode then
            print(string.format('[CHARGING DEBUG] ⚡ Fahrzeug %s in ChargingVehicles Liste eingetragen ⚡', plate))
        end
        
        lib.notify({
            title = 'Ladestation',
            description = ChargingConfig.UI.Notifications.ChargingStarted,
            type = 'success'
        })
        
        if ChargingConfig.DebugMode then
            print(string.format('[CHARGING DEBUG] Ladevorgang gestartet - Plate: %s | Rate: %.1f%%/min | Aktuell: %.1f%%', 
                plate, station.data.chargeRate, currentBattery))
        end
    end
end

-- Stoppt Ladevorgang und berechnet Kosten
local function StopCharging(paymentMethod)
    if not isCharging then return end
    
    local currentBattery = GetVehicleBattery(currentChargingVehicle)
    local chargedAmount = currentBattery - chargingStartBattery
    
    if ChargingConfig.DebugMode then
        print(string.format('[CHARGING DEBUG] Stoppe Ladevorgang - Start: %.1f%%, Aktuell: %.1f%%, Geladen: %.1f%%', 
            chargingStartBattery, currentBattery, chargedAmount))
    end
    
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
    end
    
    -- Entferne Fahrzeug aus "lädt gerade" Liste
    if currentChargingVehicle and DoesEntityExist(currentChargingVehicle) then
        local plate = string.gsub(GetVehicleNumberPlateText(currentChargingVehicle), "%s+", "")
        ChargingVehicles[plate] = nil
        
        if ChargingConfig.DebugMode then
            print(string.format('[CHARGING DEBUG] ⚡ Fahrzeug %s aus ChargingVehicles Liste entfernt ⚡', plate))
        end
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
                    
                    if ChargingConfig.DebugMode then
                        local spawnName = GetVehicleSpawnName(vehicle)
                        print(string.format('[CHARGING DEBUG] E-Fahrzeug gefunden: %s, Distanz: %.2fm', spawnName, distance))
                    end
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
        
        print(string.format('[CHARGING DEBUG] Registriere Prop: %s (Index: %d)', stationData.label, index))
        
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
                        if ChargingConfig.DebugMode then
                            print('[CHARGING DEBUG] canInteract: Spieler sitzt im Fahrzeug (muss aussteigen!)')
                        end
                        return false
                    end
                    
                    -- Suche nach E-Fahrzeug im Radius
                    local vehicle, vehDistance = FindNearestElectricVehicle(playerCoords, ChargingConfig.MaxChargingDistance)
                    
                    if ChargingConfig.DebugMode then
                        if vehicle then
                            print(string.format('[CHARGING DEBUG] canInteract: E-Fahrzeug gefunden, Distanz: %.2fm', vehDistance))
                        else
                            print('[CHARGING DEBUG] canInteract: Kein E-Fahrzeug im Radius')
                        end
                    end
                    
                    return vehicle ~= nil
                end,
                onSelect = function(data)
                    print('[CHARGING DEBUG] Ladesäule ausgewählt!')
                    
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
                    
                    if ChargingConfig.DebugMode then
                        local spawnName = GetVehicleSpawnName(vehicle)
                        print(string.format('[CHARGING DEBUG] Öffne Lade-Menü für: %s (Distanz: %.2fm)', spawnName, vehDistance))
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
        
        print(string.format('[CHARGING] ✓ Target-Zone registriert: %s', stationData.label))
    end
    
    print('[CHARGING] Alle Ladesäulen-Props registriert!')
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
        
        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        
        if vehicle ~= 0 and IsElectricVehicle(vehicle) then
            -- Verhindere Verbrauch während des Ladens
            if isCharging and currentChargingVehicle == vehicle then
                goto continue
            end
            
            local currentBattery = GetVehicleBattery(vehicle)
            
            if GetIsVehicleEngineRunning(vehicle) then
                local speed = GetEntitySpeed(vehicle) * 3.6 -- m/s zu km/h
                local consumption = ChargingConfig.BatteryConsumption.BaseConsumption
                
                -- Geschwindigkeits-abhängiger Verbrauch
                if speed > 0 then
                    consumption = consumption + (speed / ChargingConfig.BatteryConsumption.SpeedMultiplier)
                    
                    -- Extra Verbrauch bei hoher Geschwindigkeit
                    if speed > ChargingConfig.BatteryConsumption.HighSpeedThreshold then
                        consumption = consumption * ChargingConfig.BatteryConsumption.HighSpeedMultiplier
                    end
                else
                    -- Leerlauf-Verbrauch
                    consumption = ChargingConfig.BatteryConsumption.IdleConsumption
                end
                
                -- Ziehe Batterie ab
                local newBattery = currentBattery - consumption
                SetVehicleBattery(vehicle, newBattery)
                
                -- Warnung bei niedrigem Batteriestand
                if newBattery <= ChargingConfig.LowBatteryWarning and currentBattery > ChargingConfig.LowBatteryWarning then
                    lib.notify({
                        title = 'Batterie',
                        description = ChargingConfig.UI.Notifications.LowBattery,
                        type = 'warning'
                    })
                end
                
                -- Motor ausschalten wenn Batterie leer
                if newBattery <= ChargingConfig.MinBatteryLevel then
                    SetVehicleEngineOn(vehicle, false, true, true)
                    SetVehicleUndriveable(vehicle, true)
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
