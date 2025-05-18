-- client/zones.lua - Verwaltung der Wetterzonen mit PolyZone

-- Die drei Wetterzonen
local zones = {}
local currentZone = 'city' -- Standard: Los Santos
local playerInZone = false

-- Zonen aus der Konfiguration erstellen
Citizen.CreateThread(function()
    -- Warten bis alles geladen ist
    Citizen.Wait(1000)
    
    -- Für jede Zone in der Konfiguration
    for zoneName, zoneData in pairs(Config.Zones) do
        if Config.Debug then
            print('Zone erstellen: ' .. zoneName)
        end
        
        -- PolyZone erstellen
        zones[zoneName] = PolyZone:Create(
            zoneData.points,
            {
                name = zoneName,
                minZ = zoneData.minZ,
                maxZ = zoneData.maxZ,
                debugGrid = Config.Debug,
                gridDivisions = 25
            }
        )
        
        -- Callback für Betreten/Verlassen der Zone
        zones[zoneName]:onPlayerInOut(function(isPointInside, point)
            if isPointInside then
                if currentZone ~= zoneName then
                    currentZone = zoneName
                    playerInZone = true
                    TriggerEvent('darkroses_weathersync:zoneChanged', zoneName)
                    
                    if Config.Debug then
                        print('Spieler hat Zone betreten: ' .. zoneName)
                    end
                end
            else
                if currentZone == zoneName then
                    playerInZone = false
                    
                    -- Standardmäßig zur City-Zone zurückfallen, wenn keine andere aktiv ist
                    local foundZone = false
                    for name, zone in pairs(zones) do
                        if name ~= zoneName and zone:isPointInside(point) then
                            currentZone = name
                            playerInZone = true
                            foundZone = true
                            TriggerEvent('darkroses_weathersync:zoneChanged', name)
                            
                            if Config.Debug then
                                print('Spieler hat Zone gewechselt zu: ' .. name)
                            end
                            break
                        end
                    end
                    
                    -- Wenn keine Zone gefunden wurde, auf Standard zurückfallen
                    if not foundZone then
                        currentZone = 'city'
                        TriggerEvent('darkroses_weathersync:zoneChanged', 'city')
                        
                        if Config.Debug then
                            print('Spieler hat alle Zonen verlassen, Standard: city')
                        end
                    end
                end
            end
        end)
    end
    
    if Config.Debug then
        print('DarkRoses_WeatherSync: Zonen initialisiert')
    end
end)

-- Aktuelle Zone abrufen
function GetCurrentZone()
    return currentZone
end

-- Aktuelle Zone prüfen
function CheckCurrentZone()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    
    -- Prüfen, ob der Spieler in einer der definierten Zonen ist
    for name, zone in pairs(zones) do
        if zone:isPointInside(coords) then
            if currentZone ~= name then
                currentZone = name
                playerInZone = true
                TriggerEvent('darkroses_weathersync:zoneChanged', name)
                
                if Config.Debug then
                    print('Zone aktualisiert zu: ' .. name)
                end
            end
            return
        end
    end
    
    -- Wenn der Spieler in keiner Zone ist, auf Standard zurückfallen
    if playerInZone then
        currentZone = 'city'
        playerInZone = false
        TriggerEvent('darkroses_weathersync:zoneChanged', 'city')
        
        if Config.Debug then
            print('Spieler ist in keiner Zone, Standard: city')
        end
    end
end

-- Regelmäßige Zonenprüfung
Citizen.CreateThread(function()
    while true do
        CheckCurrentZone()
        Citizen.Wait(1000) -- Intervall: 1 Sekunde (kann angepasst werden)
    end
end)

-- Zone-Debug ein-/ausschalten (zeigt die Zonen-Grenzen an)
local zoneDebug = false
RegisterNetEvent('darkroses_weathersync:toggleZoneDebug')
AddEventHandler('darkroses_weathersync:toggleZoneDebug', function()
    zoneDebug = not zoneDebug
    
    -- Debug-Modus für alle Zonen umschalten
    for _, zone in pairs(zones) do
        zone.debugGrid = zoneDebug
        zone.debugColors = {
            walls = {0, 255, 0},
            outline = {255, 0, 0},
            grid = {255, 255, 255}
        }
    end
    
    if Config.Debug then
        print('Zonen-Debug ' .. (zoneDebug and 'aktiviert' or 'deaktiviert'))
    end
end)

-- Export: Aktuelle Zone abrufen
exports('getCurrentZone', GetCurrentZone)

-- Export: Manuelle Zonenprüfung
exports('checkCurrentZone', CheckCurrentZone)