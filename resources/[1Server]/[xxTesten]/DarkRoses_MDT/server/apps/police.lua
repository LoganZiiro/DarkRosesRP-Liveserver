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
