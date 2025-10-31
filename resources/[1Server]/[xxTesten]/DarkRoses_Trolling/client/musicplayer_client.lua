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
    print('[DarkRoses Music] Item verwendet, Track: ' .. tostring(track.name))
    
    if currentSound then
        -- Stoppe vorherigen Sound wenn vorhanden
        StopCurrentSound()
    end
    
    currentTrack = track
    
    -- UI sofort anzeigen, bevor Sound gestartet wird
    ShowPlayerUI(track)
    
    -- Dann Sound starten
    PlaySound(track)
end)

-- UI anzeigen
function ShowPlayerUI(track)
    print('[DarkRoses Music] Zeige UI für Track: ' .. tostring(track.name))
    
    SendNUIMessage({
        action = 'showPlayer',
        track = track,
        volume = currentVolume,
        isPlaying = isPlaying
    })
    
    print('[DarkRoses Music] SendNUIMessage aufgerufen für UI')
end

-- Sound abspielen
function PlaySound(track)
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
    
    print('[DarkRoses Music] Versuche Sound abzuspielen: ' .. track.url)
    print('[DarkRoses Music] PlayerNetId: ' .. tostring(playerNetId))
    print('[DarkRoses Music] Volume: ' .. tostring(currentVolume))
    
    -- Sound mit Play3DEntity abspielen
    -- Play3DEntity bindet Sound direkt an das Player-Entity, bewegt sich automatisch mit
    -- Gibt eine Sound-Referenz zurück, die eine destroy() Methode hat
    local sound = exports['high_3dsounds']:Play3DEntity(
        playerNetId,                   -- Network ID des Player-Peds (Sound folgt dem Entity)
        Config.SoundRange,              -- Hörweite
        track.url,                      -- URL zum Sound-File
        currentVolume,                 -- Lautstärke (0.0-1.0)
        Config.LoopSound               -- Loop (true/false)
    )
    
    print('[DarkRoses Music] Sound-Objekt zurückgegeben: ' .. tostring(sound))
    print('[DarkRoses Music] sound ~= false: ' .. tostring(sound ~= false))
    
    if sound and sound ~= false then
        currentSound = sound
        isPlaying = true
        
        print('[DarkRoses Music] Sound erfolgreich gestartet')
        
        -- UI-Status aktualisieren (isPlaying)
        SendNUIMessage({
            action = 'updatePlayState',
            isPlaying = isPlaying
        })
        
        -- Starte Thread zum Prüfen ob Sound fertig ist
        StartSoundUpdateThread()
    else
        currentSound = nil
        print('[DarkRoses Music] FEHLER: Sound konnte nicht abgespielt werden!')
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
        
        soundUpdateThread = nil
    end)
end

-- Mauszeiger aktivieren/deaktivieren
function ToggleMouseCursor()
    -- Prüfe ob UI überhaupt angezeigt wird (track muss existieren)
    if not currentTrack then
        print('[DarkRoses Music] Kein Track aktiv, Mauszeiger kann nicht aktiviert werden')
        return
    end
    
    print('[DarkRoses Music] ToggleMouseCursor aufgerufen, aktueller Status: ' .. tostring(isMouseActive))
    
    isMouseActive = not isMouseActive
    
    if isMouseActive then
        -- Mauszeiger aktivieren
        print('[DarkRoses Music] Aktiviere Mauszeiger')
        SetNuiFocus(true, true)
    else
        -- Mauszeiger deaktivieren
        print('[DarkRoses Music] Deaktiviere Mauszeiger')
        SetNuiFocus(false, false)
    end
end

-- Aktuellen Sound stoppen und UI verstecken
function StopCurrentSound()
    print('[DarkRoses Music] StopCurrentSound aufgerufen')
    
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
    
    print('[DarkRoses Music] Sound gestoppt und UI versteckt')
    
    -- Thread wird automatisch beendet wenn currentSound nil ist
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
    print('[DarkRoses Music] changeVolume aufgerufen mit: ' .. tostring(data.volume))
    
    if not data.volume then
        print('[DarkRoses Music] FEHLER: Kein Volume-Parameter')
        cb('error')
        return
    end
    
    local volume = tonumber(data.volume)
    if volume < 0.0 then volume = 0.0 end
    if volume > 1.0 then volume = 1.0 end
    
    currentVolume = volume
    print('[DarkRoses Music] Volume auf ' .. tostring(currentVolume) .. ' gesetzt')
    
    -- Verwende modify() Methode für Volume-Änderung (nur wenn Sound existiert)
    if currentSound and currentSound.modify then
        currentSound.modify("volume", volume)
        print('[DarkRoses Music] Sound-Volume geändert')
    else
        print('[DarkRoses Music] Kein aktueller Sound vorhanden für Volume-Änderung')
    end
    
    SendNUIMessage({
        action = 'updateVolume',
        volume = currentVolume
    })
    
    cb('ok')
end)

RegisterNUICallback('stopSound', function(data, cb)
    print('[DarkRoses Music] NUI Callback: stopSound')
    StopCurrentSound()
    cb('ok')
end)

RegisterNUICallback('disableMouse', function(data, cb)
    print('[DarkRoses Music] NUI Callback: disableMouse')
    
    -- Mauszeiger sofort deaktivieren
    isMouseActive = false
    SetNuiFocus(false, false)
    
    print('[DarkRoses Music] Mauszeiger deaktiviert')
    cb('ok')
end)

RegisterNUICallback('closePlayer', function(data, cb)
    print('[DarkRoses Music] NUI Callback: closePlayer')
    
    local success, err = pcall(function()
        StopCurrentSound()
    end)
    
    if not success then
        print('[DarkRoses Music] FEHLER in closePlayer: ' .. tostring(err))
    end
    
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
        StopCurrentSound()
    end
end)

