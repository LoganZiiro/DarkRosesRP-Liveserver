# Handy Position Einstellungen

Diese Funktion ermöglicht es Spielern, die Position und Rotation ihres Handys individuell anzupassen.

## Installation

### 1. Datenbank Update
Falls du bereits das Phone System installiert hast, führe das Update-Script aus:

```sql
-- Führe diese SQL-Query in deiner Datenbank aus
ALTER TABLE `homelands_phones` 
ADD COLUMN `phone_position` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL 
AFTER `call_history`;
```

### 2. Dateien
Die folgenden Dateien wurden hinzugefügt/modifiziert:

**Neue Dateien:**
- `web/src/apps/Settings/Position.tsx` - UI für Position-Einstellungen
- `phone_position_update.sql` - SQL Update-Script

**Modifizierte Dateien:**
- `web/src/apps/Settings/index.tsx` - Button für Position-Einstellungen hinzugefügt
- `apps/settings/cl_settings.lua` - Client-seitige Callbacks
- `apps/settings/sv_settings.lua` - Server-seitige Events
- `client/functions.lua` - Handy-Position Logik
- `locales.lua` - Deutsche Lokalisierung
- `sql.sql` - Datenbankstruktur erweitert

## Funktionalität

### UI Features
- **Position Slider**: X, Y, Z Position des Handys anpassen
- **Rotation Slider**: X, Y, Z Rotation des Handys anpassen
- **Live-Anpassung**: Position wird in Echtzeit aktualisiert
- **Speichern**: Position wird in der Datenbank gespeichert
- **Zurücksetzen**: Position auf Standard zurücksetzen

### Technische Details
- Position wird in der `homelands_phones` Tabelle gespeichert
- JSON-Format für Position/Rotation Daten
- Client-seitige Echtzeit-Updates
- Server-seitige Persistierung

## Verwendung

1. Öffne das Handy
2. Gehe zu **Einstellungen** (Settings)
3. Wähle **Handy Position**
4. Nutze die Slider um Position und Rotation anzupassen
5. Klicke **"Position speichern"** um die Einstellungen zu speichern

## Konfiguration

Die Standard-Position ist:
```lua
{
  x = 0.0,  -- X Position
  y = 0.0,  -- Y Position  
  z = 0.0,  -- Z Position
  rx = 0.0, -- X Rotation
  ry = 0.0, -- Y Rotation
  rz = 0.0  -- Z Rotation
}
```

## Lokalisierung

Die folgenden deutschen Texte wurden hinzugefügt:
- `phonePosition` - "Handy Position"
- `adjustPhonePosition` - "Handy Position anpassen"
- `adjustPhonePositionDesc` - "Position und Rotation des Handys individuell einstellen"
- `position` - "Position"
- `rotation` - "Rotation"
- `startAdjusting` - "Anpassung starten"
- `stopAdjusting` - "Anpassung beenden"
- `resetPosition` - "Position zurücksetzen"
- `savePosition` - "Position speichern"

## Troubleshooting

### Handy erscheint nicht an der richtigen Position
- Stelle sicher, dass die Datenbank korrekt aktualisiert wurde
- Prüfe, ob die Position in der Datenbank gespeichert wurde
- Starte den Server neu nach der Installation

### UI wird nicht angezeigt
- Stelle sicher, dass alle Dateien korrekt kopiert wurden
- Prüfe die Browser-Konsole auf JavaScript-Fehler
- Stelle sicher, dass die Lokalisierung korrekt geladen wird
