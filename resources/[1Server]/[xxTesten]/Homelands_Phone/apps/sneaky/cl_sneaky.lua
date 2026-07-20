-- Sneaky (Snake) Game - Client

RegisterNUICallback("sneaky:getData", function(data, cb)
  cb(Phone.API.TriggerServerEvent("sneaky:getData"))
end)

RegisterNUICallback("sneaky:submitScore", function(data, cb)
  cb(Phone.API.TriggerServerEvent("sneaky:submitScore", data.score))
end)
