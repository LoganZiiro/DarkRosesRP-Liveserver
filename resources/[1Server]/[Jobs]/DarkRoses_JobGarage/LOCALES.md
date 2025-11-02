# 🌍 Mehrsprachigkeit - Locale System

## Übersicht

Das DarkRoses Garage System unterstützt vollständige Mehrsprachigkeit. Alle Texte sind in separate Dateien im `locales/` Ordner ausgelagert.

## Verfügbare Sprachen

- **Deutsch** (`de`) - `locales/de.lua`
- **Englisch** (`en`) - `locales/en.lua`

## Sprache wechseln

Öffne `config.lua` und ändere die Zeile:

```lua
Config.Locale = 'de'  -- Deutsch
```

zu:

```lua
Config.Locale = 'en'  -- Englisch
```

## Neue Sprache hinzufügen

### Schritt 1: Locale-Datei erstellen

1. Kopiere die Datei `locales/de.lua`
2. Benenne sie um zu `locales/[sprachcode].lua` (z.B. `locales/fr.lua` für Französisch)

### Schritt 2: Texte übersetzen

Öffne deine neue Datei und übersetze alle Texte:

```lua
Locales['fr'] = {  -- Ändere 'de' zu deinem Sprachcode
    ['open_garage'] = 'Ouvrir garage',
    ['store_vehicle'] = 'Garer le véhicule',
    -- ... weitere Übersetzungen
}
```

### Schritt 3: Sprache aktivieren

In `config.lua`:
```lua
Config.Locale = 'fr'  -- Dein Sprachcode
```

### Schritt 4: Server neustarten

```bash
restart DarkRoses_JobGarage
```

## Alle Locale-Keys

Hier ist eine vollständige Liste aller verfügbaren Übersetzungsschlüssel:

### Garagen-Interaktionen
```lua
['open_garage']              -- Garage öffnen
['store_vehicle']            -- Fahrzeug einparken
['no_vehicles_nearby']       -- Keine Fahrzeuge in der Nähe
['vehicle_stored']           -- Fahrzeug eingeparkt
['vehicle_spawned']          -- Fahrzeug ausgeparkt
['no_spawn_available']       -- Alle Parkplätze sind besetzt
['not_your_vehicle']         -- Das ist nicht dein Fahrzeug
['vehicle_not_allowed']      -- Dieses Fahrzeug ist hier nicht erlaubt
['no_permission']            -- Keine Berechtigung
['no_vehicle_in_garage']     -- Keine Fahrzeuge in der Garage
['vehicle_despawned']        -- Fahrzeug wurde nach 2 Stunden Inaktivität eingeparkt
['not_in_vehicle']           -- Du bist in keinem Fahrzeug
['vehicle_too_far']          -- Fahrzeug ist zu weit von der Garage entfernt
```

### Admin-Menü
```lua
['admin_menu']               -- Garagen-Verwaltung
['create_garage']            -- Neue Garage erstellen
['edit_garage']              -- Garage bearbeiten
['delete_garage']            -- Garage löschen
['garage_created']           -- Garage wurde erfolgreich erstellt
['garage_updated']           -- Garage wurde erfolgreich aktualisiert
['garage_deleted']           -- Garage wurde erfolgreich gelöscht
```

### Formular-Labels
```lua
['garage_name']              -- Garagen-Name
['garage_name_desc']         -- Eindeutiger Name (keine Leerzeichen)
['garage_label']             -- Garagen-Beschriftung
['garage_label_desc']        -- Anzeigename der Garage
['radius']                   -- Erkennungsradius
['radius_desc']              -- Wie weit Fahrzeuge erkannt werden
['parking_timeout']          -- Einpark-Zeit (Sekunden)
['parking_timeout_desc']     -- Zeit bis automatisches Einparken
['allowed_jobs']             -- Erlaubte Jobs
['allowed_jobs_desc']        -- Jobs mit Zugriff, getrennt durch Komma
['allowed_vehicles']         -- Erlaubte Fahrzeuge
['allowed_vehicles_desc']    -- Fahrzeuge die eingeparkt werden dürfen
['spawn_heading']            -- Spawn-Richtung
['add_spawn_point']          -- Spawn-Punkt hinzufügen
```

### Garagen-Menü
```lua
['vehicle_plate']            -- Kennzeichen: %s (mit Platzhalter)
['vehicle_plate_label']      -- Kennzeichen (ohne Doppelpunkt)
['garage_menu_title']        -- %s - Fahrzeuge (mit Platzhalter)
['no_vehicles']              -- Keine Fahrzeuge verfügbar
```

### Admin-Dialog
```lua
['create_garage_title']      -- Neue Garage erstellen
['edit_garage_title']        -- Garage bearbeiten: %s (mit Platzhalter)
['delete_confirm_header']    -- Garage löschen
['delete_confirm_content']   -- Möchtest du die Garage "%s" wirklich löschen? (mit Platzhalter)
['config_garage_warning']    -- Config-Garagen können nur in der config.lua bearbeitet werden
```

### Benachrichtigungen
```lua
['coords_printed']           -- Koordinaten wurden in die Konsole gedruckt
['garage_title']             -- Garage
```

### Zusätzliche Beschreibungen
```lua
['garage_info']              -- Name: %s | Custom: %s (mit Platzhaltern)
['custom_yes']               -- Ja
['custom_no']                -- Nein
['edit_garage_desc']         -- Bearbeite die Einstellungen der Garage
['delete_garage_desc']       -- Lösche die Garage permanent
['create_garage_desc']       -- Erstelle eine neue Garage an deiner Position
```

### Dialog-Buttons
```lua
['confirm']                  -- Bestätigen
['cancel']                   -- Abbrechen
```

## Verwendung im Code

### Einfache Übersetzung
```lua
local text = _('open_garage')
```

### Mit Platzhaltern
```lua
local text = _('garage_info', garageName, customStatus)
```

### Uppercase
```lua
local text = _U('open_garage')  -- GARAGE ÖFFNEN
```

## Beispiel: Französisch hinzufügen

**Datei: `locales/fr.lua`**
```lua
Locales['fr'] = {
    -- Interactions de garage
    ['open_garage'] = 'Ouvrir le garage',
    ['store_vehicle'] = 'Garer le véhicule',
    ['no_vehicles_nearby'] = 'Aucun véhicule à proximité',
    ['vehicle_stored'] = 'Véhicule garé avec succès',
    ['vehicle_spawned'] = 'Véhicule sorti',
    ['no_spawn_available'] = 'Toutes les places de parking sont occupées',
    ['not_your_vehicle'] = "Ce n'est pas votre véhicule",
    ['vehicle_not_allowed'] = "Ce véhicule n'est pas autorisé ici",
    ['no_permission'] = 'Pas de permission',
    ['no_vehicle_in_garage'] = 'Aucun véhicule dans le garage',
    ['vehicle_despawned'] = "Le véhicule a été garé après 2 heures d'inactivité",
    ['not_in_vehicle'] = "Vous n'êtes pas dans un véhicule",
    ['vehicle_too_far'] = 'Le véhicule est trop éloigné du garage',
    
    -- Menu Admin
    ['admin_menu'] = 'Gestion des garages',
    ['create_garage'] = 'Créer un nouveau garage',
    ['edit_garage'] = 'Modifier le garage',
    ['delete_garage'] = 'Supprimer le garage',
    ['garage_created'] = 'Garage créé avec succès',
    ['garage_updated'] = 'Garage mis à jour avec succès',
    ['garage_deleted'] = 'Garage supprimé avec succès',
    
    -- ... weitere Übersetzungen
}
```

**In `config.lua`:**
```lua
Config.Locale = 'fr'
```

## Hinweise

- Platzhalter wie `%s` müssen in der Übersetzung erhalten bleiben
- Die Reihenfolge der Platzhalter ist wichtig
- Fehlende Übersetzungen zeigen: `Translation [sprache][key] does not exist`
- Nach Änderungen immer Server neustarten

## Support

Bei Fragen zur Übersetzung oder zum Hinzufügen neuer Sprachen:
1. Prüfe die bestehenden Locale-Dateien als Referenz
2. Stelle sicher, dass alle Keys übersetzt sind
3. Teste alle Menüs und Funktionen nach der Übersetzung

---

**Deine Sprache fehlt? Trage gerne bei und erstelle eine Pull-Request!**

