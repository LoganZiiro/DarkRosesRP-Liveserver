# Fix für Handy-Einstellungen

## Problem
Beim Öffnen des Handys wurden die Einstellungen nicht korrekt aus der Datenbank geladen und gespeichert. Es gab mehrere Probleme:
1. Einstellungen wurden nicht beim Laden des Handys korrekt geladen
2. Einige Einstellungen (Background, Notifications) wurden nicht gespeichert, wenn sie geändert wurden
3. Standard-Einstellungen wurden nicht in der Datenbank erstellt
4. Einstellungen wurden beim Öffnen des Handys nicht aus der Datenbank aktualisiert

## Lösung
Die folgenden Änderungen wurden vorgenommen:

### 1. Einstellungen werden jetzt beim Laden des Handys korrekt geladen
- **client/main.lua**: Die Einstellungen werden jetzt direkt an die `BootPhone()` Funktion übergeben, nachdem sie aus der Datenbank geladen wurden
- **client/functions.lua**: 
  - Die `BootPhone()` Funktion akzeptiert jetzt die geladenen Einstellungen als Parameter
  - `GetSettings()` hat jetzt einen Standardwert für `background`
- **web/src/providers/CoreProvider.tsx**: Der redundante useEffect zum Laden der Einstellungen wurde entfernt

### 2. Standard-Einstellungen werden automatisch erstellt
- **apps/settings/sv_settings.lua**: Beim ersten Abruf der Einstellungen werden automatisch Standard-Einstellungen in der Datenbank erstellt

### 3. Alle Einstellungen werden jetzt korrekt gespeichert
- **web/src/providers/CoreProvider.tsx**: `changeBackground()` speichert jetzt den Hintergrund in KVP und DB
- **web/src/apps/Settings/Notifications.tsx**: Die Notifications-Einstellung wird jetzt gespeichert

### 4. Einstellungen werden beim Öffnen des Handys neu geladen
- **client/functions.lua**: `OpenPhone()` lädt jetzt die Einstellungen aus der Datenbank und sendet sie an die NUI, um sicherzustellen, dass immer die aktuellsten Werte angezeigt werden

### 5. ui_position Feld entfernt
Das `ui_position` Feld wird jetzt in der `homelands_phones` Tabelle als `phone_position` gespeichert (wie bereits implementiert).

### 6. Datenbank-Migration
Falls deine Datenbank noch das `ui_position` Feld in der `homelands_phone_settings` Tabelle hat, führe die folgende Migration aus:

```sql
-- Führe diese SQL-Datei in deiner Datenbank aus:
migration_remove_ui_position.sql
```

Oder führe manuell aus:
```sql
ALTER TABLE homelands_phone_settings DROP COLUMN ui_position;
```

## Test
1. Starte den Server neu
2. Öffne das Handy mit `/phone`
3. Gehe zu den Einstellungen und teste ALLE Einstellungen:
   - Dark Mode ein/ausschalten
   - Animations ein/ausschalten
   - Helligkeit ändern (Slider)
   - Flight Mode ein/ausschalten
   - Hide Number ein/ausschalten
   - Notifications ein/ausschalten (Wichtig: Unter "Benachrichtigungen")
   - Volume ändern (Slider unter "Benachrichtigungen")
   - Ringtone ändern (Unter "Benachrichtigungen")
   - Background ändern (Unter "Hintergrund")
4. Schließe das Handy und öffne es erneut
5. Alle Einstellungen sollten jetzt korrekt gespeichert und geladen werden

## Behobene Bugs im Detail

### Bug 1: Background wurde nicht gespeichert
**Problem**: Wenn der Benutzer einen neuen Hintergrund auswählte, wurde dieser nur im State gespeichert, aber nicht in KVP oder Datenbank.
**Lösung**: `changeBackground()` ruft jetzt `post("setSetting", ...)` auf, um den Hintergrund zu speichern.

### Bug 2: Notifications wurden nicht gespeichert
**Problem**: Der Toggle für Notifications änderte nur den State, speicherte aber nicht.
**Lösung**: `handleToggle()` ruft jetzt `post("setSetting", ...)` auf.

### Bug 3: Standard-Einstellungen wurden nicht in DB gespeichert
**Problem**: Beim ersten Login gab es keine Einträge in der Datenbank. Beim nächsten Login wurden wieder Standardwerte zurückgegeben.
**Lösung**: Der Server erstellt jetzt automatisch Einträge in der Datenbank beim ersten Abruf.

### Bug 4: GetSettings() hatte keinen Fallback für background
**Problem**: Wenn background nicht in KVP war, wurde `nil` zurückgegeben.
**Lösung**: `GetSettings()` gibt jetzt `'./backgrounds/default.jpg'` zurück, wenn kein Wert vorhanden ist.

### Bug 5: Einstellungen wurden beim Öffnen nicht neu geladen
**Problem**: Beim Öffnen des Handys wurden die Einstellungen nicht aus der Datenbank geladen, sondern nur beim ersten Boot. Wenn ein Benutzer Einstellungen änderte und das Handy schloss, wurden beim nächsten Öffnen die alten Werte angezeigt.
**Lösung**: `OpenPhone()` lädt jetzt aktiv die Einstellungen aus der Datenbank und sendet eine `settingsUpdated` Message an die NUI, um sicherzustellen, dass die UI immer die aktuellsten Werte zeigt.

## Technische Details
Der Ablauf ist jetzt wie folgt:

### Beim ersten Login:
1. Handy wird geladen (`phone:loaded` Event)
2. `LoadSettingsFromDatabase()` ruft `settings:getSettings` auf dem Server auf
3. Server findet keine Einstellungen → erstellt Standard-Einstellungen in DB
4. Standard-Einstellungen werden an Client zurückgegeben
5. Client speichert sie in KVP
6. `BootPhone()` wird mit diesen Einstellungen aufgerufen
7. UI wird mit den Einstellungen initialisiert

### Bei Änderung einer Einstellung:
1. Benutzer ändert eine Einstellung in der UI
2. UI ruft `post("setSetting", { key, value })` auf
3. Client speichert Wert in KVP
4. Client wartet 150ms
5. Client lädt alle Einstellungen mit `GetSettings()`
6. Client sendet alle Einstellungen an Server mit `settings:saveSettings`
7. Server speichert Einstellungen in Datenbank

### Beim nächsten Login:
1. Handy wird geladen
2. `LoadSettingsFromDatabase()` ruft `settings:getSettings` auf
3. Server findet Einstellungen in DB und gibt sie zurück
4. Client speichert sie in KVP
5. `BootPhone()` wird mit diesen Einstellungen aufgerufen
6. UI wird mit den gespeicherten Einstellungen initialisiert

### Beim Öffnen des Handys (nach dem ersten Boot):
1. `OpenPhone()` wird aufgerufen
2. Nach 100ms wird `LoadSettingsFromDatabase()` aufgerufen
3. Aktuelle Einstellungen werden aus DB geladen und in KVP gespeichert
4. `settingsUpdated` Message wird an NUI gesendet
5. React App ruft `setSettings()` auf und aktualisiert alle State-Werte
6. UI zeigt die aktuellen Einstellungen an

