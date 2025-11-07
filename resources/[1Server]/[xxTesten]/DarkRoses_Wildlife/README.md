# DarkRoses NPC Zones

Dieses Skript sorgt dafür, dass NPCs innerhalb definierter PolyZones automatisch gespawnt, synchronisiert und bei Bedarf neu geladen werden.

## Voraussetzungen

- **FiveM Server (OneSync empfohlen)**
- **PolyZone**-Resource (https://github.com/qbcore-framework/PolyZone) – muss gestartet sein, bevor diese Resource geladen wird.

## Installation

1. Lege den Ordner `darkroses_npc_zones` im Ordner deiner FiveM-Resources ab.
2. Stelle sicher, dass PolyZone installiert und in der `server.cfg` vor dieser Resource gestartet wird.
3. Trage in deiner `server.cfg` folgendes ein:

   ```cfg
   ensure PolyZone
   ensure darkroses_npc_zones
   ```

4. Passe die Konfiguration in `config.lua` an (Zonen, Modelle, Limits).

## Konfiguration

- `Config.Zones`: Liste deiner Zonen mit Poly-Zeitpunkten, Höhenbeschränkung (`minZ`, `maxZ`) und Spawn-Optionen.
- `spawn.zoneMax`: Maximale Anzahl von NPCs (über alle Modelle) pro Zone.
- `spawn.models`: Modelle und Limits pro Modell.
- `spawn.spawnRadius`: Radius rund um den Spieler, in dem versucht wird zu spawnen.
- Optional: `spawn.taskScenario` für ein permanentes Szenario, `spawn.wander` für zufälliges Herumlaufen.

## Funktionsweise

- Clients erkennen via PolyZone, ob sich ein Spieler in einer Zone befindet, und melden das dem Server.
- Der Server verwaltet für jede Zone die vorhandenen NPCs sowie Spawn-Anfragen.
- Spawn-Anfragen werden an zufällige Spieler innerhalb der Zone geschickt, die NPCs erstellen und anschließend synchronisieren.
- Stirbt ein NPC oder verlässt die Zone, wird er entfernt und automatisch neu gespawnt, sofern das Limit nicht erreicht ist.

## Debugging

- `Config.Debug = true` aktivieren, um zusätzliche Konsolenausgaben zu erhalten.

## Hinweise

- Passe die Polygone unbedingt an deine gewünschten Bereiche an – die mitgelieferte Zone ist nur ein Beispiel.
- Achte auf ausreichende `minZ`/`maxZ`-Werte, damit der Boden korrekt erkannt wird.

