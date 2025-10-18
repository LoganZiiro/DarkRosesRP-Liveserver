-- Test-Script für die neue Leitstellen-Karte mit GTA 5 Koordinaten
-- Dieses Script kann zum Testen der neuen Funktionalität verwendet werden

-- ============================================================================
-- KOORDINATEN ANZEIGEN
-- ============================================================================

-- Command: /mypos - Zeigt aktuelle Position an
RegisterCommand('mypos', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    print('📍 DEINE POSITION:')
    print('X: ' .. string.format("%.2f", coords.x))
    print('Y: ' .. string.format("%.2f", coords.y))
    print('Z: ' .. string.format("%.2f", coords.z))
    print('Heading: ' .. string.format("%.2f", heading) .. '°')
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    
    TriggerEvent('chat:addMessage', {
        color = { 0, 255, 255 },
        multiline = true,
        args = { 
            "[Position]", 
            string.format("X: %.2f | Y: %.2f | Z: %.2f | Heading: %.0f°", 
                coords.x, coords.y, coords.z, heading)
        }
    })
end, false)

-- ============================================================================
-- TEST-EINSÄTZE ERSTELLEN
-- ============================================================================

-- Command: /testcall - Erstellt einen Test-Einsatz an aktueller Position
RegisterCommand('testcall', function(source, args)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    -- Priorität aus Command-Argument (oder default 'normal')
    local priority = args[1] or 'normal'
    local validPriorities = { low = true, normal = true, high = true, emergency = true }
    
    if not validPriorities[priority] then
        priority = 'normal'
    end
    
    -- Erstelle Test-Einsatz
    TriggerServerEvent('dispatchCalls:createAtLocation', {
        title = 'Test-Einsatz',
        description = 'Test-Einsatz erstellt mit /testcall an Position X: ' .. 
                     string.format("%.2f", coords.x) .. ' Y: ' .. 
                     string.format("%.2f", coords.y),
        coords = { 
            x = coords.x, 
            y = coords.y 
        },
        priority = priority
    })
    
    TriggerEvent('chat:addMessage', {
        color = { 0, 255, 0 },
        multiline = true,
        args = { 
            "[Test]", 
            "Test-Einsatz erstellt! Priorität: " .. priority
        }
    })
end, false)

-- Command: /testcalls - Erstellt mehrere Test-Einsätze an verschiedenen Locations
RegisterCommand('testcalls', function()
    local testLocations = {
        { x = 425.0, y = -980.0, name = 'Mission Row PD', priority = 'normal' },
        { x = 0.0, y = 0.0, name = 'Downtown', priority = 'high' },
        { x = -1100.0, y = -2800.0, name = 'Flughafen', priority = 'low' },
        { x = 1900.0, y = 3700.0, name = 'Sandy Shores', priority = 'emergency' },
        { x = 300.0, y = -600.0, name = 'Pillbox Hill', priority = 'normal' }
    }
    
    for i, location in ipairs(testLocations) do
        Citizen.Wait(500) -- 500ms Verzögerung zwischen Einsätzen
        
        TriggerServerEvent('dispatchCalls:createAtLocation', {
            title = 'Test-Einsatz ' .. i,
            description = 'Test-Einsatz bei ' .. location.name,
            coords = { 
                x = location.x, 
                y = location.y 
            },
            priority = location.priority
        })
    end
    
    TriggerEvent('chat:addMessage', {
        color = { 0, 255, 0 },
        multiline = true,
        args = { 
            "[Test]", 
            "5 Test-Einsätze erstellt! Öffne die Leitstelle um sie zu sehen."
        }
    })
end, false)

-- ============================================================================
-- FAHRZEUG-POSITION TESTEN
-- ============================================================================

-- Command: /vehiclepos - Zeigt aktuelle Fahrzeug-Position und Heading an
RegisterCommand('vehiclepos', function()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        TriggerEvent('chat:addMessage', {
            color = { 255, 0, 0 },
            args = { "[Fehler]", "Du bist in keinem Fahrzeug!" }
        })
        return
    end
    
    local coords = GetEntityCoords(vehicle)
    local heading = GetEntityHeading(vehicle)
    local speed = GetEntitySpeed(vehicle) * 3.6 -- m/s zu km/h
    local model = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    print('🚗 FAHRZEUG-INFO:')
    print('Modell: ' .. model)
    print('Position X: ' .. string.format("%.2f", coords.x))
    print('Position Y: ' .. string.format("%.2f", coords.y))
    print('Position Z: ' .. string.format("%.2f", coords.z))
    print('Heading: ' .. string.format("%.2f", heading) .. '°')
    print('Geschwindigkeit: ' .. string.format("%.1f", speed) .. ' km/h')
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    
    TriggerEvent('chat:addMessage', {
        color = { 255, 255, 0 },
        multiline = true,
        args = { 
            "[Fahrzeug]", 
            string.format("%s | X: %.2f Y: %.2f | %.0f° | %.0f km/h", 
                model, coords.x, coords.y, heading, speed)
        }
    })
end, false)

-- ============================================================================
-- KOORDINATEN-KONVERTIERUNGS-TEST
-- ============================================================================

-- Command: /coordtest - Testet die Koordinaten-Konvertierung
RegisterCommand('coordtest', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    -- Simuliere die Konvertierung wie im JavaScript
    local MAP_BOUNDS = {
        minX = -4000,
        maxX = 4000,
        minY = -4000,
        maxY = 8000
    }
    
    local percentX = ((coords.x - MAP_BOUNDS.minX) / (MAP_BOUNDS.maxX - MAP_BOUNDS.minX)) * 100
    local percentY = ((MAP_BOUNDS.maxY - coords.y) / (MAP_BOUNDS.maxY - MAP_BOUNDS.minY)) * 100
    
    -- Begrenze auf 0-100%
    percentX = math.max(0, math.min(100, percentX))
    percentY = math.max(0, math.min(100, percentY))
    
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    print('🔄 KOORDINATEN-KONVERTIERUNG:')
    print('GTA Koordinaten:')
    print('  X: ' .. string.format("%.2f", coords.x))
    print('  Y: ' .. string.format("%.2f", coords.y))
    print('Karten-Position (Prozent):')
    print('  X: ' .. string.format("%.2f", percentX) .. '%')
    print('  Y: ' .. string.format("%.2f", percentY) .. '%')
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    
    TriggerEvent('chat:addMessage', {
        color = { 255, 128, 0 },
        multiline = true,
        args = { 
            "[Koordinaten]", 
            string.format("GTA: (%.2f, %.2f) → Karte: (%.1f%%, %.1f%%)", 
                coords.x, coords.y, percentX, percentY)
        }
    })
end, false)

-- ============================================================================
-- LOCATION-FINDER
-- ============================================================================

-- Command: /findlocation <name> - Zeigt vordefinierte Location-Koordinaten an
RegisterCommand('findlocation', function(source, args)
    local locations = {
        ['downtown'] = { x = 0, y = 0, name = 'Downtown' },
        ['vinewood'] = { x = 500, y = 500, name = 'Vinewood' },
        ['sandyshores'] = { x = 1900, y = 3700, name = 'Sandy Shores' },
        ['paletobay'] = { x = -100, y = 6500, name = 'Paleto Bay' },
        ['airport'] = { x = -1100, y = -2800, name = 'Flughafen' },
        ['port'] = { x = 1200, y = -3000, name = 'Hafen' },
        ['grovestreet'] = { x = 100, y = -1850, name = 'Grove Street' },
        ['ballas'] = { x = 350, y = -2000, name = 'Ballas Territory' },
        ['mrpd'] = { x = 425, y = -980, name = 'Mission Row PD' },
        ['vespucci'] = { x = -1100, y = -1500, name = 'Vespucci' },
        ['pillbox'] = { x = 300, y = -600, name = 'Pillbox Hill' },
        ['delperro'] = { x = -1500, y = -900, name = 'Del Perro' }
    }
    
    if #args == 0 then
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
        print('📍 VERFÜGBARE LOCATIONS:')
        for key, loc in pairs(locations) do
            print(string.format('  %s: %s (%.0f, %.0f)', key, loc.name, loc.x, loc.y))
        end
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
        return
    end
    
    local searchName = args[1]:lower()
    local location = locations[searchName]
    
    if location then
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
        print('📍 LOCATION GEFUNDEN:')
        print('Name: ' .. location.name)
        print('X: ' .. location.x)
        print('Y: ' .. location.y)
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
        
        TriggerEvent('chat:addMessage', {
            color = { 0, 255, 255 },
            args = { 
                "[Location]", 
                string.format("%s: X: %.0f, Y: %.0f", location.name, location.x, location.y)
            }
        })
    else
        TriggerEvent('chat:addMessage', {
            color = { 255, 0, 0 },
            args = { 
                "[Fehler]", 
                "Location '" .. searchName .. "' nicht gefunden. Nutze /findlocation ohne Parameter für eine Liste."
            }
        })
    end
end, false)

-- ============================================================================
-- WAYPOINT-KOORDINATEN
-- ============================================================================

-- Command: /waypointpos - Zeigt Koordinaten des Waypoints an
RegisterCommand('waypointpos', function()
    local waypoint = GetFirstBlipInfoId(8) -- 8 = Waypoint
    
    if not DoesBlipExist(waypoint) then
        TriggerEvent('chat:addMessage', {
            color = { 255, 0, 0 },
            args = { "[Fehler]", "Kein Waypoint gesetzt!" }
        })
        return
    end
    
    local coords = GetBlipCoords(waypoint)
    
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    print('🎯 WAYPOINT-POSITION:')
    print('X: ' .. string.format("%.2f", coords.x))
    print('Y: ' .. string.format("%.2f", coords.y))
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    
    TriggerEvent('chat:addMessage', {
        color = { 0, 255, 255 },
        args = { 
            "[Waypoint]", 
            string.format("X: %.2f | Y: %.2f", coords.x, coords.y)
        }
    })
end, false)

-- ============================================================================
-- HILFE
-- ============================================================================

-- Command: /testhelp - Zeigt alle verfügbaren Test-Commands
RegisterCommand('testhelp', function()
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    print('📋 LEITSTELLEN-KARTE TEST-COMMANDS:')
    print('')
    print('Position & Koordinaten:')
    print('  /mypos - Deine aktuelle Position')
    print('  /vehiclepos - Fahrzeug-Position und Info')
    print('  /waypointpos - Waypoint-Koordinaten')
    print('  /coordtest - Test Koordinaten-Konvertierung')
    print('')
    print('Einsätze erstellen:')
    print('  /testcall [priority] - Einsatz an deiner Position')
    print('    Prioritäten: low, normal, high, emergency')
    print('  /testcalls - 5 Test-Einsätze an verschiedenen Orten')
    print('')
    print('Locations:')
    print('  /findlocation [name] - Zeige Location-Koordinaten')
    print('  /findlocation - Liste aller Locations')
    print('')
    print('Beispiele:')
    print('  /testcall emergency')
    print('  /findlocation mrpd')
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
    
    TriggerEvent('chat:addMessage', {
        color = { 128, 255, 128 },
        multiline = true,
        args = { 
            "[Test-Commands]", 
            "Alle Test-Commands wurden in die F8-Konsole ausgegeben. Nutze /testhelp für eine Übersicht."
        }
    })
end, false)

-- ============================================================================
-- AUTO-LOAD INFO
-- ============================================================================

-- Zeige Info beim Laden des Scripts
Citizen.CreateThread(function()
    Citizen.Wait(5000) -- Warte 5 Sekunden nach dem Laden
    
    TriggerEvent('chat:addMessage', {
        color = { 0, 255, 255 },
        multiline = true,
        args = { 
            "[Leitstellen-Karte]", 
            "Test-Script geladen! Nutze /testhelp für alle Commands."
        }
    })
end)

print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')
print('✅ Leitstellen-Karte Test-Script geladen!')
print('Nutze /testhelp für eine Liste aller Commands')
print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━')

