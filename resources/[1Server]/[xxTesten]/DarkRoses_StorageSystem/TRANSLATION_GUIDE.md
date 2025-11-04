# 🌍 Übersetzungs-Anleitung / Translation Guide

## Unterstützte Sprachen / Supported Languages

- 🇩🇪 Deutsch (de)
- 🇬🇧 English (en)

## Sprache ändern / Change Language

Öffne `config.lua` und ändere:

```lua
Config.Locale = 'de'  -- Deutsch
-- oder / or
Config.Locale = 'en'  -- English
```

## Neue Übersetzung hinzufügen / Add New Translation

### Schritt 1: Neue Locale-Datei erstellen

Erstelle eine neue Datei im `locales/` Ordner:

```
locales/fr.lua  (Französisch)
locales/es.lua  (Spanisch)
locales/it.lua  (Italienisch)
usw...
```

### Schritt 2: Struktur kopieren

Kopiere die Struktur von `de.lua` oder `en.lua`:

```lua
Locales['fr'] = {  -- Ändere 'fr' zu deinem Sprachcode
    -- Allgemein
    ['currency'] = '€',
    ['system_title'] = 'Système de stockage',
    
    -- ... alle weiteren Übersetzungen
}
```

### Schritt 3: Texte übersetzen

Übersetze alle Werte (rechte Seite nach dem `=`):

```lua
-- ✅ RICHTIG
['main_menu_title'] = 'Système de stockage',

-- ❌ FALSCH - Keys nicht ändern!
['titre_menu_principal'] = 'Système de stockage',
```

**WICHTIG:** Die Keys (linke Seite in `['']`) dürfen **NICHT** geändert werden!

### Schritt 4: Config anpassen

Ändere in `config.lua`:

```lua
Config.Locale = 'fr'  -- Deine neue Sprache
```

### Schritt 5: Testen

1. Starte die Resource neu
2. Gehe zu einem Lagerstandort
3. Überprüfe alle Menüs und Benachrichtigungen

## Verfügbare Übersetzungs-Keys / Available Translation Keys

### Allgemein / General

```lua
['currency'] = '$'                    -- Währungssymbol
['system_title'] = 'Storage System'   -- Titel der Benachrichtigungen
```

### Menü / Menu

```lua
['main_menu_title'] = 'Storage System'
['rent_new_storage'] = 'Rent New Storage'
['open_storage'] = 'Open Storage'
['manage_storages'] = 'Manage My Storages'
```

### Lagergrößen / Storage Sizes

```lua
['small_storage'] = 'Small Storage (%s Slots, %skg)'
['medium_storage'] = 'Medium Storage (%s Slots, %skg)'
['large_storage'] = 'Large Storage (%s Slots, %skg)'
['xlarge_storage'] = 'Extra Large Storage (%s Slots, %skg)'
```

### Passwörter / Passwords

```lua
['password_label'] = 'Password'
['password_confirm'] = 'Confirm Password'
['passwords_dont_match'] = 'Passwords do not match!'
['wrong_password'] = 'Wrong password'
```

### Fehler / Errors

```lua
['player_not_found'] = 'Player not found'
['storage_not_found'] = 'Storage not found'
['not_enough_money'] = 'You do not have enough cash! Required: %s%s'
```

## Platzhalter / Placeholders

Einige Übersetzungen verwenden Platzhalter (`%s`):

```lua
-- Ein Platzhalter
['storage_created'] = 'Storage successfully created! Your locker number: %s'
_U('storage_created', '123456')
// Result: "Storage successfully created! Your locker number: 123456"

-- Mehrere Platzhalter
['not_enough_money'] = 'You do not have enough cash! Required: %s%s'
_U('not_enough_money', 5000, '$')
// Result: "You do not have enough cash! Required: 5000$"
```

**Reihenfolge beachten!** Die Platzhalter werden in der Reihenfolge ersetzt, wie sie übergeben werden.

## Spezielle Funktionen / Special Functions

### _U(key, ...)

Holt eine Übersetzung:

```lua
local text = _U('storage_created', storageNumber)
```

### _UCurrency()

Holt das Währungssymbol:

```lua
local currency = _UCurrency()  -- Gibt '$' oder '€' zurück
```

## Beispiel: Vollständige Französische Übersetzung

```lua
Locales['fr'] = {
    -- Allgemein
    ['currency'] = '€',
    ['system_title'] = 'Système de stockage',
    
    -- Menü Hauptoptionen
    ['main_menu_title'] = 'Système de stockage',
    ['rent_new_storage'] = 'Louer un nouveau stockage',
    ['rent_new_storage_desc'] = 'Louer un nouveau casier',
    ['open_storage'] = 'Ouvrir le stockage',
    ['open_storage_desc'] = 'Ouvrir un stockage existant avec numéro et mot de passe',
    ['manage_storages'] = 'Gérer mes stockages',
    ['manage_storages_desc'] = 'Gérer vos propres stockages',
    
    -- ... weitere Übersetzungen
}
```

## Tipps / Tips

### ✅ Do's

- Verwende konsistente Begriffe
- Teste alle Menüs nach der Übersetzung
- Behalte die Platzhalter-Reihenfolge bei
- Nutze die gleiche Höflichkeitsform (Sie/Du) durchgehend

### ❌ Don'ts

- Keys nicht ändern!
- Platzhalter (`%s`) nicht vergessen
- Keine Sonderzeichen verwenden, die Probleme machen könnten
- String-Format nicht kaputt machen

## Beitragen / Contributing

Hast du eine neue Übersetzung erstellt? Super! 🎉

Du kannst sie:
1. Mit der Community teilen
2. Als Pull Request einreichen
3. Im Support-Forum posten

## Support

Bei Fragen zur Übersetzung:
1. Überprüfe die Beispieldateien (`de.lua`, `en.lua`)
2. Achte auf die Console für Fehler
3. Teste schrittweise

---

**Happy Translating! 🌍**

