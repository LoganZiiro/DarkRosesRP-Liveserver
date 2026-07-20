-- Null App - Client (versteckter, anonymer Gruppenchat)

-- Server sagt: Inhalte einer Gruppe haben sich geaendert -> UI laedt still neu
RegisterNetEvent("nullchat:refresh", function(groupId)
  SendNUIMessage({
    type = "nullRefresh",
    groupId = groupId
  })
end)

-- Identitaet & Alias
RegisterNUICallback("nullchat:getIdentity", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:getIdentity"))
end)

RegisterNUICallback("nullchat:setAlias", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:setAlias", data.alias))
end)

-- Gruppen
RegisterNUICallback("nullchat:getGroups", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:getGroups"))
end)

RegisterNUICallback("nullchat:createGroup", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:createGroup", data.name, data.password))
end)

RegisterNUICallback("nullchat:joinGroup", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:joinGroup", data.name, data.password))
end)

RegisterNUICallback("nullchat:leaveGroup", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:leaveGroup", data.groupId))
end)

RegisterNUICallback("nullchat:deleteGroup", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:deleteGroup", data.groupId))
end)

-- Nachrichten
RegisterNUICallback("nullchat:getMessages", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:getMessages", data.groupId))
end)

RegisterNUICallback("nullchat:sendMessage", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:sendMessage", data.groupId, data.content))
end)

RegisterNUICallback("nullchat:markRead", function(data, cb)
  cb(Phone.API.TriggerServerEvent("nullchat:markRead", data.groupId))
end)
