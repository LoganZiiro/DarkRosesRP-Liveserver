# Beispiele und Integration

Dieses Dokument zeigt verschiedene Anwendungsbeispiele für das DarkRoses Tankstellen System.

## 📍 Weitere Tankstellen hinzufügen

Du kannst einfach weitere Tankstellen in der `config.lua` hinzufügen:

```lua
Config.GasStations = {
    -- Bestehende Tankstellen...
    
    -- Deine neue Tankstelle
    {coords = vector3(123.456, -789.012, 34.567), blip = true},
    
    -- Tankstelle ohne Blip (versteckte Tankstelle)
    {coords = vector3(987.654, 321.098, 45.678), blip = false}
}
```

### Koordinaten finden

1. Gehe im Spiel zur gewünschten Position
2. Gib `/getcoords` ein (falls verfügbar) oder nutze ein Developer Tool
3. Füge die Koordinaten im Format `vector3(x, y, z)` zur Config hinzu

## 🔌 Integration mit einem HUD-System

### Beispiel: Tankstand im HUD anzeigen

**Client-seitig in deinem HUD-Script:**

```lua
-- Tankstand alle 2 Sekunden aktualisieren
Citizen.CreateThread(function()
    while true do
        Wait(2000)
        
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            
            -- Tankstand als Prozent abrufen (0-100)
            local fuelPercent = exports['DarkRoses_Gasstation']:GetFuel(vehicle)
            
            -- An dein HUD senden
            SendNUIMessage({
                action = "updateFuel",
                fuel = fuelPercent  -- Bereits in Prozent (0-100)
            })
        end
    end
end)
```

**Wichtig:** Der Export gibt immer Prozent zurück (0-100%), egal wie groß der Tank ist!
- Ein voller 45L Tank = 100%
- Ein voller 150L Tank = 100%
- Perfekt für HUD-Anzeigen, die mit Prozenten arbeiten!

## 🚗 Fahrzeug-spezifische Werte abrufen

### Beispiel: Tank-Kapazität eines Fahrzeugs herausfinden

```lua
-- Client-seitig
local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)

if vehicle ~= 0 then
    local model = GetEntityModel(vehicle)
    local modelName = string.lower(GetDisplayNameFromVehicleModel(model))
    
    -- Prüfe ob es spezifische Settings gibt
    if VehicleConfig.Settings[modelName] then
        local capacity = VehicleConfig.Settings[modelName].fuelCapacity
        local consumption = VehicleConfig.Settings[modelName].consumptionMultiplier
        
        print(string.format('Fahrzeug: %s | Tank: %dL | Verbrauch: %.1fx', 
            modelName, capacity, consumption))
    else
        print(string.format('Fahrzeug: %s verwendet Standard-Werte', modelName))
    end
end
```

## 🔧 Integration mit Mechaniker/Reparatur-System

### Beispiel: Nach Reparatur Tank wieder auffüllen

```lua
-- In deinem Mechaniker-Script
RegisterNetEvent('mechaniker:repairVehicle')
AddEventHandler('mechaniker:repairVehicle', function()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle ~= 0 then
        -- Fahrzeug reparieren
        SetVehicleFixed(vehicle)
        SetVehicleDeformationFixed(vehicle)
        
        -- Optional: Tank auf 50% setzen nach Reparatur
        exports['DarkRoses_Gasstation']:SetFuel(vehicle, 50)
        
        -- Notification
        exports.ox_lib:notify({
            title = 'Mechaniker',
            description = 'Fahrzeug repariert! Tank wurde auf 50% gefüllt.',
            type = 'success'
        })
    end
end)
```

## 🚗 Integration mit Fahrzeug-Shop

### Beispiel: Neue Fahrzeuge mit vollem Tank spawnen

```lua
-- In deinem Fahrzeug-Shop Script
function SpawnVehicle(model, coords)
    -- Fahrzeug spawnen
    local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, coords.w, true, false)
    
    -- Tank vollmachen
    exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100)
    
    return vehicle
end
```

## 💰 Integration mit Tankstellen-Job

### Beispiel: Job für Tankstellen-Mitarbeiter

```lua
-- Tankstellen-Mitarbeiter können kostenlos tanken
RegisterNetEvent('gasstation:employeeRefuel')
AddEventHandler('gasstation:employeeRefuel', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    -- Prüfe ob Spieler Job hat (ESX Beispiel)
    ESX.TriggerServerCallback('gasstation:isEmployee', function(isEmployee)
        if isEmployee then
            -- Finde nahes Fahrzeug
            local vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)
            
            if vehicle ~= 0 then
                -- Kostenlos volltanken
                exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100)
                
                exports.ox_lib:notify({
                    title = 'Tankstelle',
                    description = 'Fahrzeug kostenlos vollgetankt (Mitarbeiter)',
                    type = 'success'
                })
            end
        end
    end)
end)
```

## 🎮 Admin Befehle

### Beispiel: Admin-Command um Fahrzeug vollzutanken

```lua
-- In deinem Admin-Script
RegisterCommand('fullfuel', function(source, args)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        local ped = GetPlayerPed(source)
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle ~= 0 then
            TriggerClientEvent('gasstation:adminFuel', source, vehicle)
        end
    end
end, false)

-- Client Event
RegisterNetEvent('gasstation:adminFuel')
AddEventHandler('gasstation:adminFuel', function(vehicle)
    exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100)
    
    exports.ox_lib:notify({
        title = 'Admin',
        description = 'Fahrzeug wurde vollgetankt',
        type = 'inform'
    })
end)
```

## 🏁 Racing/Events Integration

### Beispiel: Vor Rennen alle Fahrzeuge volltanken

```lua
-- In deinem Racing-Script
RegisterNetEvent('racing:startRace')
AddEventHandler('racing:startRace', function(raceData)
    -- Alle Teilnehmer-Fahrzeuge volltanken
    for _, participant in pairs(raceData.participants) do
        local ped = GetPlayerPed(participant.source)
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle ~= 0 then
            TriggerClientEvent('racing:fuelVehicle', participant.source, vehicle)
        end
    end
end)

-- Client Event
RegisterNetEvent('racing:fuelVehicle')
AddEventHandler('racing:fuelVehicle', function(vehicle)
    exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100)
end)
```

## ⚙️ Erweiterte Konfiguration

### Hinweis zur Dateistruktur

Das System verwendet jetzt zwei separate Config-Dateien:
- **config.lua**: Allgemeine Einstellungen (Preise, Tankstellen, Props, etc.)
- **vehicle_config.lua**: Nur Fahrzeug-spezifische Einstellungen (Tank, Verbrauch)

Dies sorgt für bessere Übersichtlichkeit!

### Beispiel: Unterschiedliche Preise für verschiedene Tankstellen

```lua
-- In config.lua - erweiterte Struktur
Config.GasStations = {
    {
        coords = vector3(49.4187, 2778.793, 58.043), 
        blip = true,
        name = "Ron Tankstelle Nord",
        priceMultiplier = 1.0  -- Normaler Preis
    },
    {
        coords = vector3(1701.314, 6416.028, 32.763), 
        blip = true,
        name = "Paleto Bay Tankstelle",
        priceMultiplier = 1.2  -- 20% teurer (abgelegen)
    },
    {
        coords = vector3(620.843, 269.100, 103.089), 
        blip = true,
        name = "Vinewood Tankstelle",
        priceMultiplier = 1.3  -- 30% teurer (Luxusgegend)
    }
}
```

### Beispiel: Client-Anpassung für variable Preise

```lua
-- In client.lua - OpenRefuelMenu Funktion anpassen
function OpenRefuelMenu(vehicle)
    local currentFuel = GetFuel(vehicle)
    local maxFuel = Config.MaxFuel
    local fuelNeeded = maxFuel - currentFuel
    
    -- Finde nächste Tankstelle für Preis
    local playerCoords = GetEntityCoords(PlayerPedId())
    local closestStation = GetClosestGasStation(playerCoords)
    local priceMultiplier = closestStation.priceMultiplier or 1.0
    
    local cashPrice = math.floor(fuelNeeded * Config.PricePerLiter * priceMultiplier)
    local cardPrice = math.floor(cashPrice * Config.CardSurcharge)
    
    -- Rest des Codes...
end

function GetClosestGasStation(coords)
    local closest = nil
    local closestDist = 999999
    
    for _, station in pairs(Config.GasStations) do
        local dist = #(coords - station.coords)
        if dist < closestDist then
            closestDist = dist
            closest = station
        end
    end
    
    return closest
end
```

## 📊 Statistiken und Logging

### Beispiel: Tankstellen-Statistiken tracken

**Server-seitig:**

```lua
-- In server.lua hinzufügen
local fuelStats = {}

RegisterNetEvent('darkroses_gasstation:payFuel', function(paymentMethod, price)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    -- Bestehender Zahlungs-Code...
    
    -- Statistiken speichern
    if not fuelStats[xPlayer.identifier] then
        fuelStats[xPlayer.identifier] = {
            totalSpent = 0,
            totalLiters = 0,
            timesRefueled = 0
        }
    end
    
    fuelStats[xPlayer.identifier].totalSpent = fuelStats[xPlayer.identifier].totalSpent + price
    fuelStats[xPlayer.identifier].timesRefueled = fuelStats[xPlayer.identifier].timesRefueled + 1
end)

-- Command um Statistiken anzuzeigen
ESX.RegisterCommand('fuelstats', 'user', function(xPlayer, args, showError)
    local stats = fuelStats[xPlayer.identifier]
    
    if stats then
        TriggerClientEvent('ox_lib:notify', xPlayer.source, {
            title = 'Tankstellen Statistiken',
            description = string.format('Ausgegeben: $%d | Getankt: %d mal', 
                stats.totalSpent, stats.timesRefueled),
            type = 'info'
        })
    end
end, false)
```

---

## 💡 Weitere Ideen

- **Treueprogramm**: Nach X Tankvorgängen Rabatt geben
- **Tankwagen-Job**: Spieler können Tankstellen beliefern
- **Tankstellen-Besitz**: Spieler können Tankstellen kaufen
- **Diesel vs. Benzin**: Unterschiedliche Kraftstofftypen
- **Kanister-System**: Benzinkanister zum mitnehmen
- **Illegale Tankstellen**: Günstigere Preise, aber illegal

Bei Fragen oder für weitere Beispiele, schau in die Haupt-README oder kontaktiere den Support!

