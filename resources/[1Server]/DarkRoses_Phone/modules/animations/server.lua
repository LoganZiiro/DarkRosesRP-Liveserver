-- modules/animation/server.lua - KORRIGIERTE VERSION OHNE NUI CALLBACKS

local ESX = nil
local playerAnimationStates = {}

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Spieler-Animation-Status verwalten
function SetPlayerAnimationState(source, state)
    playerAnimationStates[source] = {
        state = state,
        timestamp = os.time()
    }
    
    if Config.Debug then
        print("^3[DEBUG][Animation] ^7Spieler " .. source .. " Animation-Status: " .. state)
    end
end

-- Animation-Status abrufen
function GetPlayerAnimationState(source)
    return playerAnimationStates[source] and playerAnimationStates[source].state or "none"
end

-- Server-Events für Animation-Synchronisation
RegisterServerEvent('phone:setAnimationState')
AddEventHandler('phone:setAnimationState', function(state)
    local src = source
    SetPlayerAnimationState(src, state)
    
    -- Optional: Andere Spieler über Animation-Änderung informieren
    -- Dies könnte für Multiplayer-Synchronisation nützlich sein
    if Config.Debug then
        print("^2[DEBUG][Animation] ^7Animation-Status für Spieler " .. src .. " gesetzt: " .. state)
    end
end)

-- Event für Telefon öffnen
RegisterServerEvent('phone:startPhoneAnimation')
AddEventHandler('phone:startPhoneAnimation', function()
    local src = source
    SetPlayerAnimationState(src, "holding")
    TriggerClientEvent('phone:startHoldingAnimation', src)
end)

-- Event für Telefon schließen
RegisterServerEvent('phone:stopPhoneAnimation')
AddEventHandler('phone:stopPhoneAnimation', function()
    local src = source
    SetPlayerAnimationState(src, "none")
    TriggerClientEvent('phone:stopHoldingAnimation', src)
end)

-- Event für Anruf starten
RegisterServerEvent('phone:startCallAnimation')
AddEventHandler('phone:startCallAnimation', function()
    local src = source
    SetPlayerAnimationState(src, "calling")
    TriggerClientEvent('phone:startCallAnimation', src)
end)

-- Event für Anruf beenden
RegisterServerEvent('phone:stopCallAnimation')
AddEventHandler('phone:stopCallAnimation', function()
    local src = source
    local currentState = GetPlayerAnimationState(src)
    
    -- Zurück zur Halte-Animation, falls Telefon noch offen
    if currentState == "calling" then
        SetPlayerAnimationState(src, "holding")
        TriggerClientEvent('phone:stopCallAnimation', src)
    end
end)

-- Callback für Animation-Status
ESX.RegisterServerCallback('phone:getAnimationState', function(source, cb)
    local state = GetPlayerAnimationState(source)
    cb({state = state})
end)

-- Spieler-Disconnect handhaben
AddEventHandler('playerDropped', function()
    local src = source
    playerAnimationStates[src] = nil
    
    if Config.Debug then
        print("^3[DEBUG][Animation] ^7Animation-Status für Spieler " .. src .. " entfernt (Disconnect)")
    end
end)

-- Export-Funktionen für andere Ressourcen
exports('SetPlayerAnimationState', SetPlayerAnimationState)
exports('GetPlayerAnimationState', GetPlayerAnimationState)

-- Admin-Command zum Prüfen der Animation-Status (Debug)
RegisterCommand('checkphoneanimations', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    -- Alle aktiven Animationen auflisten
    local activeAnimations = {}
    
    for playerId, animState in pairs(playerAnimationStates) do
        local targetPlayer = ESX.GetPlayerFromId(playerId)
        if targetPlayer then
            table.insert(activeAnimations, {
                id = playerId,
                name = targetPlayer.getName(),
                state = animState.state,
                timestamp = animState.timestamp
            })
        end
    end
    
    if #activeAnimations == 0 then
        TriggerClientEvent('esx:showNotification', source, '~y~Keine aktiven Telefon-Animationen')
    else
        TriggerClientEvent('esx:showNotification', source, 
            '~b~' .. #activeAnimations .. ' aktive Telefon-Animationen gefunden')
        
        print("^3[ADMIN] ^7Aktive Telefon-Animationen:")
        for _, anim in ipairs(activeAnimations) do
            local timeAgo = os.time() - anim.timestamp
            print("^7ID: " .. anim.id .. " | Name: " .. anim.name .. 
                  " | Status: " .. anim.state .. " | Seit: " .. timeAgo .. "s")
        end
    end
end, false)

-- Admin-Command zum Stoppen aller Animationen
RegisterCommand('stopallphoneanimations', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    local stoppedCount = 0
    
    -- Alle aktiven Animationen stoppen
    for playerId, _ in pairs(playerAnimationStates) do
        local targetPlayer = ESX.GetPlayerFromId(playerId)
        if targetPlayer then
            SetPlayerAnimationState(playerId, "none")
            TriggerClientEvent('phone:stopHoldingAnimation', playerId)
            stoppedCount = stoppedCount + 1
        end
    end
    
    playerAnimationStates = {} -- Alle States zurücksetzen
    
    TriggerClientEvent('esx:showNotification', source, 
        '~g~' .. stoppedCount .. ' Telefon-Animationen gestoppt')
    
    if Config.Debug then
        print("^2[ADMIN] ^7" .. xPlayer.getName() .. " hat alle Telefon-Animationen gestoppt (" .. stoppedCount .. ")")
    end
end, false)

-- Cleanup-Thread für alte Animation-States
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(300000) -- Alle 5 Minuten
        
        local currentTime = os.time()
        local cleanedCount = 0
        
        for playerId, animState in pairs(playerAnimationStates) do
            -- States, die älter als 30 Minuten sind, entfernen
            if currentTime - animState.timestamp > 1800 then
                local targetPlayer = ESX.GetPlayerFromId(playerId)
                
                -- Nur entfernen, wenn der Spieler nicht mehr online ist
                if not targetPlayer then
                    playerAnimationStates[playerId] = nil
                    cleanedCount = cleanedCount + 1
                end
            end
        end
        
        if Config.Debug and cleanedCount > 0 then
            print("^3[DEBUG][Animation] ^7" .. cleanedCount .. " alte Animation-States bereinigt")
        end
    end
end)