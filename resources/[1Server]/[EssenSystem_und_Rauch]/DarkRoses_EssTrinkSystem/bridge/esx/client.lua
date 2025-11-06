if GetResourceState('es_extended') ~= 'started' then return end
Framework = 'ESX'
ESX = Config.Export()
STATE = {}

Citizen.CreateThread(function()
    if GetResourceState('ox_inventory') == 'started' then
        STATE.INV = 'ox'
        ox_inventory = exports.ox_inventory
    elseif GetResourceState('qs-inventory') == 'started' then
            STATE.INV = 'qs'
    else
        STATE.INV = 'other'
    end
end)


Citizen.CreateThread(function()
    if GetResourceState('devcore_keyinteraction') ~= 'started' then
        Config.Settings.DefaultKeyInteraction = true
    end
end)

function GetPlayerItems()
    return ESX.GetPlayerData().inventory
end


function GetClosePlayer()
    return ESX.Game.GetClosestPlayer()
end 
