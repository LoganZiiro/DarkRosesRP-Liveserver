local Debug = false
local props = {
    684586828, 577432224, 2707782415, 218085040, 666561306, 4236481708, 4088277111, 1511880420, 682791951, 651101403, 3494622444, 2198652888, 4236875256, 122303831, 3792063141, 998415499, 1748268526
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
            

                ESX.Game.Utils.DrawText3D(invPos, '[~r~G~w~] Müllcontainer', 0.8)

                if IsControlJustReleased(0, 113) then
                    if invID ~= nil then
                        if Debug then
                            print('ID found')
                        end
                        local other = {}
                        other.maxweight = 1100000 -- Custom weight statsh
                        other.slots = 100 -- Custom slots spaces
                        TriggerServerEvent("inventory:server:OpenInventory", "stash", "m1_"..invID, other)
                        TriggerEvent("inventory:client:SetCurrentStash", "m1_"..invID)

                        --exports['qs-inventory']:RegisterStash("m"..invID, 100, 1100000) 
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

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerPed = PlayerPedId()
        local playerPos = GetEntityCoords(playerPed)

        local VAnlage = {x = -345.91, y = -1556.38, z = 25.23}
        local VAnlage2 = vector3(-345.91, -1556.38, 25.23)
        local distance = Vdist(playerPos, VAnlage.x, VAnlage.y, VAnlage.z)

        if distance <= 10 then
            ESX.Game.Utils.DrawText3D(VAnlage2, '[~r~G~w~] Müllverbrennung - ~g~Items werden gelöscht!', 0.8)
            DrawMarker(27, VAnlage.x, VAnlage.y, VAnlage.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 255, 100, false, true, 0, false)
        end

        if distance <= 2.0 then
            if IsControlJustReleased(0, 113) then
                local other = {}
                    other.maxweight = 9990000 -- Custom weight statsh
                    other.slots = 100 -- Custom slots spaces
                    TriggerServerEvent("inventory:server:OpenInventory", "stash", "muellverbrennungsanlage", other)
                    TriggerEvent("inventory:client:SetCurrentStash", "muellverbrennungsanlage")

                --exports['qs-inventory']:RegisterStash("muellverbrennung_1", 50, 10000)  
                Wait(2000)
                exports['DarkRoses_Notify']:Notify("Müllverbrennungsanlage", "Die Verbrennung dauert bis zu 24 Stunden. Also kommt später wieder und überprüfe ob der Müll komplett verbrannt ist", "primary", 8000, "fa-solid fa-trash")
                --ESX.ShowNotification('~r~Komm nach Server Neustart wieder!\n~g~Erst dann ist der Müll vollständig verbrannt!!')
            end
        end
    end
end)
