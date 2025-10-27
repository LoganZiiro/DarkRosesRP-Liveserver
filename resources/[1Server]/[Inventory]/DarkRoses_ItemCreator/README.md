# DarkRoses Item Creator

Ein benutzerfreundliches Admin-Tool zum Verwalten von Items für das Tgiann-Inventory System.

## 🎯 Features

- ✨ Einfache Erstellung und Bearbeitung von Items
- 🖼️ Automatische Bildvorschau für Inventory-Bilder
- 🔍 Volltextsuche durch alle Items
- 💾 Automatische Backup-Erstellung beim Speichern
- 🎨 Modernes und benutzerfreundliches Interface
- ⚙️ Vollständige Unterstützung für Tgiann-Inventory Features

## 📋 Voraussetzungen

- FiveM Server
- Tgiann-Inventory System installiert
- QB-Core oder ESX Framework
- Admin-Berechtigungen

## 🚀 Installation

1. Kopiere den Ordner `DarkRoses_ItemCreator` in deinen `resources` Ordner
2. Füge folgende Zeile zu deiner `server.cfg` hinzu:
```
ensure DarkRoses_ItemCreator
```
3. Starte den Server neu oder gib im Server ein:
```
refresh
start DarkRoses_ItemCreator
```

## ⚙️ Konfiguration

Öffne die `config.lua` Datei und passe die Einstellungen an:

```lua
-- Admin Berechtigungen
Config.AllowedAdmins = {
    "DEINE_DISCORD_ID",
}

-- Pfad zum Tgiann-Inventory
Config.InventoryPath = "tgiann-inventory/items"

-- Commands zum Öffnen
Config.Commands = {
    "itemmanager",
    "items",
    "im"
}
```

## 🎮 Verwendung

### Commands
- `/itemmanager` - Öffnet das Item-Verwaltungs-Interface
- `/items` - Alternative Command
- `/im` - Kurzform

### Item-Erstellung
1. Klicke auf "Neues Item"
2. Fülle die erforderlichen Felder aus:
   - **Item Name (Key)**: Der eindeutige Identifier (z.B. `testburger`)
   - **Label**: Der Anzeigename (z.B. `Test Burger`)
   - **Gewicht**: Das Gewicht in Gramm
   - **Typ**: `item` oder `weapon`
3. Optional: Setze erweiterte Optionen
4. Speichere das Item

### Item-Bearbeitung
1. Klicke auf "Bearbeiten" bei einem Item
2. Nimm deine Änderungen vor
3. Speichere das Item

### Bilder
Das Script sucht automatisch nach Bildern im `inventory_images` Ordner des Tgiann-Inventory Systems. Wenn ein Bild gefunden wird, wird es automatisch in der Vorschau angezeigt.

## 📁 Item-Format

Items werden im Tgiann-Inventory Format gespeichert:

```lua
testburger = {
    label = 'Test Burger',
    weight = 220,
    type = "item",
    image = "testburger.png",
    unique = false,
    useable = true,
    shouldClose = false,
    description = "It's a Burger",
    client = {
        status = { hunger = 200000, thirst = 10000 },
        usetime = 2500,
        notification = 'You used the burger'
    }
}
```

## 🔒 Sicherheit

- Nur Admins können das Interface öffnen
- Automatische Backups vor jedem Speichern
- Validierung von Eingaben

## 🛠️ Technische Details

### Struktur
```
DarkRoses_ItemCreator/
├── fxmanifest.lua
├── config.lua
├── server/
│   └── server.lua
├── client/
│   └── client.lua
└── html/
    ├── index.html
    ├── style.css
    └── script.js
```

### Dependencies
- `ox_lib` (optional)
- `es_extended` oder `qb-core`
- `tgiann-inventory`

## 📝 Bekannte Limitierungen

- Lua-Parsing ist vereinfacht (verwendet aktuelle Implementation als Basis)
- Für komplexere Item-Strukturen empfehlen wir manuelle Bearbeitung

## 🤝 Support

Bei Problemen oder Fragen:
- Discord: DarkRosesRP
- GitHub Issues

## 📄 Lizenz

Dieses Script ist für DarkRosesRP erstellt worden.

---

**Entwickelt für FiveM | DarkRosesRP | 2024**
