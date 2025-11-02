# Changelog

## Version 1.0.0 (2024-11-02)

### Features
- ✅ Initiales Release
- ✅ OX_Target Integration für Garagen-Interaktion
- ✅ OX_Lib Menüs (moderne UI)
- ✅ Automatisches Einparken nach 2 Stunden Inaktivität
- ✅ Mehrere Spawn-Punkte pro Garage (Standard: 2)
- ✅ Admin-Menü für Garagen-Verwaltung (`/garageadmin`)
- ✅ Job-basierte Zugriffskontrolle
- ✅ Fahrzeug-Whitelist System
- ✅ Anpassbarer Erkennungsradius pro Garage
- ✅ Blip-System für Garagen auf der Map
- ✅ Datenbank-Persistenz für Fahrzeuge und Garagen
- ✅ Mehrsprachigkeit (Deutsch & Englisch)
- ✅ Vollständige Fahrzeug-Persistenz:
  - Sprit-Speicherung (DarkRoses_Gasstation)
  - Schaden-Speicherung (VehicleDeformation)
- ✅ Schlüssel-basierte Zugriffskontrolle (VehicleKeyChain)

### Garagen
- 3 vorkonfigurierte Garagen:
  - Polizei (Mission Row)
  - Krankenhaus (Pillbox)
  - Mechaniker (Benny's)

### Technisch
- ESX Legacy kompatibel
- oxmysql für Datenbank
- ox_lib für Menüs und Benachrichtigungen
- ox_target für Interaktionen
- DarkRoses_Gasstation für Sprit-System
- VehicleDeformation für Schaden-Speicherung ([Dokumentation](https://docs.kiminaze.de/free-scripts/vehicledeformation/exports-client))
- VehicleKeyChain für Schlüssel-Verwaltung ([Dokumentation](https://docs.kiminaze.de/scripts/vehiclekeychain))

### Datenbank
- 3 Tabellen:
  - `darkroses_garage_vehicles` - Gespeicherte Fahrzeuge
  - `darkroses_garages` - Custom Garagen
  - `darkroses_garage_tracking` - Fahrzeug-Tracking

### Dokumentation
- README.md - Vollständige Dokumentation
- INSTALLATION.md - Schnellstart-Anleitung
- EXAMPLES.md - Beispiel-Konfigurationen für verschiedene Jobs
- LOCALES.md - Mehrsprachigkeits-Guide

---

## Geplante Features (Future Updates)

### Version 1.1.0
- [ ] Garagen-Kategorien (Öffentlich, Job, Gang)
- [ ] Fahrzeug-Schaden speichern/wiederherstellen
- [ ] Garagen-Upgrade-System (mehr Plätze, schnellerer Zugriff)
- [ ] Shared-Garagen für Teams

### Version 1.2.0
- [ ] Statistiken (meistgenutzte Fahrzeuge, etc.)
- [ ] Garagen-Logs für Admins
- [ ] Impound-System (Abgeschleppte Fahrzeuge)
- [ ] Reparatur-Option beim Ausparken (gegen Gebühr)

### Community-Requests
- Weitere Sprachen (Französisch, Spanisch, etc.)
- Discord-Webhook für Admin-Aktionen
- Unterschiedliche Einpark-Zeiten pro Job
- Automatische Reinigung (Fahrzeug-Wash beim Einparken)

---

**Feedback und Feature-Requests sind willkommen!**

