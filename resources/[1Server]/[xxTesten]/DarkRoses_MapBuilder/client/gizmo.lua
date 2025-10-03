-- Object Gizmo Integration für den MapBuilder
local gizmoActive = false
local currentObject = nil

-- Gizmo aktivieren (korrekte API basierend auf GitHub)
function activateGizmo(object)
    if GetResourceState('object_gizmo') ~= 'started' then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"MapBuilder", "Object Gizmo Resource nicht gefunden!"}
        })
        return false
    end
    
    currentObject = object
    gizmoActive = true
    
    -- Object Gizmo mit korrekter API verwenden
    local result = exports['object_gizmo']:useGizmo(object)
    
    if result then
        -- Gizmo wurde erfolgreich aktiviert
        print('[MapBuilder] Gizmo aktiviert für Objekt: ' .. tostring(object))
        return true
    else
        print('[MapBuilder] Fehler beim Aktivieren des Gizmos')
        return false
    end
end

-- Gizmo deaktivieren
function deactivateGizmo()
    gizmoActive = false
    currentObject = nil
    print('[MapBuilder] Gizmo deaktiviert')
end

-- Gizmo Events
RegisterNetEvent('mapbuilder:activateGizmo')
AddEventHandler('mapbuilder:activateGizmo', function(object)
    activateGizmo(object)
end)

RegisterNetEvent('mapbuilder:deactivateGizmo')
AddEventHandler('mapbuilder:deactivateGizmo', function()
    deactivateGizmo()
end)

-- Object Gizmo Callbacks (basierend auf der korrekten API)
-- Die object_gizmo API gibt das Ergebnis direkt zurück, keine Events

-- Gizmo Controls (basierend auf der object_gizmo API)
-- Die object_gizmo API hat ihre eigenen Controls:
-- W: Translate Mode, R: Rotate Mode, S: Scale Mode, Q: Relative/World, LAlt: Snap To Ground, Enter: Finish

CreateThread(function()
    while true do
        if gizmoActive then
            -- ESC zum Deaktivieren
            if IsControlJustPressed(0, 1) then -- ESC
                deactivateGizmo()
            end
            
            -- Delete zum Löschen des aktuellen Objekts
            if IsControlJustPressed(0, 178) then -- Delete
                if currentObject then
                    TriggerEvent('mapbuilder:removeObject', currentObject)
                    deactivateGizmo()
                end
            end
            
            -- Tab zum Wechseln zwischen Objekten
            if IsControlJustPressed(0, 37) then -- Tab
                TriggerEvent('mapbuilder:nextObject')
            end
        end
        
        Wait(0)
    end
end)

-- Hilfsfunktionen
function isGizmoActive()
    return gizmoActive
end

function getCurrentObject()
    return currentObject
end

-- Export für andere Scripts
exports('isGizmoActive', isGizmoActive)
exports('getCurrentObject', getCurrentObject)
exports('activateGizmo', activateGizmo)
exports('deactivateGizmo', deactivateGizmo)
