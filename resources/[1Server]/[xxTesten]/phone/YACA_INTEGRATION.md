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
Die Integration verwendet jetzt eine vereinfachte, direkte Implementierung mit YACA-Voice Exports:

#### Direkte YACA-Voice Integration
Das System nutzt die nativen YACA-Voice Exports direkt, ohne komplizierte Fallback-Mechanismen:

**Server-seitige Exports:**
- `exports['yaca-voice']:AddPlayerToCall(callId, playerId)` - Fügt einen Spieler zum Anruf hinzu
- `exports['yaca-voice']:RemovePlayerFromCall(callId, playerId)` - Entfernt einen Spieler vom Anruf
- `exports['yaca-voice']:MutePlayer(playerId, state)` - Stummschaltet/Entstummschaltet einen Spieler

**Client-seitige Exports:**
- `exports['yaca-voice']:JoinCall(callId)` - Client tritt dem Anruf bei
- `exports['yaca-voice']:LeaveCall(callId)` - Client verlässt den Anruf

#### Vereinfachte Struktur
- **Eine einzige Datei:** `yaca-integration-new.lua` ersetzt alle vorherigen YACA-Dateien
- **Direkte Exports:** Keine Events oder Fallback-Mechanismen mehr nötig
- **Fehlerbehandlung:** Sichere pcall-Wrapper um alle YACA-Aufrufe
- **Automatische Erkennung:** Prüft ob YACA-Voice verfügbar ist

## Kompatibilität
- Die Integration ist vollständig kompatibel mit allen bestehenden Handy-Funktionen
- Andere Voice-Systeme können weiterhin über die Config ausgewählt werden
- Keine zusätzlichen Dependencies erforderlich (außer Yaca selbst)

## Troubleshooting

### YACA-Voice Exports nicht verfügbar
Falls die YACA-Voice Exports nicht funktionieren:
1. Stellen Sie sicher, dass `yaca-voice` vor dem Handy-System gestartet wird
2. Überprüfen Sie, dass `yaca-voice` den Status 'started' hat
3. Prüfen Sie die Server-Konsole auf "[YACA Integration]" Meldungen
4. Die Integration erkennt automatisch ob YACA-Voice verfügbar ist

### Yaca funktioniert nicht
1. Vergewissern Sie sich, dass die Config korrekt auf "yaca" gesetzt ist
2. Starten Sie beide Resources neu (`restart yaca-voice` und `restart phone`)
3. Überprüfen Sie die Server-Konsole auf Fehlermeldungen
4. Prüfen Sie ob YACA-Voice die Standard-Exports bereitstellt

### Anrufe haben keinen Ton
1. Überprüfen Sie die YACA-Client-Einstellungen
2. Stellen Sie sicher, dass TeamSpeak mit YACA verbunden ist
3. Überprüfen Sie die YACA-Logs auf Fehler
4. Schauen Sie in der F8-Konsole nach "[YACA Integration]" oder "[YACA Client]" Meldungen

### YACA-Voice muss Standard-Exports bereitstellen
Die vereinfachte Integration erwartet folgende Standard-Exports von YACA-Voice:

**Server-seitig erforderlich:**
- `exports['yaca-voice']:AddPlayerToCall(callId, playerId)`
- `exports['yaca-voice']:RemovePlayerFromCall(callId, playerId)`

**Client-seitig optional:**
- `exports['yaca-voice']:JoinCall(callId)`
- `exports['yaca-voice']:LeaveCall(callId)`

Wenn Ihre YACA-Voice Installation andere Export-Namen verwendet, können Sie das `yaca-adapter-example.lua` anpassen.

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