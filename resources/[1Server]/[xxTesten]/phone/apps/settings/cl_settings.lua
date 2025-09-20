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

RegisterNUICallback("resetPhone", function(data, cb)
  ClosePhone(true)
  ResetSettings()
  BootPhone()
  Phone.API.TriggerServerEvent('phone:reset')
  Phone.SetupNeeded = true
  cb("OK")
end)

RegisterNUICallback("syncPhone", function(data, cb)
  local done = Phone.API.TriggerServerEvent('phone:sync')
  SendNUIMessage({
    type = 'sync',
    toggle = false
  })
end)

RegisterNUICallback("settings:changePassword", function(data, cb)
  local error = Phone.API.TriggerServerEvent('phone:changePassword', data.oldPass, data.newPass)
  cb(error)
end)

RegisterNUICallback("getPhonePosition", function(data, cb)
  local position = Phone.API.TriggerServerEvent("settings:getPhonePosition")
  cb(position)
end)

RegisterNUICallback("setPhonePosition", function(data, cb)
  Phone.API.TriggerServerEvent("settings:setPhonePosition", data)
  cb("OK")
end)

RegisterNUICallback("savePhonePosition", function(data, cb)
  Phone.API.TriggerServerEvent("settings:savePhonePosition", data)
  cb("OK")
end)

RegisterNUICallback("startPhonePositionAdjustment", function(data, cb)
  Phone.API.TriggerServerEvent("settings:startPhonePositionAdjustment")
  cb("OK")
end)

RegisterNUICallback("stopPhonePositionAdjustment", function(data, cb)
  Phone.API.TriggerServerEvent("settings:stopPhonePositionAdjustment")
  cb("OK")
end)

RegisterNUICallback("previewPhonePosition", function(data, cb)
  Phone.API.TriggerServerEvent("settings:previewPhonePosition", data)
  cb("OK")
end)
