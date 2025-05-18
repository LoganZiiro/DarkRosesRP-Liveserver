-- client.lua
local display = true

-- Funktion zum Empfangen der aktuellen Straße
function GetStreetAndZone()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local currentStreetHash, intersectStreetHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local currentStreetName = GetStreetNameFromHashKey(currentStreetHash)
    local area = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
    
    return area, currentStreetName
end

-- Alle möglichen Himmelsrichtungen in der richtigen Reihenfolge
local directions = {"N", "NO", "O", "SO", "S", "SW", "W", "NW"}

-- Funktion zum Ermitteln des Index einer Himmelsrichtung
function GetDirectionIndex(direction)
    for i, dir in ipairs(directions) do
        if dir == direction then
            return i
        end
    end
    return 1 -- Standard N
end

-- Funktion zur Bestimmung der Himmelsrichtung basierend auf dem Heading
function GetDirectionCardinal(heading)
    if heading >= 337.5 or heading < 22.5 then
        return "N"
    elseif heading >= 22.5 and heading < 67.5 then
        return "NO"  -- Nordost
    elseif heading >= 67.5 and heading < 112.5 then
        return "O"   -- Ost
    elseif heading >= 112.5 and heading < 157.5 then
        return "SO"  -- Südost
    elseif heading >= 157.5 and heading < 202.5 then
        return "S"   -- Süd
    elseif heading >= 202.5 and heading < 247.5 then
        return "SW"  -- Südwest
    elseif heading >= 247.5 and heading < 292.5 then
        return "W"   -- West
    elseif heading >= 292.5 and heading < 337.5 then
        return "NW"  -- Nordwest
    end
end

-- Funktion zur Ermittlung der vorherigen und nächsten Himmelsrichtung
function GetAdjacentDirections(direction)
    local index = GetDirectionIndex(direction)
    local prevIndex = index - 1
    if prevIndex < 1 then 
        prevIndex = #directions 
    end
    
    local nextIndex = index + 1
    if nextIndex > #directions then 
        nextIndex = 1 
    end
    
    return directions[prevIndex], directions[nextIndex]
end

-- HUD aktualisieren
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)
        if display then
            local area, street = GetStreetAndZone()
            local heading = GetEntityHeading(PlayerPedId())
            local direction = GetDirectionCardinal(heading)
            local prevDirection, nextDirection = GetAdjacentDirections(direction)
            
            SendNUIMessage({
                action = 'updateLocation',
                area = area,
                street = street,
                direction = direction,
                prevDirection = prevDirection,
                nextDirection = nextDirection
            })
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
