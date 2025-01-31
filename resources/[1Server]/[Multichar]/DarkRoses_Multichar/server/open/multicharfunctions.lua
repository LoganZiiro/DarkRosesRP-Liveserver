DB_TABLES = { users = 'identifier' }


if not ESX and ESX.GetConfig().Multichar == true then
	Wait(2000)
	error(
		'\n^1WARNING: Unable to start Multicharacter - you must be using ESX Legacy and you need to set Multichar in the config to true^0')
	StopResource(GetCurrentResourceName())
end
local DB_TABLES = {}
local FETCH = nil
PREFIX = 'char'
PRIMARY_IDENTIFIER = Config.Identifier or GetConvar('sv_lan', '') == 'true' and 'ip' or "license"


MySQL.ready(function()
	DebugPrint("Running on mysql ready")
	local length = 42 + #PREFIX
	local DB_COLUMNS = MySQL.query.await(
		('SELECT TABLE_NAME, COLUMN_NAME, CHARACTER_MAXIMUM_LENGTH FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = "%s" AND DATA_TYPE = "varchar" AND COLUMN_NAME IN (?)')
		:format(DATABASE, length), {
			{ 'identifier', 'owner' }
		})

	if DB_COLUMNS then
		DebugPrint("DB_COLUMNS")
		local columns = {}
		local count = 0
		DebugPrint(DB_COLUMNS)
		DebugPrint(#DB_COLUMNS)
		for i = 1, #DB_COLUMNS do
			DebugPrint(DB_COLUMNS[i])
			local column = DB_COLUMNS[i]
			DB_TABLES[column.TABLE_NAME] = column.COLUMN_NAME

			if column?.CHARACTER_MAXIMUM_LENGTH ~= length then
				count += 1
				columns[column.TABLE_NAME] = column.COLUMN_NAME
			end
		end
		databaseConnected = true
	end
end)

function multicharfunctions_GetIdentifierWithoutCharacter(source)
	local identifier = PRIMARY_IDENTIFIER .. ':'
	for _, v in pairs(GetPlayerIdentifiers(source)) do
		if string.match(v, identifier) then
			identifier = string.gsub(v, identifier, '')
			return identifier
		end
	end
end
if next(ESX.Players) then
	local players = table.clone(ESX.Players)
	table.wipe(ESX.Players)
	for _, v in pairs(players) do
		ESX.Players[multicharfunctions_GetIdentifierWithoutCharacter(v.source)] = true
	end
else ESX.Players = {} end
multicharfunctions_SetupCharactersForUI = function(playerId)
	isnotyloaded = false
	DebugPrint("in function from setting up characters")
	FETCH = MySQL.Sync.store(
		"SELECT sex, pedmode, position, identifier, height, deathcounter, accounts, job, job_grade, firstname, position, lastname, dateofbirth, sex, skin, disabled, last_seen, created_at, status, pedcomponents FROM users WHERE identifier LIKE ? LIMIT ?")
	DebugPrint("after fetch ")
	local identifier = ESX.GetIdentifier(playerId)
	local slots = MySQL.Sync.fetchScalar("SELECT slots FROM multicharacter_slots WHERE identifier LIKE ?", {
		identifier
	}) or Config.Slots
	multicharlocation = MySQL.Sync.fetchScalar(
		"SELECT multicharlocation FROM multicharacter_slots WHERE identifier LIKE ?", {
			identifier
		}) or Config.DefaultLocation


	if not sql_CheckKeyAgainstString(Config.Locations, multicharlocation) then
		DebugPrint("location not found, using Default Location")
		multicharlocation = Config.DefaultLocation
	end

	ESX.Players[multicharfunctions_GetIdentifierWithoutCharacter(playerId)] = true
	identifier = PREFIX .. '%:' .. multicharfunctions_GetIdentifierWithoutCharacter(playerId)

	MySQL.Async.fetchAll(FETCH, { identifier, slots }, function(result)
		local characters = {}
		DebugPrint(FETCH)
		DebugPrint(identifier)
		DebugPrint(slots)
		DebugPrint(#result)
		for i = 1, #result, 1 do
			DebugPrint(result[i])
			local jobname = MySQL.Sync.fetchScalar("SELECT label FROM jobs WHERE name = ? OR 'unemployed'",
				{ result[i].job }) or "unemployed"
			local gradename = MySQL.Sync.fetchScalar(
				"SELECT label FROM job_grades WHERE grade = ? AND job_name = ? OR 'unemployed'",
				{ result[i].job_grade, result[i].job })
			local job, grade = result[i].job or 'unemployed', tostring(result[i].job_grade)
			if ESX.Jobs[job] and ESX.Jobs[job].grades[grade] then
				if job ~= 'unemployed' then grade = ESX.Jobs[job].grades[grade].label else grade = '' end
				job = ESX.Jobs[job].label
			end
			local accounts = json.decode(result[i].accounts)
			local id = tonumber(string.sub(result[i].identifier, #PREFIX + 1,
				string.find(result[i].identifier, ':') - 1))
			-- needs to be fixed (if status = nil then dont...
			if type(json.decode(result[i].status)) == "table" then
				for i, status in pairs(json.decode(result[i].status)) do
					if type(status) == "table" then
						if status.name == "hunger" then
							hungerr = math.floor(status.percent) or 0
						elseif status.name == "thirst" then
							thirstt = math.floor(status.percent) or 0
						end
					elseif type(status) == "number" then
						if i == 1 then
							hungerr = math.floor(status) or 0
						elseif i == 2 then
							thirstt = math.floor(status) or 0
						end
					end
				end
			end

			if next(accounts) == nil then
				accounts = { money = 0, bank = 0 }
			end
			characters[i] = {
				id = id,
				bank = accounts.bank,
				money = accounts.money,
				job = job,
				job_grade = grade,
				firstname = result[i].firstname,
				lastname = result[i].lastname,
				dateofbirth = result[i].dateofbirth,
				skin = json.decode(result[i].skin) or Config.Defaultskin,
				disabled = result[i].disabled,
				created_at = result[i].created_at,
				last_seen = result[i].last_seen,
				hunger = hungerr,
				thirst = thirstt,
				height = result[i].height,
				spawn = result[i].position,
				slots = slots,
				pedmode = result[i].pedmode,
				multicharlocation = multicharlocation,
				sex = result[i].sex,
				jobname = jobname,
				gradename = gradename,
				coords = json.decode(result[i].position),
				pedcomponents = json.decode(result[i].pedcomponents),
				maxdeath = result[i].deathcounter or 0,
			}
		end
		TriggerClientEvent('myMultichar:SetupUI', playerId, characters, slots, multicharfunctions_GetNextCharID(playerId))
	end)
end
if Config.SearchForExtraColumnsUponDeletingCharacter == true then
function multicharfunctions_DeleteRow(searchValue, source)
	if Config.Databasename == nil or Config.Databasename == "" or string.len(Config.Databasename) <= 2 then
		DebugPrint("No database name found, please check your config")
		MySQL.Async.execute('DELETE FROM users WHERE identifier = @identifier', { ['@identifier'] = searchValue },
			function(rowsChanged)
				if rowsChanged > 0 then
					TriggerEvent('myMultichar:relog', source)
					functions_relog(searchValue)
				end
			end)
		return
	else
		local DB_COLUMNS = MySQL.query.await("SHOW TABLES")

		for _, v in pairs(DB_COLUMNS) do
			local tableName = v["Tables_in_" .. Config.Databasename]

			-- Construct the dynamic SQL query to delete rows where searchValue is located
			local deleteQuery = "DELETE FROM " .. tableName .. " WHERE "

			local firstColumn = true
			for _, columnInfo in pairs(MySQL.query.await("DESCRIBE " .. tableName)) do
				local columnName = columnInfo.Field

				if not firstColumn then
					deleteQuery = deleteQuery .. " OR "
				else
					firstColumn = false
				end

				deleteQuery = deleteQuery .. "`" .. columnName .. "`" .. " = ?"
			end

			-- Execute the delete query
			MySQL.Async.execute(deleteQuery, { searchValue }, function(rowsChanged)
				if rowsChanged > 0 then
					-- Rows were deleted, trigger the event and function_relog
					TriggerEvent('myMultichar:relog', source)
					functions_relog(searchValue) -- Assuming 'searchValue' is the identifier
				end
			end)
		end
	end
end
else
function multicharfunctions_DeleteRow(searchValue, source)
	MySQL.Async.execute('DELETE FROM users WHERE identifier = @identifier', { ['@identifier'] = searchValue },
		function(rowsChanged)
			if rowsChanged > 0 then
				TriggerEvent('myMultichar:relog', source)
				functions_relog(searchValue)
			end
		end)
end
end

function multicharfunctions_DeleteCharacter(source, charid)
	local identifier = ('%s%s:%s'):format(PREFIX, charid, multicharfunctions_GetIdentifierWithoutCharacter(source))
	name = "Unkown" or GetPlayerName(source) or ESX.GetPlayerFromSource(source).getName()
	onlinename = GetPlayerName(source) or "Unknown"


	webhook_SendToWebhook(string.format(webhook_Locale("deleted"), onlinename, charid, identifier, name), "deleted")
	DebugPrint(identifier, source)
	changedrows = multicharfunctions_DeleteRow(identifier, source)

	TriggerEvent('myMultichar:relog', source)
end

function multicharfunctions_RegisterNewAccount(identifier_res, firstname_res, lastname_res, dateofbirth_res, sex_res,
											   height_res, charid,
											   src)
	local accounts = {}
	for _, account in ipairs(Config.StartingAccounts) do
		accounts[account.name] = account.count
	end
	if type(accounts) == 'string' and accounts:match('^%d+$') or accounts == nil or accounts == "" then
		accounts = { money = tonumber(accounts), bank = 0 }
	else
		accounts = json.encode(accounts)
	end
	MySQL.Async.execute(
		"INSERT INTO `users` (`firstname`, `lastname`, `dateofbirth`, `sex`, `height`, `accounts`, `identifier`, `position`) VALUES (@firstname, @lastname, @dateofbirth, @sex, @height, @accounts, @identifier, @spawn)",
		{
			['@identifier']  = PREFIX .. charid .. ":" .. identifier_res,
			['@firstname']   = firstname_res or "FIRSNAMEERROR",
			['@lastname']    = lastname_res or "LASTNAMEERROR",
			['@dateofbirth'] = dateofbirth_res or "01.01.2000",
			['@sex']         = sex_res or "m",
			['@height']      = height_res or 200,
			['@accounts']    = accounts,
			['@spawn']       = json.encode({
				x = Config.DefaultSpawn.x,
				y = Config.DefaultSpawn.y,
				z = Config.DefaultSpawn.z
			}),
			['@skin']        = Config.DefaultSkin,
		})
	webhook_SendToWebhook(
		string.format(webhook_Locale("registered"), GetPlayerName(src), charid, identifier_res, firstname_res,
			lastname_res,
			dateofbirth_res, sex_res, height_res), "registered")
end

function multicharfunctions_GetNextCharID(source)
	identifier = PREFIX .. '%:' .. multicharfunctions_GetIdentifierWithoutCharacter(source)
	numbers = {}
	local result = MySQL.query.await('SELECT * FROM users WHERE identifier LIKE ?', { identifier })
	if result then
		for k, v in pairs(result) do
			local number = tonumber(string.match(v.identifier, '%d'))
			table.insert(numbers, number)
		end
	end
	return multicharfunctions_FindMissingNumber(numbers) or #result + 1
end

function multicharfunctions_FindMissingNumber(numbers)
	if numbers == nil or #numbers == 0 then
		return 1
	end
	table.sort(numbers)
	local last_number = 0
	for i = 1, #numbers do
		if numbers[i] ~= last_number + 1 then
			return last_number + 1
		end
		last_number = numbers[i]
	end
	return last_number + 1
end

function multicharfunctions_getCharIDFromIdentifier(identifier)
	return tonumber(string.match(identifier, ':(%d+)'))
end

RegisterServerEvent("myMultichar:DeleteCharacter")
AddEventHandler('myMultichar:DeleteCharacter', function(charid)
	local src = source
	if type(charid) == "number" then
		DebugPrint("deleting character..")
		TriggerEvent('MyMultichar:relog', src)
		multicharfunctions_DeleteCharacter(src, charid)
	end
end)


RegisterServerEvent("myMultichar:DeleteCharacteronDeath")
AddEventHandler('myMultichar:DeleteCharacterpnDeath', function()
	local src = source
	xPlayer = ESX.GetPlayerFromSource(src)
	if xPlayer then
		local identifier = xPlayer.getIdentifier()
		local charid = multicharfunctions_getCharIDFromIdentifier(identifier)
		-- set disabled in sql to 1
		MySQL.Async.execute('UPDATE users SET disabled = 1 WHERE identifier = @identifier', {
			['@identifier'] = identifier
		})
		TriggerEvent('myMultichar:relog', src)
end
end)
function vector3tostring(vector)
	if vector == nil then vector = Config.DefaultSpawn end
	return string.format("{x = %s, y = %s, z = %s}", vector.x, vector.y, vector.z) or nil
end

RegisterServerEvent("myMultichar:CharacterChosen")
AddEventHandler('myMultichar:CharacterChosen', function(charid, isNew, data, spawn)
	src = source
	DebugPrint(charid)
	DebugPrint("in char chosen")
	DebugPrint(type(charid))
	if type(charid) == 'number' and string.len(charid) <= 2 then
		if isNew then
			DebugPrint(src)
			DebugPrint(PREFIX .. charid)

			DebugPrint(src, PREFIX .. charid)
			TriggerEvent('esx:onPlayerJoined', src, PREFIX .. charid)
			DebugPrint("should be joined")

			if spawn ~= nil then
				dataa = { spawn, true, data, }
			else
				dataa = { Config.DefaultSpawn, true, data }
			end
			TriggerClientEvent("myMultichar:SpawnCharacterr", src, dataa)
			name = "Unknown" or GetPlayerName(src) or ESX.GetPlayerFromIdentifier(PREFIX .. charid).getName() or
				ESX.GetPlayerFromSource(src).getName()
			webhook_SendToWebhook(
				string.format(webhook_Locale("newspawn"), name,
					vector3tostring(spawn or Config.DefaultSpawn) or "Default Spawn"), "newspawn")
			webhook_SendToWebhook(string.format(webhook_Locale("certainpeople"), name), "certainpeople", name)
		else
			DebugPrint(src, PREFIX .. charid)
			TriggerEvent('esx:onPlayerJoined', src, PREFIX .. charid)
			dataa = { spawn or data.spawn, false, data }
			TriggerClientEvent("myMultichar:SpawnCharacterr", src, dataa)
			Wait(1000)
			xPlayer = ESX.GetPlayerFromIdentifier(PREFIX ..
				charid .. ":" .. multicharfunctions_GetIdentifierWithoutCharacter(src))
			if xPlayer then
				name = xPlayer.getName()
			else
				name = GetPlayerName(src) or "Unknown"
			end
			webhook_SendToWebhook(string.format(webhook_Locale("loggedin"), name), "loggedin")
			webhook_SendToWebhook(string.format(webhook_Locale("certainpeople"), name), "certainpeople", name)
		end
		if not GetResourceState("vehicles_keys") == "missing" or not GetResourceState("vehicles_keys") == "stopped" then
			exports["vehicles_keys"]:refreshPlayerOwnedVehicles(src, false)
		end
		ESX.Players[multicharfunctions_GetIdentifierWithoutCharacter(src)] = true
	end
end)


RegisterServerEvent("myMultichar:checkforjobs")
AddEventHandler('myMultichar:checkforjobs', function()
	if ESX.GetJobs() == nil or ESX.GetJobs() == {} then
		error("No jobs found, please check your es_extended config", 0)
		StopResource(GetCurrentResourceName())
	end
end)

-- "myMultichar:GiveItems"

RegisterServerEvent("myMultichar:GiveItems")
AddEventHandler("myMultichar:GiveItems", function()
	if Config.GiveItemsFromMyMultichar then
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer then
		local identifier = xPlayer.getIdentifier()
		coords = GetEntityCoords(GetPlayerPed(source)) or xPlayer.getCoords(true)
		MySQL.Async.execute('UPDATE users SET position = @coords WHERE identifier = @identifier', {
			['@identifier'] = identifier,
			['@coords'] = json.encode(coords)
		})

		for k,v in pairs(Config.StarterItems) do 
			if math.random(1, 100) <= v.chance then
				xPlayer.addInventoryItem(v.name, v.count)
			end
	end
end
end
end)




RegisterServerEvent("myMultichar:checkSpawn")
AddEventHandler('myMultichar:checkSpawn', function(coords)
	local src = source
	local identifier = multicharfunctions_GetIdentifierWithoutCharacter(src)
	local result = MySQL.Sync.fetchScalar("SELECT position FROM users WHERE identifier LIKE ?", { identifier })
	if result == nil or result == "null" or result == json.encode(nil) then
		MySQL.Async.execute('UPDATE users SET position = @position WHERE identifier = @identifier', {
			['@identifier'] = identifier,
			['@position'] = json.encode(coords or Config.DefaultSpawn)
		})
	end
end)

RegisterServerEvent("MyMultichar:relog")
AddEventHandler('MyMultichar:relog', function()
	local src = source
	local name = "unkown" or GetPlayerName(src) or
		ESX.GetPlayerFromSource(src).getName()
	message = string.format(webhook_Locale("relog"), name)
	webhook_SendToWebhook(message, "relog")
	TriggerEvent('esx:playerLogout', source)
end)




RegisterServerEvent('myMultichar:updateAccount')
AddEventHandler('myMultichar:updateAccount',
	function(firstname_res, lastname_res, dateofbirth_res, sex_res, height_res)
		src = source
		PREFIX = Config.Prefix or 'char'
		local identifier = multicharfunctions_GetIdentifierWithoutCharacter(src)
		local slots = MySQL.scalar.await('SELECT slots FROM multicharacter_slots WHERE identifier LIKE ?',
			{ identifier }) or Config.Slots
		local result = MySQL.query.await(FETCH, { PREFIX .. '%:' .. identifier, slots })
		charidd = multicharfunctions_GetNextCharID(src)
		--(sex_res)
		multicharfunctions_RegisterNewAccount(identifier, firstname_res, lastname_res, dateofbirth_res, sex_res,
			height_res, charidd,
			src)
	end)

RegisterServerEvent("myMultichar:SetupCharacters2")
AddEventHandler('myMultichar:SetupCharacters2', function()
	multicharfunctions_SetupCharactersForUI(source)
end)




RegisterNetEvent("myMultichar:loadModel")
AddEventHandler("myMultichar:loadModel", function(model)
	for k, v in GetPlayers() do
		TriggerClientEvent("myMultichar:loadModel", v, model, source)
	end
end)


RegisterNetEvent("myMultiChar:loadCharacter")
AddEventHandler("myMultiChar:loadCharacter", function(job)
	-- local xPlayer = ESX.GetPlayerFromId(source)
	-- if xPlayer then
	-- 	serverjob = xPlayer.getJob()
	-- 	if job ~= nil and job ~= serverjo  then
	-- 		xPlayer.setJob(job.name, job.grade)
	-- 	end
	-- end
end)

AddEventHandler('playerDropped', function(reason)
	ESX.Players[multicharfunctions_GetIdentifierWithoutCharacter(source)] = nil
end)

AddEventHandler('playerConnecting', function(playerName, setKickReason, deferrals)
	deferrals.defer()
	local identifier = multicharfunctions_GetIdentifierWithoutCharacter(source)

	if identifier then
		if ESX.Players[identifier] then
			deferrals.done(('A player is already connected to the server with this identifier.\nYour identifier: %s:%s'):format(PRIMARY_IDENTIFIER, identifier))
		else
			deferrals.done()
		end
	else
		deferrals.done(('Unable to retrieve player identifier'))
	end
end)