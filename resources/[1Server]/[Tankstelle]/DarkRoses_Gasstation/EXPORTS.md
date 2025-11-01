# 📚 DarkRoses Gasstation - Export Dokumentation

Diese Datei listet alle verfügbaren Exports auf, die von anderen Ressourcen verwendet werden können.

---

## 🔧 Client-seitige Exports

### 1. `GetFuel(vehicle)`

**Beschreibung:** Gibt den aktuellen Tankstand eines Fahrzeugs in Prozent zurück.

**Parameter:**
- `vehicle` (Entity) - Das Fahrzeug-Entity, dessen Tankstand abgefragt werden soll

**Rückgabewert:**
- `number` - Tankstand in Prozent (0-100)

**Beispiel:**
```lua
-- Hole Fahrzeug vor dem Spieler
local playerPed = PlayerPedId()
local vehicle = GetVehiclePedIsIn(playerPed, false)

-- Hole aktuellen Tankstand
local fuelLevel = exports['DarkRoses_Gasstation']:GetFuel(vehicle)
print(string.format('Tankstand: %.1f%%', fuelLevel))
```

**Hinweis:**
- Die Funktion konvertiert automatisch die interne Liter-Speicherung in Prozent
- Bei Elektrofahrzeugen gibt diese Funktion den Batteriestand zurück
- Gibt `0` zurück, wenn das Fahrzeug nicht existiert

---

### 2. `SetFuel(vehicle, percentage)`

**Beschreibung:** Setzt den Tankstand eines Fahrzeugs auf einen bestimmten Prozentwert.

**Parameter:**
- `vehicle` (Entity) - Das Fahrzeug-Entity, dessen Tankstand gesetzt werden soll
- `percentage` (number) - Tankstand in Prozent (0-100)

**Rückgabewert:**
- Keine Rückgabe

**Beispiel:**
```lua
-- Hole Fahrzeug vor dem Spieler
local playerPed = PlayerPedId()
local vehicle = GetVehiclePedIsIn(playerPed, false)

-- Setze Tank auf 50%
exports['DarkRoses_Gasstation']:SetFuel(vehicle, 50.0)

-- Volltanken
exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100.0)

-- Tank leeren
exports['DarkRoses_Gasstation']:SetFuel(vehicle, 0.0)
```

**Hinweis:**
- Der Prozentwert wird automatisch auf 0-100 begrenzt
- Die Funktion konvertiert automatisch Prozent in die fahrzeugspezifische Liter-Kapazität
- Bei Elektrofahrzeugen setzt diese Funktion den Batteriestand
- Wenn der Tank auf 0 gesetzt wird, wird der Motor automatisch ausgeschaltet

---

### 3. `CleanFuelTank(vehicle)`

**Beschreibung:** Reinigt den Tank eines Fahrzeugs von falschem Kraftstoff und repariert Motorschäden durch Falschbetankung.

**Parameter:**
- `vehicle` (Entity) - Das Fahrzeug-Entity, dessen Tank gereinigt werden soll

**Rückgabewert:**
- `boolean` - `true` wenn erfolgreich, `false` wenn fehlgeschlagen

**Beispiel:**
```lua
-- Hole Fahrzeug vor dem Spieler
local playerPed = PlayerPedId()
local vehicle = GetVehiclePedIsIn(playerPed, false)

-- Reinige Tank
local success = exports['DarkRoses_Gasstation']:CleanFuelTank(vehicle)

if success then
    print('Tank wurde erfolgreich gereinigt!')
else
    print('Tank konnte nicht gereinigt werden!')
end
```

**Hinweis:**
- Entfernt den falschen Kraftstofftyp aus dem Tank
- Stoppt den Motorschaden-Timer
- Repariert die Motorgesundheit auf 1000.0
- Setzt das Fahrzeug wieder als fahrbar
- Zeigt eine Benachrichtigung an den Spieler
- Funktioniert nur wenn das System für Kraftstoffarten aktiviert ist (`Config.EnableFuelTypes = true`)

---

## 📡 Server-seitige Callbacks

### 1. `darkroses_gasstation:checkPayment`

**Beschreibung:** Prüft, ob ein Spieler genug Geld für eine Zahlung hat.

**Parameter:**
- `source` (number) - Wird automatisch übergeben
- `paymentMethod` (string) - 'cash' oder 'bank'
- `price` (number) - Preis in Dollar

**Rückgabe (via Callback):**
- `boolean` - `true` wenn der Spieler genug Geld hat, sonst `false`

**Beispiel (Client-seitig):**
```lua
ESX.TriggerServerCallback('darkroses_gasstation:checkPayment', function(canPay)
    if canPay then
        print('Spieler kann bezahlen!')
        -- Führe Aktion aus
    else
        print('Spieler hat nicht genug Geld!')
    end
end, 'cash', 100) -- Prüfe ob Spieler $100 bar hat
```

---

## 🎯 Server-seitige Events

### 1. `darkroses_gasstation:payFuel`

**Beschreibung:** Führt eine Zahlung für Kraftstoff oder Strom durch.

**Parameter:**
- `paymentMethod` (string) - 'cash' oder 'bank'
- `price` (number) - Preis in Dollar

**Beispiel (Client-seitig):**
```lua
-- Bezahle $50 bar
TriggerServerEvent('darkroses_gasstation:payFuel', 'cash', 50)

-- Bezahle $100 per Karte
TriggerServerEvent('darkroses_gasstation:payFuel', 'bank', 100)
```

**Hinweis:**
- Entfernt automatisch Geld vom Spieler
- Zeigt eine Benachrichtigung an
- Loggt die Transaktion in der Konsole
- Prüft NICHT ob der Spieler genug Geld hat - verwende `checkPayment` Callback vorher!

---

### 2. `darkroses_charging:logCharging` (Optional)

**Beschreibung:** Loggt Ladevorgänge für Statistiken (nur wenn `ChargingConfig.DebugMode = true`).

**Parameter:**
- `data` (table) - Tabelle mit folgenden Feldern:
  - `vehicle` (string) - Fahrzeugname
  - `chargedAmount` (number) - Geladene Menge in Prozent
  - `cost` (number) - Kosten in Dollar

**Beispiel (Client-seitig):**
```lua
TriggerServerEvent('darkroses_charging:logCharging', {
    vehicle = 'npolcoq',
    chargedAmount = 45.5,
    cost = 227
})
```

---

## 💡 Anwendungsbeispiele

### Beispiel 1: Tankstellen-Job Script
```lua
-- Gib Spieler gratis 25% Tankfüllung
RegisterCommand('tankbonus', function()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle ~= 0 then
        local currentFuel = exports['DarkRoses_Gasstation']:GetFuel(vehicle)
        local newFuel = math.min(100, currentFuel + 25)
        
        exports['DarkRoses_Gasstation']:SetFuel(vehicle, newFuel)
        
        lib.notify({
            title = 'Tankbonus',
            description = 'Du hast 25% gratis Kraftstoff erhalten!',
            type = 'success'
        })
    end
end)
```

### Beispiel 2: Mechaniker Script
```lua
-- Tankreinigung als Mechaniker-Service
RegisterNetEvent('mechanik:reinigeTank', function()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle ~= 0 then
        local success = exports['DarkRoses_Gasstation']:CleanFuelTank(vehicle)
        
        if success then
            -- Berechne Kosten server-seitig
            TriggerServerEvent('mechanik:bezahleTankreinigung', 500)
        end
    end
end)
```

### Beispiel 3: Admin Tool
```lua
-- Volltanken als Admin Command
RegisterCommand('adminrefuel', function()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle ~= 0 then
        exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100.0)
        
        lib.notify({
            title = 'Admin',
            description = 'Fahrzeug vollgetankt!',
            type = 'info'
        })
    end
end)
```

### Beispiel 4: Fahrzeugstatus anzeigen
```lua
-- Zeige Tank-Info als Command
RegisterCommand('tankinfo', function()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle ~= 0 then
        local fuel = exports['DarkRoses_Gasstation']:GetFuel(vehicle)
        
        lib.notify({
            title = 'Tank-Information',
            description = string.format('Aktueller Tankstand: %.1f%%', fuel),
            type = 'info',
            duration = 5000
        })
    else
        lib.notify({
            title = 'Fehler',
            description = 'Du sitzt in keinem Fahrzeug!',
            type = 'error'
        })
    end
end)
```

---

## 🛠️ Hinweise für Entwickler

### Wichtige Informationen:
1. **Fahrzeug-Entity:** Alle Exports benötigen ein gültiges Fahrzeug-Entity
2. **Prozent vs. Liter:** Die Exports arbeiten immer mit Prozent (0-100), intern wird automatisch in die fahrzeugspezifische Liter-Kapazität umgerechnet
3. **Elektrofahrzeuge:** Die gleichen Exports funktionieren auch für Elektrofahrzeuge (Batterie statt Tank)
4. **Persistenz:** Der Tankstand wird automatisch über Entity States synchronisiert und bleibt auch nach Respawn erhalten
5. **Thread-Safe:** Alle Exports sind thread-safe und können von mehreren Threads gleichzeitig aufgerufen werden

### Performance-Tipps:
- Rufe `GetFuel` nicht in jedem Frame auf - nutze stattdessen Intervalle (z.B. alle 1-5 Sekunden)
- Vermeide häufiges `SetFuel` - setze den Wert nur wenn wirklich nötig
- Bei größeren Operationen mit mehreren Fahrzeugen, füge Delays zwischen den Calls ein

### Debugging:
- Aktiviere `Config.DebugMode = true` um detaillierte Logs zu sehen
- Verwende den `/vehinfo` Command um Fahrzeugdetails anzuzeigen
- Prüfe die F8 Konsole für Fehlermeldungen

---

## 📞 Support

Bei Fragen oder Problemen:
1. Prüfe die Hauptdokumentation: `README.md`
2. Schau dir die Beispiele an: `EXAMPLES.md`
3. Aktiviere den Debug-Modus für detaillierte Logs

---

**Letzte Aktualisierung:** November 2025  
**Version:** 1.0  
**Kompatibilität:** ESX Legacy, ox_lib, ox_target

