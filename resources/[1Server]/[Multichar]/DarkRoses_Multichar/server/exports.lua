exports("setRoutingBucket", SetRoutingBucket)
exports("ResetRoutingBucket", ResetRoutingBucket)
exports("GetroutingBucket", GetRoutingBucket)

-- @playerId - the player id (int)
exports("SetupCharactersForUI", multicharfunctions_SetupCharactersForUI)

-- @playerId - the player id (int)
exports("GetIdentifierWithoutCharacter", multicharfunctions_GetIdentifierWithoutCharacter)

-- @playerId - the player id (int)
-- @characterId - the character id (int)
exports("DeleteCharacter", multicharfunctions_DeleteCharacter)

-- @identifier_res - the identifier of the player (string) (without multichar component)
-- @firstname_res - the first name of the character (string)
-- @lastname_res - the last name of the character (string)
-- @dateofbirth_res - the date of birth of the character (string)
-- @sex_res - the gender of the character ("m" or "f") (string)
-- @height_res - the height of the character (int)
-- @charid - the character id (int)
-- @src - the source of the player (int)
exports("RegisterNewAccount", multicharfunctions_RegisterNewAccount)

-- @src - the source of the player (int)
exports("GetNextCharID", multicharfunctions_GetNextCharID)

-- @src - the source of the player (int) you want to get the character id for
exports("openMulticharMenu", multicharfunctions_SetupCharactersForUI)

-- @message - the message to send to the webhook (string)
-- @webhooktype - the type of the webhook (string) (webhook.lua)
-- name - the name of the sender (string)
-- @identifier - the identifier of the sender (string)

exports("webhook_SendToWebhook", webhook_SendToWebhook)

-- @identifier (string): The identifier of the player.
exports("functions_relog", functions_relog)

-- @table (table): The table to search.
-- @element (any): The element to search for.
exports("functions_TableContains", functions_TableContains)

-- @source (int): The source of the player.
-- @jobs (table): Table of allowed job names.
-- @groups (table): Table of allowed group names.
-- @identifiers (table): Table of allowed player identifiers.
exports("functions_IsLocationAllowed", functions_IsLocationAllowed)

-- @timestampMillis (number): The timestamp in milliseconds.
exports("functions_TimeAgo", functions_TimeAgo)

-- @timeDifference (number): The time difference in seconds.
exports("functions_GetTimeToLocale", functions_GetTimeToLocale)

-- @identifier (string): The player identifier.
exports("sql_GetMulticharLocation", sql_GetMulticharLocation)

-- @identifier (string): The player identifier.
-- @location (string): The location to set.
exports("sql_SetMulticharLocation", sql_SetMulticharLocation)

-- @source (int): The source of the player.
-- @charid (int): The character id.
exports("sql_GetMulticharCar", sql_GetMulticharCar)

-- @source (int): The source of the player.
exports("sql_GetMulticharData", sql_GetMulticharData)

-- @identifier (string): The player identifier.
-- @firstname (string): The first name to set.
exports("sql_SetFirstName", sql_SetFirstName)

-- @identifier (string): The player identifier.
-- @lastname (string): The last name to set.
exports("sql_SetLastName", sql_SetLastName)

-- @identifier (string): The player identifier.
-- @dob (string): The date of birth to set.
exports("sql_SetDateOfBirth", sql_SetDateOfBirth)

-- @identifier (string): The player identifier.
-- @height (int): The height to set.
exports("sql_ChangeHeight", sql_ChangeHeight)

-- @identifier (string): The player identifier.
-- @ped (any): The ped mode to set.
exports("sql_ChangePedMode", sql_ChangePedMode)

-- @identifier (string): The player identifier.
-- @ped (any): The ped allow mode to set.
exports("sql_ChangePedAllow", sql_ChangePedAllow)

-- @source (int): The source of the player.
exports("sql_GetPedMenuAllowed", sql_GetPedMenuAllowed)

-- @identifier (string): The player identifier.
-- @ped (any): The ped to set.
exports("sql_ChangePed", sql_ChangePed)

-- @identifier (string): The player identifier.
-- @job (any): The job to set.
exports("sql_SetJob", sql_SetJob)

-- @identifier (string): The player identifier.
-- @job_grade (any): The job grade to set.
exports("sql_SetJobGrade", sql_SetJobGrade)

-- @identifier (string): The player identifier.
-- @height (int): The height to set.
exports("sql_SetHeight", sql_SetHeight)

-- @identifier (string): The player identifier.
exports("sql_GetSlosts", sql_GetSlosts)

-- @slots (int): The number of slots to set.
-- @identifier (string): The player identifier.
exports("sql_SetSlots", sql_SetSlots)

-- @source (int): The source of the player.
-- @coords (table): The coordinates to save.
exports("sql_SaveCoords", sql_SaveCoords)

-- @identifier (string): The player identifier.
exports("sql_GetCoords", sql_GetCoords)

-- @source (int): The source of the player.
exports("sql_GetPed", sql_GetPed)

-- @source (int): The source of the player.
exports("sql_GetPedComponents", sql_GetPedComponents)

-- @source (int): The source of the player.
-- @category (number): The category of the ped component.
-- @component (number): The component to add.
-- @drawableid (number): The drawable ID of the component.
exports("sql_AddPedComponent", sql_AddPedComponent)

-- @source (int): The source of the player.
-- @category (number): The category of the ped component to remove.
exports("sql_RemovePedComponent", sql_RemovePedComponent)

-- @source (int): The source of the player.
exports("sql_ClearPedComponents", sql_ClearPedComponents)
