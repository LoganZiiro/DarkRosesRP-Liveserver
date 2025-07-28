# ESX Persistent Vehicle Rental System v2.0

Eine vollständige FiveM ESX Resource für **persistente** Fahrzeugvermietung mit Datenbank-Integration, mehrtägigen Mieten und Server-Restart-Sicherheit.

## 🚀 Neue Features v2.0

✅ **Server-Restart sicher**: Mieten überleben Server-Neustarts  
✅ **Persistente Datenbank**: MySQL Integration für dauerhafte Speicherung  
✅ **Mehrtägige Mieten**: Funktioniert auch über mehrere Tage hinweg  
✅ **Player Reconnect**: Spieler finden ihre Miete nach Wiederverbindung  
✅ **Automatische Bereinigung**: Abgelaufene Mieten werden automatisch entfernt  
✅ **Ein-/Auspark-System**: Nur ein Fahrzeug gleichzeitig ausgeparkt  
✅ **Erweiterte Admin-Tools**: Bessere Übersicht und Verwaltung  

## 📋 Features

✅ **Mehrere Rental-Shops** mit konfigurierbaren Standorten  
✅ **Führerschein-Überprüfung** (optional pro Shop)  
✅ **MV-Kennzeichen** (MV XXXX Format für Mietfahrzeuge)  
✅ **Kautionssystem** mit automatischer Schadensberechnung  
✅ **NativeUI Menüs** für intuitive Bedienung  
✅ **VehicleKeyChain Integration** für Schlüsselverwaltung  
✅ **Schadenserkennung** basierend auf Motor- und Karosseriezustand  
✅ **Bargeld & Bankkarten-Bezahlung**  
✅ **Vollständige ESX Integration**  

## 🛠️ Installation

### 1. **Datenbank Setup**
Führe die `install.sql` in deiner ESX Datenbank aus:
```sql
-- Siehe install.sql Datei
```

### 2. **Resource Installation**
1. **Ordner erstellen**: `esx_vehicle_rental` in deinem `resources` Verzeichnis
2. **Dateien kopieren**: Alle Dateien in den Resource-Ordner
3. **Dependencies prüfen**: Stelle sicher dass alle benötigten Resources installiert sind

### 3. **Dependencies**
Diese Resource benötigt:
- **es_extended** - ESX Framework
- **mysql-async** - Datenbank-Verbindung
- **NativeUILua_Reloaded** - UI Library für Menüs
- **VehicleKeyChain** - Fahrzeugschlüssel-System (optional)

### 4. **Server Config**
Füge zu deiner `server.cfg` hinzu:
```
ensure esx_vehicle_rental
```

### 5. **Resource starten**
```
/restart esx_vehicle_rental
```

## ⚙️ Konfiguration

### Shops konfigurieren

Bearbeite die `config.lua`:

```lua
Config.Shops = {
    {
        name = "Downtown Car Rental",
        coords = vector3(-1042.4, -2745.8, 21.4),
        heading = 240.0,
        requireLicense = true,         -- Führerschein erforderlich
        licenseType = "drive",         -- ESX License Type
        maxRentalDays = 7,            -- Maximale Mietdauer in Tagen
        blip = {
            sprite = 326, 
            color = 3, 
            scale = 0.8
        },
        vehicles = {
            {
                model = "sultan", 
                name = "Sultan", 
                price = 500,              -- Grundpreis (1. Tag)
                deposit = 1000,           -- Kaution
                dailyPrice = 100          -- Preis pro zusätzlichen Tag
            },
            -- Weitere Fahrzeuge...
        }
    },
    -- Weitere Shops...
}
```

### Preisberechnung
- **1 Tag**: Nur Grundpreis (`price`)
- **2 Tage**: Grundpreis + 1x Tagespreis (`price + dailyPrice`)
- **3 Tage**: Grundpreis + 2x Tagespreis (`price + (2 * dailyPrice)`)
- usw.

### Weitere Einstellungen
```lua
Config.MaxDamagePercent = 90       -- Maximaler Schaden in %
Config.WarningTime = 3600000       -- Warnung vor Ablauf (1 Stunde)
Config.InteractionDistance = 2.0   -- Interaktionsdistanz
Config.PlatePrefix = "MV"          -- Kennzeichen-Prefix
Config.Debug = true                -- Debug-Modus
```

## 🎮 Nutzung

### Für Spieler

**Fahrzeug mieten:**
1. Gehe zu einem Rental-Shop (Blips auf der Karte)
2. Drücke `E` um das Menü zu öffnen
3. Wähle Fahrzeug und Mietdauer
4. Wähle Zahlungsmethode (Bargeld/Bankkarte)
5. Bezahle Grundpreis + Tagespreis + Kaution

**Fahrzeug ausparken:**
1. Gehe zu einem beliebigen Rental-Shop
2. Drücke `E` und wähle "Fahrzeug ausparken"
3. Das Fahrzeug wird gespawnt (nur wenn keins ausgeparkt ist)

**Fahrzeug zurückgeben:**
1. Sitze in dem gemieteten Fahrzeug (MV Kennzeichen)
2. Gehe zu einem beliebigen Rental-Shop
3. Drücke `E` und wähle "Fahrzeug zurückgeben"
4. Je nach Schaden erhältst du einen Teil der Kaution zurück

### Admin-Befehle

- `/rentalstatus` - Zeigt alle aktiven Mieten an
- `/clearrentals` - Bereinigt alle aktiven Mieten (inkl. Datenbank)
- `/forcereturn [Spieler ID]` - Beendet die Miete eines bestimmten Spielers

## 🔧 Technische Details

### Datenbank-Struktur
```sql
esx_vehicle_rentals:
- id (AUTO_INCREMENT)
- identifier (ESX Player Identifier)
- player_name (Spielername)
- shop_index, vehicle_index (Referenzen)
- vehicle_model, vehicle_name (Fahrzeugdaten)
- plate (Kennzeichen)
- start_time, end_time (UNIX Timestamps)
- days (Mietdauer)
- price, deposit (Preise)
- payment_method (cash/bank)
- is_spawned (0/1 - Ausgeparkt Status)
```

### Persistenz-System
- **Server-Start**: Lädt alle aktiven Mieten aus Datenbank
- **Player Join**: Lädt individuelle Mietdaten bei Verbindung
- **Player Disconnect**: Markiert Fahrzeug als eingeparkt
- **Resource Stop**: Bereinigt RAM, Datenbank bleibt erhalten
- **Expiry Check**: Automatische Bereinigung alle 5 Minuten

### VehicleKeyChain Integration
- **Automatische Schlüsselvergabe** beim Mieten
- **Automatische Schlüsselentfernung** beim Zurückgeben
- **Bereinigung bei Disconnect/Zeitablauf**
- **Kompatibel** auch ohne VehicleKeyChain

### Ein-/Auspark-System
- Nur **ein Fahrzeug** kann gleichzeitig ausgeparkt sein
- Fahrzeug muss **eingeparkt** werden, bevor ein neues ausgeparkt werden kann
- **Server-Restart sicher**: Status wird in Datenbank gespeichert
- Fahrzeuge mit **MV-Kennzeichen** werden automatisch erkannt

### Schadenssystem
Das System berechnet Schaden basierend auf:
- **Motor-Zustand** (Engine Health)
- **Karosserie-Zustand** (Body Health)
- **Maximaler Schaden**: 90% (konfigurierbar)
- **Kautionsabzug**: Proportional zum Schaden

## 🆚 Unterschied zur v1.0

| Feature | v1.0 (RAM Only) | v2.0 (Persistent) |
|---------|-----------------|-------------------|
| **Server-Restart** | ❌ Mieten verloren | ✅ Mieten bleiben erhalten |
| **Mehrtägige Mieten** | ❌ Nicht praktikabel | ✅ Vollständig funktional |
| **Player Reconnect** | ❌ Miete verloren | ✅ Miete wird geladen |
| **Datenbank** | ❌ Keine Persistenz | ✅ MySQL Integration |
| **Admin-Tools** | ⚠️ Nur RAM-Daten | ✅ Vollständige Übersicht |
| **Bereinigung** | ⚠️ Manuell | ✅ Automatisch |

## 🚨 Wichtige Hinweise

### Upgrade von v1.0
**⚠️ ACHTUNG**: Das Upgrade von v1.0 zu v2.0 erfordert:
1. **Datenbank-Installation** (install.sql ausführen)
2. **Dependency hinzufügen** (mysql-async)
3. **Bestehende Mieten gehen verloren** bei Upgrade

### Performance
- **Datenbank-Calls** werden minimiert durch RAM-Caching
- **Automatische Bereinigung** verhindert Datenbank-Überlauf
- **Indizierte Abfragen** für optimale Performance

### Sicherheit
- **SQL-Injection Schutz** durch MySQL.Async
- **Validierung** aller Eingaben
- **Normalisierte Kennzeichen** für Konsistenz

## 🐛 Troubleshooting

**Problem**: Menü öffnet sich nicht
- **Lösung**: NativeUILua_Reloaded korrekt installiert?

**Problem**: "Database error" in Console
- **Lösung**: mysql-async installiert? install.sql ausgeführt?

**Problem**: Mieten gehen nach Restart verloren
- **Lösung**: Stelle sicher dass die v2.0 server.lua verwendet wird

**Problem**: Führerschein-Überprüfung funktioniert nicht
- **Lösung**: ESX License System korrekt konfiguriert?

**Problem**: Schlüssel funktionieren nicht
- **Lösung**: VehicleKeyChain installiert? (Optional - System funktioniert auch ohne)

## 📊 Entwickler-Informationen

### Debug-Modus
Aktiviere `Config.Debug = true` für detaillierte Console-Logs:
- Kennzeichen-Normalisierung
- Datenbank-Operationen
- VehicleKeyChain-Integration
- Mieten-Lifecycle

### Custom Notifications
Das System verwendet `DarkRoses_Notify`. Für andere Notification-Systeme ändere:
```lua
exports['DarkRoses_Notify']:Notify(title, message, type, duration, icon, sound)
```
zu deinem System.

### Hooks für Entwickler
```lua
-- Server-Side Events die du nutzen kannst:
'esx_rental:rentalCreated'    -- Neue Miete erstellt
'esx_rental:rentalReturned'   -- Miete zurückgegeben
'esx_rental:rentalExpired'    -- Miete abgelaufen
```

## 📄 Changelog

### v2.0.0
- ✅ **MySQL Persistenz** hinzugefügt
- ✅ **Server-Restart Sicherheit** implementiert
- ✅ **Player Reconnect System** entwickelt
- ✅ **Erweiterte Admin-Tools** hinzugefügt
- ✅ **Automatische Datenbereinigung** implementiert

### v1.0.0
- ✅ Grundlegendes Mietsystem
- ✅ NativeUI Integration
- ✅ Schadenssystem
- ✅ VehicleKeyChain Integration

## 🤝 Support

Bei Problemen:
1. **Console-Logs** prüfen
2. **Debug-Modus** aktivieren
3. **Dependencies** überprüfen
4. **Datenbank-Verbindung** testen

## 📜 Lizenz

Dieses Script ist für private FiveM-Server kostenlos nutzbar. Kommerzielle Nutzung oder Weiterverkauf bedarf der Genehmigung des Autors.

**Author**: LoganZiro  
**Version**: 2.0.0  
**Last Update**: 2025