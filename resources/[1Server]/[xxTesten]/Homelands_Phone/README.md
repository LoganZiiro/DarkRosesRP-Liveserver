# Homelands Phone

Handy-System für FiveM (Homelands / DarkRosesRP).

Diese README fasst alle früheren Einzel-Dokumentationen zusammen
(Installation, Datenbank, Handy-Position, Exports, YACA-Integration,
Einstellungen, Threads/Performance).

---

## Voraussetzungen

- Voice-System: pma-voice / mumble-voip / saltychat / yaca
- mysql-async
- OneSync aktiviert, aktuelle Server-Artifacts

## Installation

1. Den `Homelands_Phone` Ordner in den `resources` Ordner ziehen.
2. Bei einer **Update-Installation** (Altdaten sollen weg) zuerst `1_alte_handy_tabellen_loeschen.sql` ausführen.
3. Danach **`2_handy_komplett_install.sql`** in der Datenbank ausführen.
   - Diese eine Datei enthält die komplette Installation **und alle Updates** (ersetzt `sql.sql` sowie alle früheren `*_update.sql` Dateien).
   - Sie ist **idempotent**: mehrfach ausführbar, funktioniert für Neuinstallation und Update auf dem Liveserver gleichermaßen. **Bestehende Daten werden nicht gelöscht.**
4. `Homelands_Phone/config/config.lua` (und die `config/config.*.lua` der einzelnen Apps) nach Wunsch anpassen.
5. `ensure Homelands_Phone` in die `server.cfg` eintragen — **unterhalb** von Voice-Resource, oxmysql/mysql-async und Framework.

---

## Datenbank

Aufgeteilt in **zwei Dateien**:
- **`1_alte_handy_tabellen_loeschen.sql`** — räumt tote Alt-Tabellen auf (optional, nur für eine cleane Neuinstallation).
- **`2_handy_komplett_install.sql`** — legt alle aktuellen Tabellen an bzw. aktualisiert sie:

| Bereich | Tabellen (Präfix `homelands_`) |
|---|---|
| Basis-Handy | `phones`, `phone_accounts` (E-Mail) |
| Einstellungen | `phone_settings` (inkl. Migration: entfernt altes `ui_position`) |
| Guthaben | `phone_balances` |
| Prepaid-SIMs | `phone_sims` (inkl. Migration bestehender Nummern als "SIM 1") |
| Telefonzellen | `payphones` |
| Kontakt-Freigabe | `phone_devicenames` |
| Gruppenchats | `phone_groups` |
| Notizen + Freigabe | `phone_notes`, `phone_note_shares` |
| Homescreen-Layout | `phone_layouts` |
| Twitter | `twitter_accounts`, `twitter_tweets`, `twitter_likes`, `twitter_follows`, `twitter_blocks`, `twitter_user_accounts` |
| Spotlight (ehemals Instagram) | `spotlight_*` (Accounts, Posts, Likes, Kommentare, Follows, Blocks, Stories, Story-Views, Multi-Account) |
| Threadly | `threadly_*` (Accounts, Posts, Likes, Follows, Blocks, Multi-Account) |
| Lovely (Dating) | `lovely_profiles`, `lovely_swipes`, `lovely_matches`, `lovely_messages` |
| Need it ? (Kleinanzeigen) | `needit_listings`, `needit_bids`, `needit_conversations`, `needit_messages`, `needit_wallet`, `needit_wallet_log` |
| App Store | `appstore_purchases`, `appstore_reviews` |
| Spiele | `guessit_scores`, `sneaky_scores`, `stack_scores` |
| Geheime Apps (#06#) | `crypto_wallets`, `crypto_transactions`, `blackmarket_orders`, `plug_dealers`, `plug_orders`, `null_users`, `null_groups`, `null_members`, `null_messages` |
| News | `phone_news` |
| Weazel News | `weazelnews_articles`, `weazelnews_comments` |

Außerdem enthalten:
- **Voicemail-Update**: `voicemails` Spalte in `homelands_phones`
- **Handy-Position-Update**: `phone_position` Spalte in `homelands_phones`
- **Emoji-Fix**: Umstellung der Text-Spalten auf UTF8MB4

---

## Apps & Features (Kurzüberblick)

- **Twitter**: Tweets mit Bildern, Likes, Replies, Follow/Block, Verifiziert-Haken, Multi-Account (bis 4), Following-Feed
- **Spotlight**: Posts mit mehreren Bildern, Likes, Kommentare (inkl. Likes), Stories mit 24h-Ablauf + Gesehen-Liste, Follow/Block, Multi-Account
- **Threadly**: Posts mit bis zu 4 Bildern und @Markierungen, Likes, Reposts, Antworten, Follow/Block, Multi-Account (max. 5)
- **Lovely** (Dating): Swipe-Deck mit Like/Nope/Super-Like (3 pro Tag) + Rewind, Matches mit Chat, Likes-Tab, Suchfilter, Pause-Modus
- **Need it ?** (Kleinanzeigen): Anzeigen, Direktverkauf und Auktionen (mit Anti-Snipe); Escrow über Handelspunkt; Preisvorschläge mit Gegenangeboten; App-Guthaben auszahlbar aufs Bankkonto
- **App Store**: Kategorien Apps/Spiele, kostenpflichtige Apps (einmal gekauft = für immer), Bewertungen mit 1–5 Sternen
- **Nachrichten**: SMS-Chats + **Gruppenchats**
- **Notizen**: Titel, Farbe, Anpinnen; Freigabe an mehrere Kontakte (lesen oder bearbeiten); Live-Synchronisation
- **Kontakt-Freigabe** (AirDrop-Stil): eigener Handy-Name pro Spieler
- **Homescreen-Layout**: Long-Press-Bearbeitungsmodus, Drag & Drop, Ordner; Layout wird pro Charakter gespeichert
- **Prepaid-SIMs**: pro SIM eigene Nummer, Guthaben, Kontakte, SMS, Anrufliste, Voicemails — Galerie/Notizen/Mail/Apps bleiben am Handy
- **Telefonzellen**: jede benutzte Zelle bekommt automatisch eine eigene Rufnummer; Restguthaben bleibt in der Zelle
- **Voicemail**: Mailbox mit Aufnahme bei nicht angenommenen / Offline-Anrufen
- **Spiele**: Guess it ? (Wordle), Sneaky (Snake), Stack — jeweils mit Top-10-Leaderboard
- **Geheime Apps** (Eingabe `#06#` im Wählfeld):
  - **Krypto-Wallet**: einzigartige Adresse pro Spieler, Geld ↔ Coins tauschen, anonym Coins senden (Kurs/Gebühren in `config.wallet.lua`)
  - **Schwarzmarkt**: Items mit Coins bezahlen, Lieferung nach 2–4 Std. an zufälligen Drop-Punkt (Kiste per ox_target öffnen)
  - **Null**: anonymer Gruppenchat mit Aliassen (Anonymous-1, …); Beitritt nur mit exaktem Gruppennamen (Groß-/Kleinschreibung zählt!), keine Push-Benachrichtigungen

---

## Handy-Position (Position & Rotation des Handy-Props)

Spieler können die Position/Rotation ihres Handys individuell anpassen:

1. Handy öffnen → **Einstellungen** → **Handy Position**
2. Mit den Slidern Position (X/Y/Z) und Rotation (X/Y/Z) live anpassen
3. **"Position speichern"** — wird in `homelands_phones.phone_position` (JSON) gespeichert

Standard-Position ist `0.0` auf allen Achsen. Bei Problemen: Datenbank-Update prüfen (in `2_handy_komplett_install.sql` enthalten) und Server neu starten.

---

## Einstellungen (Persistierung)

Alle Handy-Einstellungen (Dark Mode, Animationen, Helligkeit, Flugmodus, Nummer verbergen, Benachrichtigungen, Lautstärke, Klingelton, Hintergrund) werden in `homelands_phone_settings` gespeichert:

- Beim ersten Abruf werden automatisch Standard-Einstellungen in der DB angelegt
- Änderungen werden über KVP + `settings:saveSettings` in der DB persistiert
- Beim Öffnen des Handys werden die Einstellungen aus der DB neu geladen (`settingsUpdated` an die NUI), damit immer die aktuellen Werte angezeigt werden
- Das alte `ui_position` Feld wurde entfernt (jetzt `phone_position` in `homelands_phones`; Migration in `2_handy_komplett_install.sql` enthalten)

---

## Exports: Player Death/Revive (Medicsystem)

Der frühere Death-Check-Thread wurde durch Exports ersetzt — das Medicsystem steuert direkt, wann das Handy geschlossen wird.

**Serverseitig (empfohlen):**
```lua
exports['Homelands_Phone']:onPlayerDied(source)     -- Spieler stirbt
exports['Homelands_Phone']:onPlayerRevived(source)  -- Spieler wird wiederbelebt
```

**Clientseitig (Alternative):**
```lua
exports['Homelands_Phone']:onPlayerDied()
exports['Homelands_Phone']:onPlayerRevived()
```

Beispiel-Integration (serverseitig im Medicsystem):
```lua
RegisterNetEvent('medic:playerDied')
AddEventHandler('medic:playerDied', function(source)
    exports['Homelands_Phone']:onPlayerDied(source)
end)

RegisterNetEvent('medic:playerRevived')
AddEventHandler('medic:playerRevived', function(source)
    exports['Homelands_Phone']:onPlayerRevived(source)
end)
```

Hinweise:
- Die serverseitigen Exports triggern automatisch die Client-Events
- Bei `Config.OpenPhoneWhilstDead = false` wird das Handy bei `onPlayerDied()` automatisch geschlossen
- Ein vollständiges Beispiel liegt in `EXPORT_EXAMPLE.lua`

---

## Voice / YACA-Integration

Das Voice-System wird in `config/config.lua` gewählt:

```lua
Config.VOIP = "yaca" -- pma-voice / mumblevoip / saltychat / yaca
```

### YACA einrichten

1. [yaca-voice](https://github.com/yaca-systems/fivem-yaca-typescript) installieren und `start yaca-voice` in die `server.cfg` (vor `Homelands_Phone` starten!)
2. `Config.VOIP = "yaca"` setzen
3. Server neu starten — Anrufe nutzen dann automatisch YACA (Voice-Kanäle werden automatisch erstellt/verwaltet)

Die Integration nutzt die nativen YACA-Exports direkt (mit pcall-Absicherung und automatischer Verfügbarkeits-Erkennung):

- Server: `AddPlayerToCall(callId, playerId)`, `RemovePlayerFromCall(callId, playerId)`, `MutePlayer(playerId, state)`
- Client (optional): `JoinCall(callId)`, `LeaveCall(callId)`

Verwendet deine YACA-Version andere Export-/Event-Namen, kann `yaca-adapter-example.lua` als Vorlage für eine kleine Adapter-Resource dienen (nach `yaca-voice` und `Homelands_Phone` starten). Die vollständige YACA-Doku (alle Exports/Events) gibt es im [yaca-systems Repository](https://github.com/yaca-systems/fivem-yaca-typescript).

### YACA-Troubleshooting (Spieler hören sich nicht)

1. `restart Homelands_Phone` (und `restart yaca-voice`)
2. Server-Konsole auf `[YACA Integration]` Meldungen prüfen (Kanal erstellt, Spieler hinzugefügt), F8-Konsole auf `[YACA Client]`
3. TeamSpeak-Verbindung prüfen: beide Spieler verbunden, YACA-Plugin aktiv, Channel-Rechte korrekt
4. Die Integration sendet u.a. `yaca:createChannel`, `yaca:addPlayerToChannel`, `yaca:joinChannel` — YACA muss mindestens eines dieser Events verarbeiten (sonst Adapter verwenden, siehe oben)
5. Notlösung zum Testen: temporär `Config.VOIP = "pma-voice"` setzen

---

## Threads / Performance

Übersicht der dauerhaft laufenden Threads (Stand der letzten Analyse):

**Client:**
| Thread | Datei | Wait | Bewertung |
|---|---|---|---|
| WalkWhenOpen Controls | `client/main.lua` | 0 ms | 🔴 läuft immer, auch bei geschlossenem Handy |
| Animation-Fix (Telefonieren) | `apps/phone/cl_phone.lua` | 1 ms | 🔴 läuft immer, auch ohne aktiven Anruf |
| Player Death Check | `client/main.lua` | 1000 ms | ⚠️ könnte auf 2000 ms erhöht werden (bzw. durch die Death-Exports ersetzt) |

**Server** (alle unkritisch): Auto-Save (`Config.SaveInterval`), Restart-Save (txAdmin), Voicemail-Timeouts, Call-Billing (1 Min. Takt, nur während Anrufen), Voicemail-Aufnahme-Timer.

Empfohlene Optimierung für die beiden kritischen Client-Threads: bei inaktivem Zustand (`Phone.Open = false` bzw. kein Anruf) mit `Wait(500)` / `Wait(1000)` schlafen statt `Wait(0)` / `Wait(1)`.
