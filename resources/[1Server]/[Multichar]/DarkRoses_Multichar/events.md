# Client-Side Events!

## Relog

```lua
-- Trigger the relog event for the player.
TriggerEvent("MyMultichar:relog")
```

## Choosing a Character

```lua
-- Trigger the spawn character event with character data.
-- data: Table containing spawn point, new character flag, and character data.
local data = { spawnpoint = nil, isnew = true, characterdata = 1 }
TriggerEvent("myMultichar:SpawnCharacterr", data)
```

## Loading the Ped/PedComponents

```lua
-- Trigger the event to load the ped skin and components.
-- skin: Skin data (table).
-- ped: Ped model (string).
-- pedComponents: Ped components (table).
TriggerEvent("myMultichar:loadPedSkin", skin, ped, pedComponents)
```

## Info:
If ped and pedcomponents aren't set, it will use the default ped and pedcomponents from the database.

## Open the Location Menu

```lua
-- Trigger the event to open the location menu.
TriggerEvent("myMultichar:OpenLocationMenu")
```

## Open the Ped Menu

```lua
-- Trigger the event to open the ped menu.
TriggerEvent("myMultichar:OpenPedMenu")
```

# Server-Side Events

## Opening the CharacterCreationMenu

```lua
-- Trigger the event to set up characters.
-- source: Source of the player (int).
TriggerEvent("myMultichar:SetupCharacters2")
```

## Setting the Current Job

```lua
-- Trigger the event to load character.
-- source: Source of the player (int).
TriggerEvent("myMultichar:loadCharacter", source)
```

## Registering a Character

```lua
-- Trigger the event to update account with character details.
-- source: Source of the player (int).
-- firstname: First name of the character (string).
-- lastname: Last name of the character (string).
-- dateofbirth: Date of birth of the character (string).
-- sex: Gender of the character ("m" or "f").
-- height: Height of the character (int).
TriggerServerEvent("myMultichar:updateAccount", source, firstname, lastname, dateofbirth, sex, height)
```

## Relogging a Player

```lua
-- Trigger the relog event for the player.
-- source: Source of the player (int).
TriggerEvent("myMultichar:relog", source)
```

## Checking Coords

```lua
-- Trigger the event to check spawn coordinates.
-- source: Source of the player (int).
TriggerEvent("myMultichar:checkSpawn", source)
```

## Giving Items Upon First Join

```lua
-- Trigger the event to give items upon first join.
-- source: Source of the player (int).
TriggerEvent("myMultichar:GiveItems", source)
```

## Checking for Unemployed Job

```lua
-- Trigger the event to check for the existence of an unemployed job.
-- source: Source of the player (int).
TriggerEvent("myMultichar:checkforjobs", source)
```

## Choosing a Character with Data

```lua
-- Trigger the event to choose a character with data.
-- source: Source of the player (int).
-- charid: Character ID (int).
-- isNew: Flag indicating if the character is new (bool).
-- data: Character data (table).
-- spawn: Spawn point of the character (vector3).
TriggerEvent("myMultichar:CharacterChosen", charid, isNew, data, spawn)
```

## Deleting a Character

```lua
-- Trigger the event to delete a character.
-- source: Source of the player (int).
-- charid: Character ID (int).
TriggerEvent("myMultichar:DeleteCharacter", source, charid)
```

## Resetting the Routing Bucket

```lua
-- Trigger the event to reset the routing bucket.
-- source: Source of the player (int).
TriggerEvent("einreise:resetroutingbucket", source)
```

## Setting the Routing Bucket

```lua
-- Trigger the event to set the routing bucket.
-- source: Source of the player (int).
-- bucket: Bucket of the player (string).
TriggerEvent("einreise:setroutingbucket", source)
```

## Getting the Routing Bucket

```lua
-- Trigger the event to get the routing bucket.
-- source: Source of the player (int).
TriggerEvent("einreise:getroutingbucket", source)
```
# DISCLAIMER:

Please note that not all events listed here are directly utilized in the script. Some server-side events may not be used serverside within this script but are included for potential future use or for compatibility with other scripts. Similarly, client-side events may not be used client-side within this script but are provided for potential future implementations or for integration with other client-side functionalities.

These events are designed to be flexible and adaptable for various purposes, serving as a foundation for extending the functionality of the script or integrating it with other systems. Developers are encouraged to explore and utilize these events as needed to suit their specific requirements and project goals.
