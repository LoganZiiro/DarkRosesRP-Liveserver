if GetResourceState('qb-core') ~= 'started'  then return end
if GetResourceState('qbx_core') ~= 'started' and GetResourceState('qb-core') ~= 'started' then return end

Framework = 'QB'
QBCore = Config.Export()
STATE = {}


Citizen.CreateThread(function()
    if GetResourceState('ox_inventory') == 'started' then
        STATE.INV = 'ox'
        ox_inventory = exports.ox_inventory
    elseif GetResourceState('qs-inventory') == 'started' then
            STATE.INV = 'qs'
    
        elseif GetResourceState('qb-inventory') == 'started' then
            STATE.INV = 'qb'
    else
        STATE.INV = 'qb'
    end

end)

Citizen.CreateThread(function()
    if GetResourceState('devcore_keyinteraction') ~= 'started' then
        Config.Settings.DefaultKeyInteraction = true
    end
end)

function GetPlayerItems()
    return QBCore.Functions.GetPlayerData().inventory
end


function GetClosePlayer()
    return QBCore.Functions.GetClosestPlayer()
end 
