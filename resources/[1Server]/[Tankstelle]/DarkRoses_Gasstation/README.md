# DarkRoses Tankstellen System

Ein **vollständig eigenständiges** Tankstellen- und Fuel-Management-System für FiveM ESX Server mit OX_Lib Menüs und OX_Target Interaktion.

## Features

- 🎯 OX_Target Integration für intuitive Fahrzeuginteraktion
- 📱 OX_Lib Menüs für ein modernes UI
- 💰 Zwei Zahlungsmethoden: Bar oder Karte (Karte +10% Aufpreis)
- 🔍 Automatische Erkennung von Tankstellen-Props im Radius
- ⛽ Benutzerdefinierte Tankmengen möglich
- 🗺️ Blips für alle Tankstellen auf der Map
- 🚫 Sicherheit: Motor muss aus sein beim Tanken
- 📊 Server-seitige Validierung aller Zahlungen
- ⚡ **Integriertes Fuel-Management System** - keine zusätzlichen Fuel-Scripte nötig!
- 🔋 Automatischer Benzinverbrauch während der Fahrt
- 💾 Persistente Speicherung des Tankstands pro Fahrzeug
- 🔌 **Exports für andere Ressourcen** - vollständig kompatibel
- 🛑 Motor geht aus wenn Tank leer ist
- ⚠️ **NEUE FUNKTION: Verschiedene Kraftstoffarten!**
  - 🟢 Benzin (Petrol) - Für Standard-Fahrzeuge
  - 🟠 Diesel - Für LKWs, Busse, Notfall-Fahrzeuge
  - 🔵 Kerosin - Für Flugzeuge und Helikopter
  - ⚡ Falschbetankung führt zu Motorschaden nach 5-20 Sekunden!
  - 🔧 Export zum Reinigen des Tanks

## Abhängigkeiten

- [es_extended](https://github.com/esx-framework/esx_core)
- [ox_lib](https://github.com/overextended/ox_lib)
- [ox_target](https://github.com/overextended/ox_target)

**Keine weiteren Fuel-Systeme erforderlich!** Dieses System ist komplett eigenständig.

## Installation

1. Lade die Ressource in deinen `resources` Ordner herunter
2. Füge `ensure DarkRoses_Gasstation` zu deiner `server.cfg` hinzu
3. Stelle sicher, dass ox_lib und ox_target vor dieser Ressource gestartet werden
4. Starte deinen Server neu

## Dateistruktur

Das System verwendet eine übersichtliche Struktur mit getrennten Config-Dateien:

```
DarkRoses_Gasstation/
├── fxmanifest.lua              # FiveM Manifest
├── config.lua                  # Haupt-Konfiguration (Preise, Tankstellen, etc.)
├── vehicle_config.lua          # Fahrzeug-spezifische Einstellungen
├── client/
│   └── client.lua              # Client-Logik
├── server/
│   └── server.lua              # Server-Logik
├── README.md                   # Diese Datei
├── HOW_TO_ADD_VEHICLES.md      # Anleitung für Fahrzeuge
└── EXAMPLES.md                 # Integrations-Beispiele
```

## Konfiguration

Alle Einstellungen können in der `config.lua` angepasst werden:

### Allgemeine Einstellungen
- **PricePerLiter**: Preis pro Liter Benzin (Standard: $1.5)
- **CardSurcharge**: Aufschlag bei Kartenzahlung (Standard: 1.10 = 10%)
- **MaxFuel**: Standard Tankvolumen wenn nicht fahrzeugspezifisch definiert (Standard: 100)
- **DefaultConsumptionMultiplier**: Standard Verbrauchsmultiplier (Standard: 1.0)
- **RefuelSpeed**: Tankgeschwindigkeit (Standard: 1.0 Liter/Sekunde)
- **PropCheckRadius**: Radius für Tankstellen-Prop Erkennung (Standard: 35.0m)
- **GasStationProps**: Liste der erkannten Tankstellen-Props
- **GasStations**: Koordinaten aller Tankstellen für Blips

### Fahrzeug-spezifische Einstellungen

In der separaten Datei `vehicle_config.lua` kannst du für jedes Fahrzeug individuelle Werte festlegen:

```lua
VehicleConfig.Settings = {
    ['adder'] = {
        fuelCapacity = 65,              -- Tankvolumen in Liter
        consumptionMultiplier = 1.8     -- Verbrauchsmultiplier (1.0 = normal)
    },
    ['panto'] = {
        fuelCapacity = 35,              -- Kleiner Tank
        consumptionMultiplier = 0.5     -- Halber Verbrauch
    },
    -- Weitere Fahrzeuge...
}
```

**Separate Datei für bessere Übersichtlichkeit!** Die `vehicle_config.lua` enthält nur Fahrzeug-Einstellungen, während die `config.lua` alle anderen Einstellungen enthält.

**Beispiel-Werte:**
- Sportwagen: `fuelCapacity: 60-70`, `consumptionMultiplier: 1.6-1.8`
- Kompaktwagen: `fuelCapacity: 35-45`, `consumptionMultiplier: 0.5-0.7`
- SUVs: `fuelCapacity: 80-90`, `consumptionMultiplier: 1.3-1.5`
- LKWs: `fuelCapacity: 130-150`, `consumptionMultiplier: 2.2-2.5`
- Motorräder: `fuelCapacity: 18-22`, `consumptionMultiplier: 0.4-0.5`
- Elektro: `fuelCapacity: 100`, `consumptionMultiplier: 0.3`

Das System enthält bereits Beispiele für viele gängige Fahrzeuge!

📖 **Ausführliche Anleitung**: Siehe `HOW_TO_ADD_VEHICLES.md` für eine detaillierte Schritt-für-Schritt-Anleitung zum Hinzufügen eigener Fahrzeuge.

## Verwendung

### Tanken
1. Fahre mit deinem Fahrzeug zu einer Tankstelle
2. Schalte den Motor aus
3. Steige aus dem Fahrzeug
4. Schaue auf das Fahrzeug und verwende OX_Target (Standard: Linke Alt)
5. Wähle "Fahrzeug betanken"
6. Wähle deine gewünschte Zahlung und Menge
7. Warte bis der Tankvorgang abgeschlossen ist

### Debug Commands

Hilfreiche Commands zum Debuggen und Herausfinden von Fahrzeug-Namen:

**`/vehinfo`** - Zeigt Informationen über dein aktuelles Fahrzeug
- Setz dich ins Fahrzeug und tippe `/vehinfo`
- Zeigt dir den Spawn-Namen, Tank-Kapazität und Verbrauch
- Perfekt um herauszufinden, welchen Namen du in die Config eintragen musst

**`/vehlist`** - Zeigt alle Fahrzeuge in deiner Nähe (50m)
- Listet alle Fahrzeuge mit ihren Einstellungen auf
- Nützlich um zu sehen welche Fahrzeuge Custom-Einstellungen haben

## ⛽ Kraftstoffsystem

Das System unterstützt drei verschiedene Kraftstoffarten:

### Kraftstoffarten
- **🟢 Benzin (Petrol)**: Für normale PKWs, Motorräder, Sportwagen
- **🟠 Diesel**: Für LKWs, Busse, SUVs, Notfall-Fahrzeuge
- **🔵 Kerosin**: Für Flugzeuge und Helikopter

### Automatische Erkennung (Hintergrund)
Das System erkennt automatisch welcher Kraftstoff für ein Fahrzeug benötigt wird:
- Basierend auf Fahrzeugklasse (GTA V Vehicle Class)
- Kann manuell in `vehicle_config.lua` überschrieben werden
- **Wichtig:** Diese Info wird NICHT im Menü angezeigt! Spieler müssen selbst wissen welcher Kraftstoff richtig ist!

### Falschbetankung - Realistisches Roleplay! 🎭
Das System zeigt **keinerlei Warnungen beim Tanken** an - Spieler müssen selbst wissen welcher Kraftstoff richtig ist!

**Was passiert bei Falschbetankung:**
1. ✅ Du tankst ohne jegliche Warnung jeden Kraftstoff
2. ✅ Beim Tanken passiert: **NICHTS** - keine Fehlermeldung!
3. 🚗 Das Fahrzeug fährt normal los, alles scheint in Ordnung
4. ⏱️ Nach 5-20 Sekunden (zufällig): Erste Warnungen beginnen
5. ⚠️ Während der Fahrt: Warnungen "MOTORSCHADEN!"
6. 💥 Motor fällt komplett aus und Fahrzeug kann nicht mehr fahren
7. 🔧 Nur mit dem Export `CleanFuelTank(vehicle)` reparierbar (z.B. durch Mechaniker-Script)

**Beispiel Roleplay-Szenario:**
- Spieler tankt Diesel in Benzin-Auto
- **KEINE Warnung!** Alles sieht normal aus
- Zahlt, steigt ein, fährt los
- Nach 5-20 Sekunden: "MOTORSCHADEN! Falscher Kraftstoff!"
- Motor stottert, geht aus
- Fahrzeug bleibt stehen
- Spieler denkt: "Was ist passiert? Ach, falscher Kraftstoff!"
- Muss Mechaniker rufen

**Das macht das Roleplay interessant:**
- Spieler müssen Fahrzeuge kennen
- LKW-Fahrer wissen: "Diesel!"
- Fehler haben Konsequenzen
- Mechaniker haben mehr zu tun

### Kraftstoffsystem deaktivieren
In `config.lua` kannst du das Kraftstoffsystem deaktivieren:
```lua
Config.EnableFuelTypes = false
```
Dann funktioniert das System wie vorher ohne Kraftstoffarten.

## Zahlungsmethoden

- **Bar**: Normaler Preis, Geld wird vom Bargeld abgezogen
- **Karte**: +10% Aufpreis, Geld wird vom Bankkonto abgezogen

## Exports für andere Ressourcen

Dieses System stellt zwei Exports zur Verfügung, damit andere Ressourcen (z.B. HUD-Systeme, Reparatur-Scripte, etc.) auf den Tankstand zugreifen können:

### GetFuel
Gibt den aktuellen Tankstand eines Fahrzeugs als **Prozent** zurück (0-100).

```lua
-- Beispiel Verwendung
local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
local fuelPercent = exports['DarkRoses_Gasstation']:GetFuel(vehicle)
print(string.format('Tankstand: %.1f%%', fuelPercent))
```

**Wichtig:** Der Export gibt immer Prozent zurück (0-100%), unabhängig von der tatsächlichen Tank-Kapazität des Fahrzeugs!
- Bei einem 45L Tank: 45L = 100%
- Bei einem 150L Tank: 150L = 100%
- Perfekt für HUD-Anzeigen!

### SetFuel
Setzt den Tankstand eines Fahrzeugs als **Prozent** (0-100).

```lua
-- Beispiel Verwendung
local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100) -- Volltanken (100%)
exports['DarkRoses_Gasstation']:SetFuel(vehicle, 50)  -- Auf 50% setzen
exports['DarkRoses_Gasstation']:SetFuel(vehicle, 0)   -- Tank leeren
```

**Wichtig:** Der Export arbeitet mit Prozent (0-100%), wird aber intern automatisch in die korrekte Liter-Menge umgerechnet!
- 100% = Voller Tank (egal ob 45L, 100L oder 150L)
- 50% = Halber Tank
- Der Wert wird automatisch auf 0-100 begrenzt

### CleanFuelTank ⭐ NEU
Reinigt den Tank eines Fahrzeugs (entfernt falschen Kraftstoff und repariert Motor nach Falschbetankung).

```lua
-- Beispiel Verwendung in einem Mechaniker-Script
local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
local success = exports['DarkRoses_Gasstation']:CleanFuelTank(vehicle)

if success then
    -- Tank wurde erfolgreich gereinigt
    lib.notify({
        title = 'Mechaniker',
        description = 'Tank wurde gereinigt und Motor repariert!',
        type = 'success'
    })
end
```

**Was macht dieser Export:**
- ✅ Entfernt falschen Kraftstoff aus dem Tank
- ✅ Stoppt Timer für Motorschaden
- ✅ Repariert Motor (Engine Health auf 1000)
- ✅ Setzt Fahrzeug wieder auf fahrbar
- ✅ Gibt `true` zurück wenn erfolgreich, `false` wenn Fehler

**Verwendung:**
- Für Mechaniker-Scripts oder Reparatur-Systeme
- Damit können Mechaniker falsch betankte Fahrzeuge reparieren
- Kann mit ESX Job-Checks kombiniert werden

## Kompatibilität mit anderen Fuel-Systemen

Falls du bereits ein anderes Fuel-System verwendest (z.B. LegacyFuel, ox_fuel), kannst du das integrierte Fuel-System deaktivieren:

1. Öffne `config.lua`
2. Setze `Config.EnableFuelSystem = false`
3. Das Tankstellen-System funktioniert weiterhin, nutzt aber deine Exports

**Wichtig:** Bei deaktiviertem Fuel-System musst du sicherstellen, dass dein alternatives System die Exports `GetFuel` und `SetFuel` bereitstellt!

## Fuel-Verbrauch System

Das System berechnet den Benzinverbrauch automatisch:

- **Basis Verbrauch**: Wenn der Motor läuft (konfigurierbar)
- **Geschwindigkeits-Verbrauch**: Je schneller das Fahrzeug fährt, desto mehr verbraucht es
- **Hohe Geschwindigkeit**: Ab 100 km/h erhöhter Verbrauch (1.5x Multiplier)
- **Tank leer**: Bei leerem Tank geht der Motor automatisch aus

Alle Verbrauchswerte können in der `config.lua` angepasst werden.

## Support

Bei Fragen oder Problemen erstelle ein Issue auf GitHub oder kontaktiere den Support.

## Lizenz

Dieses Projekt ist für den privaten Gebrauch auf dem DarkRoses RP Server.

## Credits

Entwickelt von DarkRoses Team

