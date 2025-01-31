local function Notify(title, text, type, length, icon, sound)
    type = type or 'primary'
    length = length or 5000
    SendNUIMessage({
        title = title,
        text = text,
        type = type,
        length = length,
        icon = icon,
        sound = sound
    })
end

exports('Notify', Notify)

RegisterNetEvent('DarkRoses_Notify:Notify', function(title, text, type, length, icon, sound)
    Notify(title, text, type, length, icon, sound)
end)