# Export: Player Death/Revive für Medicsystem

## Übersicht
Der Player Death Check Thread wurde entfernt und durch Exports ersetzt. Das Medicsystem kann jetzt direkt steuern, wann das Handy geschlossen wird.

## Verfügbare Exports

### Serverseitige Exports (empfohlen für Medicsystem)

#### `onPlayerDied(source)`
Wird serverseitig aufgerufen, wenn ein Spieler stirbt.

**Parameter:**
- `source` (number): Server-ID des Spielers (source)

**Verwendung:**
```lua
exports['phone']:onPlayerDied(source)
```

#### `onPlayerRevived(source)`
Wird serverseitig aufgerufen, wenn ein Spieler wiederbelebt wird.

**Parameter:**
- `source` (number): Server-ID des Spielers (source)

**Verwendung:**
```lua
exports['phone']:onPlayerRevived(source)
```

### Clientseitige Exports

#### `onPlayerDied()`
Wird clientseitig aufgerufen, wenn der Spieler stirbt.

**Verwendung:**
```lua
exports['phone']:onPlayerDied()
```

#### `onPlayerRevived()`
Wird clientseitig aufgerufen, wenn der Spieler wiederbelebt wird.

**Verwendung:**
```lua
exports['phone']:onPlayerRevived()
```

## Beispiel-Integration im Medicsystem

### Serverseitige Integration (empfohlen)

```lua
-- Im Medicsystem (server-side): Wenn Spieler stirbt
RegisterNetEvent('medic:playerDied')
AddEventHandler('medic:playerDied', function(source)
    -- ... andere Medicsystem-Logik ...
    
    -- Handy schließen lassen (serverseitig)
    exports['phone']:onPlayerDied(source)
end)

-- Im Medicsystem (server-side): Wenn Spieler wiederbelebt wird
RegisterNetEvent('medic:playerRevived')
AddEventHandler('medic:playerRevived', function(source)
    -- ... andere Medicsystem-Logik ...
    
    -- Handy wieder verfügbar machen (serverseitig)
    exports['phone']:onPlayerRevived(source)
end)
```

### Clientseitige Integration (alternative)

```lua
-- Im Medicsystem (client-side): Wenn Spieler stirbt
RegisterNetEvent('medic:playerDied')
AddEventHandler('medic:playerDied', function(playerId)
    -- ... andere Medicsystem-Logik ...
    
    -- Handy schließen lassen (clientseitig)
    if playerId == GetPlayerServerId(PlayerId()) then
        exports['phone']:onPlayerDied()
    end
end)

-- Im Medicsystem (client-side): Wenn Spieler wiederbelebt wird
RegisterNetEvent('medic:playerRevived')
AddEventHandler('medic:playerRevived', function(playerId)
    -- ... andere Medicsystem-Logik ...
    
    -- Handy wieder verfügbar machen (clientseitig)
    if playerId == GetPlayerServerId(PlayerId()) then
        exports['phone']:onPlayerRevived()
    end
end)
```

## Hinweis
- **Serverseitige Exports werden empfohlen**, wenn das Medicsystem serverseitig den Tod erkennt
- Wenn `Config.OpenPhoneWhilstDead = false` ist, wird das Handy automatisch geschlossen, wenn `onPlayerDied()` aufgerufen wird
- Die serverseitigen Exports triggern automatisch die entsprechenden Client-Events

