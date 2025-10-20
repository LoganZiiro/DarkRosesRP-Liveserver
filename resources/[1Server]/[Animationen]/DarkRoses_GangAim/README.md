# DarkRoses Gang Aim Animation System v2.0

## Beschreibung
Ein verbessertes Aim-Animationssystem für FiveM, das die ausgewählte Animation in der Datenbank speichert und Waffenschein-Prüfungen durchführt.

## Features
- 🎯 **3 verschiedene Aim-Animationen**: Normal, Gangster, Hillbilly
- 💾 **Datenbank-Speicherung**: Animationen werden persistent in der Datenbank gespeichert
- 🔒 **Waffenschein-Prüfung**: Spieler ohne Waffenschein können die "Normal"-Animation nicht verwenden
- ⚙️ **Automatische Zuweisung**: Beim Joinen wird automatisch die passende Animation basierend auf dem Waffenschein-Status geladen
- 🚫 **Menü-Beschränkung**: Spieler ohne Waffenschein sehen die "Normal"-Animation als deaktiviert
- 🔫 **Dual-Wield System**: Automatisches Dual-Wielding wenn Spieler 2+ gleiche Waffen im Inventar hat
- 📦 **Tgiann Inventory Integration**: Nahtlose Integration mit dem Tgiann Inventory System
- ✨ **Mündungsfeuer-Effekte**: Realistische Partikel-Effekte für beide Waffen

## Installation

### 1. Datenbank
Führe die `installation.sql` in deiner Datenbank aus, um die benötigte Tabelle zu erstellen:
```sql
CREATE TABLE IF NOT EXISTS `player_aim_animation` (
    `identifier` VARCHAR(50) NOT NULL,
    `animation` INT(11) NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### 2. Ressource
1. Platziere den Ordner in deinem `resources` Verzeichnis
2. Füge `ensure DarkRoses_GangAim` in deiner `server.cfg` hinzu
3. Starte den Server neu

### 3. Abhängigkeiten
Stelle sicher, dass folgende Ressourcen installiert sind:
- **es_extended** (ESX Framework)
- **mysql-async**
- **esx_license** (für Waffenschein-Prüfung)
- **tgiann-inventory** (für Dual-Wield System)

## Verwendung

### Spieler
- Öffne das Menü mit dem Befehl `/as` (konfigurierbar)
- Wähle deine bevorzugte Aim-Animation
- Die Animation wird automatisch gespeichert

### Animationen
- **Normal (0)**: Standard GTA-Animation - **Waffenschein erforderlich!**
- **Gangster (1)**: Seitliche Gangster-Animation - Für Spieler ohne Waffenschein
- **Hillbilly (2)**: Hillbilly-Animation - Für alle verfügbar

## Konfiguration

Die `config.lua` kann nach Belieben angepasst werden:

```lua
-- Menü öffnen per Befehl (1) oder Taste (0)
Config.OpenMenu = 1

-- Befehl zum Öffnen des Menüs
Config.Command = "as"

-- Menübreite
Config.MenuWidth = 80

-- Menü-Titel Stil
Config.MenuTitle = 0  -- 0 = Default, 1 = Spielername, 2 = Custom
```

## Funktionsweise

### Beim Server-Join:
1. System prüft, ob der Spieler einen Waffenschein hat
2. Lädt die gespeicherte Animation aus der Datenbank
3. Wenn keine Animation gespeichert ist:
   - **Mit Waffenschein**: Normal-Animation (0)
   - **Ohne Waffenschein**: Gangster-Animation (1)
4. Wenn gespeicherte Animation = Normal (0) aber kein Waffenschein: Automatisch auf Gangster (1) ändern

### Bei Menü-Auswahl:
- Spieler mit Waffenschein können alle Animationen auswählen
- Spieler ohne Waffenschein sehen "Normal" als ~r~rot und deaktiviert
- Jede Auswahl wird sofort in der Datenbank gespeichert

## Animationswerte in der Datenbank
- `0` = Normal (Standard)
- `1` = Gangster
- `2` = Hillbilly

## Dual-Wield System

### Funktionsweise
Das Dual-Wield System ermöglicht es Spielern, zwei identische Waffen gleichzeitig zu führen, wenn sie mindestens 2 Stück davon im Inventar haben.

**Basierend auf:** [rainmad0/dual_wield](https://github.com/rainmad0/dual_wield)

### ✅ NPC-freies System - Anti-NPC Script kompatibel!
Das System wurde komplett überarbeitet und nutzt **KEINE NPCs**:
- ✅ Waffen werden direkt als Objects/Props erstellt
- ✅ Funktioniert mit jedem Anti-NPC Script
- ✅ Echte Kugeln mit `ShootSingleBulletBetweenCoords`
- ✅ Realistische Muzzle-Flash Effekte
- ✅ Keine Performance-Probleme durch NPCs

### ⚠️ WICHTIG: Animation-Priorität
Wenn Dual-Wield aktiv ist (2+ gleiche Waffen), wird **automatisch die Dual-Wield Animation** abgespielt!
Die vom Spieler eingestellten Aim-Animationen (Normal/Gangster/Hillbilly) werden dann **NICHT** benutzt.

- ✅ **Mit Dual-Wield aktiv**: Dual-Wield Animation (beide Waffen hoch)
- ✅ **Ohne Dual-Wield**: Spieler-Animation (Normal/Gangster/Hillbilly)

### Automatische Aktivierung
1. Spieler zieht eine Pistole
2. System prüft automatisch das Tgiann Inventory
3. Wenn **2 oder mehr** gleiche Waffen vorhanden:
   - ✅ Zweite Waffe wird automatisch in der linken Hand gespawnt
   - ✅ Beide Waffen haben Mündungsfeuer-Effekte
   - ✅ Synchronisiert mit allen Spielern
4. Wenn weniger als 2 Waffen:
   - ❌ Dual-Wield wird deaktiviert
   - ℹ️ Spieler erhält Benachrichtigung

### Unterstützte Waffen
Standardmäßig alle Pistolen:
- WEAPON_PISTOL / PISTOL_MK2
- WEAPON_COMBATPISTOL
- WEAPON_APPISTOL
- WEAPON_PISTOL50
- WEAPON_SNSPISTOL / SNSPISTOL_MK2
- WEAPON_HEAVYPISTOL
- WEAPON_VINTAGEPISTOL
- WEAPON_REVOLVER / REVOLVER_MK2
- WEAPON_DOUBLEACTION
- WEAPON_CERAMICPISTOL
- WEAPON_NAVYREVOLVER
- Und viele mehr (siehe `config.lua`)

### Konfiguration
In der `config.lua` kannst du das System anpassen:

```lua
-- Dual-Wield aktivieren/deaktivieren
Config.EnableDualWield = true

-- Minimale Anzahl von Waffen für Dual-Wield
Config.MinWeaponsForDualWield = 2

-- Liste der erlaubten Waffen
Config.DualWieldWeapons = {
    "WEAPON_PISTOL",
    "WEAPON_COMBATPISTOL",
    -- ... weitere Waffen
}
```

### Admin Commands
- `/toggledualwield true` - Dual-Wield erzwingen (Admin)
- `/toggledualwield false` - Dual-Wield deaktivieren (Admin)

### Technische Details
- ✅ **Tgiann Inventory Integration**: Prüft live das Inventar
- ✅ **Partikel-Effekte**: Realistische Muzzle-Flash für beide Waffen
- ✅ **Automatisches Cleanup**: Entfernt zweite Waffe bei Tod/Waffenwechsel
- ✅ **Performance-optimiert**: Nur 500ms Check-Intervall
- ✅ **Fallback**: Funktioniert auch mit Standard ESX Inventory

## Support
Bei Fragen oder Problemen wende dich an das DarkRoses RP Team.

## Changelog

### Version 2.1.0 (Aktuell)
- 🔫 **NEU**: Dual-Wield System implementiert
- 📦 **NEU**: Tgiann Inventory Integration
- ✨ **NEU**: Automatische Dual-Wield Aktivierung bei 2+ Waffen
- ✨ **NEU**: Mündungsfeuer-Effekte für beide Waffen
- 🎮 **NEU**: Admin Command `/toggledualwield`
- 🔧 Performance-Optimierungen
- 🔧 Fallback für Standard ESX Inventory

### Version 2.0.0
- ✨ Datenbank-Speicherung hinzugefügt
- ✨ Waffenschein-Prüfung implementiert
- ✨ Automatische Animation-Zuweisung beim Join
- ✨ Menü-Beschränkungen für Spieler ohne Waffenschein
- 🔧 Server-seitige Logik hinzugefügt
- 🔧 Verbesserte Benutzerfreundlichkeit mit Notifications

### Version 1.0.0
- 🎉 Initiale Veröffentlichung

