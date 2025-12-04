RegisterCommand("setupproperty", function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    local group = xPlayer.getGroup()
    if group == "superadmin" or "admin" then
        TriggerClientEvent("OpenSetupMenu", source)
    end
end)



ESX.RegisterServerCallback('Test',
    function(source, ic, ec, pname, roommenucoords, IPLS, typee, buyablee, price, uniquee, garage, garageSlots,
             GarageCoords)
        print(ic, ec, pname, roommenucoords, IPLS, typee, buyablee, price, uniquee, garage, garageSlots, GarageCoords)
    end)

RegisterNetEvent('test',
    function(ic, ec, pname, roommenucoords, IPLS, typee, buyablee, price, uniquee, garage, garageSlots,
             GarageCoords, depdends, is_single)
        MySQL.insert('INSERT INTO prop (name, label, entering, inside, room_menu, ipls, type, is_buyable, price, is_unique, hasGarage, garageSlots, garageLocation, depends, is_single) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
            ,
            { pname, pname, ec, ic, roommenucoords, IPLS, typee, buyablee, price, uniquee, garage, garageSlots,
                GarageCoords, depends, is_single }
            , function(prop)
            print(prop)
        end)

    end)
