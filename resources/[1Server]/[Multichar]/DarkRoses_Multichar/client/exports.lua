-- Makes the player ready for camera usage.
exports("makeplayerreadyforcam", makeplayerreadyforcam)

-- Makes the player unready for camera usage.
exports("makeplayerunreadyforcam", makeplayerunreadyforcam)

-- Spawns the camera for selecting a character.
-- @param coords (table): The coordinates for camera spawn.
exports("camera_SpawnSelectionCamera", camera_SpawnSelectionCamera)

-- Loads the area with specified coordinates.
-- @param x (number): X-coordinate.
-- @param y (number): Y-coordinate.
-- @param z (number): Z-coordinate.
exports("loadArea", loadArea)

-- Retrieves health value from configuration.
exports("gethealthfromconfig", gethealthfromconfig)

-- Makes the player active after spawn.
-- @param isnew (bool): Indicates if the player is new.
-- @param pos (vector3): The position to spawn.
exports("spawn_MakePlayerActive", spawn_MakePlayerActive)

-- Action to perform after spawning.
exports("spawn_AfterSpawn", spawn_AfterSpawn)

-- Opens the first identity.
exports("openfirstidentity", openfirstidentity)

-- Checks if the player is in the multicharacter selection menu.
exports("isInMulticharSelection", isInMulticharSelection)

-- Checks if the input string is a valid date.
exports("functions_isDate", functions_isDate)

-- Checks if the input string contains words or numbers.
exports("functions_containsWordsOrNumbers", functions_containsWordsOrNumbers)

-- Retrieves safe Z-coordinates.
exports("functions_GetSafeZCoords", functions_GetSafeZCoords)

-- Checks if the table contains a specific element.
exports("functions_TableContains", functions_TableContains)

-- Applies default variation if out of range.
exports("applyDefaultVariationIfOutOfRange", applyDefaultVariationIfOutOfRange)

-- Gets the current drawable ID.
exports("getCurrentDrawableID", getCurrentDrawableID)

-- Checks if the variations are valid.
exports("hasValidVariations", hasValidVariations)

-- Sets the default variation.
exports("setDefaultVariation", setDefaultVariation)

-- Handles keyboard input.
exports("functions_KeyBoardInput", functions_KeyBoardInput)

-- Localizes framework string.
exports("framework_Locale", framework_Locale)

-- Plays the character with specified data.
exports("functions_PlayChar", functions_PlayChar)

-- Merges two tables.
exports("functions_mergeTables", functions_mergeTables)
