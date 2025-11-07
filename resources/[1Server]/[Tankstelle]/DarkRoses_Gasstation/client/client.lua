ESX = exports['es_extended']:getSharedObject()
local isRefueling = false
local currentVehicle = nil

-- Fuel Management System
VehicleFuel = {} -- Speichert Fuel pro Fahrzeug (GLOBAL für charging_client.lua)
ChargingVehicles = {} -- Speichert welche Fahrzeuge gerade laden (GLOBAL für charging_client.lua)
local VehicleCurrentFuelType = {} -- Speichert aktuellen Kraftstofftyp im Tank
local VehicleWrongFuelTimer = {} -- Speichert Timer für Falschbetankung
local VehicleMileageBuffer = {} -- Speichert gefahrene Kilometer bis zur Synchronisation
local VehicleMileageLastSync = {} -- Speichert den Zeitpunkt des letzten Speicher-Requests

local function NormalizePlate(plate)
    if not plate then return nil end
    return string.gsub(plate, "%s+", "")
end

local function ShouldSkipMileage(vehicle)
    if not Config.Mileage or not Config.Mileage.ExcludedClasses then
        return false
    end

    if not DoesEntityExist(vehicle) then
        return false
    end

    local class = GetVehicleClass(vehicle)
    return Config.Mileage.ExcludedClasses[class] == true
end

local function TrySyncMileage(vehicle, rawPlate)
    if not rawPlate then return end

    local plate = NormalizePlate(rawPlate)
    if not plate then return end

    local buffer = VehicleMileageBuffer[plate]
    if not buffer or buffer <= 0 then return end

    local syncDistance = Config.FuelConsumption.MileageSyncDistance or 1.0
    if buffer < syncDistance then return end

    if ShouldSkipMileage(vehicle) then
        VehicleMileageBuffer[plate] = 0
        return
    end

    local mileageConfig = Config.Mileage or {}
    local interval = mileageConfig.SaveInterval or 0
    local now = GetGameTimer()
    local last = VehicleMileageLastSync[plate] or 0

    if interval > 0 and now - last < interval then
        return
    end

    TriggerServerEvent('darkroses_gasstation:addMileage', rawPlate, buffer)
    VehicleMileageBuffer[plate] = 0
    VehicleMileageLastSync[plate] = now
end

-- Funktion um den echten Spawn-Namen des Fahrzeugs zu erhalten
local function GetVehicleSpawnName(vehicle)
    if not DoesEntityExist(vehicle) then return nil end
    
    local model = GetEntityModel(vehicle)
    
    -- Methode 1: Über GetHashKey rückwärts (funktioniert bei den meisten Fahrzeugen)
    for name, data in pairs(VehicleConfig.Settings) do
        if GetHashKey(name) == model then
            return name
        end
    end
    
    -- Methode 2: Display Name (Fallback für Vanilla-Fahrzeuge)
    local displayName = string.lower(GetDisplayNameFromVehicleModel(model))
    if VehicleConfig.Settings[displayName] then
        return displayName
    end
    
    -- Methode 3: Debug - zeige was erkannt wurde
    if Config.DebugMode then
        print(string.format('[DEBUG] Fahrzeug nicht erkannt - Model: %s | Hash: %s | DisplayName: %s', 
            model, model, displayName))
    end
    
    return nil
end

-- Funktion um den Kraftstofftyp basierend auf Fahrzeugklasse zu bestimmen
local function GetDefaultFuelType(vehicle)
    if not DoesEntityExist(vehicle) then return 'petrol' end
    
    local class = GetVehicleClass(vehicle)
    
    -- Klassen: https://docs.fivem.net/natives/?_0x29439776AAA00A62
    if class == 16 then -- Flugzeuge
        return 'kerosene'
    elseif class == 15 then -- Helikopter
        return 'kerosene'
    elseif class == 20 then -- Commercial (Busse, LKWs)
        return 'diesel'
    elseif class == 19 then -- Utility (Baufahrzeuge)
        return 'diesel'
    elseif class == 17 then -- Service (Lieferwagen, etc)
        return 'diesel'
    elseif class == 18 then -- Emergency (Notfall-Fahrzeuge)
        return 'diesel'
    else
        return 'petrol' -- Standard: Benzin
    end
end

-- Funktion um Fahrzeug-spezifische Einstellungen zu erhalten
local function GetVehicleSettings(vehicle)
    if not DoesEntityExist(vehicle) then
        return {
            fuelCapacity = Config.MaxFuel,
            consumptionMultiplier = Config.DefaultConsumptionMultiplier,
            fuelType = 'petrol'
        }
    end
    
    local spawnName = GetVehicleSpawnName(vehicle)
    
    -- Prüfe ob es spezifische Einstellungen für dieses Fahrzeug gibt
    if spawnName and VehicleConfig.Settings[spawnName] then
        local settings = VehicleConfig.Settings[spawnName]
        
        -- Wenn kein fuelType definiert, nutze Standard basierend auf Klasse
        if not settings.fuelType then
            settings.fuelType = GetDefaultFuelType(vehicle)
        end
        
        if Config.DebugMode then
            print(string.format('[DEBUG] Fahrzeug erkannt: %s | Tank: %dL | Verbrauch: %.1fx | Kraftstoff: %s', 
                spawnName, 
                settings.fuelCapacity,
                settings.consumptionMultiplier,
                settings.fuelType))
        end
        return settings
    end
    
    -- Fallback auf Standard-Werte
    local defaultFuelType = GetDefaultFuelType(vehicle)
    
    if Config.DebugMode then
        print(string.format('[DEBUG] Nutze Standard-Werte: Tank: %dL | Verbrauch: %.1fx | Kraftstoff: %s', 
            Config.MaxFuel, Config.DefaultConsumptionMultiplier, defaultFuelType))
    end
    
    return {
        fuelCapacity = Config.MaxFuel,
        consumptionMultiplier = Config.DefaultConsumptionMultiplier,
        fuelType = defaultFuelType
    }
end

-- Initialisiere Fuel für ein Fahrzeug
local function InitializeFuel(vehicle)
    if not DoesEntityExist(vehicle) then return end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return end
    
    local settings = GetVehicleSettings(vehicle)
    
    -- Prüfe ob Fahrzeug bereits Fuel-Wert hat (via Entity State)
    local savedFuel = Entity(vehicle).state.fuel
    
    if savedFuel and savedFuel > 0 then
        VehicleFuel[plate] = savedFuel
    elseif not VehicleFuel[plate] then
        -- Neues Fahrzeug: Starte mit zufälligem Fuel zwischen 30-80% der maximalen Kapazität
        local minFuel = math.floor(settings.fuelCapacity * 0.3)
        local maxFuel = math.floor(settings.fuelCapacity * 0.8)
        VehicleFuel[plate] = math.random(minFuel, maxFuel)
        Entity(vehicle).state:set('fuel', VehicleFuel[plate], true)
    end
    
    return VehicleFuel[plate]
end

-- Interne Funktion: Gibt den Tankstand in Litern zurück
local function GetFuelInLiters(vehicle)
    if not DoesEntityExist(vehicle) then return 0 end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return 0 end
    
    if not VehicleFuel[plate] then
        InitializeFuel(vehicle)
    end
    
    return VehicleFuel[plate] or 0
end

-- Interne Funktion: Setzt den Tankstand in Litern
local function SetFuelInLiters(vehicle, liters)
    if not DoesEntityExist(vehicle) then return end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return end
    
    local settings = GetVehicleSettings(vehicle)
    
    -- Begrenze Fuel auf 0 bis maximale Kapazität des Fahrzeugs
    liters = math.max(0, math.min(settings.fuelCapacity, liters))
    
    VehicleFuel[plate] = liters
    Entity(vehicle).state:set('fuel', liters, true)
    
    -- Wenn Tank leer, schalte Motor aus
    if liters <= 0 then
        SetVehicleEngineOn(vehicle, false, true, true)
    end
end

-- EXPORT: Funktion um den Tankstand in PROZENT zu erhalten (0-100)
function GetFuel(vehicle)
    if not DoesEntityExist(vehicle) then return 0 end
    
    local liters = GetFuelInLiters(vehicle)
    local settings = GetVehicleSettings(vehicle)
    
    -- Rechne Liter in Prozent um (0-100%)
    local percentage = (liters / settings.fuelCapacity) * 100
    
    if Config.DebugMode then
        print(string.format('[DEBUG] GetFuel Export: %.1fL = %.1f%%', liters, percentage))
    end
    
    return percentage
end

-- EXPORT: Funktion um den Tank in PROZENT zu setzen (0-100)
function SetFuel(vehicle, percentage)
    if not DoesEntityExist(vehicle) then return end
    
    local settings = GetVehicleSettings(vehicle)
    
    -- Begrenze Prozent auf 0-100
    percentage = math.max(0, math.min(100, percentage))
    
    -- Rechne Prozent in Liter um
    local liters = (percentage / 100) * settings.fuelCapacity
    
    if Config.DebugMode then
        print(string.format('[DEBUG] SetFuel Export: %.1f%% = %.1fL', percentage, liters))
    end
    
    SetFuelInLiters(vehicle, liters)
end

-- Funktion um aktuellen Kraftstofftyp im Tank zu erhalten
local function GetCurrentFuelType(vehicle)
    if not DoesEntityExist(vehicle) then return nil end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return nil end
    
    -- Prüfe Entity State
    local savedType = Entity(vehicle).state.fuelType
    if savedType then
        VehicleCurrentFuelType[plate] = savedType
        return savedType
    end
    
    return VehicleCurrentFuelType[plate]
end

-- Funktion um Kraftstofftyp im Tank zu setzen
local function SetCurrentFuelType(vehicle, fuelType)
    if not DoesEntityExist(vehicle) then return end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return end
    
    VehicleCurrentFuelType[plate] = fuelType
    Entity(vehicle).state:set('fuelType', fuelType, true)
end

-- Export: Tank reinigen (falschen Kraftstoff entfernen)
function CleanFuelTank(vehicle)
    if not DoesEntityExist(vehicle) then return false end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return false end
    
    -- Lösche falschen Kraftstofftyp
    VehicleCurrentFuelType[plate] = nil
    Entity(vehicle).state:set('fuelType', nil, true)
    
    -- Stoppe Timer
    if VehicleWrongFuelTimer[plate] then
        VehicleWrongFuelTimer[plate] = nil
    end
    
    -- Repariere Fahrzeug
    local playerPed = PlayerPedId()
    if GetVehiclePedIsIn(playerPed, false) == vehicle then
        SetVehicleEngineOn(vehicle, false, true, true)
    end
    SetVehicleUndriveable(vehicle, false)
    SetVehicleEngineHealth(vehicle, 1000.0)
    
    if Config.DebugMode then
        print(string.format('[DEBUG] Tank gereinigt für: %s', plate))
    end
    
    lib.notify({
        title = 'Tank gereinigt',
        description = 'Der falsche Kraftstoff wurde entfernt!',
        type = 'success'
    })
    
    return true
end

-- Prüfe ob falscher Kraftstoff getankt wurde
local function CheckWrongFuel(vehicle, newFuelType)
    if not Config.EnableFuelTypes then return false end
    if not DoesEntityExist(vehicle) then return false end
    
    local settings = GetVehicleSettings(vehicle)
    local correctFuelType = settings.fuelType
    
    -- Prüfe ob Kraftstofftypen unterschiedlich sind
    if newFuelType ~= correctFuelType then
        return true, correctFuelType
    end
    
    return false, correctFuelType
end

-- Starte Falschbetankung Timer
local function StartWrongFuelTimer(vehicle, correctFuelType, wrongFuelType)
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return end
    
    -- Zufällige Zeit zwischen Min und Max
    local damageTime = math.random(Config.WrongFuel.MinDriveTime, Config.WrongFuel.MaxDriveTime)
    
    VehicleWrongFuelTimer[plate] = {
        timeLeft = damageTime,
        correctType = correctFuelType,
        wrongType = wrongFuelType,
        lastWarning = 0
    }
    
    if Config.DebugMode then
        print(string.format('[DEBUG] Falschbetankung! Fahrzeug geht in %d Sekunden kaputt', damageTime))
    end
    
    -- KEINE Benachrichtigung mehr beim Tanken!
    -- Warnung kommt erst wenn Motor kaputt geht
end

-- Exports für andere Ressourcen
exports('GetFuel', GetFuel)
exports('SetFuel', SetFuel)
exports('CleanFuelTank', CleanFuelTank)

-- Fuel Verbrauch System
Citizen.CreateThread(function()
    while true do
        Wait(1000) -- Jede Sekunde prüfen
        
        if Config.EnableFuelSystem then
            local playerPed = PlayerPedId()
            
            if IsPedInAnyVehicle(playerPed, false) then
                local vehicle = GetVehiclePedIsIn(playerPed, false)
                
                if GetPedInVehicleSeat(vehicle, -1) == playerPed then -- Fahrer
                    local engineRunning = GetIsVehicleEngineRunning(vehicle)
                    
                    if engineRunning then
                        local currentFuel = GetFuelInLiters(vehicle)
                        local settings = GetVehicleSettings(vehicle)
                        local rawPlate = GetVehicleNumberPlateText(vehicle)
                        local plate = NormalizePlate(rawPlate)
                        
                        -- Prüfe ob Fahrzeug gerade lädt (aus charging_client.lua)
                        if plate and ChargingVehicles[plate] then
                            -- Fahrzeug lädt gerade, kein Verbrauch!
                        elseif currentFuel > 0 then
                            local fuelConsumption = 0.0
                            local speed = GetEntitySpeed(vehicle) * 3.6 -- km/h
                            local minSpeed = Config.FuelConsumption.MinSpeedForMileage or 0.0
                            local distanceKm = speed / 3600.0

                            if speed < minSpeed then
                                distanceKm = 0.0
                            end

                            local skipMileage = ShouldSkipMileage(vehicle)
                            local basePer100 = settings.consumptionPer100Km
                            if not basePer100 then
                                local fallbackMultiplier = settings.consumptionMultiplier or Config.DefaultConsumptionMultiplier or 1.0
                                basePer100 = (Config.FuelConsumption.FuelPer100Km or 0.0) * fallbackMultiplier
                            end

                            if distanceKm > 0 then
                                fuelConsumption = fuelConsumption + ((distanceKm / 100.0) * basePer100)

                                if plate then
                                    if not skipMileage then
                                        VehicleMileageBuffer[plate] = (VehicleMileageBuffer[plate] or 0) + distanceKm
                                    else
                                        VehicleMileageBuffer[plate] = 0
                                    end
                                end
                            end

                            local idlePerHour = Config.FuelConsumption.IdleLitersPerHour or 0.0
                            if idlePerHour > 0 and speed < math.max(minSpeed, 1.0) then
                                fuelConsumption = fuelConsumption + (idlePerHour / 3600.0)
                            end

                            if fuelConsumption > 0 then
                                SetFuelInLiters(vehicle, currentFuel - fuelConsumption)
                            end

                            if plate and not skipMileage then
                                TrySyncMileage(vehicle, rawPlate)
                            end
                        else
                            -- Tank ist leer, Motor ausschalten
                            SetFuelInLiters(vehicle, 0)
                            SetVehicleEngineOn(vehicle, false, true, true)
                            
                            lib.notify({
                                title = 'Tank leer',
                                description = 'Dein Tank ist leer! Du musst tanken.',
                                type = 'error'
                            })
                        end
                    end
                end
            end
        end
    end
end)

-- Falschbetankung Timer System
Citizen.CreateThread(function()
    while true do
        Wait(1000) -- Jede Sekunde
        
        if Config.EnableFuelTypes then
            local playerPed = PlayerPedId()
            
            if IsPedInAnyVehicle(playerPed, false) then
                local vehicle = GetVehiclePedIsIn(playerPed, false)
                
                if GetPedInVehicleSeat(vehicle, -1) == playerPed then -- Fahrer
                    local plate = GetVehicleNumberPlateText(vehicle)
                    
                    if plate and VehicleWrongFuelTimer[plate] then
                        local timer = VehicleWrongFuelTimer[plate]
                        timer.timeLeft = timer.timeLeft - 1
                        
                        -- Warnungen anzeigen
                        if Config.WrongFuel.ShowWarnings then
                            timer.lastWarning = timer.lastWarning + 1
                            
                            if timer.lastWarning >= Config.WrongFuel.WarningInterval then
                                timer.lastWarning = 0
                                
                                lib.notify({
                                    title = 'MOTORSCHADEN!',
                                    description = string.format('Falscher Kraftstoff! Noch ca. %d Sekunden...', 
                                        math.max(0, timer.timeLeft)),
                                    type = 'error',
                                    duration = 2000
                                })
                            end
                        end
                        
                        -- Zeit abgelaufen - Fahrzeug kaputtmachen
                        if timer.timeLeft <= 0 then
                            SetVehicleEngineOn(vehicle, false, true, true)
                            SetVehicleUndriveable(vehicle, true)
                            
                            if Config.WrongFuel.DamageEngine then
                                SetVehicleEngineHealth(vehicle, 0.0)
                            end
                            
                            lib.notify({
                                title = 'TOTALAUSFALL!',
                                description = string.format('Der Motor ist durch den falschen Kraftstoff (%s statt %s) ausgefallen!', 
                                    Config.FuelTypes[timer.wrongType].name,
                                    Config.FuelTypes[timer.correctType].name),
                                type = 'error',
                                duration = 10000
                            })
                            
                            -- Timer entfernen
                            VehicleWrongFuelTimer[plate] = nil
                        end
                    end
                end
            end
        end
    end
end)

-- Event Handler: Aktualisiere Tankstand wenn er vom Server synchronisiert wird
RegisterNetEvent('darkroses_gasstation:updateFuel', function(vehicleNetId, fuelAmount)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    
    if not DoesEntityExist(vehicle) then return end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return end
    
    -- Aktualisiere lokalen Cache
    VehicleFuel[plate] = fuelAmount
    
    if Config.DebugMode then
        print(string.format('[DEBUG] Tankstand synchronisiert: %s = %.1fL', plate, fuelAmount))
    end
end)

-- Überwache Entity State Änderungen für Tankstand-Synchronisation
Citizen.CreateThread(function()
    while true do
        Wait(1000) -- Alle Sekunde prüfen
        
        if Config.EnableFuelSystem then
            local playerPed = PlayerPedId()
            
            -- Prüfe Fahrzeug in dem Spieler sitzt
            if IsPedInAnyVehicle(playerPed, false) then
                local vehicle = GetVehiclePedIsIn(playerPed, false)
                local plate = GetVehicleNumberPlateText(vehicle)
                
                if plate then
                    -- Prüfe ob Entity State sich geändert hat
                    local stateFuel = Entity(vehicle).state.fuel
                    
                    if stateFuel and stateFuel ~= VehicleFuel[plate] then
                        -- Tankstand wurde von außen geändert (z.B. von anderem Spieler)
                        VehicleFuel[plate] = stateFuel
                        
                        if Config.DebugMode then
                            print(string.format('[DEBUG] Tankstand von Entity State aktualisiert: %s = %.1fL', plate, stateFuel))
                        end
                    end
                end
            end
        end
    end
end)

-- Initialisiere Fuel für Fahrzeuge in der Nähe
Citizen.CreateThread(function()
    while true do
        Wait(5000) -- Alle 5 Sekunden
        
        if Config.EnableFuelSystem then
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local vehicles = GetGamePool('CVehicle')
            
            for _, vehicle in ipairs(vehicles) do
                local vehCoords = GetEntityCoords(vehicle)
                local distance = #(playerCoords - vehCoords)
                
                if distance < 100 then -- Nur Fahrzeuge in 100m Radius
                    InitializeFuel(vehicle)
                end
            end
        end
    end
end)

-- Blips auf der Map erstellen
Citizen.CreateThread(function()
    for _, station in pairs(Config.GasStations) do
        if station.blip then
            local blip = AddBlipForCoord(station.coords.x, station.coords.y, station.coords.z)
            SetBlipSprite(blip, 361)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.8)
            SetBlipColour(blip, 6)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Tankstelle")
            EndTextCommandSetBlipName(blip)
        end
    end
end)

-- Funktion um zu prüfen ob ein Tankstellen-Prop in der Nähe ist
function IsNearGasStationProp(coords)
    for _, propModel in pairs(Config.GasStationProps) do
        local prop = GetClosestObjectOfType(coords.x, coords.y, coords.z, Config.PropCheckRadius, propModel, false, false, false)
        if prop ~= 0 then
            return true
        end
    end
    return false
end

-- Hilfsfunktion: Prüft ob Fahrzeug elektrisch ist
local function IsElectricVehicle(vehicle)
    if not DoesEntityExist(vehicle) then return false end
    
    local model = GetEntityModel(vehicle)
    
    -- Prüfe gegen Elektrofahrzeug-Liste
    for _, electricVehicle in ipairs(ChargingConfig.ElectricVehicles) do
        if GetHashKey(electricVehicle) == model then
            return true
        end
    end
    
    return false
end

-- OX_Target für Fahrzeuge hinzufügen
exports.ox_target:addGlobalVehicle({
    {
        name = 'darkroses_refuel',
        icon = 'fas fa-gas-pump',
        label = 'Fahrzeug betanken',
        onSelect = function(data)
            local entity = data.entity
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            
            -- Prüfen ob Spieler am Tankdeckel steht
            if not IsNearGasStationProp(playerCoords) then
                lib.notify({
                    title = 'Tankstelle',
                    description = 'Du bist nicht an einer Tankstelle!',
                    type = 'error'
                })
                return
            end
            
            -- Prüfen ob Spieler in einem Fahrzeug sitzt
            if IsPedInAnyVehicle(playerPed, false) then
                lib.notify({
                    title = 'Tankstelle',
                    description = 'Du kannst nicht tanken während du im Fahrzeug sitzt!',
                    type = 'error'
                })
                return
            end
            
            -- Prüfen ob bereits getankt wird
            if isRefueling then
                lib.notify({
                    title = 'Tankstelle',
                    description = 'Du tankst bereits!',
                    type = 'error'
                })
                return
            end
            
            OpenRefuelMenu(entity)
        end,
        canInteract = function(entity, distance, coords, name, bone)
            -- Nur für nicht-elektrische Fahrzeuge anzeigen
            -- E-Fahrzeuge haben ihre eigene Lade-Option über die Ladesäulen
            return not isRefueling and GetIsVehicleEngineRunning(entity) == false and not IsElectricVehicle(entity)
        end
    }
})

-- Tankmenü öffnen
function OpenRefuelMenu(vehicle)
    local currentFuel = GetFuelInLiters(vehicle)
    local settings = GetVehicleSettings(vehicle)
    local maxFuel = settings.fuelCapacity
    local fuelNeeded = maxFuel - currentFuel
    
    if fuelNeeded <= 0 then
        lib.notify({
            title = 'Tankstelle',
            description = 'Dein Tank ist bereits voll!',
            type = 'info'
        })
        return
    end
    
    -- Berechne Prozentsatz für Anzeige
    local fuelPercentage = (currentFuel / maxFuel) * 100
    
    -- Wenn Kraftstoffarten aktiviert sind, zeige Auswahl
    if Config.EnableFuelTypes then
        lib.registerContext({
            id = 'refuel_menu',
            title = 'Tankstelle',
            options = {
                {
                    title = 'Tank Status',
                    description = string.format('Aktueller Tankstand: %.1f%% (%.1f/%.1fL)', 
                        fuelPercentage, currentFuel, maxFuel),
                    icon = 'gas-pump',
                    readOnly = true
                },
                {
                    title = 'Kraftstoffart wählen',
                    description = 'Wähle den gewünschten Kraftstoff',
                    icon = 'list',
                    onSelect = function()
                        OpenFuelTypeMenu(vehicle)
                    end
                }
            }
        })
    else
        -- Altes Menü ohne Kraftstoffarten
        local cashPrice = math.floor(fuelNeeded * Config.PricePerLiter)
        local cardPrice = math.floor(fuelNeeded * Config.PricePerLiter * Config.CardSurcharge)
        
        lib.registerContext({
            id = 'refuel_menu',
            title = 'Tankstelle',
            options = {
                {
                    title = 'Tank Status',
                    description = string.format('Aktueller Tankstand: %.1f%% (%.1f/%.1fL)', fuelPercentage, currentFuel, maxFuel),
                    icon = 'gas-pump',
                    readOnly = true
                },
                {
                    title = 'Bar bezahlen',
                    description = string.format('Volltanken für $%d (%.1fL)', cashPrice, fuelNeeded),
                    icon = 'money-bill',
                    onSelect = function()
                        StartRefueling(vehicle, 'cash', cashPrice, fuelNeeded, nil)
                    end
                },
                {
                    title = 'Mit Karte bezahlen',
                    description = string.format('Volltanken für $%d (%.1fL) (+10%%)', cardPrice, fuelNeeded),
                    icon = 'credit-card',
                    onSelect = function()
                        StartRefueling(vehicle, 'bank', cardPrice, fuelNeeded, nil)
                    end
                },
                {
                    title = 'Benutzerdefinierte Menge',
                    description = 'Wähle eine individuelle Menge',
                    icon = 'sliders',
                    onSelect = function()
                        OpenCustomAmountMenu(vehicle)
                    end
                }
            }
        })
    end
    
    lib.showContext('refuel_menu')
end

-- Kraftstoffarten Menü
function OpenFuelTypeMenu(vehicle)
    local options = {}
    
    for fuelType, data in pairs(Config.FuelTypes) do
        table.insert(options, {
            title = data.name,
            description = 'Tanken mit ' .. data.name,
            icon = data.icon,
            onSelect = function()
                OpenPaymentMenu(vehicle, fuelType)
            end
        })
    end
    
    lib.registerContext({
        id = 'fuel_type_menu',
        title = 'Kraftstoffart wählen',
        menu = 'refuel_menu',
        options = options
    })
    
    lib.showContext('fuel_type_menu')
end

-- Zahlungsmenü für gewählten Kraftstoff
function OpenPaymentMenu(vehicle, fuelType)
    local currentFuel = GetFuelInLiters(vehicle)
    local settings = GetVehicleSettings(vehicle)
    local maxFuel = settings.fuelCapacity
    local fuelNeeded = maxFuel - currentFuel
    
    local cashPrice = math.floor(fuelNeeded * Config.PricePerLiter)
    local cardPrice = math.floor(fuelNeeded * Config.PricePerLiter * Config.CardSurcharge)
    
    lib.registerContext({
        id = 'payment_menu',
        title = Config.FuelTypes[fuelType].name .. ' tanken',
        menu = 'fuel_type_menu',
        options = {
            {
                title = 'Bar bezahlen',
                description = string.format('Volltanken für $%d (%.1fL)', cashPrice, fuelNeeded),
                icon = 'money-bill',
                onSelect = function()
                    StartRefueling(vehicle, 'cash', cashPrice, fuelNeeded, fuelType)
                end
            },
            {
                title = 'Mit Karte bezahlen',
                description = string.format('Volltanken für $%d (%.1fL) (+10%%)', cardPrice, fuelNeeded),
                icon = 'credit-card',
                onSelect = function()
                    StartRefueling(vehicle, 'bank', cardPrice, fuelNeeded, fuelType)
                end
            },
            {
                title = 'Benutzerdefinierte Menge',
                description = 'Wähle eine individuelle Menge',
                icon = 'sliders',
                onSelect = function()
                    OpenCustomAmountMenu(vehicle, fuelType)
                end
            }
        }
    })
    
    lib.showContext('payment_menu')
end

-- Benutzerdefiniertes Tankmenü
function OpenCustomAmountMenu(vehicle, fuelType)
    local currentFuel = GetFuelInLiters(vehicle)
    local settings = GetVehicleSettings(vehicle)
    local maxFuel = settings.fuelCapacity
    local maxFuelNeeded = maxFuel - currentFuel
    
    local input = lib.inputDialog('Tankstelle - Benutzerdefiniert', {
        {
            type = 'number',
            label = 'Liter tanken',
            description = string.format('Maximale Liter: %.1f', maxFuelNeeded),
            icon = 'gas-pump',
            required = true,
            min = 1,
            max = math.floor(maxFuelNeeded)
        },
        {
            type = 'select',
            label = 'Zahlungsmethode',
            icon = 'wallet',
            required = true,
            options = {
                {value = 'cash', label = 'Bar'},
                {value = 'bank', label = 'Karte (+10%)'}
            }
        }
    })
    
    if not input then return end
    
    local liters = tonumber(input[1])
    local paymentMethod = input[2]
    
    if not liters or liters <= 0 then
        lib.notify({
            title = 'Tankstelle',
            description = 'Ungültige Menge!',
            type = 'error'
        })
        return
    end
    
    if liters > maxFuelNeeded then
        liters = maxFuelNeeded
    end
    
    local price = math.floor(liters * Config.PricePerLiter)
    if paymentMethod == 'bank' then
        price = math.floor(price * Config.CardSurcharge)
    end
    
    -- Wenn kein fuelType übergeben wurde, verwende Standard vom Fahrzeug
    if not fuelType and Config.EnableFuelTypes then
        fuelType = GetVehicleSettings(vehicle).fuelType
    end
    
    StartRefueling(vehicle, paymentMethod, price, liters, fuelType)
end

-- Tankvorgang starten
function StartRefueling(vehicle, paymentMethod, price, liters, fuelType)
    if isRefueling then return end
    
    -- Server anfragen ob Zahlung möglich ist
    ESX.TriggerServerCallback('darkroses_gasstation:checkPayment', function(canPay)
        if canPay then
            isRefueling = true
            currentVehicle = vehicle
            
            local settings = GetVehicleSettings(vehicle)
            local currentFuel = GetFuelInLiters(vehicle)
            local targetFuel = math.min(currentFuel + liters, settings.fuelCapacity)
            local refuelTime = (liters / Config.RefuelSpeed) * 1000
            
            -- Animation starten
            local playerPed = PlayerPedId()
            RequestAnimDict("timetable@gardener@filling_can")
            while not HasAnimDictLoaded("timetable@gardener@filling_can") do
                Wait(10)
            end
            TaskPlayAnim(playerPed, "timetable@gardener@filling_can", "gar_ig_5_filling_can", 8.0, 8.0, -1, 1, 0, false, false, false)
            
            -- Progressbar
            local progressResult = lib.progressBar({
                duration = refuelTime,
                label = 'Fahrzeug wird betankt...',
                useWhileDead = false,
                canCancel = true,
                disable = {
                    car = true,
                    move = true,
                    combat = true
                }
            })
            
            ClearPedTasks(playerPed)
            
            -- Prüfe ob Ziel-Tankstand nahe der maximalen Kapazität ist
            -- Wenn ja, dann war der Tankvorgang erfolgreich, auch wenn Progressbar false zurückgibt
            local targetPercentage = (targetFuel / settings.fuelCapacity) * 100
            local wasAlmostFull = targetPercentage >= 95.0 -- 95% oder mehr = fast voll
            
            if progressResult or wasAlmostFull then
                -- Erfolgreich getankt
                SetFuelInLiters(vehicle, targetFuel)
                
                -- Synchronisiere Tankstand mit allen Spielern im Fahrzeug über Server
                local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
                TriggerServerEvent('darkroses_gasstation:syncFuel', vehicleNetId, targetFuel)
                
                -- Prüfe Kraftstofftyp und handle Falschbetankung
                if fuelType and Config.EnableFuelTypes then
                    SetCurrentFuelType(vehicle, fuelType)
                    
                    local isWrong, correctType = CheckWrongFuel(vehicle, fuelType)
                    if isWrong then
                        StartWrongFuelTimer(vehicle, correctType, fuelType)
                    end
                end
                
                -- Server-seitige Zahlung durchführen
                TriggerServerEvent('darkroses_gasstation:payFuel', paymentMethod, price)
                
                lib.notify({
                    title = 'Tankstelle',
                    description = string.format('Du hast für $%d getankt!', price),
                    type = 'success'
                })
            else
                -- Abgebrochen (nur wenn Tank NICHT fast voll ist)
                lib.notify({
                    title = 'Tankstelle',
                    description = 'Tankvorgang abgebrochen!',
                    type = 'error'
                })
            end
            
            isRefueling = false
            currentVehicle = nil
        else
            lib.notify({
                title = 'Tankstelle',
                description = 'Du hast nicht genug Geld!',
                type = 'error'
            })
        end
    end, paymentMethod, price)
end

-- Verhindere dass man mit laufendem Motor tankt
Citizen.CreateThread(function()
    while true do
        Wait(1000)
        if isRefueling and currentVehicle then
            if GetIsVehicleEngineRunning(currentVehicle) then
                -- Motor wurde während des Tankens gestartet
                lib.notify({
                    title = 'Tankstelle',
                    description = 'Motor darf während des Tankens nicht laufen!',
                    type = 'error'
                })
                isRefueling = false
                currentVehicle = nil
                ClearPedTasks(PlayerPedId())
            end
        end
    end
end)

-- Debug Command: Zeige Fahrzeug-Informationen
RegisterCommand('vehinfo', function()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle == 0 then
        lib.notify({
            title = 'Fahrzeug Info',
            description = 'Du sitzt in keinem Fahrzeug!',
            type = 'error'
        })
        return
    end
    
    local model = GetEntityModel(vehicle)
    local displayName = GetDisplayNameFromVehicleModel(model)
    local spawnName = GetVehicleSpawnName(vehicle)
    local settings = GetVehicleSettings(vehicle)
    local currentLiters = GetFuelInLiters(vehicle)
    local currentPercent = GetFuel(vehicle)
    
    -- Info in F8 Konsole
    print('========================================')
    print('FAHRZEUG INFORMATIONEN')
    print('========================================')
    print(string.format('Model Hash: %s', model))
    print(string.format('Display Name: %s', displayName))
    print(string.format('Erkannter Spawn Name: %s', spawnName or 'NICHT ERKANNT'))
    print(string.format('Tank Kapazität: %dL', settings.fuelCapacity))
    print(string.format('Verbrauch Multiplier: %.2fx', settings.consumptionMultiplier))
    print(string.format('Aktueller Tankstand: %.1fL (%.1f%%)', currentLiters, currentPercent))
    print('========================================')
    
    -- Info als Notification
    local message = spawnName and 
        string.format('Fahrzeug: %s\nTank: %dL | Verbrauch: %.1fx\nAktuell: %.1fL (%.1f%%)', 
            spawnName, settings.fuelCapacity, settings.consumptionMultiplier, currentLiters, currentPercent) or
        string.format('Fahrzeug nicht erkannt!\nHash: %s\nDisplay: %s\nNutzt Standard-Werte', model, displayName)
    
    lib.notify({
        title = 'Fahrzeug Info',
        description = message,
        type = spawnName and 'success' or 'warning',
        duration = 7000
    })
end, false)

-- Admin Command: Zeige alle Fahrzeuge in der Nähe
RegisterCommand('vehlist', function()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local vehicles = GetGamePool('CVehicle')
    
    print('========================================')
    print('FAHRZEUGE IN DER NÄHE (50m Radius)')
    print('========================================')
    
    local count = 0
    for _, vehicle in ipairs(vehicles) do
        local vehCoords = GetEntityCoords(vehicle)
        local distance = #(playerCoords - vehCoords)
        
        if distance < 50 then
            local spawnName = GetVehicleSpawnName(vehicle)
            local settings = GetVehicleSettings(vehicle)
            count = count + 1
            
            print(string.format('[%d] %s - Tank: %dL, Verbrauch: %.1fx, Distanz: %.1fm', 
                count,
                spawnName or 'Unbekannt',
                settings.fuelCapacity,
                settings.consumptionMultiplier,
                distance
            ))
        end
    end
    
    print('========================================')
    print(string.format('Gesamt: %d Fahrzeuge', count))
    print('========================================')
    
    lib.notify({
        title = 'Fahrzeug Liste',
        description = string.format('%d Fahrzeuge in der Nähe (siehe F8)', count),
        type = 'info'
    })
end, false)

