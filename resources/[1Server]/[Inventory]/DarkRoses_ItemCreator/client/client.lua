local isMenuOpen = false

RegisterNetEvent('itemcreator:client:openMenu', function()
    if isMenuOpen then
        return
    end
    
    isMenuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'openMenu'
    })
    
    -- Hole Items vom Server
    TriggerServerEvent('itemcreator:server:getItems')
end)

RegisterNetEvent('itemcreator:client:closeMenu', function()
    isMenuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'closeMenu'
    })
end)

RegisterNetEvent('itemcreator:client:receiveItems', function(items)
    SendNUIMessage({
        action = 'updateItems',
        items = items
    })
end)

RegisterNetEvent('itemcreator:client:saveSuccess', function()
    SendNUIMessage({
        action = 'saveSuccess'
    })
end)

RegisterNetEvent('itemcreator:client:notify', function(message, type)
    SendNUIMessage({
        action = 'notify',
        message = message,
        type = type
    })
end)

-- NUI Callbacks
RegisterNUICallback('close', function(data, cb)
    isMenuOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('saveItems', function(data, cb)
    print("^3[ItemCreator] Client: Save-Event empfangen^0")
    print("^3[ItemCreator] Data vorhanden: " .. tostring(data.items and data.items ~= "" or false) .. "^0")
    
    if data and data.items then
        local contentLength = string.len(data.items)
        print("^3[ItemCreator] Content Länge vom Client: " .. tostring(contentLength) .. "^0")
        print("^3[ItemCreator] Erste 100 Zeichen: " .. string.sub(data.items, 1, 100) .. "^0")
        print("^3[ItemCreator] Letzte 100 Zeichen: " .. string.sub(data.items, contentLength - 100, contentLength) .. "^0")
        
        TriggerServerEvent('itemcreator:server:saveItems', data.items)
    else
        print("^1[ItemCreator] Kein Items-Content in data!^0")
    end
    
    cb('ok')
end)

RegisterNUICallback('getItems', function(data, cb)
    TriggerServerEvent('itemcreator:server:getItems')
    cb('ok')
end)

-- Commands zum Öffnen
for _, cmd in ipairs(Config.Commands) do
    RegisterCommand(cmd, function()
        TriggerEvent('itemcreator:client:openMenu')
    end, false)
end
