# DarkRoses Polizeisystem - Komplett Überarbeitet

## Übersicht

Das DarkRoses Polizeisystem wurde komplett überarbeitet und erweitert mit neuen Features für eine realistischere und funktionalere Polizeiarbeit.

## Neue Features

### 1. 🚨 Leitstelle (Dispatch)
- **Los Santos Karte**: Interaktive Karte mit Standort-bedingten Einsätzen
- **Einsatzverwaltung**: Erstellen, verwalten und verfolgen von Polizeieinsätzen
- **Prioritätsstufen**: Niedrig, Normal, Hoch, Notfall
- **Dispatch Export**: Export von aktiven Einsätzen und Fahrzeug-Status
- **Echtzeit-Updates**: Live-Updates aller Einsätze

### 2. 🚔 Streifeneinteilung (Patrol Management)
- **Admin-Funktionen**: Administratoren können neue Streifen erstellen
- **Streifenbeitritt**: Benutzer können sich zu verfügbaren Streifen hinzufügen
- **Rollen-System**: Fahrer, Beifahrer, Streifenführer
- **Status-Management**: Verfügbar, Beschäftigt, Pause
- **Schicht-System**: Früh-, Spät-, Nachtschicht und flexibel

### 3. 📍 Fahrzeug-Tracking
- **Echtzeit-Position**: Fahrzeugpositionen werden alle 5 Sekunden aktualisiert
- **Karten-Integration**: Fahrzeuge werden auf der Leitstellen-Karte angezeigt
- **Status-Updates**: Verfügbar, Beschäftigt, Offline
- **Polizeifahrzeug-Erkennung**: Nur Polizeifahrzeuge werden getrackt

### 4. 📝 Erweiterte Notizen
- **Kategorien**: Einsatz, Vernehmung, Beobachtung, Verwaltung, Sonstiges
- **Benutzer-spezifisch**: Jeder Benutzer sieht nur seine eigenen Notizen
- **CRUD-Operationen**: Erstellen, Lesen, Aktualisieren, Löschen

## Installation

1. **Resource in den Server-Ordner kopieren**
2. **fxmanifest.lua überprüfen** - alle neuen Dateien sind bereits enthalten
3. **Resource starten**: `start DarkRoses_MDT`
4. **Commands testen**:
   - `/police` - Polizeisystem öffnen
   - `/toggle_tracking` - Fahrzeug-Tracking ein/aus (F7)

## Datenbankstruktur

### Neue Datenbankdateien:
- `database/dispatch_calls.json` - Einsätze
- `database/patrol_units.json` - Streifeneinheiten
- `database/vehicle_positions.json` - Fahrzeugpositionen
- `database/dispatch_settings.json` - Leitstellen-Einstellungen

## Benutzerrollen

### Admin
- Kann neue Streifen erstellen
- Kann Admin-Codes verwalten
- Kann App-Status verwalten
- Vollzugriff auf alle Funktionen

### User (Beamter)
- Kann sich zu Streifen hinzufügen/entfernen
- Kann Einsätze erstellen und bearbeiten
- Kann eigene Notizen verwalten
- Kann Fahrzeug-Tracking verwenden

## Commands & Keybinds

### Commands:
- `/police` - Polizeisystem öffnen
- `/toggle_tracking` - Fahrzeug-Tracking ein/aus

### Keybinds:
- `F6` - Polizeisystem öffnen
- `F7` - Fahrzeug-Tracking umschalten

## API & Exports

### Client Exports:
```lua
-- Fahrzeug-Tracking
exports['DarkRoses_MDT']:startVehicleTracking()
exports['DarkRoses_MDT']:stopVehicleTracking()
exports['DarkRoses_MDT']:isTrackingActive()
exports['DarkRoses_MDT']:getTrackedVehicles()

-- Polizeisystem
exports['DarkRoses_MDT']:openPoliceSystem()
exports['DarkRoses_MDT']:isPoliceUser()
```

### Server Exports:
```lua
-- Polizei-Notizen
exports['DarkRoses_MDT']:getPoliceNotes()
exports['DarkRoses_MDT']:createPoliceNote(title, category, content, priority, author)
exports['DarkRoses_MDT']:deletePoliceNote(noteId)

-- Dispatch/Leitstelle
exports['DarkRoses_MDT']:getDispatchCalls()
exports['DarkRoses_MDT']:createDispatchCall(title, description, location, priority, assignedUnit, author)

-- Streifeneinteilung
exports['DarkRoses_MDT']:getPatrolUnits()
exports['DarkRoses_MDT']:createPatrolUnit(name, vehicle, area, shift, description, author)

-- Fahrzeug-Tracking
exports['DarkRoses_MDT']:getVehiclePositions()
exports['DarkRoses_MDT']:updateVehiclePosition(vehicleId, position, status, officer)
```

## Technische Details

### Fahrzeug-Tracking:
- Update-Intervall: 5 Sekunden
- Unterstützte Fahrzeuge: Alle Polizeifahrzeuge (POLICE, POLICE2, etc.)
- Koordinaten-System: Los Santos Map-Bounds (-4000 bis 4000)
- Status-Erkennung: Verfügbar, Beschäftigt, Offline

### Echtzeit-Updates:
- Alle Änderungen werden sofort an alle Clients übertragen
- Server-Events für Live-Updates
- Optimierte Datenbankstruktur für Performance

### Sicherheit:
- Benutzer-Authentifizierung über Tablet-Session
- Rollenbasierte Berechtigung
- Input-Validierung auf Client und Server
- SQL-Injection Schutz durch JSON-Storage

## Fehlerbehebung

### Häufige Probleme:

1. **Fahrzeug-Tracking funktioniert nicht**:
   - Prüfen ob in Polizeifahrzeug
   - Command `/toggle_tracking` verwenden
   - F7 Keybind testen

2. **Leitstelle zeigt keine Karte**:
   - Browser-Konsole auf Fehler prüfen
   - JavaScript-Dateien im fxmanifest.lua prüfen

3. **Streifeneinteilung nicht verfügbar**:
   - Admin-Rolle prüfen
   - Login-Status überprüfen

4. **Positionen werden nicht aktualisiert**:
   - Server-Console auf Fehler prüfen
   - Datenbank-Berechtigung prüfen

## Performance-Optimierungen

- **Lazy Loading**: Apps werden nur geladen wenn benötigt
- **Caching**: Häufig verwendete Daten werden gecacht
- **Batch-Updates**: Mehrere Updates werden gebündelt
- **Optimierte Queries**: Minimale Datenbankzugriffe

## Zukünftige Erweiterungen

- **Voice-Integration**: Radio-System Integration
- **Weitere Karten**: Andere Städte/Areale
- **Statistiken**: Detaillierte Einsatz-Statistiken
- **Mobile App**: Companion App für Smartphones
- **AI-Integration**: Automatische Einsatz-Zuweisung

## Support

Bei Problemen oder Fragen:
1. Console-Logs prüfen
2. Datenbank-Dateien überprüfen
3. Resource-Neustart versuchen
4. GitHub Issues erstellen

## Changelog

### Version 2.0.0 (Aktuell)
- ✅ Leitstellen-App mit interaktiver Karte
- ✅ Streifeneinteilung mit Admin-Funktionen
- ✅ Fahrzeug-Tracking alle 5 Sekunden
- ✅ Erweiterte Fehlerbehandlung
- ✅ Verbesserte Benutzeroberfläche
- ✅ Performance-Optimierungen

### Version 1.0.0 (Vorher)
- ✅ Basis Polizeisystem
- ✅ Notizen-Funktion
- ✅ Login/Register System
