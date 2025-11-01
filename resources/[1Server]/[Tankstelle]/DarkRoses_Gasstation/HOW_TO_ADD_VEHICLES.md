# Fahrzeuge zur Config hinzufügen

Diese Anleitung erklärt, wie du eigene Fahrzeuge mit individuellen Tank- und Verbrauchswerten zur Config hinzufügst.

## Schritt 1: Fahrzeug-Namen herausfinden

Der **Spawn-Name** des Fahrzeugs ist entscheidend! Es gibt mehrere Methoden, diesen herauszufinden:

### ⭐ Methode 1: Mit /vehinfo Command (EMPFOHLEN!)
1. Setze dich ins Fahrzeug
2. Tippe im Chat: `/vehinfo`
3. Du bekommst sofort den Spawn-Namen angezeigt!
4. **Das ist die schnellste und einfachste Methode!**

**Beispiel Ausgabe:**
```
Fahrzeug: driftdominator10
Tank: 45L | Verbrauch: 0.3x
```

Wenn das Fahrzeug **nicht erkannt** wird, siehst du:
```
Fahrzeug nicht erkannt!
Hash: 123456789
Display: DOMINATOR
Nutzt Standard-Werte
```

In diesem Fall musst du den **exakten Spawn-Namen** mit einer der anderen Methoden finden.

### Methode 2: Über vehicles.meta
1. Öffne die `vehicles.meta` des Fahrzeug-Addons
2. Suche nach `<modelName>FAHRZEUGNAME</modelName>`
3. Dieser Name ist der Spawn-Name (immer KLEINGESCHRIEBEN in die Config eintragen!)

### Methode 3: Bei Custom Cars
1. Schaue in die `__resource.lua` oder `fxmanifest.lua`
2. Der Ordnername oder die Dateinamen geben oft Hinweise
3. Oder frage den Entwickler des Fahrzeugs

### Methode 4: F8 Debug-Modus
1. Setze in `config.lua`: `Config.DebugMode = true`
2. Fahre mit dem Fahrzeug zur Tankstelle
3. Öffne F8 Konsole - dort siehst du was das System erkennt

## Schritt 2: Zur Config hinzufügen

Öffne die Datei `vehicle_config.lua` und füge das Fahrzeug zu `VehicleConfig.Settings` hinzu:

```lua
VehicleConfig.Settings = {
    -- Bestehende Fahrzeuge...
    
    -- DEIN NEUES FAHRZEUG
    ['fahrzeugname'] = {  -- WICHTIG: alles KLEINBUCHSTABEN!
        fuelCapacity = 70,              -- Tankvolumen in Liter
        consumptionMultiplier = 1.5     -- Verbrauchsmultiplier
    },
}
```

**Wichtig:** Nutze die separate `vehicle_config.lua` Datei, nicht die `config.lua`! Das sorgt für bessere Übersichtlichkeit.

## Schritt 3: Werte richtig einstellen

### Tank-Kapazität (`fuelCapacity`)

**Orientierungswerte basierend auf Fahrzeugtyp:**

| Fahrzeugtyp | Kapazität | Beispiele |
|-------------|-----------|-----------|
| Motorrad | 15-25 | Sportbike, Chopper |
| Kompaktwagen | 35-50 | Kleine Stadtautos |
| Limousine/Sedan | 50-65 | Standard PKWs |
| Sportwagen | 60-75 | Supersportwagen |
| SUV/Geländewagen | 75-95 | Offroader, große SUVs |
| Van/Transporter | 85-110 | Lieferwagen |
| LKW | 120-200 | Schwere LKWs, Sattelschlepper |
| Bus | 150-250 | Stadtbusse, Reisebusse |

### Verbrauchs-Multiplier (`consumptionMultiplier`)

Dieser Wert multipliziert den Basis-Verbrauch:

| Wert | Bedeutung | Beispiele |
|------|-----------|-----------|
| 0.3 | Sehr sparsam | Elektroautos, Hybride |
| 0.4-0.6 | Sparsam | Motorräder, Kleinwagen |
| 0.8-1.2 | Normal | Standard PKWs, Limousinen |
| 1.3-1.7 | Erhöht | SUVs, Sportwagen |
| 1.8-2.5 | Hoch | Muscle Cars, Supersportwagen |
| 2.5+ | Sehr hoch | LKWs, Busse, Panzer |

## Beispiele für verschiedene Fahrzeugtypen

### Sportwagen
```lua
['turismor'] = {
    fuelCapacity = 68,              -- Mittlerer Tank
    consumptionMultiplier = 1.7     -- Hoher Verbrauch
},
```

### Kompaktwagen
```lua
['asea'] = {
    fuelCapacity = 42,              -- Kleiner Tank
    consumptionMultiplier = 0.6     -- Sparsam
},
```

### SUV
```lua
['patriot'] = {
    fuelCapacity = 85,              -- Großer Tank
    consumptionMultiplier = 1.4     -- Mittlerer Verbrauch
},
```

### Motorrad
```lua
['thrust'] = {
    fuelCapacity = 20,              -- Sehr kleiner Tank
    consumptionMultiplier = 0.4     -- Sehr sparsam
},
```

### LKW
```lua
['mule'] = {
    fuelCapacity = 140,             -- Sehr großer Tank
    consumptionMultiplier = 2.2     -- Sehr hoher Verbrauch
},
```

### Elektrofahrzeug
```lua
['neon'] = {
    fuelCapacity = 100,             -- "Batterie"
    consumptionMultiplier = 0.3     -- Sehr sparsam
},
```

## Tipps und Tricks

### 1. Realistische Werte
- Ein Sportwagen sollte mehr verbrauchen als ein Kleinwagen
- LKWs haben große Tanks aber auch hohen Verbrauch
- Motorräder haben kleine Tanks, sind aber sparsam

### 2. Balance für Gameplay
- Zu große Tanks = Spieler müssen selten tanken (langweilig)
- Zu kleine Tanks = Spieler müssen ständig tanken (nervig)
- Finde eine gute Balance für dein Roleplay!

### 3. Testing
Nach dem Hinzufügen:
1. Server neu starten
2. Fahrzeug spawnen
3. Tankmenü öffnen - prüfe ob Kapazität stimmt
4. Fahre eine Runde - prüfe ob Verbrauch realistisch ist
5. Bei Bedarf anpassen

### 4. Häufige Fehler

**❌ FALSCH:**
```lua
['ADDER'] = {  -- Großbuchstaben funktionieren nicht!
    fuelCapacity = 65,
    consumptionMultiplier = 1.8
},
```

**✅ RICHTIG:**
```lua
['adder'] = {  -- Immer Kleinbuchstaben!
    fuelCapacity = 65,
    consumptionMultiplier = 1.8
},
```

## Massenimport für viele Fahrzeuge

Wenn du viele Fahrzeuge auf einmal hinzufügen willst:

1. Erstelle eine Liste aller Fahrzeug-Namen
2. Sortiere sie nach Typ (Sportwagen, SUVs, etc.)
3. Weise jedem Typ Standard-Werte zu
4. Kopiere das Format in die Config

**Beispiel-Template:**
```lua
-- Sportwagen (alle ähnliche Werte)
['entityxf'] = {fuelCapacity = 65, consumptionMultiplier = 1.7},
['vacca'] = {fuelCapacity = 62, consumptionMultiplier = 1.8},
['bullet'] = {fuelCapacity = 68, consumptionMultiplier = 1.6},

-- SUVs (alle ähnliche Werte)
['cavalcade'] = {fuelCapacity = 85, consumptionMultiplier = 1.3},
['gresley'] = {fuelCapacity = 82, consumptionMultiplier = 1.4},
['serrano'] = {fuelCapacity = 80, consumptionMultiplier = 1.3},
```

## Standard-Verhalten

Wenn ein Fahrzeug **nicht** in der `vehicle_config.lua` ist:
- Es nutzt `Config.MaxFuel` (Standard: 100) aus der `config.lua`
- Es nutzt `Config.DefaultConsumptionMultiplier` (Standard: 1.0) aus der `config.lua`

Das bedeutet: Du musst nur Fahrzeuge in die `vehicle_config.lua` hinzufügen, die **abweichende** Werte haben sollen!

## Support

Bei Fragen oder Problemen:
1. Prüfe ob der Fahrzeug-Name korrekt ist (kleingeschrieben!)
2. Prüfe ob die Syntax stimmt (Kommas, Klammern)
3. Schaue in die F8 Konsole nach Fehlern
4. Teste mit einem bekannten Fahrzeug (z.B. 'adder')

Viel Erfolg beim Konfigurieren! 🚗⛽

