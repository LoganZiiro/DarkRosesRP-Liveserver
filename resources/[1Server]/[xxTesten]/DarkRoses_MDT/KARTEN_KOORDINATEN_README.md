# GTA 5 Koordinaten-System für die Leitstellen-Karte

## Übersicht

Die Leitstelle verwendet jetzt eine echte GTA 5 Los Santos Karte mit präzisen Koordinaten. Das System konvertiert automatisch GTA 5 Weltkoordinaten in Kartenpositionen.

## Wie es funktioniert

### 1. Koordinaten-Grenzen

Die Karte verwendet folgende GTA 5 Weltkoordinaten-Grenzen:
```javascript
X-Achse: -4000 bis +4000
Y-Achse: -4000 bis +8000
```

### 2. Automatische Konvertierung

Das System konvertiert automatisch GTA 5 Koordinaten in Prozentpositionen auf der Karte:
- Einsätze mit `coords.x` und `coords.y` werden korrekt positioniert
- Fahrzeuge senden ihre Position automatisch mit GTA Koordinaten
- Vordefinierte Locations haben bereits korrekte Koordinaten

### 3. Fahrzeug-Tracking

Fahrzeuge übermitteln ihre Position automatisch:
```lua
-- Client sendet Position mit GTA Koordinaten
positionData = {
    gta = {
        x = coords.x,
        y = coords.y,
        z = coords.z
    },
    heading = heading
}
```

### 4. Einsätze erstellen mit Koordinaten

#### Über Server Event:
```lua
-- Server-seitig
TriggerEvent('dispatchCalls:create', {
    title = 'Verkehrsunfall',
    description = 'Unfall auf der Highway',
    coords = { x = 425.0, y = -980.0 }, -- GTA Koordinaten
    priority = 'high',
    status = 'open'
})
```

#### Über Client Command:
```lua
-- Client-seitig - Verwendung aktueller Position
RegisterCommand('createcall', function()
    local coords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('dispatchCalls:createAtLocation', {
        title = 'Einsatz an meiner Position',
        description = 'Beschreibung',
        coords = { x = coords.x, y = coords.y },
        priority = 'normal'
    })
end)
```

## Vordefinierte Locations

Die folgenden Locations sind bereits mit korrekten GTA 5 Koordinaten vordefiniert:

| Location | GTA X | GTA Y | Beschreibung |
|----------|-------|-------|--------------|
| downtown | 0 | 0 | Downtown Los Santos |
| vinewood | 500 | 500 | Vinewood Hills |
| sandy-shores | 1900 | 3700 | Sandy Shores |
| paleto-bay | -100 | 6500 | Paleto Bay |
| airport | -1100 | -2800 | Los Santos Airport |
| port | 1200 | -3000 | Hafen |
| groove-street | 100 | -1850 | Grove Street |
| ballas | 350 | -2000 | Ballas Territory |
| mrpd | 425 | -980 | Mission Row PD |
| vespucci | -1100 | -1500 | Vespucci |
| pillbox | 300 | -600 | Pillbox Hill |
| del-perro | -1500 | -900 | Del Perro |

## Eigene Locations hinzufügen

Um eigene Locations zur Karte hinzuzufügen:

1. Öffne `html/apps/dispatch/dispatch.js`
2. Füge deine Location zu `mapLocations` hinzu:

```javascript
const mapLocations = {
    // Bestehende Locations...
    'meine-location': { 
        gta: { x: 1234.5, y: -5678.9 }, 
        name: 'Meine Location', 
        display: null 
    }
};
```

3. Die Display-Koordinaten werden automatisch beim Laden berechnet

## Koordinaten im Spiel finden

### Methode 1: In-Game Command
```lua
RegisterCommand('getcoords', function()
    local coords = GetEntityCoords(PlayerPedId())
    print(string.format("X: %.2f, Y: %.2f, Z: %.2f", coords.x, coords.y, coords.z))
end)
```

### Methode 2: Debug-Overlay
Aktiviere das Koordinaten-Overlay in den F8 Developer Tools:
```
cl_drawcoords 1
```

## Karte anpassen

### Eigene Kartendatei verwenden

Falls Sie eine bessere/eigene GTA 5 Karte verwenden möchten:

1. Legen Sie die Kartendatei in `html/apps/dispatch/` ab (z.B. `gta5-map.png`)
2. Öffnen Sie `html/apps/dispatch/dispatch.css`
3. Ändern Sie Zeile 123:
```css
background-image: url('gta5-map.png');
```

### Koordinaten-Grenzen anpassen

Falls Ihre Karte andere Grenzen hat:

1. Öffnen Sie `html/apps/dispatch/dispatch.js`
2. Passen Sie `MAP_BOUNDS` an:
```javascript
const MAP_BOUNDS = {
    minX: -4000,  // Ihre minimale X-Koordinate
    maxX: 4000,   // Ihre maximale X-Koordinate
    minY: -4000,  // Ihre minimale Y-Koordinate
    maxY: 8000    // Ihre maximale Y-Koordinate
};
```

## Wichtige Hinweise

- **Y-Achse ist invertiert**: GTA 5 Y-Koordinaten werden für die Kartenansicht invertiert
- **Automatische Begrenzung**: Koordinaten außerhalb der Grenzen werden automatisch auf 0-100% begrenzt
- **Echtzeit-Updates**: Fahrzeugpositionen werden alle 5 Sekunden automatisch aktualisiert
- **Fallback-System**: Alte Prozent-Koordinaten werden weiterhin unterstützt

## Beispiel: Vollständiger Einsatz-Workflow

```lua
-- 1. Client erfasst Koordinaten
local coords = GetEntityCoords(PlayerPedId())

-- 2. Client sendet Einsatz zum Server
TriggerServerEvent('dispatchCalls:createAtLocation', {
    title = 'Raubüberfall',
    description = 'Bewaffneter Raubüberfall im Geschäft',
    coords = { x = coords.x, y = coords.y },
    priority = 'emergency'
})

-- 3. Server erstellt Einsatz und sendet an alle Clients
-- 4. Leitstelle zeigt Marker an korrekter Position auf der Karte
-- 5. Koordinaten werden automatisch in Kartenprozente umgerechnet
```

## Support

Bei Fragen oder Problemen:
1. Überprüfen Sie die Browser-Konsole (F12) auf Fehler
2. Aktivieren Sie Debug-Logs in FiveM (F8)
3. Stellen Sie sicher, dass die Koordinaten-Grenzen korrekt sind

