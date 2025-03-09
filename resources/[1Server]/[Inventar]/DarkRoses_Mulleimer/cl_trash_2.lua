local Debug = false
local props = {
    1614656839, 1437508529, 1329570871, 1143474856, 865150065, 682422711, 2285017066, 234941195, 4164154385, 4250026252, 1792999139, 1951313592, 122303831, 2880576501, 2634705893, 1919238784, 2785812097, 2316817925, 1081399034, 3977789650, 1233216915, 3953524871, 74073934, 274859350, 437765445, 275188277, 16567861, 1291456491, 3145026922, 2822763352, 2464174121, 234941195, 2488130301, 751349707, 4179196157, 2198842852, 3106234174, 3368015847, 3965551402, 1380691550, 3070327566, 4212938575, 673826957, 3106234174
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

                ESX.Game.Utils.DrawText3D(invPos, '[~r~G~w~] Mülleimer', 0.8)

                if IsControlJustReleased(0, 113) then
                    if invID ~= nil then
                        if Debug then
                            print('ID found')
                        end
                        local other = {}
                        other.maxweight = 60000 -- Custom weight statsh
                        other.slots = 20 -- Custom slots spaces
                        TriggerServerEvent("inventory:server:OpenInventory", "stash", "m2_"..invID, other)
                        TriggerEvent("inventory:client:SetCurrentStash", "m2_"..invID)

                        --exports['qs-inventory']:RegisterStash(invID, 20, 60000) 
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
