ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
    
    -- Warte kurz, damit ESX vollständig geladen ist
    Citizen.Wait(1000)
    
    -- Registriere für jeden Sound ein eigenes Item
    RegisterSoundItems()
end)

-- Funktion zum Registrieren aller Sound-Items
function RegisterSoundItems()
    -- Prüfe ob Config.SoundItems existiert
    if not Config.SoundItems then
        print('[DarkRoses Sound] WARNUNG: Config.SoundItems ist nicht definiert!')
        return
    end
    
    if #Config.SoundItems == 0 then
        print('[DarkRoses Sound] WARNUNG: Config.SoundItems ist leer!')
        return
    end
    
    for i, soundData in ipairs(Config.SoundItems) do
        if soundData.itemName then
            -- Speichere eine lokale Kopie des Sound-Datas für die Closure
            local soundItem = soundData
            
            ESX.RegisterUsableItem(soundData.itemName, function(source)
                local xPlayer = ESX.GetPlayerFromId(source)
                
                if xPlayer then
                    -- Event an Client senden zum Abspielen des Sounds
                    TriggerClientEvent('DarkRoses:sound:useItem', source, soundItem)
                    
                    -- Optional: Item entfernen (auskommentiert, falls Item nur einmalig verwendet werden soll)
                    -- xPlayer.removeInventoryItem(soundData.itemName, 1)
                end
            end)
            
            print(string.format('[DarkRoses Sound] Item %s registriert für Sound: %s', soundData.itemName, soundData.name or 'Unbekannt'))
        else
            print(string.format('[DarkRoses Sound] WARNUNG: Sound %d hat kein itemName definiert!', i))
        end
    end
end

