RegisterNUICallback("close", function(data, cb)
  ClosePhone()
  cb("OK")
end)

RegisterNUICallback('setSetting', function(data, cb)
  print("Setting", data.key, "to", data.value)
  SetResourceKvp(tostring(data.key), tostring(data.value))
  
  -- If setting uiPosition, also save to database
  if data.key == "uiPosition" and data.value then
    -- data.value is already a table for uiPosition, no need to decode
    Phone.API.TriggerServerEvent('phone:updatePosition', data.value)
  end
  
  Wait(150)
  
  -- Save settings to database for persistence
  local currentSettings = GetSettings()
  print("Saving current settings to database:", json.encode(currentSettings))
  Phone.API.TriggerServerEvent('settings:saveSettings', currentSettings)
  
  Phone.API.TriggerServerEvent('phone:syncSettings', currentSettings)
  cb("OK")
end)

RegisterNUICallback("setupFinished", function(data, cb)
  Phone.Setup = true
  cb("OK")
end)

RegisterNUICallback("setup:getPlayerData", function(data, cb)
  local playerData = Phone.API.TriggerServerEvent("phone:getPlayerData")
  cb(playerData)
end)

RegisterNUICallback("setup:createAccount", function(data, cb)
  local status = Phone.API.TriggerServerEvent("phone:createAccount", data)

  if not status then
    Phone.SetupNeeded = false
  end

  cb({ status = status })
end)

RegisterNUICallback("setup:login", function(data, cb)
  local status = Phone.API.TriggerServerEvent("phone:login", data)

  if status then
    Phone.SetupNeeded = false
  end

  cb({ status = status })
end)

RegisterNUICallback('focus', function(data, cb)
  if Config.WalkWhenOpen then
    SetNuiFocusKeepInput(false)
  end
  cb('OK')
end)

RegisterNUICallback('unfocus', function(data, cb)
  if Config.WalkWhenOpen then
    SetNuiFocusKeepInput(true)
  end
  cb('OK')
end)

RegisterNUICallback('getVoicemailUploadSession', function(data, cb)
  cb({
    serverURL = Config.VoicemailZiplineServerURL,
    apiToken = Config.VoicemailZiplineApiToken,
    folderId = Config.VoicemailZiplineFolderId
  })
end)