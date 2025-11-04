# DarkRoses Storage System

Ein umfangreiches Lagersystem für FiveM ESX Server mit TGIANN Inventory Integration.

## Features

✅ **Lagermiete mit wöchentlicher Zahlung**
- Miete kann für bis zu 4 Wochen im Voraus bezahlt werden
- Verschiedene Lagergrößen wählbar

✅ **Sicherheit**
- Passwortgeschützter Zugang
- 6-stellige Schließfachnummer für Zugriff durch andere Personen
- Passwort jederzeit änderbar

✅ **Anonymisierung**
- Lager können anonymisiert werden (Name wird geschwärzt)
- Schützt vor Polizei-Durchsuchungen
- Cooldown von 2 Tagen zwischen Anonymisierungen
- Kostet extra Geld

✅ **Verwaltung**
- 4 verschiedene Standorte (konfigurierbar)
- 4 verschiedene Lagergrößen (konfigurierbar)
- Übersicht über alle eigenen Lager
- Zugriffsprotokolle

✅ **Integration**
- TGIANN Inventory Support
- ox_lib für moderne UI
- ox_target für Interaktion
- ESX Framework
- oxmysql für Datenbank

## Installation

### 1. Abhängigkeiten

Stelle sicher, dass folgende Ressourcen installiert sind:
- `es_extended` (ESX Framework)
- `oxmysql` (MySQL Wrapper)
- `ox_lib` (UI Library)
- `ox_target` (Target System)
- `tgiann-inventory` (Inventory System)

### 2. Datenbank

Führe die `database.sql` in deiner MySQL Datenbank aus:

```sql
source database.sql
```

Oder importiere die Datei über phpMyAdmin/HeidiSQL.

### 3. Resource Installation

1. Kopiere den Ordner `DarkRoses_StorageSystem` in deinen `resources` Ordner
2. Füge folgende Zeile in deine `server.cfg` ein:

```
ensure DarkRoses_StorageSystem
```

3. Starte deinen Server neu

## 🌍 Multi-Language Support

Das System unterstützt mehrere Sprachen:
- **Deutsch** (`de`)
- **English** (`en`)

Ändere die Sprache in der `config.lua`:

```lua
Config.Locale = 'de'  -- oder 'en' für Englisch
```

### Eigene Übersetzung hinzufügen

1. Erstelle eine neue Datei in `locales/` z.B. `fr.lua`
2. Kopiere die Struktur von `de.lua` oder `en.lua`
3. Übersetze alle Texte
4. Ändere `Config.Locale` auf deine neue Sprache

Mehr Informationen: Siehe `TRANSLATION_GUIDE.md`

## Konfiguration

Alle Einstellungen findest du in der `config.lua`:

### Standorte anpassen

```lua
Config.StorageLocations = {
    {
        name = "Dein Standort",
        coords = vector3(x, y, z),
        -- ... weitere Einstellungen
    }
}
```

### Lagergrößen anpassen

```lua
Config.StorageSizes = {
    {
        name = "Klein",
        slots = 25,
        weight = 50000, -- in Gramm
        pricePerWeek = 5000,
        label = "Kleines Lager (25 Slots, 50kg)"
    }
}
```

### Preise und Cooldowns

```lua
Config.MaxWeeksAdvance = 4              -- Maximale Wochen im Voraus
Config.AnonymizeCost = 10000            -- Kosten für Anonymisierung
Config.AnonymizeCooldown = 48           -- Cooldown in Stunden
Config.DeleteAfterExpiredDays = 7       -- Löschung nach X Tagen
```

## Nutzung

### Lager mieten

1. Gehe zu einem der 4 Lagerstandorte (Markierungen auf der Map)
2. Schaue auf die Interaktionszone (ox_target)
3. Wähle "Lager verwalten"
4. Wähle "Neues Lager mieten"
4. Wähle eine Lagergröße
5. Wähle die Anzahl der Wochen (1-4)
6. Setze ein Passwort
7. Du erhältst eine 6-stellige Schließfachnummer

### Lager öffnen

1. Gehe zu einem Lagerstandort
2. Nutze ox_target "Lager verwalten"
3. Wähle "Lager öffnen"
4. Gib deine Schließfachnummer ein
5. Gib dein Passwort ein
6. Das Lager öffnet sich

### Lager verwalten

1. Gehe zu einem Lagerstandort
2. Nutze ox_target "Lager verwalten"
3. Wähle "Meine Lager verwalten"
4. Wähle ein Lager aus
5. Verfügbare Optionen:
   - Miete verlängern
   - Passwort ändern
   - Anonymisieren/De-anonymisieren

### Zugriff für andere Personen

Andere Spieler können auf dein Lager zugreifen, wenn sie:
- Deine 6-stellige Schließfachnummer haben
- Dein Passwort kennen

## Sicherheitsfeatures

### Passwortschutz
- Passwörter werden gehasht gespeichert
- Jederzeit änderbar
- Minimum 4 Zeichen

### Anonymisierung
- Kostet 10.000€ pro Aktivierung
- 48 Stunden Cooldown
- Name wird als "███████" angezeigt
- Schützt vor Identifizierung
- Anonyme Lager sind vor Behördenzugriff geschützt

### Behördenzugriff
- Konfigurierbare Jobs können ohne Passwort auf Lager zugreifen
- Nur bei nicht-anonymisierten Lagern möglich
- Normaler Zugriff über "Lager öffnen" - Passwort wird immer abgefragt
- Separates Behörden-Menü für erweiterte Funktionen:
  - Übersicht: Alle nicht-anonymen Lager anzeigen
  - Sperrfunktion: Lager temporär für normale Nutzer sperren
- Besitzer erhält Benachrichtigung nur bei Zugriff ohne Passwort
- Zeigt Name und Job des Zugreifenden an
- Standardmäßig aktiviert für: Polizei, Rettungsdienst

### Zugriffsprotokolle
- Jede Aktion wird protokolliert
- Nachverfolgbar in der Datenbank
- Tabelle: `darkroses_storage_access_log`
- Behördenzugriffe werden speziell markiert

## Automatische Verwaltung

### Mietablauf
- Warnung 2 Tage vor Ablauf
- Lager wird 7 Tage nach Ablauf gelöscht
- Automatische Bereinigung jede Stunde

### Inventory Registrierung
- Alle Lager werden beim Start registriert
- Automatische Integration mit TGIANN Inventory

## TGIANN Inventory Integration

Das System nutzt folgende TGIANN Inventory Exports:

```lua
-- Stash registrieren
exports['tgiann-inventory']:RegisterStash(stashId, slots, weight)

-- Stash öffnen
exports['tgiann-inventory']:OpenStash(source, stashId)
```

Weitere Informationen: https://docs.tgiann.com/scripts/tgiann-inventory/exports

## Befehle

Es gibt keine Chat-Befehle. Alle Interaktionen erfolgen über ox_target an den konfigurierten Standorten.

## Support

Bei Problemen oder Fragen:
1. Überprüfe die `server console` auf Fehler
2. Überprüfe die `F8 console` (client) auf Fehler
3. Stelle sicher, dass alle Abhängigkeiten installiert sind
4. Überprüfe die Datenbank-Verbindung

## Datenbank Update

Für bestehende Installationen führe folgendes SQL aus:

```sql
ALTER TABLE `darkroses_storage` 
ADD COLUMN `is_locked` TINYINT(1) NOT NULL DEFAULT 0 AFTER `last_anonymize`,
ADD COLUMN `locked_by` VARCHAR(100) NULL DEFAULT NULL AFTER `is_locked`,
ADD COLUMN `locked_at` TIMESTAMP NULL DEFAULT NULL AFTER `locked_by`,
ADD COLUMN `lock_reason` VARCHAR(255) NULL DEFAULT NULL AFTER `locked_at`;
```

## Changelog

### Version 1.1.0
- Behörden-Menü für erweiterte Funktionen
- Übersicht aller nicht-anonymen Lager für Behörden
- Temporäre Sperrfunktion für Lager
- Behörden nutzen normales "Lager öffnen" mit Passwort
- Benachrichtigung nur bei Behördenzugriff ohne Passwort
- Verbesserte Sicherheitsmechanismen

### Version 1.0.0
- Erste Release
- Grundlegende Lagerverwaltung
- Passwortschutz
- Anonymisierung
- 4 Standorte
- 4 Lagergrößen
- TGIANN Inventory Integration
- ox_lib UI
- ox_target Interaktion
- Multi-Language Support (DE/EN)

## Credits

- **Entwickelt für:** DarkRoses RP
- **Framework:** ESX
- **Inventory System:** TGIANN Inventory
- **UI Library:** ox_lib

## Lizenz

Dieses Script wurde für DarkRoses RP entwickelt und ist für private Nutzung bestimmt.

