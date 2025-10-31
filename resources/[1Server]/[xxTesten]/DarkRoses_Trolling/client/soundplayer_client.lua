ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local currentSound = nil -- Sound-Referenz von Play3DEntity

-- Item wurde verwendet
RegisterNetEvent('DarkRoses:sound:useItem')
AddEventHandler('DarkRoses:sound:useItem', function(soundData)
    if currentSound then
        -- Stoppe vorherigen Sound wenn vorhanden
        StopCurrentSound()
    end
    
    PlaySound(soundData)
end)

-- Sound abspielen
function PlaySound(soundData)
    if not soundData or not soundData.url then
        return
    end
    
    local playerPed = PlayerPedId()
    local playerNetId = NetworkGetNetworkIdFromEntity(playerPed)
    
    -- Prüfe ob high_3dsounds verfügbar ist
    if not exports['high_3dsounds'] then
        return
    end
    
    -- Sound mit Play3DEntity abspielen
    -- Play3DEntity bindet Sound direkt an das Player-Entity, bewegt sich automatisch mit
    local sound = exports['high_3dsounds']:Play3DEntity(
        playerNetId,                   -- Network ID des Player-Peds (Sound folgt dem Entity)
        Config.SoundPlayerRange,       -- Hörweite
        soundData.url,                 -- URL zum Sound-File
        Config.SoundPlayerVolume,      -- Lautstärke (0.0-1.0)
        false                          -- Loop (immer false für kurze Sounds)
    )
    
    if sound and sound ~= false then
        currentSound = sound
        
        -- Starte Thread zum Prüfen ob Sound fertig ist
        StartSoundUpdateThread()
    else
        currentSound = nil
    end
end

-- Thread zum Prüfen ob Sound fertig ist
function StartSoundUpdateThread()
    Citizen.CreateThread(function()
        while currentSound do
            Citizen.Wait(100) -- Prüfe alle 100ms
            
            if not currentSound then
                break
            end
            
            -- Prüfe ob Sound fertig ist (falls Methode vorhanden)
            if currentSound and currentSound.isFinished then
                if currentSound:isFinished() then
                    -- Sound ist fertig, stoppe ihn
                    StopCurrentSound()
                    break
                end
            end
            
            -- Prüfe ob Sound noch existiert/gültig ist (falls Sound zerstört wurde)
            if currentSound and currentSound.destroy then
                -- Sound existiert noch, weiterlaufen
            else
                -- Sound wurde zerstört oder ist ungültig
                StopCurrentSound()
                break
            end
        end
    end)
end

-- Aktuellen Sound stoppen
function StopCurrentSound()
    if currentSound then
        -- Verwende destroy() Methode der Sound-Referenz
        if currentSound.destroy then
            currentSound:destroy()
        end
        currentSound = nil
    end
end

-- Cleanup beim Verlassen
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        StopCurrentSound()
    end
end)

