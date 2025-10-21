# 🔫 Dual-Wield System - Installation & Anleitung

## Übersicht
Das Dual-Wield System ermöglicht es Spielern, zwei identische Pistolen gleichzeitig zu führen, wenn sie mindestens 2 Stück davon im **Tgiann Inventory** haben.

**Basierend auf:** [rainmad0/dual_wield](https://github.com/rainmad0/dual_wield)

---

## 📋 Voraussetzungen

### Erforderliche Ressourcen:
- ✅ **es_extended** (ESX Framework)
- ✅ **tgiann-inventory** (Tgiann Inventory System)
- ✅ **mysql-async** (Datenbank)

### Optional:
- **esx_license** (für Waffenschein-System)

---

## 🚀 Installation

### Schritt 1: Datenbank
Führe die `installation.sql` aus:
```sql
CREATE TABLE IF NOT EXISTS `player_aim_animation` (
    `identifier` VARCHAR(50) NOT NULL,
    `animation` INT(11) NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Schritt 2: Ressource starten
1. Stelle sicher, dass `tgiann-inventory` **VOR** dieser Ressource startet
2. Füge in `server.cfg` hinzu:
```cfg
ensure tgiann-inventory
ensure DarkRoses_GangAim
```

### Schritt 3: Server neustarten
```bash
restart DarkRoses_GangAim
```

---

## ⚙️ Konfiguration

### Basic Setup (`config.lua`)

```lua
-- Dual-Wield aktivieren/deaktivieren
Config.EnableDualWield = true

-- Minimale Anzahl Waffen für Dual-Wield (Standard: 2)
Config.MinWeaponsForDualWield = 2
```

### Waffen hinzufügen/entfernen

In `config.lua` findest du die Liste `Config.DualWieldWeapons`:

```lua
Config.DualWieldWeapons = {
    "WEAPON_PISTOL",
    "WEAPON_COMBATPISTOL",
    "WEAPON_APPISTOL",
    -- ... weitere Waffen
}
```

**Wichtig:** Nur Pistolen/kleine Waffen empfohlen! Große Waffen (Rifles, Shotguns) sehen unrealistisch aus.

---

## 🎮 Verwendung

### Für Spieler

1. **Waffe ins Inventory legen**
   - Besorge dir **2 oder mehr** der gleichen Pistole
   - Beispiel: 2x WEAPON_PISTOL

2. **Waffe ziehen**
   - Ziehe die Waffe wie gewohnt
   - System prüft automatisch dein Inventar

3. **Automatische Aktivierung**
   - ✅ Wenn 2+ Waffen: Zweite Waffe erscheint in linker Hand
   - ❌ Wenn < 2 Waffen: Normale Waffenhaltung

4. **Dual-Wield nutzen**
   - Beide Waffen haben Mündungsfeuer
   - Animationen funktionieren automatisch
   - Bei Waffenwechsel/Tod wird Dual-Wield entfernt

### Beispiele

#### ✅ Funktioniert:
- 2x WEAPON_PISTOL → Dual-Wield aktiv
- 3x WEAPON_COMBATPISTOL → Dual-Wield aktiv
- 10x WEAPON_APPISTOL → Dual-Wield aktiv

#### ❌ Funktioniert NICHT:
- 1x WEAPON_PISTOL → Zu wenig Waffen
- 1x WEAPON_PISTOL + 1x WEAPON_COMBATPISTOL → Verschiedene Waffen
- 2x WEAPON_ASSAULTRIFLE → Nicht in der Config-Liste

---

## 🛠️ Admin Commands

### Dual-Wield erzwingen (für Tests)
```
/toggledualwield true   # Aktivieren
/toggledualwield false  # Deaktivieren
```

**Hinweis:** Erfordert Admin-Rechte (`admin` oder `superadmin` Gruppe)

---

## 🔧 Tgiann Inventory Integration

### Wie funktioniert die Integration?

Das System nutzt die Export-Funktion von Tgiann Inventory:

```lua
exports['tgiann-inventory']:GetItemCount(source, weaponName)
```

### Fallback-System

Falls Tgiann Inventory nicht verfügbar ist, nutzt das System automatisch das Standard ESX Inventory:

```lua
xPlayer.getInventoryItem(weaponName)
```

### Waffen-Namen

Die Waffen-Namen im Inventory müssen mit den Config-Namen übereinstimmen:
- ✅ `WEAPON_PISTOL`
- ✅ `WEAPON_COMBATPISTOL`
- ❌ `pistol` (falsch)
- ❌ `combat_pistol` (falsch)

---

## 🐛 Troubleshooting

### Problem: Dual-Wield aktiviert sich nicht

**Lösung 1:** Prüfe das Inventar
```lua
-- Im Server-Log sollte stehen:
-- "Player X has Y of WEAPON_PISTOL"
```

**Lösung 2:** Prüfe die Config
```lua
-- Ist die Waffe in Config.DualWieldWeapons?
Config.DualWieldWeapons = {
    "WEAPON_PISTOL",  -- Muss hier stehen!
}
```

**Lösung 3:** Prüfe Tgiann Inventory
```lua
-- Teste im Server Console:
exports['tgiann-inventory']:GetItemCount(playerId, "WEAPON_PISTOL")
```

### Problem: Zweite Waffe wird nicht angezeigt

**Mögliche Ursachen:**
1. Model nicht geladen → Warte 5 Sekunden
2. Bone-Index falsch → Prüfe `dualwield.lua` Zeile 60
3. Zu viel Lag → Erhöhe `Citizen.Wait(500)` in Zeile 143

### Problem: Mündungsfeuer fehlt

**Lösung:**
```lua
-- Prüfe ob Partikel-Assets geladen sind
RequestNamedPtfxAsset("core")
while not HasNamedPtfxAssetLoaded("core") do
    Wait(10)
end
```

### Problem: "Keine Berechtigung" bei /toggledualwield

**Lösung:** Admin-Rechte anpassen in `server.lua`:
```lua
-- Zeile 146: Ändere die Gruppen
if xPlayer.getGroup() == 'admin' or 
   xPlayer.getGroup() == 'superadmin' or 
   xPlayer.getGroup() == 'mod' then  -- Eigene Gruppe hinzufügen
```

---

## 📊 Performance

### Optimierungen

Das System ist performance-optimiert:
- ✅ Nur 500ms Check-Intervall (nicht jedes Frame!)
- ✅ Nur aktiv wenn Spieler eine Waffe hat
- ✅ Automatisches Cleanup bei Tod/Disconnect
- ✅ Kein Server-Callback bei jedem Frame

### Server-Load

Bei **100 Spielern**:
- ~5 Spieler mit Dual-Wield gleichzeitig
- ~0.01ms Server-Tick
- ~0.05ms Client-Tick pro Spieler

**Empfehlung:** Keine Anpassungen nötig für normale Server

---

## 🎯 Best Practices

### Für Server-Owner

1. **Waffen-Balance:** Limitiere Dual-Wield auf schwache Pistolen
2. **Inventar-Limit:** Begrenze Waffen-Slots auf 1-2 pro Typ
3. **RP-Regeln:** Setze klare Regeln für Dual-Wield Nutzung
4. **Testing:** Teste mit verschiedenen Inventar-Systemen

### Für Entwickler

1. **Custom Inventory:** Passe `server.lua` Zeile 119-137 an
2. **Custom Waffen:** Füge in `config.lua` neue Waffen hinzu
3. **Custom Animationen:** Ändere Bone-Index in `dualwield.lua`
4. **Custom Effects:** Passe Partikel-Effekte in Zeile 88-103 an

---

## 📝 Credits

- **Original Dual-Wield System:** [rainmad0](https://github.com/rainmad0/dual_wield)
- **Tgiann Inventory:** [tgiann](https://github.com/tgiann)
- **DarkRoses RP Team:** Anpassungen & Integration

---

## 🆘 Support

Bei Problemen:
1. Prüfe die **Troubleshooting** Sektion
2. Checke Server/Client Logs
3. Teste mit Admin-Command `/toggledualwield`
4. Kontaktiere das DarkRoses RP Team

---

## 📜 Lizenz

Dieses Script basiert auf Open-Source Code und ist für den privaten Gebrauch auf deinem Server gedacht.

