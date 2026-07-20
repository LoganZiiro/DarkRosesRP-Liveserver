-- Guess it ? - Client

RegisterNUICallback("guessit:getData", function(data, cb)
  cb(Phone.API.TriggerServerEvent("guessit:getData"))
end)

RegisterNUICallback("guessit:start", function(data, cb)
  cb(Phone.API.TriggerServerEvent("guessit:start"))
end)

RegisterNUICallback("guessit:guess", function(data, cb)
  cb(Phone.API.TriggerServerEvent("guessit:guess", data.word))
end)
