# DarkRoses MapBuilder - Professionelles Map-Building System für FiveM

## 🎯 Übersicht

Der **DarkRoses MapBuilder** ist ein vollständiges, professionelles System zur Platzierung und Verwaltung von Objekten in deinem FiveM-Server. Perfekt für Admins, Builder und Content-Creator, die ihre Map individuell gestalten möchten - ohne komplizierte Tools oder externe Programme!

---

## ✨ Hauptfunktionen

### 🎨 **Intuitives Objekt-Platzierungssystem**
- **Gizmo-Basierte Positionierung**: Nutze ein professionelles Gizmo-System für präzise Positionierung und Rotation von Objekten
- **Live-Vorschau**: Sieh deine Objekte in Echtzeit während der Platzierung
- **Einfache Bedienung**: Keine Vorkenntnisse erforderlich - lerne es in Minuten!

### 📦 **Umfangreiche Objekt-Verwaltung**
- **Permanente & Temporäre Objekte**: Erstelle Objekte die für immer bleiben oder nach einer bestimmten Zeit automatisch verschwinden (bis zu 20160 Minuten)
- **Scene Type Filter**: Organisiere Objekte nach Typen (z.B. "christmas", "event", etc.) und verstecke bestimmte Typen wenn nötig
- **Kollision & Freeze Einstellungen**: Bestimme ob Objekte Kollision haben und ob sie statisch (eingefroren) oder dynamisch sind
- **Automatische Synchronisation**: Alle Objekte werden automatisch für alle Spieler synchronisiert

### 🗂️ **Projekt-Management System**
- **Projekt-Organisation**: Gruppiere Objekte in Projekten für bessere Übersicht
- **Rendering-Toggle**: Aktiviere oder deaktiviere Projekte mit einem Klick - perfekt für saisonale Events!
- **Projekt-Details**: Übersicht über alle Projekte mit Objektanzahl, Ersteller und Erstellungsdatum
- **YMAP Export**: Exportiere deine Projekte als YMAP-Dateien für die Verwendung in CodeWalker oder als Streaming-Resource

### 🔧 **Flexibles Permission-System**
- **Mehrere Auth-Methoden**: Unterstützt ACE, Discord, Steam, License oder "everyone" Modus
- **Granulare Kontrolle**: Bestimme genau wer Objekte platzieren, bearbeiten und löschen darf
- **Item-basierte Berechtigungen**: Objekte können mit verschiedenen Berechtigungstypen erstellt werden (none, job, everyone)

### 🎮 **Item-System Integration**
- **Item-basierte Platzierung**: Erstelle Items die beim Verwenden einen Objekt-Platzierungs-Modus öffnen
- **Flexible Item-Gruppen**: Definiere Item-Gruppen mit mehreren Objekten zur Auswahl
- **ox_target Integration**: Interagiere mit platzierten Objekten direkt im Spiel (Verschieben, Löschen, Berechtigungen ändern)
- **Multi-Framework Support**: Kompatibel mit ESX, QBCore und anderen Frameworks

### 📋 **Predefined Props System**
- **Riesige Objekt-Bibliothek**: Lade tausende von Objekten aus einer Online-Quelle (GitHub)
- **Custom Props**: Definiere deine eigenen favorisierten Objekte in der Config
- **Chunk-basiertes Laden**: Optimiertes Laden großer Objektlisten ohne Performance-Probleme
- **Suchbare Listen**: Finde schnell das richtige Objekt mit der integrierten Suche

### 🎯 **Performance-Optimierungen**
- **Intelligentes Rendering**: Objekte werden nur in der Nähe des Spielers geladen (konfigurierbare Render-Distanz)
- **Dynamische Scan-Intervalle**: Nahe Objekte werden häufiger aktualisiert, entfernte seltener
- **Rate Limiting**: Begrenzt die Anzahl gleichzeitig gerenderter Objekte für optimale Performance
- **Fade-In Animationen**: Sanfte Einblendungen für ein professionelles Erlebnis

### 🔌 **Export-Funktionen für Entwickler**
- **startBuildMode**: Starte den Platzierungsmodus programmatisch aus anderen Ressourcen
- **deleteObject**: Lösche Objekte per ID
- **deleteClosestObject**: Lösche das nächstgelegene Objekt
- **deleteObjectsInRadius**: Lösche alle Objekte in einem bestimmten Radius
- **getClosestObject**: Finde das nächstgelegene Objekt zu bestimmten Koordinaten

### 📊 **Datenbank-Integration**
- **MySQL/MariaDB Support**: Alle Objekte werden sicher in der Datenbank gespeichert
- **Automatische Cleanup**: Abgelaufene Objekte werden automatisch entfernt
- **Discord Logging**: Automatische Logs für alle wichtigen Aktionen (platzieren, löschen, verschieben)
- **Vollständige Objekt-Historie**: Jedes Objekt speichert Ersteller, Erstellungszeit, Scene Type und mehr

### 🌐 **Multi-Language Support**
- **Deutsch & Englisch**: Vollständige Übersetzungen für beide Sprachen
- **Einfach erweiterbar**: Neue Sprachen können einfach hinzugefügt werden

---

## 🛠️ Technische Features

### Kompatibilität
- ✅ **ox_lib** Integration für moderne UI
- ✅ **oxmysql** für Datenbankzugriffe
- ✅ **ox_target** für Objekt-Interaktionen
- ✅ **ESX & QBCore** Framework Support
- ✅ **Mehrere Inventory-Systeme**: ox_inventory, qb_inventory, tgiann_inventory

### Konfiguration
- ✅ Umfangreiche Config-Datei mit allen Einstellungen
- ✅ Permission-System konfigurierbar (ACE, Discord, Steam, License, Everyone)
- ✅ Render-Distanzen und Performance-Einstellungen anpassbar
- ✅ Custom Predefined Props einfach hinzufügbar

### Sicherheit
- ✅ Server-seitige Berechtigungsprüfung
- ✅ Validierung aller Eingaben
- ✅ Schutz vor unbefugtem Zugriff
- ✅ Discord Logging für Audit-Trails

---

## 📝 Beispiel-Anwendungen

### 🎄 Saisonale Events
Erstelle temporäre Weihnachtsdekorationen die automatisch nach dem Event entfernt werden.

### 🏗️ Baustellen & Roadworks
Platziere Barrieren und Absperrungen für Roleplay-Szenarien.

### 🎪 Events & Festivals
Organisiere Events mit Projekten und schalte sie ein/aus wenn nötig.

### 🏠 Immobilien-Erweiterungen
Platziere Möbel und Dekorationen für Häuser und Wohnungen.

### 🚗 Verkehrsmanagement
Platziere Verkehrsschilder und Markierungen für realistische Straßen.

---

## 💡 Warum DarkRoses MapBuilder?

### ✅ **Alles-in-Einem Lösung**
Keine Notwendigkeit für mehrere Tools oder externe Programme - alles funktioniert direkt im Spiel!

### ✅ **Benutzerfreundlich**
Intuitive Bedienung die auch für Anfänger verständlich ist, aber mächtig genug für Profis.

### ✅ **Performance-optimiert**
Intelligente Rendering-Systeme die auch bei hunderten Objekten stabil laufen.

### ✅ **Vollständig erweiterbar**
Export-Funktionen und Callbacks ermöglichen die Integration in andere Ressourcen.

### ✅ **Regelmäßig aktualisiert**
Aktive Entwicklung mit neuen Features und Bug-Fixes.

---

## 📦 Was ist enthalten?

- ✅ Vollständiger Source-Code (kein Obfuscated)
- ✅ Datenbank-Schema und Installations-Anleitung
- ✅ Ausführliche Config-Datei mit Kommentaren
- ✅ Deutsche und Englische Übersetzungen
- ✅ Beispiel-Item-Konfigurationen
- ✅ Support und Dokumentation

---

## 🎓 Für wen ist dieses Script?

- **Server-Admins**: Die ihre Map individuell gestalten möchten
- **Builder**: Die professionelle Map-Edits erstellen wollen
- **Content-Creator**: Die ihre eigenen Maps entwickeln
- **Entwickler**: Die ein flexibles Objekt-System in ihre Ressourcen integrieren möchten

---

## 📞 Support

Bei Fragen oder Problemen steht unser Support-Team zur Verfügung. Wir helfen gerne bei der Einrichtung und beantworten alle Fragen rund um das Script.

---

**🚀 Erlebe Map-Building auf einem neuen Level!**

*Mit dem DarkRoses MapBuilder hast du die volle Kontrolle über deine Map und kannst sie genau so gestalten, wie du sie dir vorstellst.*

