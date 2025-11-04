# 📦 DarkRoses Storage System - Installation

## 🔧 Voraussetzungen

Stelle sicher, dass folgende Ressourcen **installiert und gestartet** sind:

### Erforderliche Ressourcen:
1. **es_extended** (ESX Framework)
2. **oxmysql** (MySQL Wrapper)
3. **ox_lib** (UI Library)
4. **ox_target** (Target System)
5. **tgiann-inventory** (Inventory System)

## 📥 Installation Schritt für Schritt

### Schritt 1: Datenbank einrichten

1. Öffne deine MySQL Datenbank (HeidiSQL, phpMyAdmin, etc.)
2. Führe die `database.sql` aus:

**Option A - HeidiSQL:**
- Öffne HeidiSQL
- Verbinde dich mit deiner Datenbank
- Klicke auf "Datei" → "SQL-Datei laden"
- Wähle `database.sql` aus
- Klicke auf "Ausführen" (F9)

**Option B - phpMyAdmin:**
- Öffne phpMyAdmin
- Wähle deine Datenbank aus
- Klicke auf "Importieren"
- Wähle `database.sql` aus
- Klicke auf "OK"

**Option C - Command Line:**
```bash
mysql -u root -p deinedatenbank < database.sql
```

### Schritt 2: Resource installieren

1. Kopiere den gesamten Ordner `DarkRoses_StorageSystem` nach:
   ```
   resources/[1Server]/[xxTesten]/DarkRoses_StorageSystem/
   ```

2. Stelle sicher, dass folgende Struktur vorhanden ist:
   ```
   DarkRoses_StorageSystem/
   ├── client/
   │   └── main.lua
   ├── server/
   │   └── main.lua
   ├── config.lua
   ├── fxmanifest.lua
   ├── database.sql
   └── README.md
   ```

### Schritt 3: server.cfg anpassen

Öffne deine `server.cfg` und füge folgende Zeile hinzu:

```cfg
# Lagersystem
ensure DarkRoses_StorageSystem
```

**WICHTIG:** Stelle sicher, dass die Abhängigkeiten **VOR** dem Storage System gestartet werden:

```cfg
# Framework
ensure es_extended

# Libraries
ensure oxmysql
ensure ox_lib
ensure ox_target

# Inventory
ensure tgiann-inventory

# Storage System
ensure DarkRoses_StorageSystem
```

### Schritt 4: Server neustarten

1. Stoppe deinen Server komplett
2. Starte den Server neu
3. Prüfe die Console auf Fehler

## ✅ Installation überprüfen

### In der Server Console sollte erscheinen:
```
[DarkRoses Storage] X Lager wurden registriert
[DarkRoses Storage] Server erfolgreich gestartet
```

### In der Client Console (F8) sollte erscheinen:
```
[DarkRoses Storage] Client erfolgreich gestartet
```

### Auf der Map:
- Du solltest 4 Blips sehen (Sandy Shores, Paleto Bay, La Mesa, Vespucci Beach)
- Bei den Koordinaten solltest du mit ox_target interagieren können

## 🎮 Ersten Test durchführen

1. Gehe zu einem der Lagerstandorte
2. Schaue auf den Boden/die Position
3. Das ox_target Menü sollte erscheinen mit "Lager verwalten"
4. Klicke darauf oder drücke die konfigurierte Taste
5. Das Lager-Menü sollte sich öffnen

## 🔧 Konfiguration anpassen

### Sprache ändern

Öffne `config.lua` und ändere:

```lua
Config.Locale = 'de'  -- Deutsch
-- oder
Config.Locale = 'en'  -- English
```

Das System unterstützt:
- 🇩🇪 Deutsch (de)
- 🇬🇧 English (en)

Weitere Informationen zum Hinzufügen eigener Sprachen: Siehe `TRANSLATION_GUIDE.md`

### Standorte ändern:

Öffne `config.lua` und bearbeite `Config.StorageLocations`:

```lua
{
    name = "Dein Standort",
    blip = {
        enabled = true,
        sprite = 473,  -- Blip Icon (GTA V Sprite IDs)
        color = 5,     -- Blip Farbe
        scale = 0.8    -- Blip Größe
    },
    coords = vector3(x, y, z),  -- Deine Koordinaten
    heading = 0.0,
    target = {
        size = vec3(2.0, 2.0, 2.0),  -- Größe der Target Zone
        rotation = 0.0,               -- Rotation
        debugPoly = false,            -- Auf true setzen zum Testen
        icon = "fas fa-box",          -- FontAwesome Icon
        label = "Lager verwalten"     -- Anzeige Text
    }
}
```

**Tipp:** Setze `debugPoly = true` um die Target Zone sichtbar zu machen beim Einrichten!

### Preise ändern:

In `config.lua` unter `Config.StorageSizes`:

```lua
{
    name = "Klein",
    slots = 25,
    weight = 50000,        -- Gewicht in Gramm
    pricePerWeek = 5000,   -- Preis pro Woche
    label = "Kleines Lager (25 Slots, 50kg)"
}
```

### Anonymisierungskosten ändern:

```lua
Config.AnonymizeCost = 10000      -- Kosten in $
Config.AnonymizeCooldown = 48     -- Cooldown in Stunden
```

## 🐛 Fehlersuche

### Fehler: "attempt to call a nil value"
**Lösung:** Stelle sicher, dass alle Abhängigkeiten installiert und gestartet sind.

### Fehler: "You lack the required entitlement"
**Lösung:** Du benötigst eine gültige tgiann-inventory Lizenz.

### ox_target funktioniert nicht
**Lösung:** 
- Überprüfe ob ox_target installiert ist
- Setze `debugPoly = true` in der Config
- Prüfe die Koordinaten

### Lager öffnet sich nicht
**Lösung:**
- Prüfe die F8 Console auf Client-Fehler
- Prüfe die Server Console auf Server-Fehler
- Stelle sicher, dass tgiann-inventory läuft

### Datenbank Fehler
**Lösung:**
- Stelle sicher, dass oxmysql korrekt konfiguriert ist
- Prüfe ob die Tabellen erstellt wurden
- Überprüfe die Datenbankverbindung

## 📝 Koordinaten finden

### Ingame Koordinaten herausfinden:

**Option 1 - Mit /getcoords (falls vorhanden):**
```
/getcoords
```

**Option 2 - Mit vMenu:**
- Öffne vMenu
- "Player Options" → "Player Locations"
- Kopiere die Koordinaten

**Option 3 - Mit F8 Console:**
```lua
/pos
```
oder
```lua
GetEntityCoords(PlayerPedId())
```

## 🎯 Nächste Schritte

1. ✅ Installation abgeschlossen
2. ⚙️ Konfiguration anpassen (optional)
3. 🧪 System testen
4. 📢 Spielern vorstellen

## 💡 Tipps

- Setze `debugPoly = true` beim Einrichten der Standorte
- Teste mit mehreren Spielern gleichzeitig
- Mache regelmäßige Datenbank-Backups
- Passe die Preise an deine Server-Wirtschaft an

## 📞 Support

Bei weiteren Fragen:
- Prüfe die Server/Client Console auf Fehler
- Lese die README.md für weitere Informationen
- Überprüfe alle Abhängigkeiten

---

**Viel Erfolg mit deinem Lagersystem! 🚀**

