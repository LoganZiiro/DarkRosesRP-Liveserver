-- Prepaid-SIM-System (Client)

-- Aufladekarte benutzt: Handy oeffnen und SIM-Auswahl im UI anzeigen
RegisterNetEvent("phone:openSimTopup", function(data)
  if not Phone.Open then
    OpenPhone()
  end

  -- kurz warten, bis das UI offen ist
  SetTimeout(400, function()
    SendReactMessage("openSimTopup", data)
  end)
end)

-- SIM-Liste hat sich geaendert (neue SIM / SIM gewechselt) -> UI informieren
RegisterNetEvent("phone:simsUpdated", function()
  SendReactMessage("simsUpdated", {})
end)

-- Eigene Nummer client-seitig aktuell halten (fuer Selbstanruf-Check)
RegisterNetEvent("phone:setNumber", function(number)
  if Phone.Data then
    Phone.Data.number = number
  end
end)

RegisterNUICallback("sim:getSims", function(data, cb)
  cb(Phone.API.TriggerServerEvent("sim:getSims"))
end)

RegisterNUICallback("sim:activate", function(data, cb)
  cb(Phone.API.TriggerServerEvent("sim:activate", data.simId))
end)

RegisterNUICallback("sim:topup", function(data, cb)
  cb(Phone.API.TriggerServerEvent("sim:topup", data.simId))
end)

RegisterNUICallback("sim:cancelTopup", function(data, cb)
  Phone.API.TriggerServerEvent("sim:cancelTopup")
  cb("OK")
end)
