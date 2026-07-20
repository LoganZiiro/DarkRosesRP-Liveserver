-- Voicemail Client-side functionality

local function RefreshNotifications()
  local notifications = Phone.API.TriggerServerEvent("voicemail:getNotifications")
  SetNotifications("voicemail", notifications)
end

AddEventHandler("phone:open", function()
  RefreshNotifications()
end)

AddEventHandler("phone:onNotify", function(notification)
  if notification.app == "voicemail" then
    RefreshNotifications()
  end
end)

RegisterNUICallback("getVoicemails", function(data, cb)
  local voicemails = Phone.API.TriggerServerEvent("voicemail:getVoicemails")
  RefreshNotifications()
  cb(voicemails)
end)

RegisterNUICallback("deleteVoicemail", function(data, cb)
  Phone.API.TriggerServerEvent("voicemail:deleteVoicemail", data.voicemailId)
  cb("OK")
end)

RegisterNUICallback("markVoicemailListened", function(data, cb)
  Phone.API.TriggerServerEvent("voicemail:markListened", data.voicemailId)
  cb("OK")
end)
