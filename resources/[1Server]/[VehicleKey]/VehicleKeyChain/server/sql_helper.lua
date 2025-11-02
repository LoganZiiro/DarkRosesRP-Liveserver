
-- returns column character set, collation and type
function GetColumnData(tableName, columnName)
	assert(tableName ~= nil and type(tableName) == "string", "Parameter \"tableName\" must be a string!")
	assert(columnName ~= nil and type(columnName) == "string", "Parameter \"columnName\" must be a string!")

	local result = MySQL.Sync.fetchAll(
		[[SELECT `CHARACTER_SET_NAME`, `COLLATION_NAME`, `COLUMN_TYPE`
		    FROM `information_schema`.`COLUMNS`
		    WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = @tableName AND `COLUMN_NAME` = @columnName;]],
		{
			["@tableName"] = tableName,
			["@columnName"] = columnName
		}
	)

	assert(#result > 0, "Could not fetch column data from \"" .. columnName .. "\".")

	return {
		charSet		= result[1].CHARACTER_SET_NAME,
		collation	= result[1].COLLATION_NAME,
		colType		= result[1].COLUMN_TYPE
	}
end

-- checks if a table exist
function DoesTableExist(tableName)
	assert(tableName ~= nil and type(tableName) == "string", "Parameter \"tableName\" must be a string!")

	return 0 < MySQL.Sync.fetchScalar(
		[[SELECT COUNT(*)
		    FROM `information_schema`.`TABLES`
		    WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = @tableName;]],
		{
			["@tableName"] = tableName
		}
	)
end

-- returns true if the given key name already exists in the database
function DoesForeignKeyExist(keyName)
	assert(keyName ~= nil and type(keyName) == "string", "Parameter \"keyName\" must be a string!")

	return 0 < #MySQL.Sync.fetchAll(
		[[SELECT `CONSTRAINT_NAME`
		    FROM `information_schema`.`KEY_COLUMN_USAGE`
		    WHERE `CONSTRAINT_SCHEMA` = DATABASE() AND `CONSTRAINT_NAME` = @keyName;]],
		{
			["@keyName"] = keyName
		}
	)
end
