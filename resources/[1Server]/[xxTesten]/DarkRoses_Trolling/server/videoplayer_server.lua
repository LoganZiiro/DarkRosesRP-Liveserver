ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
    
    -- Warte kurz, damit ESX vollständig geladen ist
    Citizen.Wait(1000)
    
    -- Registriere Video-Items
    RegisterVideoItems()
    
    -- Registriere Sound-Only Items
    RegisterSoundItems()
end)

-- Server-Event: Broadcast an alle Clients im Umkreis
RegisterServerEvent('DarkRoses:video:broadcastToNearby')
AddEventHandler('DarkRoses:video:broadcastToNearby', function(videoData, sourceCoords)
    local source = source -- Server-ID des Spielers, der das Item verwendet hat
    
    -- Sende an alle Spieler im Umkreis (inkl. sich selbst)
    local players = ESX.GetPlayers()
    for _, playerId in ipairs(players) do
        TriggerClientEvent('DarkRoses:video:useItem', playerId, videoData, sourceCoords, source)
    end
end)

-- Funktion zum Registrieren aller Video-Items
function RegisterVideoItems()
    for i, videoData in ipairs(Config.VideoItems) do
        if videoData.itemName then
            -- Speichere eine lokale Kopie des Video-Datas für die Closure
            local videoItem = videoData
            
            ESX.RegisterUsableItem(videoData.itemName, function(source)
                local xPlayer = ESX.GetPlayerFromId(source)
                
                if xPlayer then
                    -- Event an Client senden, der das Item verwendet hat (holt Coords selbst)
                    TriggerClientEvent('DarkRoses:video:useItemRequest', source, videoItem)
                    
                    print(string.format('[DarkRoses Video] Item %s verwendet von Spieler %d', videoData.itemName, source))
                end
            end)
            
            print(string.format('[DarkRoses Video] Item %s registriert für Video: %s', videoData.itemName, videoData.name or 'Unbekannt'))
        else
            print(string.format('[DarkRoses Video] WARNUNG: Video %d hat kein itemName definiert!', i))
        end
    end
end

-- Funktion zum Registrieren aller Sound-Only Items
function RegisterSoundItems()
    for i, soundData in ipairs(Config.VideoSoundItems) do
        if soundData.itemName then
            -- Speichere eine lokale Kopie des Sound-Datas für die Closure
            local soundItem = soundData
            
            ESX.RegisterUsableItem(soundData.itemName, function(source)
                local xPlayer = ESX.GetPlayerFromId(source)
                
                if xPlayer then
                    -- Event an Client senden zum Abspielen des Sounds (3D-Sound)
                    TriggerClientEvent('DarkRoses:video:soundItem', source, soundItem)
                    
                    print(string.format('[DarkRoses Video] Sound-Item %s verwendet von Spieler %d', soundData.itemName, source))
                end
            end)
            
            print(string.format('[DarkRoses Video] Sound-Item %s registriert: %s', soundData.itemName, soundData.name or 'Unbekannt'))
        else
            print(string.format('[DarkRoses Video] WARNUNG: Sound-Item %d hat kein itemName definiert!', i))
        end
    end
end

