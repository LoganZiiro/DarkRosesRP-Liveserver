# 🧪 Testen der neuen Leitstellen-Karte

## Schnellstart

### 1. Test-Script aktivieren

Füge in der `fxmanifest.lua` das Test-Script hinzu:

```lua
client_scripts {
    'client/main.lua',
    'client/tablet.lua',
    'client/vehicle_tracking.lua',
    'client/apps/*.lua',
    'TEST_KOORDINATEN.lua'  -- ← Diese Zeile hinzufügen
}
```

**ODER** starte das Script direkt in der F8-Konsole:
```
loadfile TEST_KOORDINATEN.lua
```

### 2. Resource neu starten

```
restart DarkRoses_MDT
```

### 3. Test-Commands verwenden

Öffne den Chat (T) und nutze die Commands:

```
/testhelp           # Zeigt alle verfügbaren Test-Commands
/testcalls          # Erstellt 5 Test-Einsätze auf der Karte
```

---

## 📋 Verfügbare Test-Commands

### Position & Koordinaten

| Command | Beschreibung | Beispiel |
|---------|--------------|----------|
| `/mypos` | Zeigt deine aktuelle Position | `/mypos` |
| `/vehiclepos` | Zeigt Fahrzeug-Position und Heading | `/vehiclepos` |
| `/waypointpos` | Zeigt Koordinaten des Waypoints | `/waypointpos` |
| `/coordtest` | Testet Koordinaten-Konvertierung | `/coordtest` |

### Einsätze erstellen

| Command | Beschreibung | Beispiel |
|---------|--------------|----------|
| `/testcall [priority]` | Erstellt Einsatz an deiner Position | `/testcall emergency` |
| `/testcalls` | Erstellt 5 Test-Einsätze an verschiedenen Orten | `/testcalls` |

**Prioritäten:** `low`, `normal`, `high`, `emergency`

### Locations

| Command | Beschreibung | Beispiel |
|---------|--------------|----------|
| `/findlocation [name]` | Zeigt Location-Koordinaten | `/findlocation mrpd` |
| `/findlocation` | Liste aller verfügbaren Locations | `/findlocation` |

**Verfügbare Locations:**
- `downtown`, `vinewood`, `sandyshores`, `paletobay`
- `airport`, `port`, `grovestreet`, `ballas`
- `mrpd`, `vespucci`, `pillbox`, `delperro`

---

## 🎯 Test-Szenarien

### Szenario 1: Basis-Funktionalität testen

1. **Öffne die Leitstelle im Tablet**
   - Drücke die Tablet-Taste
   - Navigiere zu "Polizei" → "Leitstelle"

2. **Erstelle Test-Einsätze**
   ```
   /testcalls
   ```

3. **Prüfe die Karte**
   - Siehst du 5 Einsatz-Marker auf der GTA 5 Karte?
   - Sind sie farblich unterschiedlich? (Blau, Gelb, Orange, Rot)
   - Pulsiert der Notfall-Einsatz (rot)?

### Szenario 2: Eigene Position testen

1. **Gehe zu einem bekannten Ort** (z.B. Mission Row PD)

2. **Prüfe deine Koordinaten**
   ```
   /mypos
   ```
   Mission Row PD sollte ungefähr sein: X: 425, Y: -980

3. **Erstelle einen Einsatz an deiner Position**
   ```
   /testcall emergency
   ```

4. **Öffne die Leitstelle** und prüfe:
   - Ist der Marker an der richtigen Stelle?
   - Zeigt er deine aktuelle Position korrekt an?

### Szenario 3: Fahrzeug-Tracking testen

1. **Steige in ein Polizei-Fahrzeug**

2. **Starte das Tracking**
   ```
   Drücke F7 (oder nutze /toggle_tracking)
   ```

3. **Prüfe deine Fahrzeug-Position**
   ```
   /vehiclepos
   ```

4. **Fahre herum und öffne die Leitstelle**
   - Siehst du einen grünen Pfeil-Marker?
   - Zeigt der Pfeil in die Fahrtrichtung?
   - Bewegt sich der Marker mit?

### Szenario 4: Koordinaten-Präzision testen

1. **Setze einen Waypoint auf der Karte**

2. **Prüfe die Koordinaten**
   ```
   /waypointpos
   ```

3. **Teste die Konvertierung**
   ```
   /coordtest
   ```

4. **Vergleiche**:
   - GTA Koordinaten → Karten-Prozente
   - Ist die Umrechnung plausibel?

### Szenario 5: Alle Locations testen

1. **Liste alle Locations**
   ```
   /findlocation
   ```

2. **Erstelle Test-Einsätze**
   ```
   /testcalls
   ```

3. **Prüfe in der Leitstelle**:
   - Downtown (Stadtzentrum)
   - Flughafen (unten links)
   - Sandy Shores (rechts oben)
   - Paleto Bay (oben)
   - Pillbox Hill (Zentrum)

---

## ✅ Checkliste: Was sollte funktionieren?

### Karte

- [ ] GTA 5 Los Santos Karte wird angezeigt
- [ ] Karte ist nicht zu hell/dunkel
- [ ] Grid ist dezent sichtbar
- [ ] Karte ist zentriert

### Einsatz-Marker

- [ ] Marker werden an korrekten Positionen angezeigt
- [ ] Farben entsprechen Priorität:
  - [ ] 🔵 Blau = Niedrig
  - [ ] 🟡 Gelb = Normal
  - [ ] 🟠 Orange = Hoch
  - [ ] 🔴 Rot = Notfall
- [ ] Notfall-Marker pulsieren
- [ ] Hover-Effekt funktioniert (Marker wird größer)
- [ ] Klick auf Marker öffnet Details

### Fahrzeug-Marker

- [ ] Fahrzeuge werden als Pfeile angezeigt
- [ ] Pfeil zeigt in Fahrtrichtung
- [ ] Farbe zeigt Status:
  - [ ] 🟢 Grün = Verfügbar
  - [ ] 🔴 Rot = Beschäftigt
- [ ] Marker bewegen sich in Echtzeit
- [ ] Hover-Effekt funktioniert

### Koordinaten-System

- [ ] GTA Koordinaten werden korrekt konvertiert
- [ ] Locations sind an richtigen Stellen
- [ ] Keine Marker außerhalb der Karte
- [ ] Präzision ist akzeptabel (±50m)

---

## 🐛 Fehlersuche

### Problem: Marker werden nicht angezeigt

**Lösung:**
1. Öffne F8-Konsole
2. Prüfe auf JavaScript-Fehler
3. Stelle sicher, dass Einsätze existieren: `/testcalls`

### Problem: Marker sind an falschen Positionen

**Lösung:**
1. Prüfe `MAP_BOUNDS` in `dispatch.js`:
   ```javascript
   const MAP_BOUNDS = {
       minX: -4000, maxX: 4000,
       minY: -4000, maxY: 8000
   };
   ```
2. Passe Werte an deine Karte an

### Problem: Karte wird nicht angezeigt

**Lösung:**
1. Prüfe ob die Kartendatei geladen wird (F12 → Network Tab)
2. Nutze eine lokale Kartendatei statt Online-URL
3. Prüfe CSS in `dispatch.css` Zeile 123

### Problem: Fahrzeug-Tracking funktioniert nicht

**Lösung:**
1. Stelle sicher, dass du in einem Fahrzeug bist
2. Aktiviere Tracking: `F7` oder `/toggle_tracking`
3. Prüfe Server-Logs auf Fehler

### Problem: Koordinaten stimmen nicht

**Lösung:**
1. Verwende `/coordtest` um Konvertierung zu prüfen
2. Vergleiche mit bekannten Locations: `/findlocation mrpd`
3. Passe `MAP_BOUNDS` bei Bedarf an

---

## 📸 Screenshots zum Vergleichen

### Erwartete Ansicht:

```
┌─────────────────────────────────────┐
│  🗺️ Los Santos                🎯 🚗 │
├─────────────────────────────────────┤
│                                     │
│         [Paleto Bay]                │
│              🔵                      │
│                                     │
│    🟢 ← Fahrzeug                    │
│         (Pfeil zeigt Richtung)      │
│                                     │
│      [Downtown]                     │
│  🔴 [MRPD]  🟡                      │
│              ⏸ Pulsierend           │
│                                     │
│                [Sandy Shores]       │
│                      🟠             │
│  [Airport]                          │
│    🔵                               │
└─────────────────────────────────────┘
```

---

## 💡 Tipps

1. **F8-Konsole nutzen**: Viele Commands geben detaillierte Info in der F8-Konsole aus

2. **Test-Script nach dem Testen entfernen**: 
   - Entferne `TEST_KOORDINATEN.lua` aus der `fxmanifest.lua`
   - Oder kommentiere es aus: `-- 'TEST_KOORDINATEN.lua'`

3. **Eigene Kartendatei verwenden**: 
   - Lade eine hochauflösende GTA 5 Karte herunter
   - Speichere sie in `html/apps/dispatch/`
   - Ändere die URL in `dispatch.css`

4. **Koordinaten-Grenzen optimieren**:
   - Nutze `/coordtest` an verschiedenen Ecken der Karte
   - Passe `MAP_BOUNDS` für perfekte Präzision an

---

## 📞 Support

Falls Probleme auftreten:

1. Prüfe die F8-Konsole auf Fehler
2. Prüfe die Browser-Konsole (F12) auf JavaScript-Fehler
3. Lies die Dokumentation:
   - `KARTEN_KOORDINATEN_README.md`
   - `LEITSTELLEN_KARTE_CHANGELOG.md`

---

**Viel Erfolg beim Testen! 🚀**

