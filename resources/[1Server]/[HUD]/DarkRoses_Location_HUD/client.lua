-- client.lua
local display = true

-- Performance-Optimierungen: Lookup-Tabellen für schnellere Zugriffe
local directions = {"N", "NO", "O", "SO", "S", "SW", "W", "NW"}
local directionIndex = {
    ["N"] = 1, ["NO"] = 2, ["O"] = 3, ["SO"] = 4,
    ["S"] = 5, ["SW"] = 6, ["W"] = 7, ["NW"] = 8
}

-- Optimierte Funktion zur Bestimmung der Himmelsrichtung
local function GetDirectionCardinal(heading)
    -- Normalisiere Heading auf 0-360
    heading = heading % 360.0
    if heading < 0 then heading = heading + 360.0 end
    
    -- Direkter Index-Zugriff statt if-elseif-Kette
    local index = math.floor((heading + 22.5) / 45.0) % 8 + 1
    return directions[index]
end

-- Optimierte Funktion zur Ermittlung der vorherigen und nächsten Himmelsrichtung
local function GetAdjacentDirections(direction)
    local index = directionIndex[direction] or 1
    local prevIndex = ((index - 2) % #directions) + 1
    local nextIndex = (index % #directions) + 1
    
    return directions[prevIndex], directions[nextIndex]
end

-- Cache für Change Detection
local lastData = {
    area = nil,
    street = nil,
    direction = nil,
    prevDirection = nil,
    nextDirection = nil
}

-- HUD aktualisieren
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)
        
        if display then
            local playerPed = PlayerPedId()
            local coords = GetEntityCoords(playerPed)
            
            -- Straßen- und Zonendaten abrufen
            local currentStreetHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
            local currentStreetName = GetStreetNameFromHashKey(currentStreetHash)
            local area = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
            
            -- Heading und Richtung berechnen
            local heading = GetEntityHeading(playerPed)
            local direction = GetDirectionCardinal(heading)
            local prevDirection, nextDirection = GetAdjacentDirections(direction)
            
            -- Nur updaten, wenn sich etwas geändert hat (Change Detection)
            if lastData.area ~= area or 
               lastData.street ~= currentStreetName or 
               lastData.direction ~= direction then
                
                -- Cache aktualisieren
                lastData.area = area
                lastData.street = currentStreetName
                lastData.direction = direction
                lastData.prevDirection = prevDirection
                lastData.nextDirection = nextDirection
                
                -- Nur bei Änderungen NUI-Message senden
                SendNUIMessage({
                    action = 'updateLocation',
                    area = area,
                    street = currentStreetName,
                    direction = direction,
                    prevDirection = prevDirection,
                    nextDirection = nextDirection
                })
            end
        end
    end
end)

-- NUI-Callbacks
RegisterCommand("togglehudlocation", function()
    display = not display
    SendNUIMessage({
        action = 'toggleHUD',
        show = display
    })
end, false)
