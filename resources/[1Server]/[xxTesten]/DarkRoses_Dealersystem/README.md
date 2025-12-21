# DarkRoses Dealer System

Ein vollständig lokalisiertes Dealer-System für ESX mit ox_lib Menüs, Notifier-Benachrichtigungen und Reputation.

## Features
- Anmeldung über NPC mit `ShowInteractiveNotification`
- Dynamische SMS-Aufträge inkl. GPS-Blip/Käufer-NPC und automatischer Handy-SMS (phone-Export)
- Verkaufskontrolle (Item-Check, Bezahlung auf konfigurierbares Konto)
- Reputation (Pluspunkte bei pünktlicher Lieferung, Minuspunkte bei Versagen)
- Admin-Menü (ox_lib Context) zum Speichern/Löschen von Käufer-Locations direkt im Spiel
- Sämtliche Texte in `locales/*.json` pflegbar
- Serverseitige Validierung & oxmysql Persistenz

## Voraussetzungen
- ESX (1.2+ oder Legacy)
- [ox_lib](https://github.com/overextended/ox_lib)
- [oxmysql](https://github.com/overextended/oxmysql)
- Eine Ressource `Notifier` mit den Exporten `ShowNotification` und `ShowInteractiveNotification`
- Eine Ressource `phone` mit `exports['phone']:sendSMS`

## Installation
1. Ordner `DarkRoses_Dealersystem` in den `resources`-Ordner legen.
2. SQL-Datei importieren:
   ```sql
   -- sql/install.sql
   ```
3. Ressource in der `server.cfg` starten:
   ```
   ensure DarkRoses_Dealersystem
   ```

## Konfiguration
- `shared/config.lua` enthält alle Parameter:
  - `EntryPed`: Position/Model des Einstieg-NPC
  - `Products`: Item-Liste inkl. Preis und Mengen
  - `Assignment`: Intervalle, Deadline, Blip-Einstellungen
  - `Reputation`: Grenzen & Boni/Mali
- `Locale`: Standard-Sprache (setzt ox_lib Locale, Default `de`)
- `Admin`: erlaubte Gruppen + Befehl (Standard `/dealeradmin`)

## Admin-Menü
- Standard-Kommando: `/dealeradmin`
- Menüoptionen:
  - *Neue Käufer-Location*: Position + optionales Ped-Model werden gespeichert
  - *Location entfernen*: bestehende Orte löschen
- Berechtigung über ESX-Gruppe (`Config.Admin.groups`)

## Hinweise
- Benachrichtigungen laufen ausschließlich über `Notifier`
- Käufer-NPC läuft nach erfolgreichem Verkauf für 2 Minuten weg und wird danach entfernt
- Reputation beeinflusst das Intervall bis zum nächsten Auftrag (Positive Repo = schnellere SMS)

Bei Fragen oder Erweiterungen (z. B. andere Items, zusätzliche Checks) einfach `config.lua` bzw. `locales` anpassen. Viel Spaß! 

