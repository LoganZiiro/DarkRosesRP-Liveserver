RegisterNetEvent('phone:changeNumber')
AddEventHandler('phone:changeNumber', function(src, newNumber)
    if Phones[src] then
        Phones[src].number = newNumber
        print("[^4Phone^0] Updatet Phonenumber to ^3" .. newNumber .. "^0 for ^5" .. GetPlayerName(src) .. "^0")
    end
end)