RegisterNUICallback('getHomeLayout', function(data, cb)
  local layout = Phone.API.TriggerServerEvent('homelayout:get')
  cb(layout or {})
end)

RegisterNUICallback('saveHomeLayout', function(data, cb)
  Phone.API.TriggerServerEvent('homelayout:save', data)
  cb('ok')
end)
