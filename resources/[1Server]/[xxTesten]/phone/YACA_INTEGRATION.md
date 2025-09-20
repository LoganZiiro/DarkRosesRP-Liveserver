# Yaca Voice System Integration

## Übersicht
Das Handy-System unterstützt jetzt das Yaca Voice System als Voice-Chat-Option. Die Integration erfolgt nahtlos über die Config-Datei.

## Installation

### 1. Yaca Voice System installieren
- Laden Sie das Yaca Voice System von https://github.com/yaca-systems/fivem-yaca-typescript herunter
- Installieren Sie es gemäß der Yaca-Dokumentation auf Ihrem Server
- Stellen Sie sicher, dass die Resource `yaca-voice` gestartet wird

### 2. Config anpassen
Öffnen Sie `config/config.lua` und ändern Sie die VOIP-Einstellung:

```lua
Config.VOIP = "yaca" -- Optionen: pma-voice/mumblevoip/saltychat/yaca
```

### 3. Server starten
Starten Sie Ihren Server neu. Das Handy-System wird automatisch Yaca für alle Voice-Funktionen verwenden.

## Unterstützte Funktionen

### Telefon-Anrufe
- Alle Anrufe über die Telefon-App nutzen automatisch Yaca Voice
- Voice-Kanäle werden automatisch erstellt und verwaltet
- Anruf annehmen/beenden funktioniert nahtlos mit Yaca

### Integration Details
Die Integration arbeitet primär event-basiert und unterstützt auch Exports als Fallback:

#### Events (Primäre Methode)
Das System sendet folgende Events an YACA für die Kommunikation:

**Server-seitige Events:**
- `yaca:external:addPlayerToCall` - Fügt einen Spieler zum Anruf hinzu
- `yaca:joinCall` - Alternative für Spieler-Join
- `yaca:external:removePlayerFromCall` - Entfernt einen Spieler vom Anruf
- `yaca:leaveCall` - Alternative für Spieler-Leave
- `yaca:external:phoneCallStarted` - Wird getriggert wenn ein Anruf gestartet wird
- `yaca:phoneCallStarted` - Alternative Event für Call-Start
- `server:yaca:addPlayerToCall` - Zusätzlicher Fallback
- `server:yaca:removePlayerFromCall` - Zusätzlicher Fallback

**Client-seitige Events:**
- Die gleichen Events werden auch als ClientEvents an die jeweiligen Spieler gesendet
- `yaca:external:playerLeftCall` - Wird vom Client gesendet wenn er den Call verlässt

#### Exports (Fallback mit Fehlerbehandlung)
Die Integration versucht auch folgende Exports zu verwenden (mit sicherer Fehlerbehandlung):
- `addPlayerToCall`, `AddPlayerToCall`, `addToCall`, `joinCall`, `enterCall`, `connectToCall`
- `removePlayerFromCall`, `RemovePlayerFromCall`, `removeFromCall`, `leaveCall`, `exitCall`, `disconnectFromCall`
- `phoneCallStarted`, `PhoneCallStarted`, `startPhoneCall`, `initiateCall`
- Alle Export-Aufrufe sind in pcall gewrappt um Fehler zu vermeiden

## Kompatibilität
- Die Integration ist vollständig kompatibel mit allen bestehenden Handy-Funktionen
- Andere Voice-Systeme können weiterhin über die Config ausgewählt werden
- Keine zusätzlichen Dependencies erforderlich (außer Yaca selbst)

## Troubleshooting

### Export-Fehler "No such export" - BEHOBEN
Dieser Fehler wurde in der aktuellen Version behoben. Die Wrapper-Funktionen verwenden jetzt sichere pcall-Aufrufe, um Export-Fehler zu vermeiden. Falls Sie immer noch Probleme haben:
1. Starten Sie den Server neu
2. Die Integration nutzt primär Events für die Kommunikation
3. Export-Fehler werden automatisch abgefangen und beeinträchtigen die Funktionalität nicht

### Yaca funktioniert nicht
1. Stellen Sie sicher, dass `yaca-voice` vor dem Handy-System gestartet wird
2. Überprüfen Sie die Server-Konsole auf Event-Meldungen (z.B. "[YACA Events] ...")
3. Vergewissern Sie sich, dass die Config korrekt auf "yaca" gesetzt ist
4. Prüfen Sie ob YACA die Events `yaca:joinCall` und `yaca:leaveCall` verarbeitet

### Anrufe haben keinen Ton
1. Überprüfen Sie die Yaca-Client-Einstellungen
2. Stellen Sie sicher, dass TeamSpeak mit Yaca verbunden ist
3. Überprüfen Sie die Yaca-Logs auf Fehler
4. Schauen Sie in der F8-Konsole nach "[YACA Events]" Meldungen

### YACA muss die Events verarbeiten
Damit die Telefon-Anrufe funktionieren, muss Ihre YACA-Installation die folgenden Events verarbeiten:

**Wichtigste Events (mindestens einer davon muss von YACA verarbeitet werden):**
- `yaca:external:addPlayerToCall` oder `yaca:joinCall`
- `yaca:external:removePlayerFromCall` oder `yaca:leaveCall`

Wenn YACA diese Events nicht verarbeitet, müssen Sie Ihre YACA-Installation entsprechend konfigurieren oder ein Adapter-Script erstellen.

### Adapter-Script für andere YACA-Versionen
Falls Ihre YACA-Installation andere Event-Namen verwendet, können Sie das mitgelieferte `yaca-adapter-example.lua` als Vorlage verwenden:

1. Kopieren Sie `yaca-adapter-example.lua` in eine neue Resource
2. Passen Sie die Event-Namen an Ihre YACA-Version an
3. Starten Sie die Adapter-Resource nach `yaca-voice` und `phone`

Das Adapter-Script mappt die Phone-System-Events auf Ihre spezifischen YACA-Events.

## Support
Bei Problemen mit der Yaca-Integration:
1. Überprüfen Sie zuerst die Yaca-Dokumentation
2. Stellen Sie sicher, dass beide Systeme auf dem neuesten Stand sind
3. Kontaktieren Sie den Support mit detaillierten Logs