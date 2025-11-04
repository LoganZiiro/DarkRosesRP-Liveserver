# 🎮 DarkRoses Storage System - Features

## ✨ Hauptfunktionen

### 🔐 Sicherheit

**Passwortschutz**
- Passwörter werden sicher gehasht gespeichert
- Minimum 4 Zeichen
- Jederzeit vom Besitzer änderbar
- Passwort wird niemals im Klartext gespeichert

**6-stellige Schließfachnummer**
- Zufällig generiert und einzigartig
- Ermöglicht Zugriff durch andere Personen
- Wird bei der Erstellung angezeigt

**Zugriffsprotokolle**
- Jede Aktion wird protokolliert
- Nachverfolgbar in der Datenbank
- Timestamps für alle Aktionen

### 💰 Miet-System

**Flexible Mietzeiträume**
- Miete für 1-4 Wochen im Voraus bezahlbar
- Automatische Berechnung der Gesamtkosten
- Jederzeit verlängerbar

**Automatische Verwaltung**
- Warnung 2 Tage vor Ablauf (konfigurierbar)
- Automatische Löschung 7 Tage nach Ablauf
- Stündliche Überprüfung abgelaufener Lager

**Preisgestaltung**
- 4 verschiedene Lagergrößen
- Unterschiedliche Preise pro Woche
- Komplett konfigurierbar

### 📦 Lager-Größen

| Größe | Slots | Gewicht | Standard-Preis/Woche |
|-------|-------|---------|---------------------|
| Klein | 25 | 50kg | $5,000 |
| Mittel | 50 | 100kg | $8,500 |
| Groß | 100 | 200kg | $15,000 |
| Extra Groß | 150 | 350kg | $25,000 |

*Alle Werte können in der config.lua angepasst werden*

### 🕵️ Anonymisierung

**Name verbergen**
- Besitzername wird als "███████" angezeigt
- Schützt vor Identifizierung durch Polizei
- Kosten: $10,000 (standard)
- **NEU:** Schützt auch vor Behördenzugriff

**Cooldown-System**
- 48 Stunden zwischen Anonymisierungen
- Verhindert Missbrauch
- Konfigurierbar

**Toggle-Funktion**
- Kann jederzeit an/ausgeschaltet werden
- Kostet bei jeder Änderung
- Status wird gespeichert

### 🚔 Behördenzugriff

**Autorisierte Jobs**
- Polizei, Rettungsdienst (Standard)
- Weitere Jobs in Config hinzufügbar
- Separates Behörden-Menü

**Zugriffsmöglichkeiten**
- Normaler Zugriff über "Lager öffnen" (mit Passwort)
- Behördenzugriff über Lager-Übersicht (ohne Passwort)

**Erweiterte Funktionen**
- **Lager-Übersicht**: Alle nicht-anonymen Lager anzeigen
- **Sperrfunktion**: Lager temporär sperren
  - Grund der Sperrung erforderlich
  - Nur Behörden können gesperrte Lager öffnen
  - Sperrung kann jederzeit aufgehoben werden

**Sicherheitsmechanismen**
- Nur bei nicht-anonymisierten Lagern
- Besitzer erhält Benachrichtigung nur bei Zugriff ohne Passwort
- Name und Job des Zugreifenden wird angezeigt
- Alle Zugriffe werden protokolliert

**Transparenz**
- Besitzer wird über Behördenzugriff informiert
- Zeitstempel des Zugriffs
- Grund des Zugriffs (Job-Name)
- Sperrgrund wird dokumentiert

### 🗺️ Standorte

**4 Standard-Standorte:**

1. **Sandy Shores Lager**
   - Koordinaten: `vector3(1733.93, 3710.09, 34.14)`
   - Ländliche Gegend

2. **Paleto Bay Lager**
   - Koordinaten: `vector3(-137.82, 6356.09, 31.49)`
   - Nördliche Region

3. **La Mesa Lager**
   - Koordinaten: `vector3(815.09, -2145.32, 29.62)`
   - Industriegebiet

4. **Vespucci Beach Lager**
   - Koordinaten: `vector3(-1091.45, -1637.56, 4.64)`
   - Strandnähe

**Anpassbar:**
- Beliebig viele Standorte hinzufügbar
- Blips konfigurierbar (Sprite, Farbe, Größe)
- ox_target Zonen einstellbar

### 🎯 ox_target Integration

**Moderne Interaktion**
- Keine Marker-Loops (bessere Performance)
- Visuelle Anzeige bei Annäherung
- Klick oder Tastendruck zum Öffnen
- Debug-Modus zum Einrichten

**Konfigurierbar:**
- Zonengröße anpassbar
- Icon wählbar (FontAwesome)
- Label änderbar
- Rotation einstellbar

### 🎨 Benutzeroberfläche

**ox_lib Menüs**
- Moderne, übersichtliche UI
- Kontext-Menüs
- Input-Dialoge
- Alert-Dialoge
- Benachrichtigungen

**Intuitive Navigation**
- Hauptmenü mit allen Optionen
- Untermenüs für spezifische Aktionen
- Zurück-Navigation
- Klare Beschreibungen

### 📦 TGIANN Inventory Integration

**Volle Kompatibilität**
- Automatische Stash-Registrierung
- Slots und Gewicht aus Config
- Standard TGIANN Exports
- Funktioniert out-of-the-box

**Unterstützte Funktionen:**
- Items lagern
- Items entnehmen
- Gewichtsbegrenzung
- Slot-Begrenzung

### 🌍 Multi-Language Support

**Unterstützte Sprachen:**
- 🇩🇪 Deutsch (de)
- 🇬🇧 English (en)

**Einfach erweiterbar:**
- Neue Sprachen in 5 Minuten
- Übersichtliche Struktur
- Detaillierte Anleitung (`TRANSLATION_GUIDE.md`)
- Platzhalter-System für dynamische Texte

**Übersetzbare Elemente:**
- Alle Menütexte
- Benachrichtigungen
- Fehlermeldungen
- Beschreibungen
- Button-Labels

### 🔧 Verwaltungsfunktionen

**Für Besitzer:**
- Übersicht aller eigenen Lager
- Miete verlängern
- Passwort ändern
- Anonymisierung an/aus
- Details einsehen

**Für Nutzer:**
- Zugriff mit Nummer + Passwort
- Items einlagern/entnehmen
- Lager-Info einsehen

### 💾 Datenbank

**Zwei Tabellen:**

1. `darkroses_storage`
   - Speichert alle Lager-Informationen
   - Owner, Größe, Miete, etc.
   - Anonymisierungs-Status

2. `darkroses_storage_access_log`
   - Protokolliert alle Zugriffe
   - Wer, wann, welche Aktion
   - Für Audits und Sicherheit

**Performance:**
- Indizierte Felder
- Optimierte Queries
- Auto-Cleanup

### 🎛️ Konfiguration

**Komplett anpassbar:**
- Standorte
- Lagergrößen
- Preise
- Cooldowns
- Mietzeiten
- Lösch-Zeiten
- Sprache
- Währung

**Einfache Config:**
- Eine zentrale Datei
- Übersichtliche Struktur
- Kommentiert
- Beispiele enthalten

## 🚀 Performance

- **Keine Marker-Loops:** ox_target statt DrawMarker
- **Optimierte Queries:** Indizierung und Caching
- **Event-basiert:** Keine ständigen Checks
- **Client/Server Trennung:** Klare Aufgabenverteilung

## 🛡️ Sicherheit

- **Passwort-Hashing:** Niemals Klartext
- **Server-Side Validation:** Keine Client-Manipulationen
- **SQL Injection geschützt:** Prepared Statements
- **Access Control:** Owner-Prüfungen

## 📊 Statistiken

- **4** Standard-Standorte
- **4** Lager-Größen
- **2** Sprachen
- **Unbegrenzt** Lager pro Spieler
- **6-stellige** Schließfachnummern (1 Million Kombinationen)

## 🔄 Automatisierung

- Stündliche Bereinigung abgelaufener Lager
- Automatische Stash-Registrierung beim Start
- Cooldown-Verwaltung
- Miet-Ablauf-Checks

## 📱 Benachrichtigungen

**Typen:**
- ✅ Erfolg (Grün)
- ❌ Fehler (Rot)
- ℹ️ Info (Blau)

**Wann:**
- Lager erstellt
- Passwort geändert
- Miete verlängert
- Anonymisierung geändert
- Fehler aufgetreten

## 🎓 Benutzerfreundlichkeit

- Klare Menüstruktur
- Hilfreiche Beschreibungen
- Sofortiges Feedback
- Fehlerbehandlung
- Tutorial nicht nötig

## 🔌 Kompatibilität

**Benötigt:**
- ESX Framework
- oxmysql
- ox_lib
- ox_target
- tgiann-inventory

**Kompatibel mit:**
- Allen ESX-basierten Servern
- Standard FiveM Resources
- Anderen tgiann Scripts

---

**Version:** 1.0.0  
**Entwickelt für:** DarkRoses RP  
**Lizenz:** Private Use

