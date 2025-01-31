local Debug = false
local props = {
    3198190107, 354692929, 2012837021, 2051806701, 2868958492, 3826337632, 3640092973, 3107680657, 4201147406, 909943734, 173513051, 3198190107, 4164154385, 474896541, 4066370557, 3881769092, 3881769092
}

ESX = exports.es_extended:getSharedObject()

CreateThread(function()
    while true do
        local sleep = 5000
        local playerPed = PlayerPedId()
        local playerPos = GetEntityCoords(playerPed)

        if Debug then
            print(playerPed)
            print(playerPos)
        end

        for k, prop in pairs (props) do
            local inventory = GetClosestObjectOfType(playerPos.x, playerPos.y, playerPos.z, 25.0, prop, false, false, false)
            local invPos = GetEntityCoords(inventory)
            local dist = GetDistanceBetweenCoords(playerPos.x, playerPos.y, playerPos.z, invPos.x, invPos.y, invPos.z, true)

            if Debug then
                print('inventory = ' .. inventory)
                print('invPos = ' .. invPos)
                print('dist = ' .. dist)
            end
            
            if dist < 2 then
                sleep = 0
                --local invID = invPos .. ' - ' .. prop
                local invID = invPos.x + invPos.y + invPos.z + 10000
                --print(invPos.z)
                --print(invPos.y)
                --print(invPos.x)
                --print(invPos.x + invPos.y + invPos.z + 10000)

                ESX.Game.Utils.DrawText3D(invPos, '[~r~G~w~] Mülltonne', 0.8)

                if IsControlJustReleased(0, 113) then
                    if invID ~= nil then
                        if Debug then
                            print('ID found')
                        end
                        local other = {}
                        other.maxweight = 120000 -- Custom weight statsh
                        other.slots = 30 -- Custom slots spaces
                        TriggerServerEvent("inventory:server:OpenInventory", "stash", "m3_"..invID, other)
                        TriggerEvent("inventory:client:SetCurrentStash", "m3_"..invID)

                        --exports['qs-inventory']:RegisterStash(invID, 30, 120000) 
                    else
                        if Debug then
                            print('ID not found')
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)
