-- apps/contacts/client.lua

-- ESX initialisieren
local ESX = nil
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

-- Eigene Telefonnummer abrufen
RegisterNUICallback('getOwnPhoneNumber', function(data, cb)
    ESX.TriggerServerCallback('phone:getPlayerPhoneNumber', function(phoneNumber)
        cb({
            number = phoneNumber or "Unbekannt"
        })
    end)
end)

-- Kontakte abrufen
RegisterNUICallback('getContacts', function(data, cb)
    ESX.TriggerServerCallback('phone:getContacts', function(contacts)
        cb({
            contacts = contacts
        })
    end)
end)

-- Kontakt hinzufügen
RegisterNUICallback('addContact', function(data, cb)
    if not data.name or not data.number then
        cb({ success = false })
        return
    end
    
    ESX.TriggerServerCallback('phone:addContact', function(success)
        cb({ success = success })
        
        -- UI über die Aktualisierung informieren
        if success then
            SendNUIMessage({
                action = "updateContacts"
            })
        end
    end, data.name, data.number, data.favorite, data.avatar)
end)

-- Kontakt aktualisieren
RegisterNUICallback('updateContact', function(data, cb)
    if not data.id or not data.name or not data.number then
        cb({ success = false })
        return
    end
    
    ESX.TriggerServerCallback('phone:updateContact', function(success)
        cb({ success = success })
        
        -- UI über die Aktualisierung informieren
        if success then
            SendNUIMessage({
                action = "updateContacts"
            })
        end
    end, data.id, data.name, data.number, data.favorite, data.avatar)
end)

-- Kontakt löschen
RegisterNUICallback('deleteContact', function(data, cb)
    if not data.id then
        cb({ success = false })
        return
    end
    
    ESX.TriggerServerCallback('phone:deleteContact', function(success)
        cb({ success = success })
        
        -- UI über die Aktualisierung informieren
        if success then
            SendNUIMessage({
                action = "updateContacts"
            })
        end
    end, data.id)
end)

-- Kontakt als Favorit markieren/entmarkieren
RegisterNUICallback('toggleFavoriteContact', function(data, cb)
    if not data.id then
        cb({ success = false })
        return
    end
    
    ESX.TriggerServerCallback('phone:toggleFavoriteContact', function(success)
        cb({ success = success })
        
        -- UI über die Aktualisierung informieren
        if success then
            SendNUIMessage({
                action = "updateContacts"
            })
        end
    end, data.id, data.favorite)
end)

-- Nummer anrufen
RegisterNUICallback('callNumber', function(data, cb)
    if not data.number then
        return
    end
    
    TriggerEvent('phone:callNumber', data.number)
    cb({})
end)

-- Bild-URL validieren
RegisterNUICallback('validateImageUrl', function(data, cb)
    if not data.url or data.url == "" then
        cb({ valid = false })
        return
    end
    
    -- Einfache Überprüfung, ob die URL eine Bilddatei sein könnte
    local imageExtensions = {".jpg", ".jpeg", ".png", ".gif", ".webp", ".svg"}
    local isImageUrl = false
    
    for _, ext in ipairs(imageExtensions) do
        if string.match(string.lower(data.url), ext .. "$") then
            isImageUrl = true
            break
        end
    end
    
    -- Eine einfachere Prüfung: überprüfen, ob die URL mit http beginnt
    local startsWithHttp = string.match(string.lower(data.url), "^https?://")
    
    cb({ 
        valid = startsWithHttp and (isImageUrl or string.match(data.url, "i%.pravatar%.cc") or string.match(data.url, "imgur%.com")), 
        url = data.url 
    })
end)