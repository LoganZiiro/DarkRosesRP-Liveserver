-- NUI-Callbacks für Gruppenchats (Nachrichten-App)

RegisterNUICallback("createGroup", function(data, cb)
  cb(Phone.API.TriggerServerEvent("groups:create", data))
end)

RegisterNUICallback("getGroup", function(data, cb)
  cb(Phone.API.TriggerServerEvent("groups:get", data.group))
end)

RegisterNUICallback("sendGroupMessage", function(data, cb)
  if Phone.SpamLock then
    cb("OK")
    return
  end

  Phone.SpamLock = true
  SpamLock()

  if data.gps then
    local coords = GetEntityCoords(PlayerPedId())
    data.gps = { x = coords.x, y = coords.y, z = coords.z }
  end

  Phone.API.TriggerServerEvent("groups:sendMessage", data)
  cb("OK")
end)

RegisterNUICallback("delGroupMessage", function(data, cb)
  Phone.API.TriggerServerEvent("groups:deleteMessage", data)
  cb("OK")
end)

RegisterNUICallback("addGroupMember", function(data, cb)
  cb(Phone.API.TriggerServerEvent("groups:addMember", data))
end)

RegisterNUICallback("kickGroupMember", function(data, cb)
  cb(Phone.API.TriggerServerEvent("groups:kickMember", data))
end)

RegisterNUICallback("setGroupRole", function(data, cb)
  cb(Phone.API.TriggerServerEvent("groups:setRole", data))
end)

RegisterNUICallback("leaveGroup", function(data, cb)
  Phone.API.TriggerServerEvent("groups:leave", data)
  cb("OK")
end)

RegisterNUICallback("setGroupSettings", function(data, cb)
  cb(Phone.API.TriggerServerEvent("groups:setSettings", data))
end)

RegisterNUICallback("updateGroupInfo", function(data, cb)
  cb(Phone.API.TriggerServerEvent("groups:updateInfo", data))
end)

RegisterNUICallback("setGroupWallpaper", function(data, cb)
  Phone.API.TriggerServerEvent("groups:setWallpaper", data)
  cb("OK")
end)
