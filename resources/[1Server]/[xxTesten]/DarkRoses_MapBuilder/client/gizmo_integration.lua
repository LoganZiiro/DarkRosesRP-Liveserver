-- Object Gizmo Integration für DarkRoses MapBuilder
-- Basierend auf der korrekten API von https://github.com/DemiAutomatic/object_gizmo

local gizmoActive = false
local currentObject = nil

-- Gizmo für ein Objekt aktivieren
function activateGizmoForObject(object)
    if GetResourceState('object_gizmo') ~= 'started' then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"MapBuilder", "Object Gizmo Resource nicht gefunden!"}
        })
        return false
    end
    
    if not object or not DoesEntityExist(object) then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"MapBuilder", "Ungültiges Objekt für Gizmo!"}
        })
        return false
    end
    
    currentObject = object
    gizmoActive = true
    
    -- Object Gizmo aktivieren - das Gizmo macht alles selbst
    local result = exports['object_gizmo']:useGizmo(object)
    
    if result then
        print('[MapBuilder] Gizmo aktiviert für Objekt: ' .. tostring(object))
        
        -- Zeige Gizmo-Controls an
        TriggerEvent('chat:addMessage', {
            color = {0, 255, 255},
            multiline = true,
            args = {"MapBuilder", "Gizmo aktiviert! Das Gizmo macht alles selbst - nur Position/Rotation werden gespeichert."}
        })
        
        return true
    else
        print('[MapBuilder] Fehler beim Aktivieren des Gizmos')
        gizmoActive = false
        currentObject = nil
        return false
    end
end

-- Gizmo deaktivieren
function deactivateGizmo()
    gizmoActive = false
    currentObject = nil
    print('[MapBuilder] Gizmo deaktiviert')
end

-- Einfache Objektaktualisierung - nur für Debug
function updatePlacedObjectData(object, newPosition, newRotation)
    -- Das Gizmo macht alles selbst, wir müssen nichts aktualisieren
    print('[MapBuilder] Gizmo hat Objekt bearbeitet - Position/Rotation werden automatisch gespeichert')
end

-- Prüfen ob Gizmo aktiv ist
function isGizmoActive()
    return gizmoActive
end

-- Aktuelles Objekt abrufen
function getCurrentGizmoObject()
    return currentObject
end

-- Gizmo Events
RegisterNetEvent('mapbuilder:activateGizmo')
AddEventHandler('mapbuilder:activateGizmo', function(object)
    activateGizmoForObject(object)
end)

RegisterNetEvent('mapbuilder:deactivateGizmo')
AddEventHandler('mapbuilder:deactivateGizmo', function()
    deactivateGizmo()
end)

-- Gizmo Controls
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

-- Export für andere Scripts
exports('activateGizmoForObject', activateGizmoForObject)
exports('deactivateGizmo', deactivateGizmo)
exports('isGizmoActive', isGizmoActive)
exports('getCurrentGizmoObject', getCurrentGizmoObject)
