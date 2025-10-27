# Item Creator - Schnellstart Anleitung

## ✅ Was funktioniert jetzt:

### Features:
- ✅ Alle bestehenden Items werden geladen
- ✅ Items werden korrekt im Format `itemsData = { ... }` gespeichert
- ✅ Neue Items werden am Ende der Datei eingefügt
- ✅ Bestehende Items bleiben erhalten
- ✅ Automatische Backups beim Speichern
- ✅ Support für alle Felder: name, label, clothe, weight, type, image, rareName, unique, useable, shouldClose, description, client.export
- ✅ Admin-Berechtigungen über Discord-ID

## 🚀 Installation:

1. **Resource starten:**
   ```
   ensure DarkRoses_ItemCreator
   ```

2. **Admin-Discord-ID konfigurieren:**
   Öffne `config.lua` und füge deine Discord-ID hinzu:
   ```lua
   Config.AllowedAdmins = {
       "348766314585915404",  -- Deine Discord-ID
   }
   ```

3. **Im Spiel öffnen:**
   ```
   /itemcreator
   ```

## 📝 Verwendung:

### Neues Item erstellen:
1. Klicke auf "➕ Neues Item"
2. Fülle die Felder aus:
   - **Item Key**: z.B. `mein_neues_item`
   - **Label**: z.B. `Mein Neues Item`
   - **Gewicht**: z.B. `100`
   - **Typ**: `item` oder `weapon`
   - **Bild**: z.B. `mein_bild.webp`
   - **Beschreibung**: Optional
   - **Kleidung (Clothe)**: Optional ankreuzen
   - **Unique**: Optional ankreuzen
   - **Client Export**: Optional, z.B. `DarkRoses_ExportItemUse.Funktionsname`
3. Klicke "💾 Speichern"
4. **Wichtig**: Klicke dann auf "💾 Speichern" in der Hauptansicht um die Änderungen in die Datei zu schreiben!

### Item bearbeiten:
1. Suche das Item
2. Klicke "✏️ Bearbeiten"
3. Nimm Änderungen vor
4. Speichere das Item
5. Klicke "💾 Speichern" in der Hauptansicht

### Item löschen:
1. Klicke "🗑️ Löschen" beim gewünschten Item
2. Bestätige die Löschung
3. Klicke "💾 Speichern" in der Hauptansicht

## ⚠️ Wichtige Hinweise:

1. **Immer speichern:** Nach dem Hinzufügen/Bearbeiten muss auf "💾 Speichern" geklickt werden!

2. **Backups:** Automatische Backups werden im Ordner `tgiann-inventory/items/` erstellt

3. **Ressource neu laden:** Nach dem Speichern wird `tgiann-inventory` automatisch neu geladen

4. **Bilder:** Bilder müssen im Ordner `inventory_images` vorhanden sein (CDN-basierte Bilder)

## 🐛 Fehlerbehebung:

### "Du hast keine Berechtigung!"
- Überprüfe, ob deine Discord-ID in `config.lua` eingetragen ist
- Falls du discord_perms nicht verwendest, funktioniert es über Framework-Adminrechte

### "Konnte items.lua nicht laden!"
- Stelle sicher, dass `tgiann-inventory` installiert ist
- Überprüfe den Pfad in `config.lua`

### Bilder werden nicht angezeigt:
- Bilder werden von der CDN geladen: `https://cdn.tgiann.com/images/`
- Stelle sicher, dass das Bild auf der CDN existiert oder passe die URL im Code an

## 📁 Dateistruktur:

```
DarkRoses_ItemCreator/
├── fxmanifest.lua
├── config.lua              # Admin-IDs & Commands
├── server/
│   └── server.lua           # Server-Logik
├── client/
│   └── client.lua           # Client-Logik
└── html/
    ├── index.html           # Interface
    ├── style.css            # Styling
    └── script.js            # JavaScript-Logik
```

## 🎯 Features im Detail:

- **Automatisches Format:** Neue Items werden im exakten Format gespeichert
- **Sichere Speicherung:** Backups werden automatisch erstellt
- **Echtzeit-Vorschau:** Bilder werden sofort angezeigt
- **Suchfunktion:** Schnelles Finden von Items
- **Admin-only:** Nur Admins können das Interface öffnen

---

**Viel Erfolg mit deinem Item-Creator! 🎮**
