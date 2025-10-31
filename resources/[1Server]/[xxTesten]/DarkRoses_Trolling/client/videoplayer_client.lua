ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local currentVideo = nil -- Video-Referenz
local currentSound = nil -- Sound-Referenz von Play3DEntity
local isVideoPlaying = false

-- Video-Item wurde verwendet (vom Server angefragt)
RegisterNetEvent('DarkRoses:video:useItemRequest')
AddEventHandler('DarkRoses:video:useItemRequest', function(videoData)
    -- Hole Coords vom Spieler, der das Item verwendet hat
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    -- Sende Event an alle Clients im Umkreis (inkl. sich selbst)
    TriggerServerEvent('DarkRoses:video:broadcastToNearby', videoData, playerCoords)
end)

-- Server-Event: Broadcast an alle Clients im Umkreis
RegisterNetEvent('DarkRoses:video:useItem')
AddEventHandler('DarkRoses:video:useItem', function(videoData, sourceCoords, sourcePlayerId)
    -- Stoppe vorheriges Video/Sound wenn vorhanden
    StopCurrentVideo()
    
    -- Prüfe ob wir im Umkreis sind
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local distance = #(playerCoords - sourceCoords)
    
    if distance > Config.VideoPlayerRange then
        return -- Zu weit weg
    end
    
    -- Spiele Video/Sound ab
    PlayVideo(videoData, sourceCoords, sourcePlayerId)
end)

-- Sound-Only Item wurde verwendet
RegisterNetEvent('DarkRoses:video:soundItem')
AddEventHandler('DarkRoses:video:soundItem', function(soundData)
    -- Stoppe vorherigen Sound wenn vorhanden
    StopCurrentSound()
    
    PlaySound(soundData)
end)

-- Video abspielen
function PlayVideo(videoData, sourceCoords, sourcePlayerId)
    if not videoData then
        return
    end
    
    -- Prüfe ob Video-URL vorhanden ist
    if videoData.videoUrl then
        -- Konvertiere lokale Pfade zu FiveM Resource-URLs
        local videoUrl = ConvertToResourceUrl(videoData.videoUrl)
        
        -- Zeige Video im Vollbild
        SendNUIMessage({
            action = 'showVideo',
            videoUrl = videoUrl,
            volume = Config.VideoPlayerVolume,
            autoplay = Config.VideoAutoplay,
            loop = Config.VideoLoop,
            fullscreen = Config.VideoFullscreen
        })
        
        isVideoPlaying = true
        currentVideo = videoData
        
        -- Starte Thread zum Prüfen ob Video fertig ist
        StartVideoUpdateThread()
    end
    
    -- Spiele 3D-Sound ab (falls separat definiert oder Video-Sound als 3D-Sound)
    if videoData.soundUrl then
        Play3DSound(videoData.soundUrl, sourceCoords, sourcePlayerId)
    elseif videoData.videoUrl then
        -- Falls kein separater Sound, verwende Video-Sound als 3D-Sound
        -- (Video-Sound wird normalerweise vom Video-Element abgespielt, aber wir können es auch als 3D machen)
        -- Hier können wir optional das Video-Sound als 3D-Sound abspielen
    end
end

-- 3D-Sound abspielen (an einer Position im Umkreis)
function Play3DSound(soundUrl, sourceCoords, sourcePlayerId)
    if not soundUrl then
        return
    end
    
    -- Konvertiere lokale Pfade zu FiveM Resource-URLs (für Sounds funktioniert nui:// nicht, daher muss es HTTP sein)
    -- Für lokale Sound-Dateien müssen diese über HTTP verfügbar sein
    -- Sound-URL bleibt wie sie ist (high_3dsounds benötigt HTTP/HTTPS URLs)
    
    -- Prüfe ob high_3dsounds verfügbar ist
    if not exports['high_3dsounds'] then
        return
    end
    
    -- Hole das Player-Entity des ursprünglichen Spielers (der das Item verwendet hat)
    local soundNetId = nil
    
    if sourcePlayerId then
        local targetPlayer = GetPlayerFromServerId(sourcePlayerId)
        if targetPlayer ~= -1 then
            local targetPed = GetPlayerPed(targetPlayer)
            if targetPed and targetPed ~= 0 then
                soundNetId = NetworkGetNetworkIdFromEntity(targetPed)
            end
        end
    end
    
    -- Falls kein gültiges Player-Entity gefunden, verwende das eigene Player-Entity als Fallback
    if not soundNetId or soundNetId == 0 then
        local playerPed = PlayerPedId()
        soundNetId = NetworkGetNetworkIdFromEntity(playerPed)
    end
    
    -- Sound mit Play3DEntity abspielen (wie in soundplayer_client.lua)
    if soundNetId and soundNetId ~= 0 then
        local sound = exports['high_3dsounds']:Play3DEntity(
            soundNetId,                   -- Network ID des Player-Peds (Sound folgt dem Entity)
            Config.VideoPlayerRange,       -- Hörweite
            soundUrl,                     -- URL zum Sound-File
            Config.VideoPlayerVolume,     -- Lautstärke (0.0-1.0)
            false                         -- Loop (immer false)
        )
        
        if sound and sound ~= false then
            currentSound = sound
            
            -- Starte Thread zum Prüfen ob Sound fertig ist
            StartSoundUpdateThread(nil)
        else
            currentSound = nil
        end
    else
        currentSound = nil
    end
end

-- Konvertiert lokale Pfade zu FiveM Resource-URLs
function ConvertToResourceUrl(url)
    if not url then
        return url
    end
    
    -- Prüfe ob es bereits eine HTTP/HTTPS URL ist
    if string.find(url, "^https?://") then
        return url
    end
    
    -- Prüfe ob es ein lokaler Pfad ist (beginnt mit / oder kein Protokoll)
    local resourceName = GetCurrentResourceName()
    
    -- Entferne führenden Slash falls vorhanden
    local cleanPath = string.gsub(url, "^/", "")
    
    -- Konvertiere zu FiveM nui:// URL
    return string.format("nui://%s/%s", resourceName, cleanPath)
end

-- Sound abspielen (an Spieler gebunden)
function PlaySound(soundData)
    if not soundData or not soundData.soundUrl then
        return
    end
    
    local playerPed = PlayerPedId()
    local playerNetId = NetworkGetNetworkIdFromEntity(playerPed)
    
    -- Prüfe ob high_3dsounds verfügbar ist
    if not exports['high_3dsounds'] then
        return
    end
    
    -- Sound mit Play3DEntity abspielen (folgt dem Spieler)
    local sound = exports['high_3dsounds']:Play3DEntity(
        playerNetId,                   -- Network ID des Player-Peds (Sound folgt dem Entity)
        Config.VideoPlayerRange,       -- Hörweite
        soundData.soundUrl,            -- URL zum Sound-File
        Config.VideoPlayerVolume,      -- Lautstärke (0.0-1.0)
        false                          -- Loop (immer false)
    )
    
    if sound and sound ~= false then
        currentSound = sound
        
        -- Starte Thread zum Prüfen ob Sound fertig ist
        StartSoundUpdateThread(nil)
    else
        currentSound = nil
    end
end

-- Thread zum Prüfen ob Video fertig ist
function StartVideoUpdateThread()
    Citizen.CreateThread(function()
        while isVideoPlaying and currentVideo do
            Citizen.Wait(100) -- Prüfe alle 100ms
            
            -- Prüfe ob Video noch läuft (über NUI)
            -- Video wird automatisch gestoppt wenn es fertig ist (außer bei Loop)
            if not isVideoPlaying then
                break
            end
        end
    end)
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
            
            -- Prüfe ob Sound noch existiert/gültig ist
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

-- Aktuelles Video stoppen
function StopCurrentVideo()
    if isVideoPlaying then
        -- Verstecke Video
        SendNUIMessage({
            action = 'hideVideo'
        })
        
        isVideoPlaying = false
        currentVideo = nil
    end
    
    -- Stoppe auch Sound wenn vorhanden
    StopCurrentSound()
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

-- NUI Callbacks
RegisterNUICallback('videoEnded', function(data, cb)
    -- Video ist fertig
    if not Config.VideoLoop then
        StopCurrentVideo()
    end
    cb('ok')
end)

RegisterNUICallback('videoError', function(data, cb)
    -- Video-Fehler
    ESX.ShowNotification('~r~Fehler beim Abspielen des Videos!')
    StopCurrentVideo()
    cb('ok')
end)

-- Cleanup beim Verlassen
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        StopCurrentVideo()
        StopCurrentSound()
    end
end)

