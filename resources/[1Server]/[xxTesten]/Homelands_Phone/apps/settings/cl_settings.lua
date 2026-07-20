RegisterNUICallback("getProfile", function(data, cb)
  local profile = Phone.API.TriggerServerEvent("settings:getProfile")
  cb(profile)
end)

RegisterNUICallback("setAvatar", function(data, cb)
  Phone.API.TriggerServerEvent("settings:setAvatar", data.avatar)
  Wait(100)
  local profile = Phone.API.TriggerServerEvent("settings:getProfile")
  cb(profile)
end)

RegisterNUICallback("settings:changePassword", function(data, cb)
  local error = Phone.API.TriggerServerEvent('phone:changePassword', data.oldPass, data.newPass)
  cb(error)
end)

RegisterNUICallback("settings:getSettings", function(data, cb)
  local settings = Phone.API.TriggerServerEvent("settings:getSettings")
  cb(settings)
end)

RegisterNUICallback("settings:saveSettings", function(data, cb)
  local result = Phone.API.TriggerServerEvent("settings:saveSettings", data.settings)
  cb(result)
end)

