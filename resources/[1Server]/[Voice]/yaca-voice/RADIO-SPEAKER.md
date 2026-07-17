# Funkgerät-Lautsprecher (Ohrhörer-Feature)

Eigener Patch auf Basis von YaCA v3.2.0 (nicht im offiziellen Release enthalten!).

**Quellcode des Forks:** `D:\ServerDateien\OpenSource\yaca-voice-fork` (Branch `radio-speaker`).
Nach Änderungen dort: `npx pnpm@10.13.1 run build`, dann die beiden Dateien aus
`apps/yaca-client/dist/client.js` und `apps/yaca-server/dist/server.js` nach `yaca-voice/dist/` kopieren.

## Was macht das Feature?

- **Lautsprecher AN (kein Ohrhörer):** Spieler im Umkreis (`range`, Standard 5 m) hören den
  **eingehenden** Funkverkehr des Spielers mit. Der Ton kommt positionsbezogen vom Funkgerät-Träger
  (näher = lauter) und klingt wie aus einem kleinen Lautsprecher (PHONE_SPEAKER-Filter des TS-Plugins).
- **Lautsprecher AUS (Ohrhörer drin):** Nur der Spieler selbst hört seinen Funk – wie bisher.
- Funktioniert im Whisper-Modus (unser Server: `useWhisper: true`) und ohne.
- Wer den Sender sowieso direkt im selben Funkkanal hört, bekommt kein Doppel-Audio.
- Gemutete Kanäle strahlen nichts ab.

## Konfiguration (`config/shared.json5` → `radioSettings.speaker`)

| Key            | Bedeutung                                                              | Aktuell |
| -------------- | ---------------------------------------------------------------------- | ------- |
| `enabled`      | Master-Schalter für das ganze Feature                                  | `true`  |
| `defaultState` | Zustand für neue Spieler (`true` = Lautsprecher an, kein Ohrhörer)     | `true`  |
| `range`        | Mithör-Reichweite in Metern                                            | `5`     |

## Exports für das Funkgerät-Script (z. B. Homelands_Funkgerat)

**Server:**

```lua
-- Ohrhörer eingesteckt -> Lautsprecher aus (nur Spieler hört Funk)
exports["yaca-voice"]:enableRadioSpeaker(source, false)

-- Ohrhörer rausgenommen -> Lautsprecher an (Umgebung hört mit)
exports["yaca-voice"]:enableRadioSpeaker(source, true)

-- Zustand abfragen
local speakerAn = exports["yaca-voice"]:isRadioSpeakerEnabled(source)
```

**Client:**

```lua
local speakerAn = exports["yaca-voice"]:isRadioSpeakerActive()
```

**Event für andere Resources (Server):**

```lua
AddEventHandler("yaca:external:changedRadioSpeaker", function(source, state) ... end)
```

**SaltyChat-Bridge:** `SetPlayerRadioSpeaker(playerHandle, toggle)` ist jetzt ebenfalls implementiert.

## Beispiel: Ohrhörer als Item (ESX/ox_inventory-Pseudocode)

```lua
-- Item "ohrhoerer" benutzen -> togglen
RegisterNetEvent("funk:ohrhoerer", function()
    local src = source
    local an = exports["yaca-voice"]:isRadioSpeakerEnabled(src)
    -- Speaker an = KEIN Ohrhörer. Ohrhörer rein heißt also speaker -> false.
    exports["yaca-voice"]:enableRadioSpeaker(src, not an)
    TriggerClientEvent("notify", src, an and "Ohrhörer eingesteckt" or "Ohrhörer entfernt")
end)
```

## Technik-Kurzfassung (für Updates auf neue YaCA-Versionen)

- Statebag `yacaRadioSpeaker` am Empfänger = Liste der Server-IDs, die gerade auf seinen
  Frequenzen senden (`null` = Lautsprecher aus/kein Funk aktiv).
- Clients in Reichweite positionieren diese Sender an der Position des Funkgerät-Trägers
  und registrieren den PHONE_SPEAKER-Empfang (analog Phone-Speaker in `calcPlayers`).
- Whisper-Modus: Der Client des Trägers meldet Umstehende per `server:yaca:radioSpeakerEmit`;
  der Server lässt die aktuell Sendenden diese per `client:yaca:radioSpeakerEmitWhisper`
  zusätzlich anwhispern.
- Geänderte Dateien im Fork: `packages/common/src/constants.ts`, `packages/types/src/{config,types}.ts`,
  `apps/yaca-server/src/yaca/{main,radio}.ts`, `apps/yaca-server/src/bridge/saltychat.ts`,
  `apps/yaca-client/src/yaca/{main,radio}.ts`.
