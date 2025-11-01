# ⚡ Schnellstart - Elektrofahrzeug-Ladesystem

## 🚀 In 3 Minuten startklar!

### Schritt 1: Resource starten

Die Resource ist bereits installiert! Starte einfach deinen Server:

```
restart DarkRoses_Gasstation
```

**KEINE DATENBANK NÖTIG!** Das System nutzt das bestehende Tanksystem. 🎉

### Schritt 2: Props platzieren

**Empfohlene Props (bereits in GTA V vorhanden):**
- `prop_elecbox_12` - Standard Elektrokasten
- `prop_elecbox_24` - Großer Elektrokasten
- `prop_elecbox_01a` - Wandmontiert
- `prop_elecbox_02a` - Elektrische Verteilung

Platziere diese Props mit einem Prop-Spawner in der Welt oder nutze bereits vorhandene!

**TIPP:** Diese Props findest du oft bei Tankstellen oder öffentlichen Gebäuden!

### Schritt 3: Elektrofahrzeug konfigurieren

#### In `charging_config.lua`:
```lua
ChargingConfig.ElectricVehicles = {
    'teslamodels',  -- Bereits konfiguriert
    'deinfahrzeug', -- Füge dein Fahrzeug hinzu
}
```

#### In `vehicle_config.lua`:
```lua
VehicleConfig.Settings = {
    ['deinfahrzeug'] = {
        fuelCapacity = 100,           -- Batterie-Kapazität
        consumptionMultiplier = 0.8,  -- Verbrauch
        fuelType = 'electric',        -- Optional
        displayName = "Dein E-Auto"
    },
}
```

**WICHTIG:** Der Name muss in beiden Dateien GLEICH sein!

### Schritt 4: Testen!

1. Spawne ein E-Fahrzeug (z.B. `teslamodels`)
2. Fahre zu einem Elektrokasten (`prop_elecbox_12`)
3. Schaue den Kasten an (ox_target zeigt Option)
4. Wähle "Ladevorgang starten"
5. Fertig! 🎉

## 📝 System-Übersicht

### Wie funktioniert es?

1. **Batterie = Tankinhalt** - Das System nutzt das gleiche Speichersystem wie Benzin/Diesel
2. **Nur Props** - Funktioniert ausschließlich über Props (keine Koordinaten/Blips)
3. **ox_target** - Interaktion über ox_target
4. **Hintergrund-Laden** - Spieler kann weggehen, Fahrzeug lädt weiter

### Bereits vorkonfigurierte E-Fahrzeuge:

✅ Tesla Model S (`teslamodels`)  
✅ Tesla Model 3 (`teslamodel3`)  
✅ Tesla Model X (`teslamodelx`)  
✅ BMW i3 (`i3`)  
✅ BMW i8 (`i8`)  
✅ Porsche Taycan (`taycan`)  
✅ Audi e-tron (`etron`)  
✅ Nissan Leaf (`leaf`)  

## ⚙️ Wichtige Einstellungen

### Ladegeschwindigkeiten

In `charging_config.lua`:

```lua
{
    prop = `prop_elecbox_12`,
    chargeRate = 5.0,  -- 5% pro Minute = 20 Minuten für voll
}
```

**Beispiele:**
- `3.0` = Langsam (33 min)
- `5.0` = Normal (20 min)
- `10.0` = Schnell (10 min)
- `20.0` = Blitz (5 min)

### Preise

```lua
ChargingConfig.PricePerPercent = 0.50   -- 50 Cent pro Prozent
ChargingConfig.CardSurcharge = 1.10     -- 10% Aufschlag bei Karte
```

**Kostenbeispiel:**
- 50% laden = 50 × 0.50 = $25
- Mit Karte = $25 × 1.10 = $28

### Verbrauch

```lua
ChargingConfig.BatteryConsumption = {
    BaseConsumption = 0.01,       -- Basis-Verbrauch
    HighSpeedThreshold = 100,     -- Ab 100 km/h mehr Verbrauch
    HighSpeedMultiplier = 1.5     -- 1.5x bei hoher Geschwindigkeit
}
```

## 🎮 Für Spieler

### Fahrzeug laden:

1. **In E-Fahrzeug setzen**
2. **Zu Ladesäule (Elektrokasten) fahren**
3. **Ladesäule anschauen** → ox_target Option erscheint
4. **"Ladevorgang starten" wählen**
5. **Weggehen oder bleiben** (max 7m Entfernung)
6. **Zurückkommen wenn geladen**
7. **Menü öffnen** → "Ladevorgang beenden"
8. **Zahlungsmethode wählen** (Bar/Karte)

### Batterieanzeige:

Die Batterie wird über dein bestehendes HUD angezeigt (z.B. ESX_HUD oder ähnliches). Da E-Fahrzeuge das gleiche `VehicleFuel` System nutzen, zeigt dein HUD automatisch den Batteriestand statt Tankinhalt an!

## 🔧 Eigenes E-Fahrzeug hinzufügen

### Fahrzeug Spawn-Name finden:

1. Aktiviere Debug in `charging_config.lua`:
```lua
ChargingConfig.DebugMode = true
```

2. Steige ins Fahrzeug ein
3. Öffne F8 Konsole
4. Der Name wird angezeigt

### Fahrzeug hinzufügen:

**Schritt 1 - `charging_config.lua`:**
```lua
ChargingConfig.ElectricVehicles = {
    'teslamodels',
    'meinneuesauto',  -- ← Hier hinzufügen
}
```

**Schritt 2 - `vehicle_config.lua`:**
```lua
VehicleConfig.Settings = {
    ['meinneuesauto'] = {  -- ← Gleicher Name!
        fuelCapacity = 100,
        consumptionMultiplier = 0.8,
        fuelType = 'electric',
        displayName = "Mein E-Auto"
    },
}
```

**Fertig!** 🎉

## 🔍 Props finden

### Props in der Welt finden:

1. Gehe zu einer Tankstelle
2. Suche nach Elektrokästen an Wänden
3. Diese kannst du als Ladesäule verwenden!

### Eigene Props spawnen:

1. Nutze ein Prop-Spawner Script
2. Spawne `prop_elecbox_12` oder ähnliche
3. Platziere sie wo du willst
4. Fertig - ox_target erkennt sie automatisch!

### Props zur Config hinzufügen:

```lua
ChargingConfig.ChargingStationProps = {
    {
        prop = `dein_prop_name`,
        label = "Meine Ladesäule",
        chargeRate = 5.0,
        icon = "fa-solid fa-charging-station"
    },
}
```

## 🛠️ Problembehebung

### ❌ Keine Interaktion möglich

**Prüfe:**
- Sitzt du im Fahrzeug? ✓
- Ist es ein E-Fahrzeug? (in Config eingetragen) ✓
- Läuft ox_target? ✓
- Nah genug am Prop? (max 3m) ✓

### ❌ Fahrzeug nicht erkannt

**Lösung:**
1. Aktiviere Debug-Modus
2. Steige ins Fahrzeug
3. Prüfe F8 Konsole für Namen
4. Füge zur Config hinzu (beide Dateien!)

### ❌ Batterie lädt nicht

**Prüfe:**
- Ladevorgang gestartet? ✓
- Nicht zu weit weggefahren? (max 7m) ✓
- Fahrzeug nicht voll? (100%) ✓

### ❌ Batterie entlädt sich nicht

**Lösung:**
- Motor muss laufen ✓
- Fahrzeug muss in Config sein ✓
- System muss aktiviert sein ✓

## 💡 Tipps & Tricks

### Tipp 1: Verschiedene Laderaten
Erstelle verschiedene Ladesäulen-Typen:
- Öffentlich (langsam, günstig)
- Standard (normal)
- Schnelllader (teuer)

### Tipp 2: Realistische Werte
Nutze realistische Verbrauchswerte:
- Kleine E-Autos: 0.5-0.8
- Mittelklasse: 0.8-1.2
- SUVs: 1.2-1.5

### Tipp 3: Props platzieren
Platziere Props an:
- Tankstellen
- Parkplätzen
- Öffentlichen Gebäuden
- Polizei-Stationen

### Tipp 4: Fuel-Commands nutzen
Da E-Fahrzeuge das gleiche System nutzen, kannst du die bestehenden Fuel-Commands verwenden:
```
/vehinfo    # Zeigt Fahrzeug-Info inkl. Batteriestand
```

## 📊 Standard-Einstellungen

| Einstellung | Wert | Beschreibung |
|------------|------|--------------|
| Max. Ladedistanz | 7m | Wie weit darf man wegfahren? |
| Preis pro % | $0.50 | Kosten pro Prozent |
| Kartengebühr | 10% | Aufschlag bei Kartenzahlung |
| Niedrige Batterie | 15% | Warnung erscheint |
| Min. Batterie | 0% | Motor geht aus |

## 🎨 Anpassungen

### Icons ändern

Nutze Font Awesome Icons:
```lua
icon = "fa-solid fa-bolt"              -- Blitz
icon = "fa-solid fa-charging-station"  -- Ladestation
icon = "fa-solid fa-plug"              -- Stecker
```

Alle Icons: https://fontawesome.com/icons

### Texte ändern

In `charging_config.lua`:
```lua
ChargingConfig.UI.Notifications = {
    ChargingStarted = "Ladevorgang gestartet!",
    ChargingCompleted = "Fahrzeug voll geladen!",
    -- ...
}
```

## ✨ System-Vorteile

✅ **Keine Datenbank** - Nutzt VehicleFuel System  
✅ **Kein SQL** - Keine extra Tabellen nötig  
✅ **Nur Props** - Keine Koordinaten/Blips  
✅ **Integriert** - Nutzt bestehendes Bezahlsystem & HUD  
✅ **Performance** - Minimal CPU-Last  
✅ **Einfach** - Leicht zu konfigurieren  
✅ **Kompatibel** - Funktioniert mit jedem Fuel-HUD  

## 📞 Hilfe

1. Aktiviere Debug: `ChargingConfig.DebugMode = true`
2. Prüfe F8 Konsole
3. Prüfe Server-Konsole
4. Lies `CHARGING_SYSTEM_README.md` für Details

---

**Du bist startklar! Viel Spaß mit dem Ladesystem! ⚡**

Für ausführliche Infos: `CHARGING_SYSTEM_README.md`
