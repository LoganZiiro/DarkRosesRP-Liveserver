Calls = {}
CallID = 0
CallTimers = {} -- Track call durations and costs
GroupCalls = {} -- Track group call participants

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

  CallID = CallID + 1
  Calls[CallID] = { started = phone.getNumber(), to = number }

  TriggerClientEvent("phone:call", source, { app = "phone", title = phone.findContact(number).name, incoming = false, CallID = CallID })

  local target = GetPlayerPhone(GetPlayerFromPhone(number))
  if target then
    TriggerClientEvent("phone:call", target.source, { app = "phone", title = phone.settings.hideNumber and 'Unknown Number' or target.findContact(phone.getNumber()).name, incoming = true, CallID = CallID })
  end
end)

Phone.API.RegisterServerEvent("phone:answerCall", function(source, callid)
  local phone = GetPlayerPhone(source)
  local call = Calls[callid]

  if not call then
    return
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
  if Config.BalanceSystem.enabled then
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
end)

Phone.API.RegisterServerEvent("phone:endCall", function(source, callid, missed)
  local call = Calls[callid]
  if not call then
    return
  end
  
  -- Handle group calls
  if GroupCalls[callid] then
    local participants = {}
    for _, participant in ipairs(GroupCalls[callid]) do
      participants[#participants + 1] = participant
    end

    -- Remove leaving participant from the group
    for index, participant in ipairs(participants) do
      if participant == source then
        table.remove(participants, index)
        break
      end
    end

    -- Update the stored participants list
    GroupCalls[callid] = participants

    -- Remove the leaving participant from the VOIP group
    if Config.VOIP == 'yaca' then
      exports["yaca-voice"]:callPlayer(source, source, false)
      print(string.format("[YACA Integration] Ended call for player %d", source))
    elseif Config.VOIP:match('salt') then
      exports[Config.VOIP]:RemovePlayerFromCall(callid, source)
    end

    -- Notify the leaving participant that their call ended
    TriggerClientEvent("phone:endCall", source, callid)

    local participantCount = #participants

    -- Inform the remaining participants
    for _, participant in ipairs(participants) do
      TriggerClientEvent("phone:participantLeft", participant, callid, source, participantCount)
    end

    -- If more than one participant stays, keep the group call running
    if participantCount > 1 then
      return
    end

    -- If exactly one participant remains, end the call for them as well
    if participantCount == 1 then
      local lastParticipant = participants[1]

      if lastParticipant then
        if Config.VOIP == 'yaca' then
          exports["yaca-voice"]:callPlayer(lastParticipant, lastParticipant, false)
          print(string.format("[YACA Integration] Ended call for last participant %d", lastParticipant))
        elseif Config.VOIP:match('salt') then
          exports[Config.VOIP]:RemovePlayerFromCall(callid, lastParticipant)
        end

        TriggerClientEvent("phone:endCall", lastParticipant, callid)
      end
    end

    -- Clean up group call state
    GroupCalls[callid] = nil
    Calls[callid] = nil
    if CallTimers[callid] then
      CallTimers[callid] = nil
    end
    return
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
  if Config.BalanceSystem.enabled and CallTimers[callid] then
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

  Calls[callid] = nil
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
