-- apps/settings/client.lua

-- Sicherstellen, dass ESX geladen ist
local ESX = nil
local currentWallpaper = nil
local currentThemeMode = 'dark'

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

-- Spielerdaten abrufen
RegisterNUICallback('getPlayerInfo', function(data, cb)
    ESX.TriggerServerCallback('phone:getPlayerInfo', function(playerInfo)
        if playerInfo and playerInfo.wallpaper then
            currentWallpaper = playerInfo.wallpaper
        end
        if playerInfo and playerInfo.themeMode then
            currentThemeMode = playerInfo.themeMode
        end
        cb(playerInfo)
    end)
end)

-- Hintergrundbild ändern
RegisterNUICallback('setWallpaper', function(data)
    local wallpaperUrl = data.wallpaperUrl
    
    TriggerServerEvent('phone:setWallpaper', wallpaperUrl)
end)

-- Hintergrundbild auf Standard zurücksetzen
RegisterNUICallback('resetWallpaper', function()
    TriggerServerEvent('phone:resetWallpaper')
end)

-- Theme-Modus ändern
RegisterNUICallback('setThemeMode', function(data)
    local themeMode = data.themeMode
    
    TriggerServerEvent('phone:setThemeMode', themeMode)
end)

-- Theme-Modus abrufen
RegisterNUICallback('getThemeMode', function(data, cb)
    ESX.TriggerServerCallback('phone:getThemeMode', function(result)
        cb(result)
    end)
end)

-- Hintergrundbild aktualisieren (vom Server)
RegisterNetEvent('phone:updateWallpaper')
AddEventHandler('phone:updateWallpaper', function(wallpaperUrl)
    currentWallpaper = wallpaperUrl
    -- UI über das neue Hintergrundbild informieren
    SendNUIMessage({
        action = "updateWallpaper",
        wallpaper = wallpaperUrl
    })
end)

-- Theme-Modus aktualisieren (vom Server)
RegisterNetEvent('phone:updateThemeMode')
AddEventHandler('phone:updateThemeMode', function(themeMode)
    currentThemeMode = themeMode
    -- UI über den neuen Theme-Modus informieren
    SendNUIMessage({
        action = "updateThemeMode",
        themeMode = themeMode
    })
end)

-- Verfügbare Hintergrundbilder abrufen
RegisterNUICallback('getAvailableWallpapers', function(data, cb)
    ESX.TriggerServerCallback('phone:getAvailableWallpapers', function(wallpapers)
        -- Debug-Ausgabe
        if Config.Debug then
            print("Received wallpapers from server: " .. json.encode(wallpapers))
        end
        
        -- Wallpapers direkt an das UI senden
        SendNUIMessage({
            action = "setAvailableWallpapers",
            wallpapers = wallpapers
        })
        
        -- Auch direkt als Antwort auf die Callback zurückgeben
        cb(wallpapers)
    end)
end)