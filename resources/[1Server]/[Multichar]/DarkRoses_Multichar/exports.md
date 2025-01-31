# Server-Side Exports

### Routing Bucket Functions

- **setRoutingBucket**

  - Sets the routing bucket.

- **esetRoutingBucket**

  - Resets the routing bucket.

- **GetroutingBucket**
  - Retrieves the routing bucket.

### Multi-Character Management Functions

- **SetupCharactersForUI(playerId: int)**

  - Sets up characters for UI based on player ID.

- **GetIdentifierWithoutCharacter(playerId: int)**

  - Retrieves the identifier of the player without character.

- **DeleteCharacter(playerId: int, characterId: int)**

  - Deletes the specified character of the player.

- **RegisterNewAccount(identifier_res: string, firstname_res: string, lastname_res: string, dateofbirth_res: string, sex_res: string, height_res: int, charid: int, src: int)**

  - Registers a new account with provided details.

- **GetNextCharID(src: int)**

  - Retrieves the next character ID for the player.

- **openMulticharMenu(src: int)**
  - Opens the multi-character menu for the player.

### Webhook Functions

- **webhook_SendToWebhook(message: string, webhooktype: string, name: string)**
  - Sends a message to the specified webhook with sender's name and type.

### SQL Functions

- **functions_relog(identifier: string)**

  - Relogs the player with the provided identifier.

- **functions_TableContains(table: table, element: any)**

  - Checks if the provided element exists in the table.

- **functions_IsLocationAllowed(source: int, jobs: table, groups: table, identifiers: table)**

  - Checks if the player's location is allowed based on jobs, groups, and identifiers.

- **functions_TimeAgo(timestampMillis: number)**

  - Converts timestamp to a human-readable time ago format.

- **functions_GetTimeToLocale(timeDifference: number)**

  - Converts time difference to a localized time format.

- **sql_GetMulticharLocation(identifier: string)**

  - Retrieves the location of the player with the provided identifier.

- **sql_SetMulticharLocation(identifier: string, location: string)**

  - Sets the location for the player with the provided identifier.

- **sql_GetMulticharCar(source: int, charid: int)**

  - Retrieves the vehicle of the specified character for the player.

- **sql_GetMulticharData(source: int)**

  - Retrieves data for the player with the provided source.

- **sql_SetFirstName(identifier: string, firstname: string)**

  - Sets the first name for the player with the provided identifier.

- **sql_SetLastName(identifier: string, lastname: string)**

  - Sets the last name for the player with the provided identifier.

- **sql_SetDateOfBirth(identifier: string, dob: string)**

  - Sets the date of birth for the player with the provided identifier.

- **sql_ChangeHeight(identifier: string, height: int)**

  - Changes the height for the player with the provided identifier.

- **sql_ChangePedMode(identifier: string, ped: any)**

  - Changes the ped mode for the player with the provided identifier.

- **sql_ChangePedAllow(identifier: string, ped: any)**

  - Changes the ped allow mode for the player with the provided identifier.

- **sql_GetPedMenuAllowed(source: int)**

  - Checks if the ped menu is allowed for the player with the provided source.

- **sql_ChangePed(identifier: string, ped: any)**

  - Changes the ped for the player with the provided identifier.

- **sql_SetJob(identifier: string, job: any)**

  - Sets the job for the player with the provided identifier.

- **sql_SetJobGrade(identifier: string, job_grade: any)**

  - Sets the job grade for the player with the provided identifier.

- **sql_SetHeight(identifier: string, height: int)**

  - Sets the height for the player with the provided identifier.

- **sql_GetSlosts(identifier: string)**

  - Retrieves the number of slots for the player with the provided identifier.

- **sql_SetSlots(slots: int, identifier: string)**

  - Sets the number of slots for the player with the provided identifier.

- **sql_SaveCoords(source: int, coords: table)**

  - Saves the coordinates for the player with the provided source.

- **sql_GetCoords(identifier: string)**

  - Retrieves the coordinates for the player with the provided identifier.

- **sql_GetPed(source: int)**

  - Retrieves the ped for the player with the provided source.

- **sql_GetPedComponents(source: int)**

  - Retrieves the ped components for the player with the provided source.

- **sql_AddPedComponent(source: int, category: number, component: number, drawableid: number)**

  - Adds a ped component for the player with the provided source, category, component, and drawable ID.

- **sql_RemovePedComponent(source: int, category: number)**

  - Removes a ped component for the player with the provided source and category.

- **sql_ClearPedComponents(source: int)**
  - Clears all ped components for the player with the provided source.

# Client-Side Exports

### Camera Functions

- **makeplayerreadyforcam**

  - Makes the player ready for camera usage.

- **makeplayerunreadyforcam**

  - Makes the player unready for camera usage.

- **camera_SpawnSelectionCamera(coords: table)**
  - Spawns the camera for selecting a character.
    - `coords` (table): The coordinates for camera spawn.

### Area Functions

- **loadArea(x: number, y: number, z: number)**
  - Loads the area with specified coordinates.
    - `x` (number): X-coordinate.
    - `y` (number): Y-coordinate.
    - `z` (number): Z-coordinate.

### Health Functions

- **gethealthfromconfig**
  - Retrieves health value from configuration.

### Player Management Functions

- **spawn_MakePlayerActive(isnew: bool, pos: vector3)**

  - Makes the player active after spawn.
    - `isnew` (bool): Indicates if the player is new.
    - `pos` (vector3): The position to spawn.

- **spawn_AfterSpawn**

  - Action to perform after spawning.

- **openfirstidentity**

  - Opens the first identity.

- **isInMulticharSelection**
  - Checks if the player is in the multicharacter selection menu.

### Utility Functions

- **functions_isDate(inputString: string)**

  - Checks if the input string is a valid date.

- **functions_containsWordsOrNumbers(inputString: string)**

  - Checks if the input string contains words or numbers.

- **functions_GetSafeZCoords(coord: vector3)**

  - Retrieves safe Z-coordinates.

- **functions_TableContains(table: table, thing: any)**

  - Checks if the table contains a specific element.

- **applyDefaultVariationIfOutOfRange(componentID: number)**

  - Applies default variation if out of range.

- **getCurrentDrawableID(componentID: number)**

  - Gets the current drawable ID.

- **hasValidVariations(componentID: number)**

  - Checks if the variations are valid.

- **setDefaultVariation(componentID: number)**

  - Sets the default variation.

- **functions_KeyBoardInput(TextEntry: string, ExampleText: string, MaxStringLenght: number)**

  - Handles keyboard input.

- **framework_Locale(string: string, secondVariable: any)**

  - Localizes framework string.

- **functions_PlayChar(id: any, isnew: bool, data: table, coords: vector3)**

  - Plays the character with specified data.

- **functions_mergeTables(table1: table, table2: table)**
  - Merges two tables.
