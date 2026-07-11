-- Stack Game - Client

RegisterNUICallback("stack:getData", function(data, cb)
  cb(Phone.API.TriggerServerEvent("stack:getData"))
end)

RegisterNUICallback("stack:submitScore", function(data, cb)
  cb(Phone.API.TriggerServerEvent("stack:submitScore", data.score))
end)
