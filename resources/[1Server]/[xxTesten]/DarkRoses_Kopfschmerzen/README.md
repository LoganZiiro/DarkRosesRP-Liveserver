# DarkRoses_Kopfschmerzen - Crash Recovery System

Ein FiveM ESX Script, das Spieler nach einem Crash automatisch wieder ins Fahrzeug teleportiert, auch wenn andere Spieler weiterfahren.

## Features

- ✅ **ESX-Integration:** Startet automatisch nach `esx:playerLoaded` Event
- ✅ Automatische Erkennung wenn Spieler in Fahrzeug einsteigt
- ✅ Speichert Fahrzeugposition alle 5 Sekunden in der Datenbank
- ✅ Erkennt Crashes (Spieler verlässt nicht das Fahrzeug)
- ✅ Teleportiert Spieler nach Reconnect zurück ins Fahrzeug
- ✅ Sucht Fahrzeug im konfigurierbaren Radius
- ✅ Platziert Spieler auf ursprünglichem Sitz oder freiem Platz
- ✅ Integration mit AdvancedParking möglich
- ✅ **Mehrere Spieler im gleichen Fahrzeug werden unterstützt**
  - **Geteilte Fahrzeugposition:** Alle Spieler nutzen die gleiche Fahrzeugposition-Datenbank
  - **Individuelle Sitzplätze:** Jeder Spieler hat seinen eigenen gespeicherten Sitz
  - **Optimierte Datenbank:** Keine Redundanz bei mehreren Spielern im selben Auto

## Anforderungen

- ESX Legacy (oder neuere ESX Version)
- oxmysql
- MySQL/MariaDB Datenbank

## Installation

### 1. Datenbank einrichten

**Neuinstallation:**

Führe die `install.sql` in deiner Datenbank aus:

```sql
-- Öffne die install.sql und führe sie aus
```

**Migration von alter Version:**

Falls du bereits eine ältere Version installiert hattest, nutze stattdessen `migration.sql`:

```sql
-- Öffne die migration.sql und führe sie aus
-- Migriert automatisch die alten Daten in die neue Struktur
```

### 2. Script installieren

1. Lade den `DarkRoses_Kopfschmerzen` Ordner in dein `resources` Verzeichnis hoch
2. Füge folgende Zeile zu deiner `server.cfg` hinzu:

```cfg
ensure DarkRoses_Kopfschmerzen
```

### 3. Konfiguration anpassen

Öffne die `config.lua` und passe die Einstellungen nach Bedarf an:

```lua
Config.SaveInterval = 5000          -- Speicherintervall (5 Sekunden)
Config.SearchRadius = 1000.0        -- Suchradius in Metern
Config.Debug = true                 -- Debug-Modus
Config.RejoinDelay = 5000           -- Verzögerung nach Join (5 Sekunden)
Config.LoadWaitTime = 2000          -- Wartezeit nach Teleport (2 Sekunden)
Config.CleanupTime = 30             -- Bereinigung alter Einträge (30 Minuten)
Config.UseAdvancedParking = true    -- AdvancedParking Integration (true/false)
Config.RecoveryProtection = true    -- Schutz während Recovery (Unsichtbar + Godmode)
```

## Wie es funktioniert

### Datenbankstruktur
Das System verwendet **zwei separate Tabellen** für optimale Performance bei mehreren Spielern:

1. **`crash_recovery_vehicles`** - Speichert Fahrzeugpositionen (geteilt von allen Spielern)
   - Ein Eintrag pro Fahrzeug (Kennzeichen als PRIMARY KEY)
   - Wird von allen Spielern im gleichen Fahrzeug genutzt
   - Wird alle 5 Sekunden aktualisiert
   
2. **`crash_recovery_players`** - Speichert Spieler-Sitz-Zuordnung
   - Ein Eintrag pro Spieler (identifier als PRIMARY KEY)
   - Speichert welchen Sitz der Spieler hatte
   - Verknüpft Spieler mit Fahrzeug via Kennzeichen

### Beim Einsteigen
1. Spieler steigt in ein Fahrzeug ein
2. **Fahrzeugposition** wird in `crash_recovery_vehicles` gespeichert/aktualisiert
3. **Spieler-Sitz-Zuordnung** wird in `crash_recovery_players` gespeichert
4. Alle 5 Sekunden wird die Fahrzeugposition aktualisiert (einmal pro Fahrzeug, nicht pro Spieler!)

### Beim Aussteigen (Normal)
1. Spieler steigt aus
2. System markiert Spieler als "nicht im Fahrzeug" in `crash_recovery_players`
3. Falls letzter Spieler: Fahrzeug-Eintrag wird aus `crash_recovery_vehicles` gelöscht
4. Keine Crash Recovery nötig

### Bei Crash (mehrere Spieler möglich!)
1. Spieler disconnected während er im Fahrzeug ist
2. System behält Status "im Fahrzeug" in `crash_recovery_players`
3. Beim Reconnect:
   - Spieler spawnt normal
   - System liest Spieler-Daten aus `crash_recovery_players` (welcher Sitz)
   - System liest Fahrzeugposition aus `crash_recovery_vehicles` (wo ist das Auto)
   - **Spieler wird zur letzten Fahrzeugposition teleportiert**
   - Wartet kurz damit Entities laden (Config.LoadWaitTime)
   - Sucht Fahrzeug im Radius (Config.SearchRadius)
   - **Falls nicht gefunden: Spieler wird zurück zum Spawn teleportiert**
   - Falls gefunden: Prüft ob ursprünglicher Sitz frei ist
   - Falls besetzt: Sucht freien Platz (z.B. andere Spieler sitzen schon drin)
   - Falls kein Platz: Spieler wird zurück zum Spawn teleportiert
   - Bei Erfolg: Teleportiert Spieler ins Fahrzeug

**Beispiel mit mehreren Spielern:**
- Spieler A (Fahrer) und Spieler B (Beifahrer) fahren zusammen
- Beide crashen gleichzeitig
- Beide haben separate Einträge mit ihrem jeweiligen Sitz
- Fahrzeugposition ist nur 1x gespeichert
- Beim Reconnect werden beide auf ihre ursprünglichen Sitze gesetzt

**Datenbank-Beispiel:**
```
crash_recovery_vehicles:
+---------------+--------------+-------------------------+---------+
| vehicle_plate | vehicle_model| vehicle_coords          | heading |
+---------------+--------------+-------------------------+---------+
| ABC 123       | adder        | {"x":123,"y":456,"z":7} | 90.5    |
+---------------+--------------+-------------------------+---------+

crash_recovery_players:
+------------------+---------------+------------+---------------+
| identifier       | vehicle_plate | seat_index | is_in_vehicle |
+------------------+---------------+------------+---------------+
| license:abc123   | ABC 123       | -1         | 1             |
| license:def456   | ABC 123       | 0          | 1             |
+------------------+---------------+------------+---------------+

→ Beide Spieler teilen sich die Fahrzeugposition, aber haben individuelle Sitze!
```

## AdvancedParking Integration

Das System kann automatisch mit AdvancedParking zusammenarbeiten! 🚗

### Wie es funktioniert:

Wenn `Config.UseAdvancedParking = true` ist, nutzt das System **zwei AdvancedParking Exports**:

#### 1. Position speichern (alle 5 Sekunden):
```lua
exports["AdvancedParking"]:UpdateVehicle(vehicle)
```
→ Fahrzeug wird parallel in AdvancedParking gespeichert

#### 2. Fahrzeug finden (bei Crash Recovery):
```lua
local position = exports["AdvancedParking"]:GetVehiclePosition(plate)
```
→ Aktuelle Fahrzeugposition wird aus AdvancedParking geholt

**Vorteile:**
- ✅ Fahrzeug wird gleichzeitig in beiden Systemen gespeichert
- ✅ **Findet Fahrzeuge auch wenn sie noch nicht im Client geladen sind**
- ✅ **Nutzt immer die aktuellste Position (AdvancedParking > Datenbank)**
- ✅ Doppelte Sicherheit bei Crash Recovery
- ✅ Keine manuelle Konfiguration nötig
- ✅ Funktioniert automatisch falls AdvancedParking aktiv ist

### Crash Recovery Ablauf mit AdvancedParking:

```
1. System erkennt Crash
   ↓
2. Versucht Position über AdvancedParking zu holen
   ├─ ✅ Gefunden → Nutze AdvancedParking Position (aktuellste!)
   └─ ❌ Nicht gefunden → Nutze DB Position (Fallback)
   ↓
3. Teleportiere zur Position
   ↓
4. Suche & setze Spieler ins Fahrzeug
```

### Aktivieren/Deaktivieren:

In der `config.lua`:
```lua
Config.UseAdvancedParking = true   -- Aktiviert (Standard)
Config.UseAdvancedParking = false  -- Deaktiviert
```

**Hinweis:** Falls AdvancedParking nicht installiert ist, wird diese Funktion einfach übersprungen (kein Fehler).

## Befehle & Events

### Server Events
```lua
-- Spieler ist in Fahrzeug eingestiegen
TriggerServerEvent('darkroses_kopfschmerzen:playerEnteredVehicle', vehicleData)

-- Position aktualisieren
TriggerServerEvent('darkroses_kopfschmerzen:updateVehiclePosition', vehicleData)

-- Fahrzeug verlassen
TriggerServerEvent('darkroses_kopfschmerzen:playerLeftVehicle', vehiclePlate)

-- Spieler ist bereit für Recovery Check
TriggerServerEvent('darkroses_kopfschmerzen:playerReady')

-- Crash Recovery erfolgreich
TriggerServerEvent('darkroses_kopfschmerzen:recoverySuccess')

-- Crash Recovery fehlgeschlagen
TriggerServerEvent('darkroses_kopfschmerzen:recoveryFailed', reason)
```

### Client Events
```lua
-- Suche und betrete Fahrzeug nach Crash
TriggerClientEvent('darkroses_kopfschmerzen:searchAndEnterVehicle', source, data)
```

### Exports (Client)
```lua
-- 1. Fahrzeug speichern (wird alle 5 Sekunden aufgerufen)
exports["AdvancedParking"]:UpdateVehicle(vehicle)

-- 2. Fahrzeugposition abrufen (bei Crash Recovery)
local position = exports["AdvancedParking"]:GetVehiclePosition(plate)
```
Beide werden automatisch verwendet falls `Config.UseAdvancedParking = true`

## Teleport-Ablauf (visuell)

```
1. Spieler crashed im Fahrzeug
   ↓
2. Spieler reconnected
   ↓
3. Spieler spawnt an normaler Spawn-Position
   │
   │ [Position gespeichert]
   ↓
4. Nach 5 Sekunden: 🛡️ SCHUTZ AKTIVIERT
   │                  ├─ Spieler unsichtbar
   │                  ├─ Godmode (kein Schaden)
   │                  └─ Keine Kollisionen
   ↓
5. Teleport zur letzten Fahrzeugposition
   ↓
6. 2 Sekunden warten (Entities laden)
   ↓
7. Fahrzeug suchen im Radius
   │
   ├─→ Nicht gefunden? → Zurück zum Spawn + 🛡️ Schutz AUS ❌
   │
   └─→ Gefunden! → Sitzplatz prüfen
       │
       ├─→ Ursprünglicher Sitz frei? → Einsteigen + 🛡️ Schutz AUS ✅
       │
       ├─→ Anderer Sitz frei? → Dort einsteigen + 🛡️ Schutz AUS ✅
       │
       └─→ Kein Platz frei? → Zurück zum Spawn + 🛡️ Schutz AUS ❌
```

**Schutz während Recovery (Config.RecoveryProtection):**
- 👻 Spieler ist **unsichtbar** für andere Spieler
- 🛡️ Spieler nimmt **keinen Schaden** (Godmode)
- 🚫 Spieler hat **keine Kollisionen** (läuft durch alles durch)
- ⏱️ Schutz bleibt aktiv vom Teleport-Start bis zum erfolgreichen Einsteigen oder Abbruch

## Troubleshooting

### Spieler wird nicht ins Fahrzeug teleportiert
- **Symptom:** Spieler wird zur Fahrzeugposition teleportiert, dann zurück zum Spawn
- **Lösung:** 
  - Erhöhe `Config.SearchRadius` in der config.lua (z.B. auf 2000.0)
  - Erhöhe `Config.LoadWaitTime` (z.B. auf 3000) für langsamere Server
  - Aktiviere Debug-Modus (`Config.Debug = true`) und prüfe die Console

### Fahrzeug wird nicht gefunden
- **Ursache 1:** Fahrzeug ist despawned (zu weit weg oder zu lange her)
  - **Lösung:** Stelle sicher dass das Fahrzeug noch im Spiel existiert
  
- **Ursache 2:** Entities laden nicht schnell genug
  - **Lösung:** Erhöhe `Config.LoadWaitTime` auf 3000-5000ms
  
- **Ursache 3:** Fahrzeug ist außerhalb des Suchradius
  - **Lösung:** Erhöhe `Config.SearchRadius` auf 2000.0 oder mehr

### Spieler wird sofort zurück teleportiert
- **Symptom:** Kurzer "Blitz" an anderer Position, dann wieder am Spawn
- **Ursache:** Fahrzeug nicht rechtzeitig geladen
- **Lösung:** Erhöhe `Config.LoadWaitTime` von 2000 auf 3000-5000

### Position wird nicht gespeichert
- Prüfe ob oxmysql korrekt installiert ist
- Kontrolliere die Datenbank-Verbindung
- Prüfe die Server-Console auf Fehler
- Kontrolliere ob die Tabellen korrekt erstellt wurden

## Debug-Modus

Aktiviere den Debug-Modus in der `config.lua`:

```lua
Config.Debug = true
```

Danach werden folgende Informationen in der Console angezeigt:

**Server-Console:**
```
[DarkRoses_Kopfschmerzen] ========================================
[DarkRoses_Kopfschmerzen] CRASH RECOVERY CHECK gestartet
[DarkRoses_Kopfschmerzen] Spieler: MaxMustermann (license:abc123)
[DarkRoses_Kopfschmerzen] ========================================
[DarkRoses_Kopfschmerzen] ✓ Spieler war im Fahrzeug: ABC 123 (Sitz: -1)
[DarkRoses_Kopfschmerzen] ✓ Fahrzeugdaten gefunden: adder
[DarkRoses_Kopfschmerzen] ✓ Position: X=123.4 Y=456.7 Z=8.9
[DarkRoses_Kopfschmerzen] → Starte Crash Recovery für Spieler MaxMustermann
[DarkRoses_Kopfschmerzen] ========================================
```

**Client-Console (F8):**
```
[DarkRoses_Kopfschmerzen] ========================================
[DarkRoses_Kopfschmerzen] CRASH RECOVERY EVENT EMPFANGEN
[DarkRoses_Kopfschmerzen] Fahrzeug: ABC 123 (adder)
[DarkRoses_Kopfschmerzen] DB-Position: X=123.4 Y=456.7 Z=8.9
[DarkRoses_Kopfschmerzen] Zielsitz: -1
[DarkRoses_Kopfschmerzen] ========================================
[DarkRoses_Kopfschmerzen] Warte 5 Sekunden...
[DarkRoses_Kopfschmerzen] → Versuche Fahrzeugposition über AdvancedParking zu holen...
[DarkRoses_Kopfschmerzen] ✓ AdvancedParking Position gefunden: X=234.5 Y=567.8 Z=9.1
[DarkRoses_Kopfschmerzen] Spawn-Position gespeichert: X=0.0 Y=0.0 Z=71.0
[DarkRoses_Kopfschmerzen] → Teleportiere zur Fahrzeugposition...
[DarkRoses_Kopfschmerzen] ✓ Teleport durchgeführt
[DarkRoses_Kopfschmerzen] Warte 2 Sekunden auf Entity-Loading...
[DarkRoses_Kopfschmerzen] → Suche nach Fahrzeug im Radius von 1000.0m
[DarkRoses_Kopfschmerzen] Gefundene Fahrzeuge im Pool: 15
[DarkRoses_Kopfschmerzen] Fahrzeug gefunden! Entfernung: 5.2m
[DarkRoses_Kopfschmerzen] ✓ Spieler wurde ins Fahrzeug teleportiert (Sitz: -1)
[DarkRoses_Kopfschmerzen] ========================================
```

**Hinweis:** Falls AdvancedParking nicht verfügbar ist, wird die DB-Position verwendet.

**Mit aktiviertem Schutz:**
```
[DarkRoses_Kopfschmerzen] → Aktiviere Crash Recovery Schutz
[DarkRoses_Kopfschmerzen] ✓ Schutz aktiviert: Unsichtbar + Godmode + Keine Kollision
[... Recovery läuft ...]
[DarkRoses_Kopfschmerzen] → Deaktiviere Crash Recovery Schutz
[DarkRoses_Kopfschmerzen] ✓ Schutz deaktiviert: Spieler wieder normal
```

## Support

Bei Fragen oder Problemen:
- Prüfe die Server-Console auf Fehler
- Aktiviere Debug-Modus
- Kontrolliere die Datenbank

## Changelog

### Version 1.1.0
- ⚡ **Optimierte Datenbankstruktur für mehrere Spieler**
  - Zwei separate Tabellen: `crash_recovery_vehicles` und `crash_recovery_players`
  - Fahrzeugposition wird nur 1x pro Fahrzeug gespeichert (nicht pro Spieler)
  - Jeder Spieler hat seinen eigenen Sitz-Eintrag
  - Deutlich bessere Performance bei mehreren Spielern
- 🚀 **Verbesserter Teleport-Mechanismus**
  - Spieler wird zuerst zur Fahrzeugposition teleportiert
  - Besseres Laden von Entities in der Umgebung
  - Automatischer Rückteleport bei Fehler (Fahrzeug nicht gefunden / kein Platz)
- 🔍 **ESX Event-basierter Start**
  - Script startet erst nach `esx:playerLoaded` Event
  - Fahrzeugüberwachung wird erst nach ESX-Load aktiviert
  - Saubere Initialisierung und Cleanup bei Logout
  - Fallback-Mechanismus falls Event nicht kommt (10 Sekunden)
  - Verhindert doppelte Recovery-Versuche
- 🚗 **AdvancedParking Integration**
  - Automatischer Export-Aufruf bei Position-Updates
  - Verwendet `exports["AdvancedParking"]:UpdateVehicle(vehicle)` zum Speichern
  - Verwendet `exports["AdvancedParking"]:GetVehiclePosition(plate)` zum Finden
  - **Findet Fahrzeuge auch wenn sie nicht im Client geladen sind**
  - Nutzt immer aktuellste Position (AdvancedParking hat Vorrang vor DB)
  - Konfigurierbar über `Config.UseAdvancedParking`
  - Fehlerbehandlung falls AdvancedParking nicht verfügbar
- 🐛 **Ausführliche Debug-Ausgaben**
  - Detaillierte Logs für jeden Schritt des Crash Recovery
  - Bessere Fehlerdiagnose
  - Visuelle Fortschrittsanzeige im Spiel
  - ESX Event-Tracking
- 🛡️ **Crash Recovery Schutz**
  - Spieler ist unsichtbar während der Recovery
  - Godmode verhindert Schaden während des Teleports
  - Keine Kollisionen während der Recovery
  - Automatische Deaktivierung nach erfolgreichem Einsteigen
  - Konfigurierbar über `Config.RecoveryProtection`
- 🔧 Neue Config-Optionen: 
  - `Config.LoadWaitTime` für Entity-Ladezeit
  - `Config.UseAdvancedParking` für AdvancedParking Integration
  - `Config.RecoveryProtection` für Schutz während Recovery
- 📝 Verbesserte Dokumentation mit Datenbank-Beispielen

### Version 1.0.0
- Erste Release
- Basis Crash Recovery System
- Fahrzeug-Tracking alle 5 Sekunden
- Automatische Platzierung nach Crash
- Multi-Spieler Support im selben Fahrzeug

## Lizenz

Dieses Script wurde für DarkRosesRP entwickelt.

## Credits

Entwickelt für DarkRosesRP Server

