RegisterNetEvent('phone:addContact')
AddEventHandler('phone:addContact', function(number, name)
    local src = source
    local phone = GetPlayerPhone(source)
    phone.addContact(name, number, name)
    Phones[src] = phone
end)