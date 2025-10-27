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

-- ============================================================================
-- EVENT HANDLERS FÜR DISPATCH/LEITSTELLE
-- ============================================================================

-- Hilfsfunktion zum Laden von JSON-Dateien
local function loadJsonFile(path)
    local data = LoadResourceFile(GetCurrentResourceName(), path)
    if data then
        local decoded = json.decode(data)
        if decoded and type(decoded) == 'table' then
            return decoded
        end
    end
    return {}
end

-- Hilfsfunktion zum Speichern von JSON-Dateien
local function saveJsonFile(path, data)
    SaveResourceFile(GetCurrentResourceName(), path, json.encode(data, { indent = true }), -1)
end

-- ============================================================================
-- DISPATCH CALLS (Einsätze)
-- ============================================================================

-- Dispatch Calls laden
RegisterNetEvent('dispatchCalls:load')
AddEventHandler('dispatchCalls:load', function()
    local src = source
    print('[Leitstelle] Loading dispatch calls for player:', src)
    
    local dispatchCalls = loadJsonFile('database/dispatch_calls.json')
    
    -- Konvertiere Map zu Array für Client
    local callsArray = {}
    for id, call in pairs(dispatchCalls) do
        table.insert(callsArray, call)
    end
    
    TriggerClientEvent('dispatchCalls:loaded', src, callsArray)
end)

-- Dispatch Call erstellen
RegisterNetEvent('dispatchCalls:create')
AddEventHandler('dispatchCalls:create', function(data)
    local src = source
    print('[Leitstelle] Creating dispatch call:', json.encode(data))
    
    local dispatchCalls = loadJsonFile('database/dispatch_calls.json')
    
    local callId = 'call_' .. os.time() .. '_' .. math.random(1000, 9999)
    local call = {
        id = callId,
        title = data.title or 'Unbekannter Einsatz',
        description = data.description or '',
        location = data.location or 'unknown',
        coords = data.coords or nil,
        priority = data.priority or 'normal',
        assignedUnit = data.assignedUnit or nil,
        status = 'open',
        author = GetPlayerName(src),
        createdAt = os.time() * 1000,
        updatedAt = os.time() * 1000
    }
    
    dispatchCalls[callId] = call
    saveJsonFile('database/dispatch_calls.json', dispatchCalls)
    
    print('[Leitstelle] Dispatch call created:', callId)
    
    -- Sende an alle Clients
    TriggerClientEvent('dispatchCalls:created', -1, call)
end)

-- Dispatch Call mit Location-Koordinaten erstellen
RegisterNetEvent('dispatchCalls:createAtLocation')
AddEventHandler('dispatchCalls:createAtLocation', function(data)
    local src = source
    print('[Leitstelle] Creating dispatch call at location:', json.encode(data))
    
    TriggerEvent('dispatchCalls:create', data)
end)

-- Dispatch Call schließen
RegisterNetEvent('dispatchCalls:close')
AddEventHandler('dispatchCalls:close', function(data)
    local src = source
    local callId = data.id
    print('[Leitstelle] Closing dispatch call:', callId)
    
    local dispatchCalls = loadJsonFile('database/dispatch_calls.json')
    
    if dispatchCalls[callId] then
        dispatchCalls[callId].status = 'closed'
        dispatchCalls[callId].updatedAt = os.time() * 1000
        
        saveJsonFile('database/dispatch_calls.json', dispatchCalls)
        
        -- Sende Update an alle Clients
        TriggerClientEvent('dispatchCalls:closed', -1, { id = callId })
        TriggerClientEvent('dispatchCalls:updated', -1, dispatchCalls[callId])
    end
end)

-- Dispatch Call aktualisieren
RegisterNetEvent('dispatchCalls:update')
AddEventHandler('dispatchCalls:update', function(data)
    local src = source
    local callId = data.id
    print('[Leitstelle] Updating dispatch call:', callId)
    
    local dispatchCalls = loadJsonFile('database/dispatch_calls.json')
    
    if dispatchCalls[callId] then
        -- Update nur die übergebenen Felder
        for key, value in pairs(data) do
            if key ~= 'id' then
                dispatchCalls[callId][key] = value
            end
        end
        
        dispatchCalls[callId].updatedAt = os.time() * 1000
        
        saveJsonFile('database/dispatch_calls.json', dispatchCalls)
        
        -- Sende Update an alle Clients
        TriggerClientEvent('dispatchCalls:updated', -1, dispatchCalls[callId])
    end
end)

-- ============================================================================
-- PATROL UNITS (Streifeneinheiten)
-- ============================================================================

-- Patrol Units laden
RegisterNetEvent('patrolUnits:load')
AddEventHandler('patrolUnits:load', function()
    local src = source
    print('[Leitstelle] Loading patrol units for player:', src)
    
    local patrolUnits = loadJsonFile('database/patrol_units.json')
    
    -- Konvertiere Map zu Array für Client
    local unitsArray = {}
    for id, unit in pairs(patrolUnits) do
        table.insert(unitsArray, unit)
    end
    
    TriggerClientEvent('patrolUnits:loaded', src, unitsArray)
end)

-- Patrol Unit erstellen
RegisterNetEvent('patrolUnits:create')
AddEventHandler('patrolUnits:create', function(data)
    local src = source
    print('[Leitstelle] Creating patrol unit:', json.encode(data))
    
    local patrolUnits = loadJsonFile('database/patrol_units.json')
    
    local unitId = 'unit_' .. os.time() .. '_' .. math.random(1000, 9999)
    local unit = {
        id = unitId,
        name = data.name or 'Streife',
        vehicle = data.vehicle or 'Unbekannt',
        area = data.area or 'Los Santos',
        shift = data.shift or 'Tag',
        description = data.description or '',
        status = 'available',
        members = {},
        maxMembers = data.maxMembers or 2,
        author = GetPlayerName(src),
        createdAt = os.time() * 1000,
        updatedAt = os.time() * 1000
    }
    
    patrolUnits[unitId] = unit
    saveJsonFile('database/patrol_units.json', patrolUnits)
    
    print('[Leitstelle] Patrol unit created:', unitId)
    
    -- Sende an alle Clients
    TriggerClientEvent('patrolUnits:created', -1, unit)
    TriggerClientEvent('patrolUnits:updated', -1, {patrolUnits})
end)

-- Patrol Unit beitreten
RegisterNetEvent('patrolUnits:join')
AddEventHandler('patrolUnits:join', function(data)
    local src = source
    local unitId = data.unitId
    local playerName = GetPlayerName(src)
    
    print('[Leitstelle] Player joining patrol unit:', playerName, unitId)
    
    local patrolUnits = loadJsonFile('database/patrol_units.json')
    
    if patrolUnits[unitId] then
        local unit = patrolUnits[unitId]
        
        -- Prüfe ob bereits Mitglied
        local alreadyMember = false
        for _, member in ipairs(unit.members or {}) do
            if member.name == playerName then
                alreadyMember = true
                break
            end
        end
        
        if not alreadyMember then
            -- Prüfe ob noch Platz ist
            if #(unit.members or {}) < (unit.maxMembers or 2) then
                table.insert(unit.members, {
                    name = playerName,
                    source = src,
                    joinedAt = os.time() * 1000
                })
                
                unit.updatedAt = os.time() * 1000
                patrolUnits[unitId] = unit
                
                saveJsonFile('database/patrol_units.json', patrolUnits)
                
                -- Sende Update an alle Clients
                TriggerClientEvent('patrolUnits:updated', -1, {patrolUnits})
                TriggerClientEvent('patrolUnits:joined', src, { success = true, unit = unit })
            else
                TriggerClientEvent('patrolUnits:joined', src, { 
                    success = false, 
                    message = 'Streife ist voll' 
                })
            end
        else
            TriggerClientEvent('patrolUnits:joined', src, { 
                success = false, 
                message = 'Du bist bereits in dieser Streife' 
            })
        end
    else
        TriggerClientEvent('patrolUnits:joined', src, { 
            success = false, 
            message = 'Streife nicht gefunden' 
        })
    end
end)

-- Patrol Unit verlassen
RegisterNetEvent('patrolUnits:leave')
AddEventHandler('patrolUnits:leave', function(data)
    local src = source
    local unitId = data.unitId
    local playerName = GetPlayerName(src)
    
    print('[Leitstelle] Player leaving patrol unit:', playerName, unitId)
    
    local patrolUnits = loadJsonFile('database/patrol_units.json')
    
    if patrolUnits[unitId] then
        local unit = patrolUnits[unitId]
        local newMembers = {}
        
        for _, member in ipairs(unit.members or {}) do
            if member.name ~= playerName then
                table.insert(newMembers, member)
            end
        end
        
        unit.members = newMembers
        unit.updatedAt = os.time() * 1000
        patrolUnits[unitId] = unit
        
        saveJsonFile('database/patrol_units.json', patrolUnits)
        
        -- Sende Update an alle Clients
        TriggerClientEvent('patrolUnits:updated', -1, {patrolUnits})
        TriggerClientEvent('patrolUnits:left', src, { success = true })
    end
end)

-- Patrol Unit löschen
RegisterNetEvent('patrolUnits:delete')
AddEventHandler('patrolUnits:delete', function(data)
    local src = source
    local unitId = data.id
    
    print('[Leitstelle] Deleting patrol unit:', unitId)
    
    local patrolUnits = loadJsonFile('database/patrol_units.json')
    
    if patrolUnits[unitId] then
        patrolUnits[unitId] = nil
        saveJsonFile('database/patrol_units.json', patrolUnits)
        
        -- Sende Update an alle Clients
        TriggerClientEvent('patrolUnits:deleted', -1, { id = unitId })
        TriggerClientEvent('patrolUnits:updated', -1, {patrolUnits})
    end
end)

-- ============================================================================
-- VEHICLE POSITIONS (Fahrzeug-Tracking)
-- ============================================================================

-- Vehicle Positions laden
RegisterNetEvent('vehiclePositions:load')
AddEventHandler('vehiclePositions:load', function()
    local src = source
    print('[Leitstelle] Loading vehicle positions for player:', src)
    
    local vehiclePositions = loadJsonFile('database/vehicle_positions.json')
    
    -- Konvertiere Map zu Array für Client
    local positionsArray = {}
    for id, position in pairs(vehiclePositions) do
        table.insert(positionsArray, position)
    end
    
    TriggerClientEvent('vehiclePositions:loaded', src, positionsArray)
end)

-- Vehicle Position aktualisieren
RegisterNetEvent('vehiclePositions:update')
AddEventHandler('vehiclePositions:update', function(vehicleId, position, status, officer)
    local src = source
    
    if not vehicleId then
        vehicleId = tostring(src)
    end
    
    local vehiclePositions = loadJsonFile('database/vehicle_positions.json')
    
    if position == nil or status == 'offline' then
        -- Fahrzeug entfernen
        vehiclePositions[vehicleId] = nil
    else
        vehiclePositions[vehicleId] = {
            id = vehicleId,
            name = 'Streifenwagen ' .. vehicleId,
            position = position,
            status = status or 'available',
            officer = officer or GetPlayerName(src),
            lastUpdate = os.time() * 1000
        }
    end
    
    saveJsonFile('database/vehicle_positions.json', vehiclePositions)
    
    -- Sende Update an alle Clients
    local positionsArray = {}
    for id, pos in pairs(vehiclePositions) do
        table.insert(positionsArray, pos)
    end
    
    TriggerClientEvent('vehiclePositions:updated', -1, positionsArray)
end)

-- ============================================================================
-- DISPATCH NOTIFICATIONS (Benachrichtigungen für Streifen)
-- ============================================================================

-- Benachrichtige Streife über zugewiesenen Einsatz
RegisterNetEvent('dispatch:notifyUnit')
AddEventHandler('dispatch:notifyUnit', function(data)
    local src = source
    print('[Leitstelle] Notifying unit:', data.unitId, 'about call:', data.callId)
    
    -- Sende Benachrichtigung an alle Mitglieder der Streife
    local patrolUnits = loadJsonFile('database/patrol_units.json')
    
    if patrolUnits and patrolUnits[data.unitId] then
        local unit = patrolUnits[data.unitId]
        local members = unit.members or {}
        
        print('[Leitstelle] Notifying', #members, 'members of unit:', unit.name)
        
        -- Sende an alle Mitglieder der Streife
        for _, member in ipairs(members) do
            if member.source and tonumber(member.source) then
                TriggerClientEvent('dispatch:receiveNotification', member.source, {
                    callId = data.callId,
                    title = data.title,
                    description = data.description,
                    location = data.location,
                    priority = data.priority,
                    unitId = data.unitId,
                    unitName = unit.name
                })
                print('[Leitstelle] Sent notification to player:', member.source)
            end
        end
        
        -- Update call status
        local dispatchCalls = loadJsonFile('database/dispatch_calls.json')
        if dispatchCalls[data.callId] then
            dispatchCalls[data.callId].status = 'assigned'
            dispatchCalls[data.callId].updatedAt = os.time() * 1000
            saveJsonFile('database/dispatch_calls.json', dispatchCalls)
        end
    else
        print('[Leitstelle] Unit not found:', data.unitId)
    end
end)

-- Streife akzeptiert Einsatz
RegisterNetEvent('dispatch:acceptCall')
AddEventHandler('dispatch:acceptCall', function(data)
    local src = source
    print('[Leitstelle] Unit accepting call:', data.callId)
    
    TriggerClientEvent('dispatch:callAccepted', src, { 
        success = true, 
        message = 'Einsatz akzeptiert',
        callId = data.callId
    })
    
    -- Update call status
    local dispatchCalls = loadJsonFile('database/dispatch_calls.json')
    if dispatchCalls[data.callId] then
        dispatchCalls[data.callId].status = 'in-progress'
        dispatchCalls[data.callId].updatedAt = os.time() * 1000
        saveJsonFile('database/dispatch_calls.json', dispatchCalls)
        
        -- Notify all clients
        TriggerClientEvent('dispatchCalls:updated', -1, dispatchCalls[data.callId])
    end
end)

-- Streife lehnt Einsatz ab
RegisterNetEvent('dispatch:rejectCall')
AddEventHandler('dispatch:rejectCall', function(data)
    local src = source
    print('[Leitstelle] Unit rejecting call:', data.callId)
    
    TriggerClientEvent('dispatch:callRejected', src, { 
        success = true, 
        message = 'Einsatz abgelehnt',
        callId = data.callId
    })
end)

print('[Polizeisystem] Dispatch/Leitstelle Event-Handler geladen')