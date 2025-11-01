# 🔋 DarkRoses Elektrofahrzeug-Ladesystem

## Übersicht

Ein vollständiges Ladesystem für Elektrofahrzeuge mit ox_target Integration. Das System nutzt das bestehende Tanksystem - die Batterie wird genauso gespeichert wie der Tankinhalt! Spieler können ihre Elektrofahrzeuge an konfigurierbaren Ladesäulen (Props) aufladen, während sie andere Aktivitäten durchführen.

## Features

✅ **Nutzt bestehendes Fuel-System** - Batterie = Tankinhalt, keine extra Datenbank!  
✅ **Nur über Props** - Funktioniert ausschließlich über konfigurierbare Props  
✅ **Ox_Target Integration** - Einfache Interaktion über ox_target  
✅ **Hintergrund-Laden** - Spieler können während des Ladens weggehen  
✅ **Individuelle Laderaten** - Jede Ladesäule kann unterschiedlich schnell laden  
✅ **Batterieverbrauch** - Realistische Batterie-Entladung während der Fahrt  
✅ **Bestehendes Bezahlsystem** - Nutzt das Bezahlsystem von `server.lua`  
✅ **Vollständige Konfiguration** - Alles über Config-Dateien anpassbar  
✅ **Nutzt bestehendes HUD** - Batterie wird über gleiches UI wie Tankstand angezeigt  
✅ **Keine Blips** - Nur Props, keine Map-Marker  

## Installation

### 1. Dateien

Die folgenden neuen Dateien wurden erstellt:
- `charging_config.lua` - Konfiguration für das Ladesystem
- `client/charging_client.lua` - Client-seitige Logik
- `server/charging_server.lua` - Server-seitige Logik (minimal!)

Die `fxmanifest.lua` wurde automatisch aktualisiert.

### 2. Datenbank

**KEINE DATENBANK NÖTIG!** 🎉

Das System nutzt das bestehende `VehicleFuel` System. Die Batterie wird genauso gespeichert wie der Tankinhalt. Es ist keine separate Datenbank-Tabelle erforderlich!

### 3. Dependencies

Stelle sicher, dass folgende Resources installiert und gestartet sind:
- `es_extended` (ESX Framework)
- `ox_lib` (für UI-Elemente)
- `ox_target` (für Interaktionen)

### 4. Resource starten

```
restart DarkRoses_Gasstation
```

## Konfiguration

### Ladesäulen hinzufügen

Öffne `charging_config.lua` und füge neue Props hinzu:

```lua
ChargingConfig.ChargingStationProps = {
    {
        prop = `prop_name_hier`,           -- Prop-Name
        label = "Deine Ladesäule",         -- Name im Menü
        chargeRate = 5.0,                  -- Prozent pro Minute
        icon = "fa-solid fa-charging-station"
    },
}
```

#### Laderate Beispiele:
- `3.0` = Langsam (33 Minuten für 0-100%)
- `5.0` = Normal (20 Minuten für 0-100%)
- `10.0` = Schnell (10 Minuten für 0-100%)
- `20.0` = Super-Schnell (5 Minuten für 0-100%)

### Elektrofahrzeuge hinzufügen

**WICHTIG:** Elektrofahrzeuge müssen auch in `vehicle_config.lua` eingetragen sein!

In `charging_config.lua`:
```lua
ChargingConfig.ElectricVehicles = {
    'teslamodels',
    'teslamodel3',
    'deinfahrzeug',  -- Füge hier hinzu
}
```

In `vehicle_config.lua`:
```lua
VehicleConfig.Settings = {
    ['deinfahrzeug'] = {
        fuelCapacity = 100,        -- Batterie-Kapazität (0-100%)
        consumptionMultiplier = 0.8,
        fuelType = 'electric',     -- Optional: für Anzeige
        displayName = "Dein E-Auto"
    },
}
```

**Der `fuelCapacity` Wert ist gleichzeitig die Batterie-Kapazität!**

### Preise anpassen

```lua
ChargingConfig.PricePerPercent = 0.50      -- Preis pro Prozent (z.B. 50 Cent)
ChargingConfig.CardSurcharge = 1.10        -- 10% Aufschlag für Kartenzahlung
```

**Kostenbeispiel:**
- 50% laden × 0.50 = $25
- Mit Karte: $25 × 1.10 = $28 (inkl. 10% Gebühr)

## Verwendung

### Für Spieler

1. **Fahre mit einem Elektrofahrzeug zu einer Ladesäule**
2. **Bleibe im Fahrzeug sitzen**
3. **Schaue auf die Ladesäule** (ox_target zeigt Option an)
4. **Wähle "Ladevorgang starten"**
5. **Fahre weg oder bleibe** - Fahrzeug lädt automatisch!
6. **Komme zurück zur Ladesäule** wenn du fertig bist
7. **Öffne Menü und beende Ladevorgang** - Wähle Zahlungsmethode

### Batterieanzeige

Die Batterieanzeige wird über dein bestehendes HUD/UI System angezeigt (z.B. ESX_HUD oder ähnliches). Da die Batterie im gleichen `VehicleFuel` System gespeichert wird wie Benzin/Diesel, zeigt das HUD automatisch den korrekten Wert an - egal ob Tankinhalt oder Batteriestand!

### Ladevorgang

Der Ladevorgang läuft automatisch im Hintergrund. Du kannst:
- ✅ Wegfahren (max 7m von der Ladesäule)
- ✅ Aussteigen
- ✅ Andere Dinge tun
- ❌ Nicht zu weit wegfahren (sonst bricht der Ladevorgang ab)

**Bezahlung:** Erst beim Beenden des Ladevorgangs wird gezahlt - nur für die tatsächlich geladene Menge!

## Props finden

Du bist nicht sicher welche Props als Ladesäulen funktionieren? Hier sind einige:

### Standard GTA V Props:
- `prop_elecbox_12` - Elektrischer Kasten
- `prop_elecbox_24` - Großer Elektrokasten
- `prop_elecbox_01a` - Wandmontierter Elektrokasten
- `prop_elecbox_02a` - Elektrische Verteilung

### Custom Props finden:

1. Aktiviere Debug-Modus in `charging_config.lua`:
```lua
ChargingConfig.DebugMode = true
```

2. Verwende ein Prop-Spawner Script um Props zu spawnen

3. Füge den Prop-Namen zur Config hinzu

## System-Funktionen

### Batterieverbrauch

Das System berechnet realistische Batterie-Entladung basierend auf:
- **Geschwindigkeit** - Schneller fahren = mehr Verbrauch
- **Fahrweise** - Konstante Geschwindigkeit vs. Stop-and-Go

Konfigurierbar in `charging_config.lua`:
```lua
ChargingConfig.BatteryConsumption = {
    BaseConsumption = 0.01,      -- Basis Verbrauch
    SpeedMultiplier = 1000,      -- Geschwindigkeits-Teiler
    HighSpeedThreshold = 100,    -- Ab 100 km/h extra Verbrauch
    HighSpeedMultiplier = 1.5,   -- 1.5x bei hoher Geschwindigkeit
    IdleConsumption = 0.001      -- Leerlauf-Verbrauch
}
```

### Speicherung

- Batteriestände werden über das **VehicleFuel System** gespeichert
- Gleiche Speicherung wie Benzin/Diesel
- Automatisch persistent
- Keine extra Datenbank nötig!

### Bezahlsystem

**Bargeld:**
- Direkter Abzug vom Spieler-Inventar
- Normaler Preis

**Karte:**
- Abzug vom Bankkonto
- 10% Gebühr (konfigurierbar)

**Das bestehende Bezahlsystem von `server.lua` wird wiederverwendet!**

## Export/Funktionen

Das System nutzt die gleichen Funktionen wie das Tanksystem. Du kannst die Batterie über die bestehenden Fuel-Funktionen auslesen und setzen, z.B.:

- `GetFuel(vehicle)` - Gibt Batteriestand in Prozent zurück (für E-Fahrzeuge)
- `SetFuel(vehicle, amount)` - Setzt Batteriestand (für E-Fahrzeuge)

Da E-Fahrzeuge und normale Fahrzeuge das gleiche System nutzen, funktionieren alle bestehenden Fuel-Scripts automatisch auch für Elektrofahrzeuge!

## Debugging

### Debug-Modus aktivieren

In `charging_config.lua`:
```lua
ChargingConfig.DebugMode = true
```

Debug-Ausgaben erscheinen in der F8 Konsole:
- Erkannte Elektrofahrzeuge
- Ladevorgänge (Start/Stop)
- Batterie-Updates
- Laderate und Geschwindigkeit

## Häufige Probleme

### ❌ "Dies ist kein Elektrofahrzeug"

**Lösung:** 
1. Füge das Fahrzeug in `charging_config.lua` unter `ElectricVehicles` hinzu
2. Füge es auch in `vehicle_config.lua` unter `VehicleConfig.Settings` hinzu

### ❌ Keine Interaktion mit Ladesäule möglich

**Lösungen:**
1. Stelle sicher, dass `ox_target` läuft
2. Prüfe ob du in einem Elektrofahrzeug sitzt
3. Prüfe Distanz zur Ladesäule (max. 3m)
4. Aktiviere Debug-Modus

### ❌ Batterie entlädt sich nicht

**Lösungen:**
1. Prüfe ob `ChargingConfig.EnableChargingSystem = true`
2. Fahrzeug muss als Elektrofahrzeug konfiguriert sein
3. Motor muss laufen

### ❌ Ladevorgang stoppt sofort

**Mögliche Ursachen:**
1. Zu weit von Ladesäule weggefahren (max. 7m)
2. Fahrzeug wurde zerstört/gelöscht
3. Prüfe Server-Konsole für Fehler

### ❌ Batterie wird nicht gespeichert

**Lösung:** Die Batterie nutzt das VehicleFuel System. Wenn Tanken funktioniert, funktioniert auch die Batterie-Speicherung!

## Performance

Das System ist optimiert für:
- ✅ Minimale CPU-Last
- ✅ Keine Datenbank-Queries
- ✅ Geringe Netzwerk-Nutzung
- ✅ Keine FPS-Drops

**Update-Intervalle:**
- Batterieverbrauch: 1 Sekunde
- Lade-Updates: 1 Sekunde
- UI-Anzeige: 100ms

## Integration mit bestehendem System

Das Ladesystem ist vollständig in das bestehende Tanksystem integriert:

| Feature | Tanksystem | Ladesystem |
|---------|-----------|------------|
| Speicherung | VehicleFuel | VehicleFuel (gleich!) |
| Bezahlung | server.lua Callbacks | server.lua Callbacks (gleich!) |
| Verbrauch | BaseConsumption | BaseConsumption (angepasst) |
| Anzeige | Fuel HUD | Battery HUD |

**Vorteil:** Konsistente Datenstruktur, keine Duplikation!

## Anpassungen

### Eigene Icons

Du kannst Font Awesome Icons verwenden:
```lua
icon = "fa-solid fa-bolt"              -- Blitz
icon = "fa-solid fa-charging-station"  -- Ladestation
icon = "fa-solid fa-battery-full"      -- Batterie
```

[Font Awesome Icons durchsuchen](https://fontawesome.com/icons)

### Eigene Benachrichtigungen

In `charging_config.lua` unter `ChargingConfig.UI.Notifications`:
```lua
Notifications = {
    ChargingStarted = "Deine Nachricht hier",
    -- ...
}
```

### Eigene Kosten-Berechnung

Die Kosten werden direkt im Client berechnet:
```lua
local baseCost = math.ceil(chargedAmount * ChargingConfig.PricePerPercent)
```

Du kannst die Formel in `client/charging_client.lua` in der Funktion `StopCharging` anpassen.

## Support

Bei Problemen oder Fragen:
1. Aktiviere Debug-Modus
2. Prüfe F8 Konsole
3. Prüfe Server-Konsole
4. Stelle sicher, dass Tanken funktioniert (nutzt gleiches System!)

## Credits

- **Entwickelt von:** DarkRoses
- **Framework:** ESX
- **UI Library:** ox_lib
- **Target System:** ox_target
- **System-Integration:** Nutzt bestehendes Fuel-System

## Changelog

### Version 1.0.0
- ✅ Initiales Release
- ✅ Ladesystem mit ox_target (nur Props)
- ✅ Batterieverbrauch
- ✅ Integration mit VehicleFuel System
- ✅ Nutzt bestehendes Bezahlsystem
- ✅ Nutzt bestehendes HUD/UI System
- ✅ Vollständige Konfiguration
- ✅ Keine separate Datenbank
- ✅ Keine Blips/Koordinaten
- ✅ Keine Admin-Commands (nutzt bestehende Fuel-Commands)

---

**Viel Spaß mit dem Ladesystem! ⚡🚗**
