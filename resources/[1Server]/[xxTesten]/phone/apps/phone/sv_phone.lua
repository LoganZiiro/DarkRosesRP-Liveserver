Calls = {}
CallID = 0
CallTimers = {} -- Track call durations and costs
GroupCalls = {} -- Track group call participants
VoicemailTimers = {} -- Track voicemail recording timers

Phone.API.RegisterServerEvent("phone:getNotifications", function(source)
  local phone = GetPlayerPhone(source)
  local callHistory = phone.getCallHistory()

  local notifications = 0
  for k, v in pairs(callHistory) do
    if not v.read then
      notifications = notifications + 1
    end
  end

  return notifications
end)

Phone.API.RegisterServerEvent("phone:getCallHistory", function(source)
  local phone = GetPlayerPhone(source)
  local callHistory = GetCallHistory(phone)
  phone.markCallsRead()
  return callHistory
end)

Phone.API.RegisterServerEvent("phone:deleteCallLog", function(source, id)
  local phone = GetPlayerPhone(source)
  phone.deleteCallLog(id)
end)

Phone.API.RegisterServerEvent("phone:call", function(source, number)
  local phone = GetPlayerPhone(source)

  -- make it so the player cannot call themself
  if phone.getNumber() == number then
    return
  end

  -- Check balance if balance system is enabled and number is not free
  if Config.BalanceSystem.enabled and not IsNumberFree(number) then
    local balance = tonumber(GetPlayerBalance(phone.identifier)) or 0
    if balance < Config.BalanceSystem.callCostPerMinute then
      TriggerClientEvent("phone:notify", source, {
        title = "Phone",
        description = Config.BalanceSystem.insufficientBalanceMessage,
        type = "error"
      })
      return
    end
  end

  -- Telefonzellen: Anrufe an Zellen-Nummern separat behandeln (apps/payphone)
  if IsPayphoneNumber and IsPayphoneNumber(number) then
    PayphoneStartIncoming(source, phone, number)
    return
  end

  CallID = CallID + 1
  Calls[CallID] = { started = phone.getNumber(), to = number }

  TriggerClientEvent("phone:call", source, { app = "phone", title = phone.findContact(number).name, incoming = false, CallID = CallID })

  local target = GetPlayerPhone(GetPlayerFromPhone(number))
  if target then
    TriggerClientEvent("phone:call", target.source, { app = "phone", title = phone.settings.hideNumber and 'Unknown Number' or target.findContact(phone.getNumber()).name, incoming = true, CallID = CallID })
    
    -- Start voicemail timer if enabled
    if Config.MailboxSystem.enabled and Config.MailboxSystem.voicemailEnabled then
      VoicemailTimers[CallID] = {
        startTime = os.time(),
        callerNumber = phone.getNumber(),
        targetNumber = number,
        targetSource = target.source
      }
      
      -- Start voicemail timer
      CreateThread(function()
        Wait(Config.MailboxSystem.voicemailTimeout * 1000)
        
        if VoicemailTimers[CallID] and Calls[CallID] then
          print("[Voicemail] Timer expired, starting voicemail for call " .. CallID)
          
          -- Call wasn't answered, start voicemail
          TriggerClientEvent("phone:startVoicemail", target.source, CallID, phone.getNumber())
          
          -- Also send missed call SMS
          if Config.MailboxSystem.sendMissedCallSMS then
            local currentTime = os.date("%H:%M", os.time())
            local callerName = phone.findContact(phone.getNumber()).name
            local smsMessage = string.format(Config.MailboxSystem.missedCallSMSMessage, callerName, currentTime, phone.getNumber())
            
            target.addMessage(tostring(phone.getNumber()), "mailbox", math.random(100000, 999999), smsMessage, nil, nil, false, os.time())
            TriggerClientEvent("phone:refreshMessages", target.source, phone.getNumber())
          end
          
          -- Mark call as missed and end it
          TriggerEvent("phone:endCall", target.source, CallID, true)
        end
      end)
    end
  else
    -- Target is offline, start voicemail timer for caller as well
    if Config.MailboxSystem.enabled and Config.MailboxSystem.voicemailEnabled then
      VoicemailTimers[CallID] = {
        startTime = os.time(),
        callerNumber = phone.getNumber(),
        targetNumber = number,
        targetSource = source,
        offlineTarget = true
      }

      CreateThread(function()
        Wait(Config.MailboxSystem.voicemailTimeout * 1000)

        if VoicemailTimers[CallID] then
          print("[Voicemail] Offline timer expired, starting voicemail for caller " .. source)
          TriggerClientEvent("phone:startVoicemail", source, CallID, number, true)
          TriggerEvent("phone:endCall", source, CallID, true)
          TriggerClientEvent("phone:callEndedForVoicemail", source, CallID)
        end
      end)
    end

    -- Send missed call SMS if enabled
    if Config.MailboxSystem.enabled and Config.MailboxSystem.sendMissedCallSMS then
      local currentTime = os.date("%H:%M", os.time())
      local callerName = phone.findContact(phone.getNumber()).name
      local smsMessage = string.format(Config.MailboxSystem.missedCallSMSMessage, callerName, currentTime, phone.getNumber())
      
      -- Send SMS to offline player
      UpdateMessagesOffline(
        number,
        "mailbox",
        {
          from = "mailbox",
          id = math.random(100000, 999999),
          msg = smsMessage,
          images = nil,
          read = false,
          timestamp = os.time()
        }
      )
    end
    
    -- Add missed call to offline player's call history
    local targetIdentifier = GetIdentifierFromPhone(number)
    if targetIdentifier then
      AddMissedCallOffline(targetIdentifier, phone.getNumber(), os.time(), phone.settings.hideNumber or false)
    end
    
    -- End the call for the caller will happen after voicemail timer (on client)
  end
end)

Phone.API.RegisterServerEvent("phone:answerCall", function(source, callid)
  local phone = GetPlayerPhone(source)
  local call = Calls[callid]

  if not call then
    return
  end

  -- Telefonzellen-Anruf: eigene Behandlung (apps/payphone)
  if call.payphone then
    PayphoneAnswerFromMobile(source, callid)
    return
  end

  -- Cancel voicemail timer if call is answered
  if VoicemailTimers[callid] then
    print("[Voicemail] Call answered, canceling voicemail timer for call " .. callid)
    VoicemailTimers[callid] = nil
  end

  local started = false
  if call.started == phone.getNumber() then
    started = true
  end

  TriggerClientEvent("phone:answerCall", source, callid)

  local target = GetPlayerFromPhone(call.started)
  if started then
    target = GetPlayerFromPhone(call.to)
  end

  if Config.VOIP == 'yaca' then
    -- Direct YACA Voice Integration using callPlayer export
    exports["yaca-voice"]:callPlayer(source, target, true)
    print(string.format("[YACA Integration] Started call between players %d and %d", source, target))
  elseif Config.VOIP:match('salt') then
    exports[Config.VOIP]:AddPlayerToCall(callid, source)
    exports[Config.VOIP]:AddPlayerToCall(callid, target)
  end

  if target then
    TriggerClientEvent("phone:answerCall", target, callid)
  end

  -- Start billing timer if balance system is enabled
  StartCallBilling(callid, call)
end)

-- Minutenabrechnung fuer den Anrufer starten (auch von apps/payphone genutzt)
function StartCallBilling(callid, call)
  if not Config.BalanceSystem.enabled then
    return
  end

  local callerPhone = GetPlayerPhone(GetPlayerFromPhone(call.started))
  if callerPhone and not IsNumberFree(call.to) then
    CallTimers[callid] = {
      startTime = os.time(),
      callerIdentifier = callerPhone.identifier,
      minutesCharged = 0
    }

    -- Start monitoring balance
    CreateThread(function()
      while CallTimers[callid] do
        Wait(60000) -- Check every minute
        if CallTimers[callid] then
          CallTimers[callid].minutesCharged = CallTimers[callid].minutesCharged + 1
          local cost = Config.BalanceSystem.callCostPerMinute
          local success, newBalance = DeductBalance(CallTimers[callid].callerIdentifier, cost)

          if success then
            -- Notify about balance deduction
            local callerSrc = GetPlayerFromIdentifier(CallTimers[callid].callerIdentifier)
            if callerSrc then
              TriggerClientEvent("phone:notify", callerSrc, {
                title = "Phone",
                description = string.format(Config.BalanceSystem.balanceDeductedMessage, cost),
                type = "info"
              })

              -- Check if balance is low
              if newBalance < Config.BalanceSystem.lowBalanceWarning then
                TriggerClientEvent("phone:notify", callerSrc, {
                  title = "Phone",
                  description = "Low balance warning",
                  type = "warning"
                })
              end
            end
          else
            -- End call due to insufficient balance
            local callerSrc = GetPlayerFromIdentifier(CallTimers[callid].callerIdentifier)
            if callerSrc then
              TriggerClientEvent("phone:notify", callerSrc, {
                title = "Phone",
                description = Config.BalanceSystem.callEndedDueToBalanceMessage,
                type = "error"
              })
              TriggerEvent("phone:endCall", callerSrc, callid, false)
            end
          end
        end
      end
    end)
  end
end

Phone.API.RegisterServerEvent("phone:endCall", function(source, callid, missed)
  local call = Calls[callid]
  if not call then
    return
  end

  -- Telefonzellen-Anruf: eigene Behandlung (apps/payphone)
  if call.payphone then
    PayphoneEndCall(source, callid, missed)
    return
  end

  -- Handle group calls
  if GroupCalls[callid] then
    -- Remove this participant from the group
    local remainingParticipants = {}
    for _, participant in ipairs(GroupCalls[callid]) do
      if participant ~= source then
        table.insert(remainingParticipants, participant)
      end
    end
    
    -- Update the group
    GroupCalls[callid] = remainingParticipants
    
    -- Remove from VOIP
    if Config.VOIP == 'yaca' then
      -- End call for this player using YACA callPlayer export
      exports["yaca-voice"]:callPlayer(source, source, false)
      print(string.format("[YACA Integration] Ended call for player %d", source))
    elseif Config.VOIP:match('salt') then
      exports[Config.VOIP]:RemovePlayerFromCall(callid, source)
    end
    
    -- Notify the leaving participant
    TriggerClientEvent("phone:endCall", source, callid)
    
    -- If more than one participant remains, just notify them
    if #remainingParticipants > 1 then
      for _, participant in ipairs(remainingParticipants) do
        TriggerClientEvent("phone:participantLeft", participant, callid, source)
      end
      return -- Don't end the entire call
    elseif #remainingParticipants == 1 then
      -- End call for the last participant
      local lastParticipant = remainingParticipants[1]
      
      if Config.VOIP == 'yaca' then
        -- End call for last participant using YACA callPlayer export
        exports["yaca-voice"]:callPlayer(lastParticipant, lastParticipant, false)
        print(string.format("[YACA Integration] Ended call for last participant %d", lastParticipant))
      elseif Config.VOIP:match('salt') then
        exports[Config.VOIP]:RemovePlayerFromCall(callid, lastParticipant)
      end
      
      TriggerClientEvent("phone:endCall", lastParticipant, callid)
      
      -- Clean up
      GroupCalls[callid] = nil
      Calls[callid] = nil
      if CallTimers[callid] then
        CallTimers[callid] = nil
      end
      return
    end
  end

  -- Normal call handling (non-group calls)
  if Config.VOIP == 'yaca' then
    -- End call using YACA callPlayer export
    exports["yaca-voice"]:callPlayer(source, source, false)
    print(string.format("[YACA Integration] Ended call for player %d", source))
  elseif Config.VOIP:match('salt') then
    exports[Config.VOIP]:RemovePlayerFromCall(callid, source)
  end

  local phone = GetPlayerPhone(source)
  local target = GetPlayerPhone(GetPlayerFromPhone(call.started))

  local startedCall = false
  if call.started == phone.getNumber() then
    startedCall = true
    target = GetPlayerPhone(GetPlayerFromPhone(call.to))
  end

  if startedCall then
    phone.addToCallhistory(call.to, os.time(), false, false, true)

    if target then
      target.addToCallhistory(call.started, os.time(), missed, phone and phone.settings.hideNumber or false, not missed)
      
      -- If call was missed, trigger voicemail
      if missed and Config.MailboxSystem.enabled and Config.MailboxSystem.voicemailEnabled then
        print("[Voicemail] Call missed, triggering voicemail for call " .. callid)
        TriggerClientEvent("phone:startVoicemail", target.source, callid, phone.getNumber())
      end
    end
  else
    phone.addToCallhistory(call.started, os.time(), missed, target and target.settings.hideNumber or false, not missed)

    if target then
      if Config.VOIP == 'yaca' then
        -- End call for target using YACA callPlayer export
        exports["yaca-voice"]:callPlayer(target.source, target.source, false)
        print(string.format("[YACA Integration] Ended call for target player %d", target.source))
      elseif Config.VOIP:match('salt') then
        exports[Config.VOIP]:RemovePlayerFromCall(callid, target.source)
      end
      target.addToCallhistory(call.to, os.time(), false, false, true)
    end
  end

  TriggerClientEvent("phone:endCall", source, callid)

  if target then
    TriggerClientEvent("phone:endCall", target.source, callid)
  end

  -- Calculate final call cost if balance system is enabled
  FinishCallBilling(callid)

  Calls[callid] = nil
  
  -- Clean up voicemail timer
  if VoicemailTimers[callid] then
    print("[Voicemail] Cleaning up voicemail timer for call " .. callid)
    VoicemailTimers[callid] = nil
  end
end)

-- Mute/Unmute handler
Phone.API.RegisterServerEvent("phone:toggleMute", function(source, callid, muted)
  if Config.VOIP == 'yaca' then
    -- YACA Voice Integration for mute
    exports["yaca-voice"]:muteOnPhone(source, muted)
    print(string.format("[YACA Integration] Set mute state for player %d to %s", source, tostring(muted)))
  elseif Config.VOIP:match('salt') then
    -- Salt Voice Integration (if available)
    if exports[Config.VOIP].SetPlayerMuted then
      exports[Config.VOIP]:SetPlayerMuted(source, muted)
    end
  end
  
  -- Notify other participants in group calls
  if GroupCalls[callid] then
    for _, participant in ipairs(GroupCalls[callid]) do
      if participant ~= source then
        TriggerClientEvent("phone:participantMuted", participant, source, muted)
      end
    end
  else
    -- For regular calls, notify the other participant
    local call = Calls[callid]
    if call then
      local targetPlayer = nil
      if GetPlayerFromPhone(call.started) == source then
        targetPlayer = GetPlayerFromPhone(call.to)
      else
        targetPlayer = GetPlayerFromPhone(call.started)
      end
      
      if targetPlayer then
        TriggerClientEvent("phone:participantMuted", targetPlayer, source, muted)
      end
    end
  end
end)

-- Speaker toggle handler
Phone.API.RegisterServerEvent("phone:toggleSpeaker", function(source, callid, speaker)
  if Config.VOIP == 'yaca' then
    -- Yaca Voice Integration for speaker
    TriggerEvent('server:yaca:enablePhoneSpeaker', source, speaker)
  elseif Config.VOIP:match('salt') then
    -- Salt Voice Integration (if available)
    if exports[Config.VOIP].SetPlayerSpeakerphone then
      exports[Config.VOIP]:SetPlayerSpeakerphone(source, speaker)
    end
  end
  
  -- You can add additional logging or notifications here if needed
end)

-- Add participant to group call
Phone.API.RegisterServerEvent("phone:addParticipant", function(source, callid, participant)
  local phone = GetPlayerPhone(source)
  local call = Calls[callid]
  
  if not call then
    return
  end
  
  -- Initialize group call if not exists
  if not GroupCalls[callid] then
    GroupCalls[callid] = {}
    -- Add existing participants
    table.insert(GroupCalls[callid], GetPlayerFromPhone(call.started))
    table.insert(GroupCalls[callid], GetPlayerFromPhone(call.to))
  end
  
  local targetPlayer = GetPlayerFromPhone(participant)
  if targetPlayer then
    -- Add to group call
    table.insert(GroupCalls[callid], targetPlayer)
    
    -- Add to VOIP channel
    if Config.VOIP == 'yaca' then
      -- Add participant to group call using YACA callPlayer export
      exports["yaca-voice"]:callPlayer(source, targetPlayer, true)
      print(string.format("[YACA Integration] Added participant %d to group call %d", targetPlayer, callid))
    elseif Config.VOIP:match('salt') then
      exports[Config.VOIP]:AddPlayerToCall(callid, targetPlayer)
    end
    
    -- Notify the new participant
    local targetPhone = GetPlayerPhone(targetPlayer)
    TriggerClientEvent("phone:call", targetPlayer, { 
      app = "phone", 
      title = "Group Call", 
      incoming = true, 
      CallID = callid,
      isGroupCall = true 
    })
    
    -- Notify all existing participants
    for _, participant in ipairs(GroupCalls[callid]) do
      TriggerClientEvent("phone:participantAdded", participant, callid, participant)
    end
  end
end)


-- Restliche Minutenkosten beim Auflegen abrechnen (auch von apps/payphone genutzt)
function FinishCallBilling(callid)
  if not Config.BalanceSystem.enabled or not CallTimers[callid] then
    return
  end

  local timer = CallTimers[callid]
  local duration = os.time() - timer.startTime
  local minutes = math.ceil(duration / 60) -- Round up to next minute
  local remainingMinutes = minutes - timer.minutesCharged

  if remainingMinutes > 0 then
    local cost = remainingMinutes * Config.BalanceSystem.callCostPerMinute
    DeductBalance(timer.callerIdentifier, cost)

    local callerSrc = GetPlayerFromIdentifier(timer.callerIdentifier)
    if callerSrc then
      TriggerClientEvent("phone:notify", callerSrc, {
        title = "Phone",
        description = string.format("Call ended. Total cost: $%.2f (%d minutes)", minutes * Config.BalanceSystem.callCostPerMinute, minutes),
        type = "info"
      })
    end
  end

  CallTimers[callid] = nil
end

function GetCallHistory(phone)
  local callHistory = phone.getCallHistory()

  local formattedCalls = {}
  for k, v in pairs(callHistory) do
    local contact = phone.findContact(v.number)
    if v.hidden then
      contact.name = 'Unknown Number'
    end
    formattedCalls[#formattedCalls + 1] = { id = v.id, contact = contact, hidden = v.hidden, date = v.time, missed = v.missed }
  end

  table.sort(formattedCalls, function(a, b) return tonumber(a.date) > tonumber(b.date) end)

  return formattedCalls
end

-- Voicemail handlers
Phone.API.RegisterServerEvent("phone:startVoicemailRecording", function(source, callid)
  local phone = GetPlayerPhone(source)
  local voicemailTimer = VoicemailTimers[callid]
  
  if not voicemailTimer then
    return
  end
  
  -- Notify caller that voicemail has started
  local callerSource = GetPlayerFromPhone(voicemailTimer.callerNumber)
  if callerSource then
    TriggerClientEvent("phone:notify", callerSource, {
      title = "Voicemail",
      description = "Voicemail-Aufnahme gestartet...",
      type = "info"
    })
  end
  
  -- Start recording timer
  CreateThread(function()
    local startTime = os.time()
    while VoicemailTimers[callid] and Calls[callid] do
      Wait(1000)
      local duration = os.time() - startTime
      
      if duration >= Config.MailboxSystem.voicemailMaxDuration then
        -- Max duration reached, end recording
        TriggerClientEvent("phone:endVoicemailRecording", source, callid, true)
        break
      end
    end
  end)
end)

Phone.API.RegisterServerEvent("phone:endVoicemailRecording", function(source, callid, audioUrl, duration, isOfflineMode, targetNumber, audioFormat)
  local phone = GetPlayerPhone(source)
  local voicemailTimer = VoicemailTimers[callid]
  
  print("[Voicemail] Received audio URL: " .. tostring(audioUrl))
  print("[Voicemail] Received audio format: " .. tostring(audioFormat))
  
  if isOfflineMode then
    -- Offline mode: save voicemail for the target player
    print("[Voicemail] Processing offline voicemail for: " .. targetNumber)
    local targetIdentifier = GetIdentifierFromPhone(targetNumber)
    if targetIdentifier then
      if audioUrl and audioUrl ~= "" then
        local voicemailId = math.random(100000, 999999)
        SaveVoicemailWithAudio(targetIdentifier, phone.getNumber(), duration or 1, os.time(), audioUrl)
        print("[Voicemail] Voicemail saved for offline player: " .. targetNumber)
      else
        print("[Voicemail] Error: No audio URL received for offline voicemail")
      end
    else
      print("[Voicemail] Error: Could not find identifier for phone number: " .. targetNumber)
    end

    if VoicemailTimers[callid] then
      VoicemailTimers[callid] = nil
    end
  else
    -- Online mode: save voicemail for the current player
    if voicemailTimer then
      local voicemailId = math.random(100000, 999999)
      phone.addVoicemail(voicemailId, voicemailTimer.callerNumber, duration or 1, os.time(), audioUrl or "")

      -- Prepare data for immediate client update
      local voicemailData = {
        id = voicemailId,
        from = voicemailTimer.callerNumber,
        duration = duration or 1,
        timestamp = os.time(),
        audioUrl = audioUrl or "",
        listened = false
      }
      TriggerClientEvent("phone:voicemailAdded", source, voicemailData)

      -- Notify caller
      local callerSource = GetPlayerFromPhone(voicemailTimer.callerNumber)
      if callerSource then
        TriggerClientEvent("phone:notify", callerSource, {
          title = "Voicemail",
          description = "Voicemail wurde hinterlassen",
          type = "success"
        })
      end

      -- Clean up
      VoicemailTimers[callid] = nil
    end
  end
  
  -- End the call
  TriggerEvent("phone:endCall", source, callid, false)
end)

Phone.API.RegisterServerEvent("phone:getVoicemails", function(source)
  local phone = GetPlayerPhone(source)
  return phone.getVoicemails()
end)

Phone.API.RegisterServerEvent("phone:deleteVoicemail", function(source, voicemailId)
  local phone = GetPlayerPhone(source)
  phone.deleteVoicemail(voicemailId)
end)

Phone.API.RegisterServerEvent("phone:markVoicemailListened", function(source, voicemailId)
  local phone = GetPlayerPhone(source)
  phone.markVoicemailListened(voicemailId)
end)
