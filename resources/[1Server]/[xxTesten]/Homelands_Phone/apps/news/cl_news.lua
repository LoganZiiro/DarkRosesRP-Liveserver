-- News-App (Client) - NUI-Bruecke zu den Server-Events

RegisterNUICallback("getNews", function(data, cb)
  cb(Phone.API.TriggerServerEvent("news:get"))
end)

RegisterNUICallback("saveNews", function(data, cb)
  cb(Phone.API.TriggerServerEvent("news:save", data))
end)

RegisterNUICallback("deleteNews", function(data, cb)
  cb(Phone.API.TriggerServerEvent("news:delete", data))
end)

-- Server-Push: Beitraege haben sich geaendert -> UI neu laden
RegisterNetEvent("news:refresh", function()
  if Phone.Open then
    SendNUIMessage({ type = "news:refresh" })
  end
end)
