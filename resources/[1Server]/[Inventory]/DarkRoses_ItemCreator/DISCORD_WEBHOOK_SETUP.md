# Discord Webhook Setup - Item Creator

## 🎯 Übersicht

Beim Klicken auf "Speichern" im Item Creator wird die Datei **NUR an Discord gesendet** - sie wird **NICHT auf dem Server gespeichert**. Du musst die Datei dann manuell aus Discord herunterladen und in den Server einfügen.

## 📋 Einrichtung

### 1. Discord Webhook erstellen

1. Öffne deinen Discord-Server
2. Gehe zu **Channel Settings** (Zahnrad-Symbol neben dem Channel-Namen)
3. Klicke auf **Integrations** > **Webhooks**
4. Klicke auf **New Webhook** oder **Webhook erstellen**
5. Gib dem Webhook einen Namen (z.B. "Item Creator")
6. Wähle den Channel aus, in dem die Nachrichten erscheinen sollen
7. Klicke auf **Copy Webhook URL**
8. Speichere die URL sicher (sie wird nur einmal angezeigt!)

### 2. Config anpassen

Öffne `config.lua` und setze die Webhook-URL:

```lua
Config.DiscordWebhook = {
    enabled = true,
    webhookUrl = "https://discord.com/api/webhooks/DEINE_WEBHOOK_URL_HIER",
    sendOnSave = true,      -- Sende Datei beim Speichern
    sendBackup = true,      -- Sende auch Backup
    mentionRole = nil,      -- Optional: Role ID zum Erwähnen
    mentionUser = nil       -- Optional: User ID zum Erwähnen
}
```

### 3. Optional: Mentions einrichten

Falls du bei jedem Speichern eine Role oder einen User erwähnen möchtest:

- **Role ID:** Rechtsklick auf die Role > ID kopieren (Developer Mode muss aktiviert sein)
- **User ID:** Rechtsklick auf den User > ID kopieren (Developer Mode muss aktiviert sein)

## 🎮 Verwendung

1. Öffne den Item Creator im Spiel: `/itemcreator`
2. Bearbeite oder erstelle Items
3. Klicke auf **💾 Speichern**
4. Die Datei wird automatisch an Discord gesendet!

## 📨 Was wird gesendet?

- **Backup:** Automatisches Backup der Original-Datei (falls `sendBackup = true`) - wird NICHT lokal gespeichert
- **Neue Datei:** Die bearbeitete Datei mit Timestamp (z.B. `items_20241201_143022.lua`) - wird NICHT lokal gespeichert

### Format:
- Kleine Dateien (< 1900 Zeichen): Werden direkt im Embed angezeigt
- Große Dateien (> 1900 Zeichen): Werden in mehreren Nachrichten aufgeteilt

## ⚠️ WICHTIG: Manuelle Einfügung erforderlich!

Die Datei wird **NICHT automatisch auf dem Server gespeichert**. Du musst:
1. Die Datei aus Discord herunterladen (Code kopieren)
2. Die Datei manuell in `tgiann-inventory/items/items.lua` einfügen
3. Die Resource neu starten: `restart tgiann-inventory`

## 🔒 Sicherheit

⚠️ **WICHTIG:** Die Webhook-URL ist wie ein Passwort! 
- Teile sie nicht öffentlich
- Wenn die URL kompromittiert wurde, lösche den Webhook und erstelle einen neuen

## 🛠️ Troubleshooting

### Datei wird nicht gesendet
- Prüfe ob `enabled = true` ist
- Prüfe ob die Webhook-URL korrekt ist
- Prüfe die Server-Konsole auf Fehlermeldungen

### Webhook funktioniert nicht
- Stelle sicher, dass der Webhook nicht gelöscht wurde
- Erstelle einen neuen Webhook und aktualisiere die URL

### Zu viele Nachrichten
- Setze `sendBackup = false` um Backups nicht zu senden
- Setze `sendOnSave = false` um Dateien nicht automatisch zu senden

