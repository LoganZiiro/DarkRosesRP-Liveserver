-- Notizen-App (Client) - NUI-Bruecke zu den Server-Events

RegisterNUICallback("getNotes", function(data, cb)
  cb(Phone.API.TriggerServerEvent("notes:get"))
end)

RegisterNUICallback("saveNote", function(data, cb)
  cb(Phone.API.TriggerServerEvent("notes:save", data))
end)

RegisterNUICallback("deleteNote", function(data, cb)
  cb(Phone.API.TriggerServerEvent("notes:delete", data))
end)

RegisterNUICallback("shareNote", function(data, cb)
  cb(Phone.API.TriggerServerEvent("notes:share", data))
end)

RegisterNUICallback("unshareNote", function(data, cb)
  cb(Phone.API.TriggerServerEvent("notes:unshare", data))
end)

RegisterNUICallback("setNotePermission", function(data, cb)
  cb(Phone.API.TriggerServerEvent("notes:setPermission", data))
end)

-- Server-Push: Notizen neu laden (Freigabe/Bearbeitung durch andere)
RegisterNetEvent("notes:refresh", function()
  if Phone.Open then
    SendNUIMessage({ type = "notes:refresh" })
  end
end)
