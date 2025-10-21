# 🧪 Test-Commands Aktivierung

## Standard-Commands (Immer aktiv)

Diese Commands funktionieren **sofort** nach dem Restart:

### `/AimAnimation`
- Öffnet das Aim-Animations Menü
- Hier kannst du zwischen Normal, Gangster und Hillbilly Animationen wählen

### `/toggledualwield true/false` (Admin-Only)
- Aktiviert/Deaktiviert Dual-Wield manuell
- Beispiel: `/toggledualwield true`
- **Hinweis:** Benötigt Admin-Rechte

---

## Test-Commands (Optional)

Die Test-Commands aus `test_dualwield.lua` sind **standardmäßig DEAKTIVIERT**.

### Aktivierung:

1. Öffne `fxmanifest.lua`
2. Füge unter `client_scripts` hinzu:

```lua
client_scripts {
    "NativeUI.lua",
    "config.lua",
    "functions.lua",
    "menu.lua",
    "dualwield.lua",
    "test_dualwield.lua"  -- ✅ Diese Zeile hinzufügen
}
```

3. Füge unter `server_scripts` hinzu:

```lua
server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'config.lua',
    'server.lua',
    'test_dualwield.lua'  -- ✅ Diese Zeile hinzufügen
}
```

4. Restart: `restart DarkRoses_GangAim`

### Verfügbare Test-Commands:

- `/givedualweapon [waffe] [anzahl]` - Gibt Waffen (Admin)
  - Beispiel: `/givedualweapon WEAPON_PISTOL 2`

- `/checkdualweapon [waffe]` - Prüft Inventar-Count
  - Beispiel: `/checkdualweapon WEAPON_PISTOL`

- `/forcedualwield` - Erzwingt Dual-Wield für aktuelle Waffe

- `/dualweapondebug` - Zeigt alle Debug-Informationen

- `/dualweaponhelp` - Zeigt Test-Commands Hilfe

---

## Restart Command

Nach jeder Änderung im Server-Console eingeben:

```
restart DarkRoses_GangAim
```

Oder im Chat (als Admin):
```
/restart DarkRoses_GangAim
```

---

## ⚠️ Hinweis

Die Test-Commands sind **nur für Entwicklung/Testing** gedacht!
Auf einem Live-Server sollten sie **DEAKTIVIERT** bleiben.

