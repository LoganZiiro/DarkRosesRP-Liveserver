RegisterNUICallback("getContacts", function (data, cb)
  local contacts = Phone.API.TriggerServerEvent("getContacts")
  cb(contacts)
end)

RegisterNUICallback("addContact", function (data, cb)
  Phone.API.TriggerServerEvent("addContact", data)
  cb("OK")
end)

RegisterNUICallback("removeContact", function (data, cb)
  Phone.API.TriggerServerEvent("removeContact", data.id)
  cb("OK")
end)

RegisterNUICallback("editContact", function (data, cb)
  Phone.API.TriggerServerEvent("editContact", data)
  cb("OK")
end)

RegisterNUICallback("toggleFavorite", function (data, cb)
  local result = Phone.API.TriggerServerEvent("toggleFavorite", data.id)
  cb(result)
end)

RegisterNUICallback("contacts:getSimStatus", function (data, cb)
  cb(Phone.API.TriggerServerEvent("contacts:getSimStatus"))
end)

-- Kontakt-Freigabe (AirDrop-Stil) --------------------------------------------

RegisterNUICallback("contactshare:getDeviceName", function (data, cb)
  cb(Phone.API.TriggerServerEvent("contactshare:getDeviceName"))
end)

RegisterNUICallback("contactshare:setDeviceName", function (data, cb)
  cb(Phone.API.TriggerServerEvent("contactshare:setDeviceName", data.name))
end)

RegisterNUICallback("contactshare:getNearby", function (data, cb)
  cb(Phone.API.TriggerServerEvent("contactshare:getNearby"))
end)

RegisterNUICallback("contactshare:send", function (data, cb)
  cb(Phone.API.TriggerServerEvent("contactshare:send", data.target))
end)

RegisterNUICallback("contactshare:respond", function (data, cb)
  cb(Phone.API.TriggerServerEvent("contactshare:respond", data.accepted))
end)

-- Eingehende Freigabe: Overlay im NUI anzeigen; bei geschlossenem Handy
-- zusaetzlich eine Benachrichtigung (klappt das Handy halb auf)
RegisterNetEvent("contactshare:receive", function(payload)
  if IsBatteryEmpty and IsBatteryEmpty() then return end
  if IsPhonePoweredOn and not IsPhonePoweredOn() then return end -- Handy ausgeschaltet

  SendNUIMessage({
    type = "contactshare:incoming",
    data = payload
  })

  if not Phone.Open then
    Notify({
      app = "contacts",
      title = Locales.shareIncomingTitle or "Kontakt-Freigabe",
      content = (Locales.shareIncomingNotify or "%s möchte dir einen Kontakt senden"):format(payload.name),
      sound = "notify.mp3"
    })
  end
end)