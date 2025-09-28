-- Voicemail Upload to Zipline Server
-- This file handles uploading voicemail audio files to Zipline

function UploadVoicemailToZipline(payload)
  if payload and payload.ziplineUrl and payload.ziplineUrl ~= "" then
    return payload.ziplineUrl
  end

  print("[Voicemail] UploadVoicemailToZipline called without pre-uploaded URL")
  return nil
end

-- Function to save voicemail with audio URL
function SaveVoicemailWithAudio(identifier, callerNumber, duration, timestamp, audioUrl)
  local p = promise.new()
  
  print("[Voicemail] Saving voicemail for identifier: " .. identifier)
  print("[Voicemail] Audio URL: " .. tostring(audioUrl))
  
  MySQL.Async.fetchAll("SELECT voicemails FROM homelands_phones WHERE identifier=@identifier", {
    ["@identifier"] = identifier
  }, function(result)
    if #result > 0 then
      local voicemails = json.decode(result[1].voicemails) or {}
      
      -- Check if we're at the maximum limit
      if #voicemails >= Config.MailboxSystem.maxVoicemails then
        -- Remove the oldest voicemail
        table.remove(voicemails, 1)
      end
      
      -- Add new voicemail
      table.insert(voicemails, {
        id = math.random(100000, 999999),
        from = callerNumber,
        duration = duration,
        timestamp = timestamp,
        audioUrl = audioUrl,
        listened = false
      })
      
      print("[Voicemail] Added voicemail to list, total: " .. #voicemails)
      
      -- Update database
      MySQL.Async.execute("UPDATE homelands_phones SET voicemails=@voicemails WHERE identifier=@identifier", {
        ["@voicemails"] = json.encode(voicemails),
        ["@identifier"] = identifier
      }, function()
        print("[Voicemail] Database updated successfully")
        p:resolve(true)
      end)
    else
      print("[Voicemail] Error: No phone record found for identifier: " .. identifier)
      p:resolve(false)
    end
  end)
  
  return Citizen.Await(p)
end
