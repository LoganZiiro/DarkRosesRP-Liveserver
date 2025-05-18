ESX	= exports[cfg.es_extended]:getSharedObject()
local IsPaused = false
local currentStars = 0

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function()
    ESX.playerLoaded = true
    SendNUIMessage({type = 'open'})
end)

RegisterNetEvent('stars:updateStars', function(count)
    if (count >= cfg.fiveStars) then
        currentStars = 5
        SendNUIMessage({type = 'updateStars', stars = 5})
    elseif (count >= cfg.fourStars) then
        currentStars = 4
        SendNUIMessage({type = 'updateStars', stars = 4})
    elseif (count >= cfg.threeStars) then
        currentStars = 3
        SendNUIMessage({type = 'updateStars', stars = 3})
    elseif (count >= cfg.twoStars) then
        currentStars = 2
        SendNUIMessage({type = 'updateStars', stars = 2})
    elseif (count >= cfg.oneStar) then
        currentStars = 1
        SendNUIMessage({type = 'updateStars', stars = 1})
    else
        currentStars = 0
        SendNUIMessage({type = 'updateStars', stars = 0})
    end
end)

CreateThread(function()
    ::finish::
        if IsPauseMenuActive() and not IsPaused then
            IsPaused = true
            SendNUIMessage({type = 'close'})
        elseif not IsPauseMenuActive() and IsPaused then
            IsPaused = false
            SendNUIMessage({type = 'open'})
        end
        Wait(1000)
    goto finish
end)

for i = 1, #cfg.Commands, 1 do
    RegisterCommand(cfg.Commands[i], function()
        if #cfg.CheckMessages[currentStars] ~= nil and #cfg.CheckMessages[currentStars] > 1 then
            for k, v in pairs(cfg.CheckMessages[currentStars]) do
                ESX.ShowNotification(v)
            end
        else
            ESX.ShowNotification(cfg.CheckMessages[currentStars][1])
        end
    end)
end

exports('currentStars', function()
    return currentStars
end)

-- experimental
AddEventHandler('onClientResourceStart', function(res)
    if GetCurrentResourceName() ~= res then return end
    Wait(5000) -- for low clients

    SendNUIMessage({type = 'open'})
end)