-- Voicemail Server-side functionality
-- This file handles voicemail notifications and management

Phone.API.RegisterServerEvent("voicemail:getNotifications", function(source)
  local phone = GetPlayerPhone(source)
  local voicemails = phone.getVoicemails()
  
  local notifications = 0
  for k, v in pairs(voicemails) do
    if not v.listened then
      notifications = notifications + 1
    end
  end
  
  return notifications
end)

Phone.API.RegisterServerEvent("voicemail:getVoicemails", function(source)
  local phone = GetPlayerPhone(source)
  return phone.getVoicemails()
end)

Phone.API.RegisterServerEvent("voicemail:deleteVoicemail", function(source, voicemailId)
  local phone = GetPlayerPhone(source)
  phone.deleteVoicemail(voicemailId)
end)

Phone.API.RegisterServerEvent("voicemail:markListened", function(source, voicemailId)
  local phone = GetPlayerPhone(source)
  phone.markVoicemailListened(voicemailId)
end)
