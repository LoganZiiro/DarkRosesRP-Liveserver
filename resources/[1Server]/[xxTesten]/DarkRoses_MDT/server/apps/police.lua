-- Polizeisystem Server Logic
-- This file contains additional police-specific server functions
-- The main police notes events are handled in server/main.lua

-- Export functions for other resources
exports('getPoliceNotes', function()
    local policeNotes = {}
    local policeNotesData = LoadResourceFile(GetCurrentResourceName(), 'database/police_notes.json')
    if policeNotesData then
        local decoded = json.decode(policeNotesData)
        if decoded and type(decoded) == 'table' then
            policeNotes = decoded
        end
    end
    return policeNotes
end)

exports('createPoliceNote', function(title, category, content, priority, author)
    local policeNotes = {}
    local policeNotesData = LoadResourceFile(GetCurrentResourceName(), 'database/police_notes.json')
    if policeNotesData then
        local decoded = json.decode(policeNotesData)
        if decoded and type(decoded) == 'table' then
            policeNotes = decoded
        end
    end
    
    local noteId = 'note_' .. os.time() .. '_' .. math.random(1000, 9999)
    local note = {
        id = noteId,
        title = title,
        category = category or 'sonstiges',
        priority = priority or 'normal',
        content = content,
        author = author or 'system',
        createdAt = os.time() * 1000,
        updatedAt = os.time() * 1000
    }
    
    policeNotes[noteId] = note
    SaveResourceFile(GetCurrentResourceName(), 'database/police_notes.json', json.encode(policeNotes, { indent = true }), -1)
    
    return note
end)

exports('deletePoliceNote', function(noteId)
    local policeNotes = {}
    local policeNotesData = LoadResourceFile(GetCurrentResourceName(), 'database/police_notes.json')
    if policeNotesData then
        local decoded = json.decode(policeNotesData)
        if decoded and type(decoded) == 'table' then
            policeNotes = decoded
        end
    end
    
    if policeNotes[noteId] then
        policeNotes[noteId] = nil
        SaveResourceFile(GetCurrentResourceName(), 'database/police_notes.json', json.encode(policeNotes, { indent = true }), -1)
        return true
    end
    return false
end)

-- Dispatch/Leitstelle exports
exports('getDispatchCalls', function()
    local dispatchCalls = {}
    local dispatchCallsData = LoadResourceFile(GetCurrentResourceName(), 'database/dispatch_calls.json')
    if dispatchCallsData then
        local decoded = json.decode(dispatchCallsData)
        if decoded and type(decoded) == 'table' then
            dispatchCalls = decoded
        end
    end
    return dispatchCalls
end)

exports('createDispatchCall', function(title, description, location, priority, assignedUnit, author)
    local dispatchCalls = {}
    local dispatchCallsData = LoadResourceFile(GetCurrentResourceName(), 'database/dispatch_calls.json')
    if dispatchCallsData then
        local decoded = json.decode(dispatchCallsData)
        if decoded and type(decoded) == 'table' then
            dispatchCalls = decoded
        end
    end
    
    local callId = 'call_' .. os.time() .. '_' .. math.random(1000, 9999)
    local call = {
        id = callId,
        title = title,
        description = description,
        location = location,
        priority = priority or 'normal',
        assignedUnit = assignedUnit,
        status = 'open',
        author = author or 'system',
        createdAt = os.time() * 1000,
        updatedAt = os.time() * 1000
    }
    
    dispatchCalls[callId] = call
    SaveResourceFile(GetCurrentResourceName(), 'database/dispatch_calls.json', json.encode(dispatchCalls, { indent = true }), -1)
    
    return call
end)

-- Patrol/Streifeneinteilung exports
exports('getPatrolUnits', function()
    local patrolUnits = {}
    local patrolUnitsData = LoadResourceFile(GetCurrentResourceName(), 'database/patrol_units.json')
    if patrolUnitsData then
        local decoded = json.decode(patrolUnitsData)
        if decoded and type(decoded) == 'table' then
            patrolUnits = decoded
        end
    end
    return patrolUnits
end)

exports('createPatrolUnit', function(name, vehicle, area, shift, description, author)
    local patrolUnits = {}
    local patrolUnitsData = LoadResourceFile(GetCurrentResourceName(), 'database/patrol_units.json')
    if patrolUnitsData then
        local decoded = json.decode(patrolUnitsData)
        if decoded and type(decoded) == 'table' then
            patrolUnits = decoded
        end
    end
    
    local unitId = 'unit_' .. os.time() .. '_' .. math.random(1000, 9999)
    local unit = {
        id = unitId,
        name = name,
        vehicle = vehicle,
        area = area,
        shift = shift,
        description = description,
        status = 'active',
        members = {},
        maxMembers = 2, -- Default max members per patrol
        author = author or 'system',
        createdAt = os.time() * 1000,
        updatedAt = os.time() * 1000
    }
    
    patrolUnits[unitId] = unit
    SaveResourceFile(GetCurrentResourceName(), 'database/patrol_units.json', json.encode(patrolUnits, { indent = true }), -1)
    
    return unit
end)

-- Vehicle tracking exports
exports('getVehiclePositions', function()
    local vehiclePositions = {}
    local vehiclePositionsData = LoadResourceFile(GetCurrentResourceName(), 'database/vehicle_positions.json')
    if vehiclePositionsData then
        local decoded = json.decode(vehiclePositionsData)
        if decoded and type(decoded) == 'table' then
            vehiclePositions = decoded
        end
    end
    return vehiclePositions
end)

exports('updateVehiclePosition', function(vehicleId, position, status, officer)
    local vehiclePositions = {}
    local vehiclePositionsData = LoadResourceFile(GetCurrentResourceName(), 'database/vehicle_positions.json')
    if vehiclePositionsData then
        local decoded = json.decode(vehiclePositionsData)
        if decoded and type(decoded) == 'table' then
            vehiclePositions = decoded
        end
    end
    
    vehiclePositions[vehicleId] = {
        id = vehicleId,
        name = 'Streifenwagen ' .. vehicleId,
        position = position,
        status = status or 'available',
        officer = officer,
        lastUpdate = os.time() * 1000
    }
    
    SaveResourceFile(GetCurrentResourceName(), 'database/vehicle_positions.json', json.encode(vehiclePositions, { indent = true }), -1)
    
    return vehiclePositions[vehicleId]
end)