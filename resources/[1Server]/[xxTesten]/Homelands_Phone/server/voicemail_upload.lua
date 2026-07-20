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
-- Voicemails werden auf der SIM mit dieser Nummer gespeichert
-- (Besitzer offline oder SIM gerade nicht aktiv)
function SaveVoicemailWithAudio(number, callerNumber, duration, timestamp, audioUrl)
  local p = promise.new()

  print("[Voicemail] Saving voicemail for number: " .. tostring(number))
  print("[Voicemail] Audio URL: " .. tostring(audioUrl))

  MySQL.Async.fetchAll("SELECT id, voicemails FROM homelands_phone_sims WHERE phone_number=@number", {
    ["@number"] = number
  }, function(result)
    if #result > 0 then
      local voicemails = result[1].voicemails and json.decode(result[1].voicemails) or {}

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
      MySQL.Async.execute("UPDATE homelands_phone_sims SET voicemails=@voicemails WHERE id=@id", {
        ["@voicemails"] = json.encode(voicemails),
        ["@id"] = result[1].id
      }, function()
        print("[Voicemail] Database updated successfully")
        p:resolve(true)
      end)
    else
      print("[Voicemail] Error: No SIM found for number: " .. tostring(number))
      p:resolve(false)
    end
  end)

  return Citizen.Await(p)
end
