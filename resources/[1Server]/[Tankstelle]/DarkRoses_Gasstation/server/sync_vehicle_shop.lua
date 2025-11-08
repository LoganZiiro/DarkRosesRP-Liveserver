local function notifyTarget(src, message, messageType, duration)
    messageType = messageType or 'info'

    if messageType == 'inform' then
        messageType = 'info'
    end

    if src then
        TriggerClientEvent('showNotification', src, 'Fahrzeugshop', message, messageType, duration or 5000)
    else
        print(('[GASSTATION] %s'):format(message))
    end
end

local function synchronizeVehicleShop(src)
    if not VehicleConfig or not VehicleConfig.Settings then
        notifyTarget(src, 'vehicle_config.lua konnte nicht geladen werden.', 'error')
        return
    end

    local settings = VehicleConfig.Settings
    local updated = 0
    local missing = 0
    local skipped = 0
    local failed = {}

    for model, data in pairs(settings) do
        local exists = MySQL.scalar.await('SELECT id FROM mycardealer WHERE model = ?', { model })

        if exists then
            local columns = {}
            local params = {}

            if data.fuelType ~= nil then
                local label

                if type(data.fuelTypeLabel) == 'string' then
                    label = data.fuelTypeLabel
                elseif Config and Config.FuelTypes and Config.FuelTypes[data.fuelType] then
                    label = Config.FuelTypes[data.fuelType].name or data.fuelType
                else
                    label = data.fuelType
                end

                table.insert(columns, 'fuel_type = ?')
                table.insert(params, tostring(label))
            end

            if data.fuelCapacity ~= nil then
                table.insert(columns, 'tank_volume = ?')
                table.insert(params, tostring(data.fuelCapacity))
            end

            if data.consumptionPer100Km ~= nil then
                table.insert(columns, 'fuel_consumption = ?')
                table.insert(params, tostring(data.consumptionPer100Km))
            end

            if #columns == 0 then
                skipped = skipped + 1
            else
                local query = ('UPDATE mycardealer SET %s WHERE model = ?'):format(table.concat(columns, ', '))
                table.insert(params, model)

                local success = MySQL.update.await(query, params)

                if success and success > 0 then
                    updated = updated + 1
                else
                    table.insert(failed, model)
                end
            end
        else
            missing = missing + 1
        end
    end

    if updated == 0 and missing == 0 and skipped == 0 then
        notifyTarget(src, 'Keine Fahrzeuge in vehicle_config.lua gefunden.', 'error')
        return
    end

    notifyTarget(
        src,
        ('Synchronisation abgeschlossen: %d aktualisiert, %d übersprungen, %d nicht gefunden.'):format(updated, skipped, missing),
        'success'
    )

    if #failed > 0 then
        notifyTarget(
            src,
            ('Bei folgenden Modellen trat ein Fehler auf: %s'):format(table.concat(failed, ', ')),
            'error'
        )
    end
end

RegisterCommand('syncvehicleshop_tank', function(source)
    if source ~= 0 then
        notifyTarget(source, 'Dieser Befehl kann nur über die Server-Konsole ausgeführt werden.', 'error')
        return
    end

    synchronizeVehicleShop(nil)
end, true)

