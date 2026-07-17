# Homelands_Funkgerat

Funkgerät mit UI für YaCA Voice, im Design an das DarkRoses_Phone angelehnt.

## Features

- **Öffnen:** `/funk` oder Taste **F6** (in den GTA-Tastatureinstellungen änderbar), Schließen mit ESC
- **Primär-/Sekundärkanal** frei wählbar (Kanäle 1–9, Badges P/S im Kanal-Raster)
- **Frequenz pro Kanal** setzen/verlassen (YaCA prüft gesicherte Frequenzen serverseitig)
- **Lautstärke pro Kanal** (Slider 0–100 %)
- **Stereo pro Kanal:** Links / Beide / Rechts
- **Mute pro Kanal**
- **Ohrhörer-Button:** Ohrhörer raus = Umgebung hört den eingehenden Funk über den
  Lautsprecher mit (nutzt den Radio-Speaker-Patch in yaca-voice, siehe
  `[Voice]/yaca-voice/RADIO-SPEAKER.md`). Ohrhörer drin = nur der Spieler hört den Funk.
- TX-/RX-Anzeige im Display (rot = senden, grün = empfangen)
- Senden weiterhin über die YaCA-Tasten (Primär: CAPSLOCK, Sekundär: N — aus yaca-voice config)

## Hinweise

- Startet automatisch über `ensure [xxTesten]` in der server.cfg.
- `yaca-ui` läuft aktuell parallel (ensure Zeile 261). Wenn dieses Funkgerät die
  Funk-UI ersetzen soll, kann `ensure yaca-ui` entfernt werden — vorher prüfen, ob
  yaca-ui noch für andere Anzeigen genutzt wird.
- Später geplant: Ohrhörer als Inventar-Item (tgiann-inventory) statt Button —
  dazu einfach im Item-Use-Event `exports["yaca-voice"]:enableRadioSpeaker(src, state)` togglen
  (siehe server.lua als Vorlage).
