# 🚗 DarkRoses Job Garage System

Ein umfassendes Garagen-System für FiveM ESX Server mit OX_Target und OX_Lib Integration.

## ✨ Features

- **OX_Target Integration**: Interaktion mit Garagen über OX_Target
- **OX_Lib Menüs**: Moderne und benutzerfreundliche Menüs
- **Automatisches Einparken**: Fahrzeuge werden nach 2 Stunden Inaktivität automatisch eingeparkt
- **Intelligentes Tracking**: Verfolgt die letzte Interaktion mit jedem Fahrzeug
- **Vollständige Fahrzeug-Persistenz**: 
  - Sprit-Stand wird gespeichert/wiederhergestellt
  - Fahrzeug-Schäden und Beulen bleiben erhalten
- **Schlüssel-System**: Nur Spieler mit Fahrzeugschlüssel können ein-/ausparken
- **Mehrere Spawn-Punkte**: Bis zu 2 Spawn-Punkte pro Garage mit automatischer Auswahl
- **Job-basierte Zugangskontrolle**: Garagen können auf bestimmte Jobs beschränkt werden
- **Fahrzeug-Whitelist**: Kontrolliere welche Fahrzeuge eingeparkt werden dürfen
- **Admin-Menü**: Ingame-Verwaltung von Garagen ohne Server-Neustart
- **Anpassbarer Radius**: Stelle ein, wie weit Fahrzeuge für das Einparken erkannt werden
- **Blip-System**: Automatische Map-Marker für Garagen
- **Datenbank-Persistenz**: Alle Fahrzeuge und Garagen werden in der Datenbank gespeichert
- **Mehrsprachigkeit**: Deutsch und Englisch (weitere Sprachen einfach hinzufügbar)

## 📋 Voraussetzungen

- **ESX Legacy** (neueste Version)
- **oxmysql** 
- **ox_lib**
- **ox_target**
- **DarkRoses_Gasstation** (für Sprit-System)
- **VehicleDeformation** (für Schaden-Speicherung) - [Download](https://github.com/kiminaze/kimi_vehicledeformation)
- **VehicleKeyChain** (für Schlüssel-System) - [Dokumentation](https://docs.kiminaze.de/scripts/vehiclekeychain)

## 🔧 Installation

### 1. Ressource installieren

1. Lade das Script in deinen `resources` Ordner
2. Benenne es in `DarkRoses_JobGarage` um (falls anders benannt)

### 2. Datenbank einrichten

Führe die SQL-Datei aus:
```sql
-- Führe sql/install.sql in deiner Datenbank aus
```

Die Datei erstellt drei Tabellen:
- `darkroses_garage_vehicles` - Gespeicherte Fahrzeuge
- `darkroses_garages` - Benutzerdefinierte Garagen
- `darkroses_garage_tracking` - Fahrzeug-Tracking für Auto-Park

### 3. Server.cfg anpassen

Füge in deine `server.cfg` hinzu:
```cfg
ensure DarkRoses_JobGarage
```

**Wichtig**: Stelle sicher, dass die Dependencies vorher geladen werden:
```cfg
ensure es_extended
ensure oxmysql
ensure ox_lib
ensure ox_target
ensure DarkRoses_Gasstation
ensure VehicleDeformation
ensure VehicleKeyChain
ensure DarkRoses_JobGarage
```

### 4. Config anpassen

Öffne `config.lua` und passe die Einstellungen an:

```lua
Config.ParkingTimeout = 7200 -- 2 Stunden in Sekunden
Config.DefaultRadius = 50.0 -- Standard-Radius für Fahrzeug-Erkennung
Config.CheckInterval = 60000 -- Prüfung alle 60 Sekunden

-- Admin-Gruppen die Zugriff auf Admin-Menü haben
Config.AdminGroups = {
    'admin',
    'superadmin'
}
```

## 🎮 Nutzung

### Für Spieler

#### Garage öffnen
1. Gehe zu einer Garage (erkennbar am Blip auf der Karte)
2. Drücke die OX_Target Taste (standardmäßig linke Alt)
3. Wähle "Garage öffnen"
4. Wähle ein Fahrzeug zum Ausparken

#### Fahrzeug einparken
**Methode 1**: Über Target
1. Steige in dein Fahrzeug
2. Fahre zur Garage
3. Drücke die OX_Target Taste
4. Wähle "Fahrzeug einparken"

**Methode 2**: Automatisch
- Lasse dein Fahrzeug einfach stehen
- Wenn 2 Stunden lang niemand einsteigt, wird es automatisch eingeparkt

**Wichtig**: Du benötigst einen **Fahrzeugschlüssel** um ein-/auszuparken!

#### Was wird gespeichert?
Beim Einparken wird der **komplette Fahrzeugzustand** gespeichert:
- ✅ **Sprit-Stand** - Dein Tank bleibt wie er war
- ✅ **Fahrzeug-Schäden** - Beulen, Dellen und Kratzer bleiben erhalten
- ✅ **Fahrzeug-Eigenschaften** - Farbe, Tuning, Extras, etc.
- ✅ **Motor-Zustand** - Motorschaden bleibt gespeichert

#### Schlüssel-System
- Nur Spieler mit einem **Fahrzeugschlüssel** können Fahrzeuge ein-/ausparken
- Schlüssel können an andere Spieler weitergegeben werden
- Mehrere Spieler können Zugriff auf dasselbe Fahrzeug haben

### Für Admins

#### Admin-Menü öffnen
```
/garageadmin
```

#### Neue Garage erstellen
1. Öffne das Admin-Menü mit `/garageadmin`
2. Wähle "Neue Garage erstellen"
3. Fülle das Formular aus:
   - **Garage-Name**: Eindeutiger Name ohne Leerzeichen (z.B. `lspd_garage`)
   - **Garage-Beschriftung**: Anzeigename (z.B. `LSPD Garage`)
   - **Radius**: Wie weit Fahrzeuge erkannt werden (Standard: 50.0)
   - **Einpark-Zeit**: Zeit in Sekunden bis Auto-Park (Standard: 7200 = 2 Stunden)
   - **Erlaubte Jobs**: Jobs mit Zugriff, getrennt durch Komma (z.B. `police,sheriff`)
   - **Erlaubte Fahrzeuge**: Fahrzeuge die eingeparkt werden dürfen (z.B. `police,police2`)

4. Die Garage wird an deiner aktuellen Position erstellt
5. Spawn-Punkte werden automatisch vor dir gesetzt

#### Garage bearbeiten
1. Öffne das Admin-Menü
2. Wähle die Garage die du bearbeiten möchtest
3. Wähle "Garage bearbeiten"
4. Ändere die gewünschten Werte

#### Garage löschen
1. Öffne das Admin-Menü
2. Wähle die Garage die du löschen möchtest
3. Wähle "Garage löschen"
4. Bestätige die Löschung

**Hinweis**: Nur Custom-Garagen (aus der Datenbank) können gelöscht werden. Config-Garagen müssen in der `config.lua` bearbeitet werden.

## 🌍 Mehrsprachigkeit

Das Script unterstützt mehrere Sprachen. Alle Texte sind in separaten Dateien im `locales/` Ordner:

- **Deutsch**: `locales/de.lua`
- **Englisch**: `locales/en.lua`

### Sprache ändern

Öffne `config.lua` und ändere:
```lua
Config.Locale = 'de'  -- Für Deutsch
-- oder
Config.Locale = 'en'  -- Für Englisch
```

### Eigene Sprache hinzufügen

1. Kopiere `locales/de.lua` zu `locales/[deine_sprache].lua`
2. Übersetze alle Texte
3. Setze in `config.lua`: `Config.Locale = '[deine_sprache]'`
4. Server neustarten

📖 **Detaillierte Anleitung**: Siehe [LOCALES.md](LOCALES.md) für eine vollständige Liste aller Übersetzungsschlüssel und Beispiele.

## 🛠️ Konfiguration

### Garagen in Config.lua

Beispiel einer Garagen-Konfiguration:

```lua
Config.Garages = {
    ['police'] = {
        label = 'Polizei Garage',
        coords = vector3(452.6, -1017.4, 28.4),
        heading = 90.0,
        radius = 50.0,
        parkingTimeout = 7200,
        allowedJobs = {'police'},
        allowedVehicles = {
            'police',
            'police2',
            'police3',
            'policeb'
        },
        spawnPoints = {
            {coords = vector3(454.6, -1017.4, 28.4), heading = 90.0},
            {coords = vector3(454.6, -1020.4, 28.4), heading = 90.0}
        },
        blip = {
            enabled = true,
            sprite = 357,
            color = 29,
            scale = 0.8
        }
    }
}
```

### Koordinaten finden

Nutze den Command:
```
/getcoords
```

Die Koordinaten werden in der F8-Konsole angezeigt.

## 📊 Datenbank-Struktur

### darkroses_garage_vehicles
Speichert alle eingeparkten Fahrzeuge
- `id`: Eindeutige ID
- `owner`: Spieler-Identifier
- `plate`: Kennzeichen
- `vehicle`: Fahrzeugmodell
- `garage`: Garagen-Name
- `state`: 0 = eingeparkt, 1 = ausgeparkt
- `stored_time`: Zeitpunkt des Einparkens
- `vehicle_data`: JSON mit Fahrzeug-Properties

### darkroses_garages
Speichert Custom-Garagen (über Admin-Menü erstellt)
- `id`: Eindeutige ID
- `name`: Garagen-Name
- `label`: Anzeigename
- `coords`: JSON mit Koordinaten
- `heading`: Spawn-Richtung
- `radius`: Erkennungsradius
- `parking_timeout`: Zeit bis Auto-Park
- `allowed_jobs`: JSON mit erlaubten Jobs
- `allowed_vehicles`: JSON mit erlaubten Fahrzeugen
- `spawn_points`: JSON mit Spawn-Punkten
- `blip_*`: Blip-Konfiguration

### darkroses_garage_tracking
Temporäres Tracking für ausgeparkte Fahrzeuge
- `id`: Eindeutige ID
- `plate`: Kennzeichen
- `owner`: Spieler-Identifier
- `garage`: Garagen-Name
- `spawn_time`: Zeitpunkt des Ausparkens
- `last_interaction`: Letzte Interaktion (Einstieg)
- `vehicle_data`: JSON mit Fahrzeug-Properties

## 🔍 Troubleshooting

### Fahrzeuge verschwinden sofort
- Prüfe ob `Config.ParkingTimeout` richtig gesetzt ist
- Prüfe Server-Console auf Fehler
- Stelle sicher dass oxmysql korrekt konfiguriert ist

### Keine Garagen sichtbar
- Stelle sicher dass du den richtigen Job hast
- Prüfe ob `allowedJobs` in der Config richtig gesetzt ist
- Prüfe ob ox_target korrekt läuft

### Admin-Menü funktioniert nicht
- Prüfe ob deine Gruppe in `Config.AdminGroups` eingetragen ist
- Prüfe deine ESX-Gruppe mit `/getgroup` (falls verfügbar)

### Spawn-Punkt immer besetzt
- Erhöhe die Anzahl der Spawn-Punkte in der Config
- Vergrößere den Abstand zwischen den Spawn-Punkten
- Prüfe ob Fahrzeuge korrekt gelöscht werden

## 🎨 Anpassungen

### Texte ändern
Alle Texte befinden sich in den Dateien im `locales/` Ordner:

**Deutsch** (`locales/de.lua`):
```lua
Locales['de'] = {
    ['open_garage'] = 'Garage öffnen',
    ['store_vehicle'] = 'Fahrzeug einparken',
    -- ... weitere Texte
}
```

**Englisch** (`locales/en.lua`):
```lua
Locales['en'] = {
    ['open_garage'] = 'Open Garage',
    ['store_vehicle'] = 'Store Vehicle',
    -- ... weitere Texte
}
```

### Blip-Icons ändern
Ändere die Blip-Einstellungen in der Garagen-Config:

```lua
blip = {
    enabled = true,
    sprite = 357,  -- Blip-Icon (siehe FiveM docs)
    color = 29,    -- Blip-Farbe
    scale = 0.8    -- Blip-Größe
}
```

Alle Blip-IDs: https://docs.fivem.net/docs/game-references/blips/

## 📝 Support

Bei Problemen oder Fragen:
1. Prüfe die Server-Console auf Fehler
2. Prüfe die F8-Console auf Client-Fehler
3. Stelle sicher dass alle Dependencies installiert sind
4. Prüfe ob die Datenbank-Tabellen korrekt erstellt wurden

## 📜 Lizenz

Dieses Script wurde für DarkRoses RP entwickelt.

## 🔄 Updates

### Version 1.0.0
- Initiales Release
- OX_Target & OX_Lib Integration
- Automatisches Einparken nach 2 Stunden
- Admin-Menü zur Verwaltung
- Mehrere Spawn-Punkte
- Job- und Fahrzeug-basierte Zugriffskontrolle

---

**Entwickelt mit ❤️ für die FiveM Community**

