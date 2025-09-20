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

#### Events (Empfohlen)
Das System verwendet folgende Events für die Kommunikation mit YACA:
- `yaca:joinCall` / `yaca:addPlayerToCall` - Fügt einen Spieler zum Anruf hinzu
- `yaca:leaveCall` / `yaca:removePlayerFromCall` - Entfernt einen Spieler vom Anruf
- `yaca:phoneCallStarted` - Wird getriggert wenn ein Anruf gestartet wird
- `yaca:setMuted` - Stummschaltung eines Spielers
- `yaca:setSpeaker` - Lautsprecher-Modus aktivieren/deaktivieren

#### Exports (Falls verfügbar)
Die Integration versucht auch folgende Exports zu verwenden:
- `addPlayerToCall(callId, playerId)` - Fügt einen Spieler zum Anruf hinzu
- `removePlayerFromCall(callId, playerId)` - Entfernt einen Spieler vom Anruf
- Verschiedene Variationen dieser Funktionsnamen werden automatisch erkannt

## Kompatibilität
- Die Integration ist vollständig kompatibel mit allen bestehenden Handy-Funktionen
- Andere Voice-Systeme können weiterhin über die Config ausgewählt werden
- Keine zusätzlichen Dependencies erforderlich (außer Yaca selbst)

## Troubleshooting

### Export-Fehler "No such export"
Falls Sie Fehler wie "No such export addPlayerToCall in resource yaca-voice" erhalten:
1. Das ist normal - die Integration nutzt jetzt primär Events statt Exports
2. Die Fehler beeinträchtigen die Funktionalität nicht
3. YACA wird über Events korrekt angesteuert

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

## Support
Bei Problemen mit der Yaca-Integration:
1. Überprüfen Sie zuerst die Yaca-Dokumentation
2. Stellen Sie sicher, dass beide Systeme auf dem neuesten Stand sind
3. Kontaktieren Sie den Support mit detaillierten Logs