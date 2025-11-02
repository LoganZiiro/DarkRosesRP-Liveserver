# 🚀 Schnelle Installation

## Schritt 1: SQL ausführen
```bash
Führe die Datei sql/install.sql in deiner Datenbank aus
```

## Schritt 2: Server.cfg
```cfg
ensure DarkRoses_JobGarage
```

## Schritt 3: Dependencies prüfen
Stelle sicher, dass folgende Ressourcen **VOR** DarkRoses_JobGarage starten:
- es_extended
- oxmysql
- ox_lib
- ox_target
- DarkRoses_Gasstation
- VehicleDeformation ([Download](https://github.com/kiminaze/kimi_vehicledeformation))
- VehicleKeyChain ([Dokumentation](https://docs.kiminaze.de/scripts/vehiclekeychain))

## Schritt 4: Server neu starten
```bash
restart your-server-name
```

## Schritt 5: Testen
1. Logge dich ein
2. Gehe zu einer vorkonfigurierten Garage (siehe config.lua):
   - Polizei: `452.6, -1017.4, 28.4`
   - Krankenhaus: `294.3, -574.3, 43.2`
   - Mechaniker: `-348.9, -133.7, 39.0`
3. Teste die OX_Target Interaktion

## Admin-Funktionen nutzen
```
/garageadmin
```

## Koordinaten für neue Garagen finden
```
/getcoords
```

## Bei Problemen
1. Prüfe die Server-Console auf Fehler
2. Prüfe F8-Console auf Client-Fehler
3. Stelle sicher dass alle Dependencies korrekt laufen
4. Prüfe ob die SQL-Tabellen erstellt wurden

---

✅ **Installation abgeschlossen!**

Weitere Details und Konfiguration: siehe [README.md](README.md)

