ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
    
    -- Warte kurz, damit ESX vollständig geladen ist
    Citizen.Wait(1000)
    
    -- Registriere für jeden Track ein eigenes Item
    RegisterMusicItems()
end)

-- Funktion zum Registrieren aller Musik-Items
function RegisterMusicItems()
    -- Prüfe ob Config.MusicTracks existiert
    if not Config.MusicTracks then
        print('[DarkRoses Music] WARNUNG: Config.MusicTracks ist nicht definiert!')
        return
    end
    
    if #Config.MusicTracks == 0 then
        print('[DarkRoses Music] WARNUNG: Config.MusicTracks ist leer!')
        return
    end
    
    for i, track in ipairs(Config.MusicTracks) do
        if track.itemName then
            -- Speichere eine lokale Kopie des Tracks für die Closure
            local trackData = track
            
            ESX.RegisterUsableItem(track.itemName, function(source)
                local xPlayer = ESX.GetPlayerFromId(source)
                
                if xPlayer then
                    -- Event an Client senden zum Abspielen des zugehörigen Tracks
                    TriggerClientEvent('DarkRoses:music:useItem', source, trackData)
                end
            end)
            
            print(string.format('[DarkRoses Music] Item %s registriert für Track: %s', track.itemName, track.name or 'Unbekannt'))
        else
            print(string.format('[DarkRoses Music] WARNUNG: Track %d hat kein itemName definiert!', i))
        end
    end
end

-- Server Event zum Beenden des Sounds (wenn Item entfernt wird)
RegisterNetEvent('DarkRoses:music:stop')
AddEventHandler('DarkRoses:music:stop', function()
    -- Kann für Logging verwendet werden
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        print(string.format('[DarkRoses Music] Spieler %s hat den Musik-Player gestoppt', xPlayer.getName()))
    end
end)

