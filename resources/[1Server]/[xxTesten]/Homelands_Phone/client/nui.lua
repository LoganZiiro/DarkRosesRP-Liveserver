RegisterNUICallback("close", function(data, cb)
  ClosePhone()
  cb("OK")
end)

RegisterNUICallback('setSetting', function(data, cb)
  local key = tostring(data.key)
  local value = data.value

  if type(value) == "table" then
    SetResourceKvp(key, json.encode(value))
  else
    SetResourceKvp(key, tostring(value))
  end
  
  -- If setting uiPosition, also save to database
  if key == "uiPosition" and value then
    -- data.value is already a table for uiPosition, no need to decode
    Phone.API.TriggerServerEvent('phone:updatePosition', value)
  end

  -- If setting uiScale, also save to database (stored in phone_position JSON)
  if key == "uiScale" and value then
    Phone.API.TriggerServerEvent('phone:updateScale', tonumber(value))
  end
  
  Wait(150)
  
  -- Save settings to database for persistence
  local currentSettings = GetSettings()
  Phone.API.TriggerServerEvent('settings:saveSettings', currentSettings)
  
  Phone.API.TriggerServerEvent('phone:syncSettings', currentSettings)

  SendNUIMessage({
    type = 'settingsUpdated',
    settings = currentSettings
  })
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
  if Config.WalkWhenOpen and not PayphoneActive then
    SetNuiFocusKeepInput(false)
  end
  cb('OK')
end)

RegisterNUICallback('unfocus', function(data, cb)
  if Config.WalkWhenOpen and not PayphoneActive then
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