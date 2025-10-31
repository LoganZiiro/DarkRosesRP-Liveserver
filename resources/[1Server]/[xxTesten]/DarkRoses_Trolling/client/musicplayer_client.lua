ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local currentSound = nil -- Sound-Referenz von Play3DEntity
local currentTrack = nil
local isPlaying = false
local currentVolume = Config.DefaultVolume
local soundUpdateThread = nil -- Thread zum Prüfen ob Sound fertig ist
local isMouseActive = false -- Status des Mauszeigers

-- Item wurde verwendet
RegisterNetEvent('DarkRoses:music:useItem')
AddEventHandler('DarkRoses:music:useItem', function(track)
    if currentSound then
        -- Stoppe vorherigen Sound wenn vorhanden
        StopMusicPlayer()
    end
    
    currentTrack = track
    
    -- UI sofort anzeigen, bevor Sound gestartet wird
    ShowPlayerUI(track)
    
    -- Dann Sound starten
    PlayMusicSound(track)
end)

-- UI anzeigen
function ShowPlayerUI(track)
    SendNUIMessage({
        action = 'showPlayer',
        track = track,
        volume = currentVolume,
        isPlaying = isPlaying
    })
end

-- Sound abspielen (umbenannt um Konflikte zu vermeiden)
function PlayMusicSound(track)
    if not track or not track.url then
        ESX.ShowNotification('~r~Fehler: Keine gültige Musik-URL gefunden!')
        return
    end
    
    local playerPed = PlayerPedId()
    local playerNetId = NetworkGetNetworkIdFromEntity(playerPed)
    
    -- Prüfe ob high_3dsounds verfügbar ist
    if not exports['high_3dsounds'] then
        ESX.ShowNotification('~r~Fehler: high_3dsounds Resource nicht gefunden!')
        return
    end
    
    -- Sound mit Play3DEntity abspielen
    local sound = exports['high_3dsounds']:Play3DEntity(
        playerNetId,
        Config.SoundRange,
        track.url,
        currentVolume,
        Config.LoopSound
    )
    
    if sound and sound ~= false then
        currentSound = sound
        isPlaying = true
        
        -- UI-Status aktualisieren (isPlaying)
        SendNUIMessage({
            action = 'updatePlayState',
            isPlaying = isPlaying
        })
        
        -- Starte Thread zum Prüfen ob Sound fertig ist
        StartSoundUpdateThread()
    else
        currentSound = nil
        ESX.ShowNotification('~r~Fehler: Sound konnte nicht abgespielt werden!')
    end
end

-- Thread zum Prüfen ob Sound fertig ist
function StartSoundUpdateThread()
    -- Stoppe vorherigen Thread falls vorhanden
    if soundUpdateThread then
        return
    end
    
    soundUpdateThread = Citizen.CreateThread(function()
        while currentSound do
            Citizen.Wait(100) -- Prüfe alle 100ms
            
            if not currentSound then
                break
            end
            
            -- Prüfe ob Sound fertig ist (falls Methode vorhanden)
            if currentSound and currentSound.isFinished then
                if currentSound:isFinished() then
                    -- Sound ist fertig, stoppe ihn
                    StopMusicPlayer()
                    break
                end
            end
            
            -- Prüfe ob Sound noch existiert/gültig ist (falls Sound zerstört wurde)
            if currentSound and currentSound.destroy then
                -- Sound existiert noch, weiterlaufen
            else
                -- Sound wurde zerstört oder ist ungültig
                StopMusicPlayer()
                break
            end
        end
        
        soundUpdateThread = nil
    end)
end

-- Mauszeiger aktivieren/deaktivieren
function ToggleMouseCursor()
    -- Prüfe ob UI überhaupt angezeigt wird (track muss existieren)
    if not currentTrack then
        return
    end
    
    isMouseActive = not isMouseActive
    
    if isMouseActive then
        -- Mauszeiger aktivieren
        SetNuiFocus(true, true)
    else
        -- Mauszeiger deaktivieren
        SetNuiFocus(false, false)
    end
end

-- Aktuellen Sound stoppen und UI verstecken
function StopMusicPlayer()
    -- Stoppe Sound wenn vorhanden
    if currentSound then
        -- Verwende destroy() Methode der Sound-Referenz
        if currentSound.destroy then
            currentSound:destroy()
        end
        currentSound = nil
        
        -- Server informieren
        TriggerServerEvent('DarkRoses:music:stop')
    end
    
    -- Reset Zustand
    isPlaying = false
    currentTrack = nil
    
    -- Mauszeiger deaktivieren wenn aktiv
    if isMouseActive then
        isMouseActive = false
        SetNuiFocus(false, false)
    end
    
    -- UI verstecken (immer, unabhängig davon ob Sound existiert)
    SendNUIMessage({
        action = 'hidePlayer'
    })
end

-- NUI Callbacks
RegisterNUICallback('playPause', function(data, cb)
    if not currentSound then
        cb('error')
        return
    end
    
    if currentSound then
        if isPlaying then
            if currentSound.pause then
                currentSound:pause()
            end
            isPlaying = false
        else
            if currentSound.resume then
                currentSound:resume()
            end
            isPlaying = true
        end
        
        SendNUIMessage({
            action = 'updatePlayState',
            isPlaying = isPlaying
        })
    end
    
    cb('ok')
end)

RegisterNUICallback('changeVolume', function(data, cb)
    if not data.volume then
        cb('error')
        return
    end
    
    local volume = tonumber(data.volume)
    if volume < 0.0 then volume = 0.0 end
    if volume > 1.0 then volume = 1.0 end
    
    currentVolume = volume
    
    -- Verwende modify() Methode für Volume-Änderung (nur wenn Sound existiert)
    if currentSound and currentSound.modify then
        currentSound.modify("volume", volume)
    end
    
    SendNUIMessage({
        action = 'updateVolume',
        volume = currentVolume
    })
    
    cb('ok')
end)

RegisterNUICallback('stopSound', function(data, cb)
    StopMusicPlayer()
    cb('ok')
end)

RegisterNUICallback('disableMouse', function(data, cb)
    -- Mauszeiger sofort deaktivieren
    isMouseActive = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('closePlayer', function(data, cb)
    StopMusicPlayer()
    cb('ok')
end)

-- F9 Taste zum Togglen des Mauszeigers
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        -- F9 Taste (Key Code 56)
        if IsControlJustReleased(0, 56) then
            ToggleMouseCursor()
        end
    end
end)

-- Cleanup beim Verlassen
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        StopMusicPlayer()
    end
end)

