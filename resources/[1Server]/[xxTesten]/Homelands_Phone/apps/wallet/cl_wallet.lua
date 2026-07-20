-- Krypto-Wallet - Client (geheime App, erreichbar ueber #06#)

-- Server sagt: Wallet hat sich geaendert (z.B. Coins erhalten) -> UI neu laden
RegisterNetEvent("wallet:refresh", function()
  if Phone.Open then
    SendNUIMessage({ type = "wallet:refresh" })
  end
end)

RegisterNUICallback("wallet:get", function(data, cb)
  cb(Phone.API.TriggerServerEvent("wallet:get"))
end)

RegisterNUICallback("wallet:buy", function(data, cb)
  cb(Phone.API.TriggerServerEvent("wallet:buy", data.amount))
end)

RegisterNUICallback("wallet:sell", function(data, cb)
  cb(Phone.API.TriggerServerEvent("wallet:sell", data.amount))
end)

RegisterNUICallback("wallet:send", function(data, cb)
  cb(Phone.API.TriggerServerEvent("wallet:send", data.address, data.amount))
end)
