# 🔐 Sicherheits-Features

## Zugriffskontrolle

Das DarkRoses Garage System verfügt über mehrere Sicherheitsebenen, um unbefugten Zugriff auf Fahrzeuge zu verhindern.

## 🔑 Schlüssel-System (VehicleKeyChain)

### Funktionsweise

Das System nutzt [VehicleKeyChain von kiminaze](https://docs.kiminaze.de/scripts/vehiclekeychain) für die Schlüssel-Verwaltung.

**Beim Einparken:**
- Spieler muss einen gültigen Fahrzeugschlüssel besitzen
- Ohne Schlüssel: Fehlermeldung "Du hast keinen Schlüssel für dieses Fahrzeug"
- Fahrzeug wird NICHT eingeparkt

**Beim Ausparken:**
- Spieler muss einen gültigen Fahrzeugschlüssel besitzen
- Ohne Schlüssel: Fahrzeug bleibt in der Garage
- Fehlermeldung wird angezeigt

### Vorteile

✅ **Realismus**: Nur mit Schlüssel Zugriff  
✅ **Mehrere Besitzer**: Schlüssel können geteilt werden  
✅ **Flexibilität**: Jobs können Master-Keys haben  
✅ **Sicherheit**: Verhindert Fahrzeugdiebstahl aus Garagen

## 🏢 Job-basierte Kontrolle

### Garagen-Zugriff

Garagen können auf bestimmte Jobs beschränkt werden:

```lua
Config.Garages = {
    ['police'] = {
        allowedJobs = {'police', 'sheriff'},
        -- ...
    }
}
```

**Nur Spieler mit dem entsprechenden Job können:**
- Die Garage sehen
- Das Garagen-Menü öffnen
- Fahrzeuge ein-/ausparken

## 🚗 Fahrzeug-Whitelist

### Erlaubte Fahrzeuge

Kontrolliere welche Fahrzeuge eingeparkt werden dürfen:

```lua
Config.Garages = {
    ['police'] = {
        allowedVehicles = {
            'police',
            'police2',
            'police3'
        }
    }
}
```

**Vorteile:**
- Verhindert falsche Fahrzeuge in Job-Garagen
- Organisiert Fahrzeugflotten
- Verhindert Missbrauch

## 👤 Besitzer-Validierung

### Datenbank-Prüfung

Server-seitig wird geprüft:
- Ist der Spieler der Besitzer? (Identifier-Check)
- Existiert das Fahrzeug in der Datenbank?
- Ist das Fahrzeug bereits ausgeparkt?

### Schutz vor Exploits

❌ **Verhindert:**
- Fremde Fahrzeuge ausparken
- Duplikation von Fahrzeugen
- SQL-Injection (durch oxmysql)
- Client-seitige Manipulation

## 🛡️ Sicherheits-Layers

### Layer 1: Job-Check
```
Spieler → Job prüfen → Zugriff erlauben/verweigern
```

### Layer 2: Schlüssel-Check
```
Spieler → Schlüssel prüfen → Aktion erlauben/verweigern
```

### Layer 3: Besitzer-Check
```
Spieler → Identifier prüfen → Fahrzeug ausgeben/verweigern
```

### Layer 4: Fahrzeug-Whitelist
```
Fahrzeug → Model prüfen → Einparken erlauben/verweigern
```

## 📊 Sicherheits-Flow

### Fahrzeug Ausparken

```
1. Spieler öffnet Garage
   ↓
2. System prüft Job
   ↓ (OK)
3. System zeigt Fahrzeuge an
   ↓
4. Spieler wählt Fahrzeug
   ↓
5. Server prüft Besitzer
   ↓ (OK)
6. Server prüft Schlüssel ✅ NEU
   ↓ (OK)
7. Fahrzeug wird gespawnt
```

### Fahrzeug Einparken

```
1. Spieler fährt zur Garage
   ↓
2. System prüft Job
   ↓ (OK)
3. System prüft Fahrzeug-Model
   ↓ (OK)
4. Server prüft Schlüssel ✅ NEU
   ↓ (OK)
5. Fahrzeug wird eingeparkt
```

## 🚨 Fehlermeldungen

| Fehler | Bedeutung | Ursache |
|--------|-----------|---------|
| "Kein Schlüssel" | Schlüssel fehlt | VehicleKeyChain Check |
| "Keine Berechtigung" | Job/Besitzer-Check | ESX Permission |
| "Fahrzeug nicht erlaubt" | Whitelist | Model-Check |
| "Zu weit entfernt" | Radius-Check | Distance-Check |

## 🔧 Admin-Bypass

Admins können über das Admin-Menü:
- ✅ Garagen erstellen/bearbeiten/löschen
- ❌ NICHT: Fremde Fahrzeuge ausparken (Schlüssel bleibt Pflicht)

**Warum?**
- Realismus wahren
- Missbrauch verhindern
- Schlüssel-System respektieren

## 🎯 Best Practices

### Für Server-Owner

1. **Schlüssel richtig verteilen**
   - Master-Keys für Job-Fahrzeuge
   - Individuelle Keys für Spieler-Fahrzeuge

2. **Job-Whitelist nutzen**
   - Verhindert falsche Fahrzeuge
   - Organisiert Flotten

3. **Garagen-Zugriff kontrollieren**
   - Pro Job separate Garagen
   - Öffentliche Garagen für alle

### Für Spieler

1. **Schlüssel sicher verwahren**
   - Nicht an Unbekannte geben
   - Bei Verlust neue erstellen lassen

2. **Job-Fahrzeuge richtig nutzen**
   - Nur im Dienst verwenden
   - Nach Dienst einparken

## 📝 Sicherheits-Log

Das System loggt automatisch:
- Wer welches Fahrzeug ausparkt
- Wann Fahrzeuge eingeparkt werden
- Automatisches Einparken nach Timeout

**Verfügbar in Datenbank:**
- `darkroses_garage_vehicles` - Historie
- `darkroses_garage_tracking` - Aktuelle Fahrzeuge

## 🔍 Audit-Trail

Alle Aktionen sind nachvollziehbar:

```sql
-- Wer hat Fahrzeug XYZ ausgeparkt?
SELECT * FROM darkroses_garage_vehicles 
WHERE plate = 'ABC123' 
ORDER BY stored_time DESC;

-- Welche Fahrzeuge sind aktuell draußen?
SELECT * FROM darkroses_garage_tracking;
```

## ⚠️ Bekannte Einschränkungen

1. **Schlüssel-Bypass**: Admins mit VehicleKeyChain-Bypass können immer zugreifen
2. **Master-Keys**: Job-Master-Keys geben vollen Zugriff
3. **Temporary Keys**: Temporäre Schlüssel funktionieren auch

**Lösung**: Korrekte VehicleKeyChain-Konfiguration verwenden!

---

**Zusammenfassung:**  
Das System bietet mehrschichtige Sicherheit durch Job-Checks, Schlüssel-Validierung und Besitzer-Prüfung. Die Integration mit VehicleKeyChain sorgt für realistisches und sicheres Fahrzeug-Management.

