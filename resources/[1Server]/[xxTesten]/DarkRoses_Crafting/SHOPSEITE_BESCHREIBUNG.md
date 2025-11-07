# DarkRoses Crafting System - Vollständige Systemübersicht

## 🎯 Überblick

Das **DarkRoses Crafting System** ist ein hochmodernes, vollständig konfigurierbares Crafting-System für FiveM Server mit ESX Framework. Es bietet eine umfassende Lösung für alle Crafting-Bedürfnisse mit einem fortgeschrittenen Rezeptsystem, Haltbarkeitsmechanik und Upgrade-System.

---

## ✨ Hauptfeatures

### 🔧 Rezeptsystem mit Datenbankanbindung
- **Persistentes Rezept-Lernen**: Spieler lernen Rezepte dauerhaft und behalten sie auch nach Server-Neustarts
- **Dynamische Anzeige**: Rezepte werden intelligent angezeigt basierend auf:
  - Erlernten Rezepten des Spielers
  - Verfügbaren Materialien im Inventar
  - Einstellungen (`showAlways`, `requiresRecipe`)
- **Rezept-Status-Tracking**: System merkt sich, welche Rezepte bereits einmal gecraftet wurden
- **Rezeptböcke**: Items können als Rezeptbücher verwendet werden, um neue Rezepte zu lernen

### 🏭 Crafting-Stationen
- **Mehrere Stationstypen**: Verschiedene Crafting-Stationen (Waffenwerkbank, Chemielabor, etc.)
- **Station-spezifische Rezepte**: Jede Station kann nur bestimmte Rezepte herstellen
- **Multiple Standorte**: Mehrere statische Standorte pro Stationstyp möglich
- **Blip-System**: Automatische Kartenmarkierungen für alle Stationen
- **Interaktionssystem**: Unterstützung für ox_target (modern) oder klassische 3D-Text-Prompts

### 🛠️ Workbench-Haltbarkeitssystem
- **Verschleiß-Mechanik**: Werkbänke verschleißen mit jeder Nutzung
- **Kostenlose Nutzungen**: Jede Werkbank startet mit einer bestimmten Anzahl kostenloser Crafts
- **Bruchwahrscheinlichkeit**: Nach den kostenlosen Crafts steigt die Wahrscheinlichkeit, dass die Werkbank kaputt geht
- **Visuelle Effekte**: Rauch- und Partikeleffekte wenn Werkbänke kaputt gehen
- **Datenbank-Persistenz**: Haltbarkeitsstatus überlebt Server-Restarts
- **Warnsystem**: Warnungen bei kritischem Verschleiß

### ⬆️ Workbench-Upgrade-System
- **3 Upgrade-Levels**: Werkbänke können auf 3 verschiedene Stufen verbessert werden
- **Level-spezifische Vorteile**:
  - Mehr kostenlose Crafts vor Verschleiß
  - Reduzierte Bruchwahrscheinlichkeit
  - Schnelleres Crafting
- **Upgrade-Anforderungen**: Items und Geld erforderlich für Upgrades
- **Upgrade-Animationen**: Realistische Animationen während des Upgrades

### 🔨 Workbench-Reparatur-System
- **Reparatur-Items**: Verschiedene Items können zur Reparatur verwendet werden
- **Reparatur-Mengen**: Unterschiedliche Items stellen unterschiedlich viele Nutzungen wieder her
- **Skill-Checks**: Optional können Skill-Checks für professionelle Reparaturen eingebaut werden
- **Automatische Reparatur**: Werkbänke können wiederhergestellt werden, bevor sie kaputt gehen

### 📦 Platzierbare Werkbänke
- **Item-basiertes System**: Werkbänke können als Items im Inventar mitgeführt werden
- **Freie Platzierung**: Spieler können Werkbänke überall in der Welt platzieren
- **MapBuilder-Integration**: Vollständige Integration mit DarkRoses_MapBuilder für persistente Objekte
- **Persistente Speicherung**: Platzierte Werkbänke bleiben nach Server-Restarts erhalten
- **Owner-System**: Jede Werkbank gehört einem Spieler (Identifier-basiert)

### 🎨 Moderne Benutzeroberfläche
- **ox_lib Integration**: Modernes Context-Menü-System
- **Farbcodierung**: 
  - ✅ Grün = Materialien vorhanden
  - ❌ Rot = Materialien fehlen
  - ⚠️ Orange = Kritischer Zustand
- **Detaillierte Informationen**: Zeigt alle benötigten Materialien, Crafting-Zeit und Ergebnis
- **Workbench-Status-Anzeige**: Zeigt Haltbarkeit, Level und Zustand direkt im Menü

### 📊 Fortschrittsbalken & Animationen
- **Anpassbare Crafting-Zeiten**: Jedes Rezept hat individuelle Crafting-Dauer
- **Rezept-spezifische Animationen**: Verschiedene Animationen für verschiedene Rezepte
- **Scenario-Support**: Unterstützung für GTA Szenarien und Animation-Dictionaries
- **Progressbar-Integration**: Unterstützt DarkRoses_Progressbar oder andere Systeme

### 🔌 API & Exports
Das System bietet umfangreiche Exports für andere Ressourcen:

**Client Exports:**
- `LearnRecipeWithAnimation(recipeName)` - Rezept mit Animation lernen
- `LearnRandomRecipe()` - Zufälliges unbekanntes Rezept lernen

**Server Exports:**
- `LearnRecipe(source, recipeName)` - Rezept für Spieler freischalten
- `GetPlayerRecipes(source)` - Alle Rezepte eines Spielers abrufen
- `AddItem(source, item, amount)` - Item hinzufügen
- `RemoveItem(source, item, amount)` - Item entfernen
- `HasMaterials(source, ingredients)` - Materialien prüfen
- `RepairWorkbench(workbenchId)` - Werkbank reparieren
- `GetWorkbenchStatus(workbenchId)` - Werkbank-Status abrufen
- `GetWorkbenchData(workbenchId)` - Vollständige Werkbank-Daten
- `GetAllWorkbenches()` - Alle Werkbänke abrufen
- `UseWorkbench(workbenchId)` - Werkbank nutzen (mit Haltbarkeitsprüfung)

### 📋 Admin-Befehle
- `/giverecipe [spielerId] [rezeptName]` - Rezept für Spieler freischalten
- `/removerecipe [spielerId] [rezeptName]` - Rezept von Spieler entfernen
- `/repairworkbench [workbenchId]` - Werkbank reparieren
- `/workbenchstatus [workbenchId]` - Werkbank-Status anzeigen
- `/rezepte` - Alle erlernten Rezepte anzeigen

### 🗄️ Datenbank-System
- **Automatische Tabellenerstellung**: Kein manuelles SQL-Import nötig
- **Zwei Haupttabellen**:
  - `player_recipes`: Speichert alle erlernten Rezepte pro Spieler
  - `placed_workbenches`: Speichert alle platzierte Werkbänke mit Haltbarkeitsdaten
- **Migrations-System**: Automatische Updates für bestehende Installationen
- **Optimierte Indizes**: Schnelle Datenbankabfragen

### 🔄 Kompatibilität
- **ESX Framework**: Vollständige Integration
- **oxmysql**: Moderne MySQL-Integration
- **ox_lib**: Modernes UI-Framework
- **ox_target**: Modernes Targeting-System
- **DarkRoses_MapBuilder**: Integration für platzierbare Objekte
- **DarkRoses_Progressbar**: Progressbar-Integration
- **tgiann-inventory**: Optimiert für tgiann-inventory (verwendet `amount` statt `count`)

---

## 🎮 Spieler-Features

### Für Spieler
- ✅ Rezepte lernen durch Items oder Befehle
- ✅ Items an verschiedenen Stationstypen craften
- ✅ Werkbänke als Items kaufen und platzieren
- ✅ Werkbänke upgraden für bessere Performance
- ✅ Werkbänke reparieren bevor sie kaputt gehen
- ✅ Rezept-Status im Menü einsehen
- ✅ Alle erlernten Rezepte mit `/rezepte` anzeigen

### Workbench-Management
- 📊 Status-Anzeige (Haltbarkeit, Level, Zustand)
- 🔧 Reparatur-Optionen
- ⬆️ Upgrade-Möglichkeiten
- 📍 Persistente Platzierung
- 👤 Owner-System (nur Besitzer kann verwalten)

---

## ⚙️ Konfiguration

Das System ist vollständig über die `config.lua` konfigurierbar:

- **Crafting-Stationen**: Standorte, Models, erlaubte Rezepte
- **Rezepte**: Zutaten, Zeit, Animationen, Sichtbarkeit
- **Haltbarkeitssystem**: Kostenlose Crafts, Bruchwahrscheinlichkeit
- **Upgrade-System**: Levels, Anforderungen, Vorteile
- **Reparatur-System**: Reparatur-Items, Dauer, Skill-Checks
- **UI-Einstellungen**: Menütypen, Progressbars, Textgrößen
- **Interaktion**: ox_target oder 3D-Text
- **Benachrichtigungen**: Typen, Cooldowns, Warnungen

---

## 🚀 Installation & Setup

1. **Dependencies installieren:**
   - ESX Framework
   - oxmysql
   - ox_lib
   - ox_target (optional)
   - DarkRoses_MapBuilder (für platzierbare Werkbänke)

2. **Ressource installieren:**
   - In `server.cfg` einbinden
   - Datenbank wird automatisch erstellt

3. **Konfiguration anpassen:**
   - Rezepte in `config.lua` definieren
   - Crafting-Stationen einrichten
   - Workbench-Items erstellen

---

## 📈 Performance

- **Optimierte Datenbankabfragen**: Indizierte Tabellen für schnelle Zugriffe
- **Caching-System**: Workbench-Status wird gecacht
- **Asynchrone Callbacks**: Keine Server-Lags durch asynchrone Inventarprüfungen
- **Efficient Sync**: Nur notwendige Daten werden synchronisiert

---

## 🎁 Was ist im Paket enthalten?

- ✅ Vollständiges Crafting-System
- ✅ Rezeptsystem mit Datenbank
- ✅ Workbench-Haltbarkeitssystem
- ✅ Upgrade-System
- ✅ Reparatur-System
- ✅ Platzierbare Werkbänke
- ✅ Admin-Befehle
- ✅ API & Exports
- ✅ Automatische Datenbank-Erstellung
- ✅ Vollständige Konfiguration
- ✅ Debug-Modus
- ✅ Dokumentierte Exports

---

## 💡 Nutzungsszenarien

Das System eignet sich perfekt für:
- 🏭 Waffenherstellung
- 🧪 Chemie-Labor
- 🔨 Mechaniker-Werkstatt
- 🍕 Lebensmittelherstellung
- 💊 Medikamentenherstellung
- 🎨 Kunsthandwerk
- 🔧 Reparatur-Werkstätten
- Und vieles mehr!

---

## 📞 Support

Bei Fragen oder Problemen:
- Prüfe die `config.lua` für alle Einstellungen
- Aktiviere `Config.Debug = true` für detaillierte Logs
- Nutze die Admin-Befehle für Testing
- Konsultiere die Code-Kommentare für technische Details

---

**Version:** 2.0.0  
**Autor:** Logan  
**Framework:** ESX  
**Kompatibilität:** FiveM (Lua 5.4)

