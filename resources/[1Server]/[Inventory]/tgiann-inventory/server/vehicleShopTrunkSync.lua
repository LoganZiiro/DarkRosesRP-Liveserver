local GRAMS_PER_KILOGRAM = 1000

local function notifyTarget(src, message, messageType)
    messageType = messageType or 'inform'

    if src and src ~= 0 then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Fahrzeugshop',
            description = message,
            type = messageType
        })
    else
        print(('[VEHICLESHOP] %s'):format(message))
    end
end

local function resolveModelName(key, data)
    if type(data) == 'table' then
        if type(data.model) == 'string' and data.model ~= '' then
            return data.model
        elseif type(data.name) == 'string' and data.name ~= '' then
            return data.name
        end
    end

    if type(key) == 'string' then
        return key
    end

    return nil
end

local function computeModelHash(model)
    if type(model) ~= 'string' or model == '' then
        return nil
    end

    return joaat(model)
end

local function convertWeightToKilogram(weight)
    if not weight then
        return nil
    end

    local numberWeight = tonumber(weight)
    if not numberWeight then
        return nil
    end

    if numberWeight <= 0 then
        return 0
    end

    return math.ceil(numberWeight / GRAMS_PER_KILOGRAM)
end

local function synchronizeVehicleShopTrunks(src)
    if not config or type(config.vehicleModelSlotsMaxWeights) ~= 'table' then
        notifyTarget(src, 'config.vehicleModelSlotsMaxWeights ist nicht verfügbar.', 'error')
        return
    end

    local dealerRows = MySQL.query.await('SELECT id, model FROM mycardealer') or {}
    local dealerByName = {}
    local dealerByHash = {}

    for _, row in ipairs(dealerRows) do
        if row.model then
            local normalizedModel = row.model:lower()
            dealerByName[normalizedModel] = row

            local hash = computeModelHash(row.model)
            if hash then
                dealerByHash[hash] = row
            end
        end
    end

    local updated = 0
    local missing = 0
    local skipped = 0
    local failed = {}

    for key, entry in pairs(config.vehicleModelSlotsMaxWeights) do
        local model = resolveModelName(key, entry)
        local record = nil

        if model then
            record = dealerByName[model:lower()]
        end

        if not record then
            local hashFromModel = model and computeModelHash(model)
            if hashFromModel then
                record = dealerByHash[hashFromModel]
            end
        end

        if not record and type(key) == 'number' then
            record = dealerByHash[key]
        end

        if record then
            local updates = {}
            local params = {}

            local slots = entry and tonumber(entry.slots)
            if slots then
                table.insert(updates, 'trunk_size = ?')
                table.insert(params, slots)
            end

            local maxWeightKg = convertWeightToKilogram(entry and entry.maxWeight)
            if maxWeightKg then
                table.insert(updates, 'trunk_max_weight = ?')
                table.insert(params, maxWeightKg)
            end

            if #updates == 0 then
                skipped = skipped + 1
            else
                table.insert(params, record.id)
                local affected = MySQL.update.await(('UPDATE mycardealer SET %s WHERE id = ?'):format(table.concat(updates, ', ')), params)

                if affected ~= false then
                    updated = updated + 1
                else
                    table.insert(failed, record.model or tostring(key))
                end
            end
        elseif model then
            missing = missing + 1
            table.insert(failed, model)
        else
            missing = missing + 1
            table.insert(failed, tostring(key))
        end
    end

    notifyTarget(
        src,
        ('Synchronisation abgeschlossen: %d aktualisiert, %d übersprungen, %d nicht gefunden.'):format(updated, skipped, missing),
        'success'
    )

    if #failed > 0 then
        notifyTarget(
            src,
            ('Fehler bei folgenden Modellen: %s'):format(table.concat(failed, ', ')),
            'error'
        )
    end
end

RegisterCommand('syncvehicleshop_trunk', function(source)
    if source ~= 0 then
        notifyTarget(source, 'Dieser Befehl kann nur über die Server-Konsole ausgeführt werden.', 'error')
        return
    end

    synchronizeVehicleShopTrunks(nil)
end, true)