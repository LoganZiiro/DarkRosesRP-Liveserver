# DarkRoses MapBuilder

Ein FiveM Ingame Mapper mit Item-System und Object Gizmo Integration.

## Features

- **Item-basiertes System**: Mapper wird über Items aktiviert
- **Flexible Konfiguration**: 
  - Gruppierte Items (ein Item = mehrere Props)
  - Einzelne Items (ein Item = ein Prop)
- **Object Gizmo Integration**: Vollständige Integration mit object_gyzmo
- **Map Management**: Speichern, Laden und Teilen von Maps
- **Moderne UI**: Responsive und benutzerfreundliche Oberfläche

## Installation

1. Kopiere den Ordner in dein `resources` Verzeichnis
2. Füge `ensure DarkRoses_MapBuilder` zu deiner `server.cfg` hinzu
3. Stelle sicher, dass `object_gyzmo` installiert und gestartet ist
4. Stelle sicher, dass entweder ESX oder QBCore läuft (für Item-System)

## Konfiguration

### Items hinzufügen

Öffne `config.lua` und füge deine Items hinzu:

```lua
-- Gruppierte Items (ein Item = mehrere Props)
['dein_item'] = {
    name = 'Dein Item Name',
    type = 'group',
    props = {
        'prop_model_1',
        'prop_model_2',
        'prop_model_3'
    }
},

-- Einzelne Items (ein Item = ein Prop)
['dein_einzelnes_item'] = {
    name = 'Dein Einzelnes Item',
    type = 'single',
    prop = 'prop_model'
}
```

### Item-System Integration

Das System macht die Items direkt in ESX und QBCore nutzbar. Die Items werden automatisch erkannt und öffnen den Mapper.

#### ESX Integration

1. **Füge die Items zu deiner `items.sql` hinzu:**
```sql
INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
('ramp', 'Rampen', 1000, 0, 1),
('barrier', 'Barrieren', 500, 0, 1),
('cone', 'Kegel', 200, 0, 1),
('single_ramp', 'Ramp 01', 1000, 0, 1),
('single_barrier', 'Barriere 01', 500, 0, 1),
('single_cone', 'Kegel 01', 200, 0, 1);
```

2. **Die Items sind automatisch nutzbar** - kein weiterer Code erforderlich!

#### QBCore Integration

1. **Füge die Items zu deiner `qb-core/shared/items.lua` hinzu:**
```lua
['ramp'] = {
    ['name'] = 'ramp',
    ['label'] = 'Rampen',
    ['weight'] = 1000,
    ['type'] = 'item',
    ['image'] = 'ramp.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Ein Set verschiedener Rampen für den MapBuilder'
},
```

2. **Die Items sind automatisch nutzbar** - kein weiterer Code erforderlich!

## Verwendung

### Item-Use System

Das System erkennt automatisch, wenn ein MapBuilder-Item verwendet wird und öffnet den Mapper:

- **ESX**: Item im Inventar verwenden → Mapper öffnet sich automatisch
- **QBCore**: Item im Inventar verwenden → Mapper öffnet sich automatisch
- **Universell**: Funktioniert mit den meisten Inventar-Systemen

### Commands

- `/mapper [itemname]` - Mapper mit spezifischem Item öffnen
- `/mapper` - Mapper ohne Item öffnen (zeigt Hilfe)
- `/gizmo [id]` - Gizmo für bereits platziertes Objekt aktivieren
- `/gizmo` - Alle platzierten Objekte anzeigen

### Steuerung

#### Elegantes Interface
- **Pfeiltasten ↑↓**: Menü-Navigation
- **Enter**: Auswahl bestätigen
- **ESC**: Menü schließen/Zurück
- **E**: Objekt platzieren (während des Mappings)
- **ESC**: Mapping abbrechen

#### Object Gizmo Controls
Das Gizmo macht alles selbst - wir aktivieren es nur und speichern die Koordinaten:
- **W**: Translate Mode (Position ändern)
- **R**: Rotate Mode (Rotation ändern)
- **S**: Scale Mode (Größe ändern)
- **Q**: Relative/World Mode wechseln
- **LAlt**: Snap To Ground
- **Enter**: Bearbeitung beenden und speichern

### Map Management

- **Speichern**: Gib einen Namen ein und klicke "Speichern"
- **Laden**: Gib einen Namen ein und klicke "Laden"
- **Teilen**: Maps können mit anderen Spielern geteilt werden

## Abhängigkeiten

- `object_gizmo` - Für die Objekt-Manipulation ([GitHub](https://github.com/DemiAutomatic/object_gizmo))
- `es_extended` ODER `qb-core` - Für das Item-System
- FiveM Server (Build 2944+)

**Keine weiteren Dependencies erforderlich!** Das System verwendet nur FiveM's eingebaute Funktionen.

## Admin Commands

- `mapbuilder_admin list` - Alle gespeicherten Maps anzeigen
- `mapbuilder_admin delete [mapname]` - Map löschen

## Konfigurationsoptionen

### Mapper Einstellungen
- `key`: Taste zum Öffnen des Mappers
- `maxDistance`: Maximale Distanz für Prop Platzierung
- `gridSize`: Grid Größe für Snap-to-Grid
- `enableSnap`: Snap-to-Grid aktivieren
- `enableRotation`: Rotation aktivieren
- `enableScaling`: Skalierung aktivieren

### UI Einstellungen
- `position`: UI Position
- `width/height`: UI Größe
- `showPreview`: Preview anzeigen
- `previewSize`: Preview Größe

### Speicher Einstellungen
- `maxMaps`: Maximale Anzahl gespeicherter Maps
- `autoSave`: Automatisches Speichern
- `saveInterval`: Speicher-Intervall

## Support

Bei Problemen oder Fragen, erstelle ein Issue oder kontaktiere das DarkRosesRP Team.

## Lizenz

Dieses Script ist für den DarkRosesRP Server entwickelt worden.
