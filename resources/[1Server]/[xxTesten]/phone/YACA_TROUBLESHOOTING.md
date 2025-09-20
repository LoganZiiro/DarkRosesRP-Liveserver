# YACA Voice Integration - Troubleshooting Guide

## Problem: Spieler hören sich nicht über das Telefon

Wenn die Anrufe funktionieren, aber die Spieler sich nicht hören können, liegt das Problem wahrscheinlich an der YACA-Konfiguration. Die verbesserte Integration erstellt jetzt automatisch Voice-Kanäle und verwaltet diese.

### Lösung

1. **Server neu starten**
   ```
   ensure phone
   restart phone
   ```

2. **YACA-Konfiguration überprüfen**
   
   Die Phone-Integration sendet folgende Events an YACA:
   
   **Kanal-Verwaltung:**
   - `yaca:createChannel` - Erstellt einen Voice-Kanal
   - `yaca:createPhoneChannel` - Spezifisch für Telefon-Kanäle
   - `yaca:phone:createChannel` - Alternative Event-Name
   
   **Spieler-Verwaltung:**
   - `yaca:phone:addPlayer` - Fügt Spieler zum Telefon-Kanal hinzu
   - `yaca:addPlayerToChannel` - Generisches Kanal-Join
   - `yaca:joinChannel` - Client-seitiges Join-Event
   - `yaca:phone:joinCall` - Spezifisches Phone-Join-Event
   
   **YACA muss mindestens eines dieser Events verarbeiten!**

3. **Debug-Modus aktivieren**
   
   Schauen Sie in der Server-Konsole nach folgenden Meldungen:
   ```
   [YACA Integration] Phone channel X created
   [YACA Integration] Adding player Y to phone call X
   [YACA Integration] Initialized phone call X between Y and Z
   ```
   
   In der Client-Konsole (F8):
   ```
   [YACA Client] Joining phone call X
   [YACA Client] Joined call using export 'functionName'
   ```

4. **YACA-Adapter erstellen**
   
   Wenn Ihre YACA-Version andere Events verwendet, erstellen Sie eine neue Resource:
   
   ```lua
   -- yaca-phone-adapter/server.lua
   
   -- Kanal erstellen
   RegisterServerEvent('yaca:createChannel')
   AddEventHandler('yaca:createChannel', function(channelId)
       -- Ersetzen Sie dies mit Ihrem YACA-Event
       exports['yaca-voice']:CreateRadioChannel(tostring(channelId))
   end)
   
   -- Spieler zu Kanal hinzufügen
   RegisterServerEvent('yaca:addPlayerToChannel')
   AddEventHandler('yaca:addPlayerToChannel', function(channelId, playerId)
       -- Ersetzen Sie dies mit Ihrem YACA-Event
       exports['yaca-voice']:AddPlayerToRadioChannel(playerId, tostring(channelId))
   end)
   
   -- Spieler aus Kanal entfernen
   RegisterServerEvent('yaca:removePlayerFromChannel')
   AddEventHandler('yaca:removePlayerFromChannel', function(channelId, playerId)
       -- Ersetzen Sie dies mit Ihrem YACA-Event
       exports['yaca-voice']:RemovePlayerFromRadioChannel(playerId, tostring(channelId))
   end)
   ```
   
   ```lua
   -- yaca-phone-adapter/client.lua
   
   -- Kanal beitreten
   RegisterNetEvent('yaca:joinChannel')
   AddEventHandler('yaca:joinChannel', function(channelId)
       -- Ersetzen Sie dies mit Ihrem YACA-Client-Event
       exports['yaca-voice']:JoinRadioChannel(tostring(channelId))
   end)
   
   -- Kanal verlassen
   RegisterNetEvent('yaca:leaveChannel')
   AddEventHandler('yaca:leaveChannel', function(channelId)
       -- Ersetzen Sie dies mit Ihrem YACA-Client-Event
       exports['yaca-voice']:LeaveRadioChannel()
   end)
   ```
   
   ```lua
   -- yaca-phone-adapter/fxmanifest.lua
   fx_version 'cerulean'
   game 'gta5'
   
   client_script 'client.lua'
   server_script 'server.lua'
   
   dependencies {
       'yaca-voice',
       'phone'
   }
   ```

5. **Alternative: YACA-Konfiguration anpassen**
   
   Manche YACA-Versionen nutzen Radio-Kanäle für Telefon-Anrufe. In diesem Fall:
   - Prüfen Sie die YACA-Konfiguration für Phone-Integration
   - Aktivieren Sie Phone-Support in YACA
   - Stellen Sie sicher, dass YACA Phone-Channels unterstützt

6. **TeamSpeak-Verbindung prüfen**
   - Stellen Sie sicher, dass beide Spieler mit TeamSpeak verbunden sind
   - YACA-Plugin in TeamSpeak muss aktiv sein
   - Richtige TeamSpeak-Channel-Rechte müssen gesetzt sein

### Erweiterte Fehlerbehebung

1. **Events manuell testen**
   
   Server-Konsole:
   ```lua
   -- Kanal erstellen
   TriggerEvent('yaca:createChannel', 999)
   
   -- Spieler hinzufügen (ersetzen Sie 1 und 2 mit echten Spieler-IDs)
   TriggerEvent('yaca:addPlayerToChannel', 999, 1)
   TriggerEvent('yaca:addPlayerToChannel', 999, 2)
   ```

2. **YACA-Logs überprüfen**
   - Server-seitige YACA-Logs
   - Client-seitige YACA-Logs
   - TeamSpeak-Plugin-Logs

3. **Kompatibilitätsmodus**
   
   Falls nichts funktioniert, können Sie temporär auf pma-voice wechseln:
   ```lua
   -- config/config.lua
   Config.VOIP = "pma-voice"
   ```

### Bekannte YACA-Versionen

- **YACA v1.x**: Verwendet meist Radio-Channel-System
- **YACA v2.x**: Hat dedizierte Phone-Channel-Unterstützung
- **YACA-TS**: TeamSpeak-basierte Version mit eigenen Events

Prüfen Sie Ihre YACA-Version und passen Sie die Events entsprechend an.

### Support

Bei weiteren Problemen:
1. Sammeln Sie alle Debug-Logs
2. Notieren Sie Ihre YACA-Version
3. Erstellen Sie einen Minimal-Test-Case
4. Kontaktieren Sie den Support mit diesen Informationen