
local function GetVehicleIdentifier(vehicle)
    if not DoesEntityExist(vehicle) then
        return nil
    end
    -- You could replace this with your custom solution for getting the vehicles
    return GetVehicleNumberPlateText(vehicle) .. '-' .. GetEntityModel(vehicle)
end

--- SQL Stuff
local SQL_DRIVER = Config.sql.driver
local function SqlQuery(query, data)
    if SQL_DRIVER == 'mysql' then
        return MySQL.Sync.fetchAll(query, data or {})
    end

    if SQL_DRIVER == 'oxmysql' then
        return exports[SQL_DRIVER]:query_async(query, data or {})
    else
        return exports[SQL_DRIVER]:executeSync(query, data or {})
    end
end

local function SqlMutate(query, data)
    if SQL_DRIVER == 'mysql' then
        return MySQL.Sync.insert(query, data)
    end

    if SQL_DRIVER == 'oxmysql' then
        return exports[SQL_DRIVER]:insert_async(query, data)
    else
        return exports[SQL_DRIVER]:executeSync(query, data)
    end
end


DB = {
    -- Vehicle states
    FetchVehicleData = function(vehicle)
        local query = 'SELECT * FROM kq_snowchains_vehicles WHERE `vehicle` = @vehicle LIMIT 1'
        local data = {
            ['@vehicle'] = GetVehicleIdentifier(vehicle),
        }

        return SqlQuery(query, data)[1] or nil
    end,

    UpdateVehicleState = function(vehicle, newData)
        local mutation = 'INSERT INTO kq_snowchains_vehicles (`vehicle`, `data`) VALUES(@vehicle, @data) ON DUPLICATE KEY UPDATE data = @data;'
        local data = {
            ['@vehicle'] = GetVehicleIdentifier(vehicle),
            ['@data'] = json.encode(newData),
        }

        return SqlMutate(mutation, data)
    end,
}

DB.SqlMutate = SqlMutate
DB.SqlQuery = SqlQuery
