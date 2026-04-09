# Homelands Phone — Modul-System

Jedes Modul ist ein eigener Ordner in `/modules/` und wird automatisch auf der Startseite des Handys angezeigt, sobald es in der `config.lua` aktiviert wird.

## Datenbank (optional)

Hat ein Modul eine `schema.sql`, wird diese **automatisch** vom Migrations-Runner verarbeitet:
- Tabellen werden angelegt falls nicht vorhanden
- Fehlende Spalten werden bei jedem Serverstart automatisch ergänzt

```sql
-- modules/mein_modul/schema.sql
CREATE TABLE IF NOT EXISTS `phone_mein_modul_data` (
    `id`      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner`   VARCHAR(50)  NOT NULL,
    `value`   TEXT         NOT NULL,
    PRIMARY KEY (`id`),
    INDEX `idx_owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

> **Wichtig:** Spaltennamen immer in Backticks, jede Spalte auf einer eigenen Zeile — der Parser erkennt Spalten anhand des führenden Backtick-Bezeichners.

## Aktivierung

```lua
-- config.lua
Config.Modules = {
    'bank',    -- Aktiviert modules/bank/
    'radio',   -- Aktiviert modules/radio/
}
```

## Modul-Struktur

```
modules/
└── mein_modul/
    ├── module.json   ← Metadaten (optional, für Dokumentation)
    ├── script.js     ← Pflicht: App-Registrierung
    └── style.css     ← Optional: Modul-spezifische Styles
```

## script.js — Mindestvorlage

```javascript
// modules/mein_modul/script.js
window.registerApp({
    id:   'mein_modul',          // Eindeutige ID (kein Leerzeichen)
    name: 'Mein Modul',          // Angezeigter Name auf der Startseite

    // Hintergrundfarbe des App-Icons (CSS-Gradient oder Farbe)
    background: 'linear-gradient(145deg, #1A0A0A, #2B1010)',

    // SVG-Icon (26x26 empfohlen)
    icon: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none"
                stroke="#E05555" stroke-width="1.8" stroke-linecap="round">
        <circle cx="12" cy="12" r="10"/>
    </svg>`,

    // HTML-Vorlage der App (wird in den App-Bereich geladen)
    render() {
        return `<div style="padding:20px;color:white">Hallo Welt!</div>`;
    },

    // Wird aufgerufen wenn die App geöffnet wird
    // container = das DOM-Element mit dem App-Inhalt
    onOpen(container) {
        // Logik hier
    },

    // Wird aufgerufen wenn die App geschlossen wird
    onClose() {
        // Aufräumen
    },
});
```

## NUI-Kommunikation aus einem Modul

```javascript
// NUI-Request senden (gibt ein Promise zurück)
window.nuiPost('meinEndpunkt', { key: 'value' }).then(response => {
    console.log(response);
});
```

```lua
-- client/main.lua (oder eine eigene Lua-Datei im Modul)
RegisterNUICallback('meinEndpunkt', function(data, cb)
    -- data.key = 'value'
    cb({ ok = true, result = 'Antwort' })
end)
```

## Verfügbare CSS-Variablen

```css
/* Alle globalen Variablen aus html/style.css stehen zur Verfügung: */
var(--gold)         /* Homelands Gold #C9A84C */
var(--bg-0) ... var(--bg-5)  /* Dunkle Hintergründe */
var(--text-1) ... var(--text-3)
var(--green), var(--red), var(--blue)
/* ... siehe html/style.css für alle Variablen */
```
