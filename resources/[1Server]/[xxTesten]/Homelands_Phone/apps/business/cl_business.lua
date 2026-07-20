-- Business App (Client) - NUI-Bruecke zu den Server-Events

RegisterNUICallback("business:getOverview", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:getOverview"))
end)

RegisterNUICallback("business:getBusiness", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:getBusiness", data))
end)

RegisterNUICallback("business:toggleDuty", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:toggleDuty", data))
end)

RegisterNUICallback("business:savePost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:savePost", data))
end)

RegisterNUICallback("business:deletePost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:deletePost", data))
end)

RegisterNUICallback("business:saveHours", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:saveHours", data))
end)

RegisterNUICallback("business:getReviews", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:getReviews", data))
end)

RegisterNUICallback("business:saveReview", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:saveReview", data))
end)

RegisterNUICallback("business:deleteReview", function(data, cb)
  cb(Phone.API.TriggerServerEvent("business:deleteReview", data))
end)

-- Server-Push: Leitstelle/News/Bewertungen haben sich geaendert -> UI neu laden
RegisterNetEvent("business:refresh", function(payload)
  if Phone.Open then
    payload = payload or {}
    SendNUIMessage({ type = "businessRefresh", what = payload.what, business = payload.business })
  end
end)

-- EmergencyDispatch: Anruf auf einen Notruf-Kontakt -> Handy zu, Notruf-Tablet auf
-- (https://docs.loverp-scripts.de/love-rp-de/emergencydispatch/home)
RegisterNetEvent("business:openDispatchTablet", function()
  if Phone.Open then
    ClosePhone(true)
    Wait(300)
  end
  TriggerEvent("emergencydispatch:tablet:open")
end)
