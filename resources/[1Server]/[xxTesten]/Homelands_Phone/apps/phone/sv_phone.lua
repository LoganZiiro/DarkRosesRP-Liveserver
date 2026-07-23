Calls = {}
CallID = 0
CallTimers = {} -- Track call durations and costs
GroupCalls = {} -- Track group call participants
VoicemailTimers = {} -- Track voicemail recording timers
RingingPhones = {} -- [src] = callid, Handys die gerade hoerbar klingeln (Config.RingSound)

-- Bisher angefallene Kosten eines laufenden Anrufs (angefangene Minuten * Minutenpreis).
-- Muss VOR FinishCallBilling aufgerufen werden (auch von apps/payphone genutzt).
function GetCallCost(callid)
  if not Config.BalanceSystem.enabled or not CallTimers[callid] then
    return 0
  end

  local minutes = math.ceil((os.time() - CallTimers[callid].startTime) / 60)
  if minutes < 1 then minutes = 1 end
  return minutes * Config.BalanceSystem.callCostPerMinute
end

-- ========== Klingeln fuer Umstehende (Config.RingSound) ==========

local function GetRingtoneFile(phone)
  local id = phone and phone.settings and phone.settings.ringtone
  for _, rt in pairs(Config.Ringtones or {}) do
    if rt.id == id then
      return rt.file
    end
  end
  return Config.Ringtones and Config.Ringtones[1] and Config.Ringtones[1].file or "ringtones/rick.mp3"
end

-- Klingeln eines Spielers beenden (auch von apps/payphone genutzt)
function StopNearbyRing(src, callid)
  if not src then return end
  if RingingPhones[src] and (not callid or RingingPhones[src] == callid) then
    RingingPhones[src] = nil
    TriggerClientEvent("phone:nearbyRing", -1, src, false)
  end
end

-- Alle zu einem Anruf klingelnden Handys stoppen
function StopNearbyRingForCall(callid)
  for src, cid in pairs(RingingPhones) do
    if cid == callid then
      StopNearbyRing(src, cid)
    end
  end
end

-- Der angerufene Client meldet, dass sein Handy tatsaechlich klingelt
-- (klingelt nicht bei leerem Akku o.ae. -> dann auch kein Sound fuer Umstehende)
Phone.API.RegisterServerEvent("phone:ringingStarted", function(source, callid)
  if not Config.RingSound or not Config.RingSound.enabled then return end

  local call = Calls[callid]
  if not call or call.answeredAt then return end

  local phone = GetPlayerPhone(source)
  if not phone then return end

  -- Nur der tatsaechlich angerufene Spieler darf das Klingeln ausloesen
  if call.to ~= phone.getNumber() then return end

  RingingPhones[source] = callid
  TriggerClientEvent("phone:nearbyRing", -1, source, true, GetRingtoneFile(phone))
end)

AddEventHandler("playerDropped", function()
  StopNearbyRing(source)
end)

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

  -- Ohne aktive SIM keine Anrufe
  if not phone.getNumber() then
    TriggerClientEvent("phone:notify", source, {
      title = "Handy",
      description = Locales.simNoSim or "Keine aktive SIM-Karte",
      type = "error"
    })
    return false
  end

  -- make it so the player cannot call themself
  if phone.getNumber() == number then
    return
  end

  -- Check balance if balance system is enabled and number is not free
  if Config.BalanceSystem.enabled and not IsNumberFree(number) then
    local balance = tonumber(phone.getSimBalance()) or 0
    if balance < Config.BalanceSystem.callCostPerMinute then
      TriggerClientEvent("phone:notify", source, {
        title = "Handy",
        description = Config.BalanceSystem.insufficientBalanceMessage,
        type = "error"
      })
      return false
    end
  end

  -- Telefonzellen: Anrufe an Zellen-Nummern separat behandeln (apps/payphone)
  if IsPayphoneNumber and IsPayphoneNumber(number) then
    PayphoneStartIncoming(source, phone, number)
    return
  end

  -- Business-App: Standard-Kontakte umleiten (apps/business, config.business.lua)
  -- false = Anruf uebernommen (EmergencyDispatch), table = besetzte Leitstelle
  local routeLabel = nil
  local routeLogAs = nil
  local routeFree = false
  if BusinessRouteCall then
    local route = BusinessRouteCall(source, phone, number)
    if route == false then
      return false
    elseif type(route) == "table" and route.number then
      routeLabel = route.label
      routeLogAs = number -- Anrufliste zeigt weiterhin den Firmen-Kontakt
      routeFree = IsNumberFree(number) -- kostenloser Standard-Kontakt bleibt kostenlos
      number = route.number
    end
  end

  CallID = CallID + 1
  Calls[CallID] = { started = phone.getNumber(), to = number, logAs = routeLogAs, freeCall = routeFree }

  TriggerClientEvent("phone:call", source, { app = "phone", title = routeLabel or phone.findContact(number).name, incoming = false, CallID = CallID })

  local target = GetPlayerPhone(GetPlayerFromPhone(number))
  if target then
    local calleeTitle = phone.settings.hideNumber and 'Unbekannte Nummer' or target.findContact(phone.getNumber()).name
    if routeLabel then
      -- Leitstellen-Mitarbeiter sieht, dass der Anruf ueber die Firmen-Nummer kommt
      calleeTitle = routeLabel .. " · " .. calleeTitle
    end
    TriggerClientEvent("phone:call", target.source, { app = "phone", title = calleeTitle, incoming = true, CallID = CallID })
    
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
    
    -- Add missed call to the SIM with this number (offline or inactive)
    AddMissedCallOffline(number, phone.getNumber(), os.time(), phone.settings.hideNumber or false)
    
    -- End the call for the caller will happen after voicemail timer (on client)
  end
end)

Phone.API.RegisterServerEvent("phone:answerCall", function(source, callid)
  local phone = GetPlayerPhone(source)
  local call = Calls[callid]

  if not call then
    return
  end

  -- Umstehende hoeren das Klingeln nicht mehr, sobald abgenommen wird
  StopNearbyRing(source, callid)

  -- Telefonzellen-Anruf: eigene Behandlung (apps/payphone)
  if call.payphone then
    PayphoneAnswerFromMobile(source, callid)
    return
  end

  -- Startzeitpunkt des Gespraechs fuer Dauer/Kosten in der Anrufliste
  if not call.answeredAt then
    call.answeredAt = os.time()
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

  -- Umgeleitete Anrufe auf kostenlose Standard-Kontakte (Business-App) bleiben kostenlos
  if call.freeCall then
    return
  end

  local callerPhone = GetPlayerPhone(GetPlayerFromPhone(call.started))
  if callerPhone and not IsNumberFree(call.to) then
    CallTimers[callid] = {
      startTime = os.time(),
      callerIdentifier = callerPhone.identifier,
      callerSimId = callerPhone.getActiveSimId(),
      minutesCharged = 0
    }

    -- Start monitoring balance
    CreateThread(function()
      while CallTimers[callid] do
        Wait(60000) -- Check every minute
        if CallTimers[callid] then
          CallTimers[callid].minutesCharged = CallTimers[callid].minutesCharged + 1
          local cost = Config.BalanceSystem.callCostPerMinute
          local success, newBalance = DeductSimBalance(CallTimers[callid].callerSimId, cost)

          if success then
            -- Notify about balance deduction
            local callerSrc = GetPlayerFromIdentifier(CallTimers[callid].callerIdentifier)
            if callerSrc then
              TriggerClientEvent("phone:notify", callerSrc, {
                title = "Handy",
                description = string.format(Config.BalanceSystem.balanceDeductedMessage, cost),
                type = "info"
              })

              -- Check if balance is low
              if newBalance < Config.BalanceSystem.lowBalanceWarning then
                TriggerClientEvent("phone:notify", callerSrc, {
                  title = "Handy",
                  description = "Guthaben ist bald aufgebraucht",
                  type = "warning"
                })
              end
            end
          else
            -- End call due to insufficient balance
            local callerSrc = GetPlayerFromIdentifier(CallTimers[callid].callerIdentifier)
            if callerSrc then
              TriggerClientEvent("phone:notify", callerSrc, {
                title = "Handy",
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

  -- Klingeln fuer Umstehende beenden
  StopNearbyRingForCall(callid)

  -- Telefonzellen-Anruf: eigene Behandlung (apps/payphone)
  if call.payphone then
    PayphoneEndCall(source, callid, missed)
    return
  end

  -- Handle group calls
  if GroupCalls[callid] then
    -- Unlink the leaving participant from everyone else still in the call (full mesh teardown)
    if Config.VOIP == 'yaca' then
      for _, participant in ipairs(GroupCalls[callid]) do
        if participant ~= source then
          exports["yaca-voice"]:callPlayer(source, participant, false)
          print(string.format("[YACA Integration] Unlinked participant %d from %d in group call %d", source, participant, callid))
        end
      end
    elseif Config.VOIP:match('salt') then
      exports[Config.VOIP]:RemovePlayerFromCall(callid, source)
    end

    -- Remove this participant from the group
    local remainingParticipants = {}
    for _, participant in ipairs(GroupCalls[callid]) do
      if participant ~= source then
        table.insert(remainingParticipants, participant)
      end
    end

    -- Update the group
    GroupCalls[callid] = remainingParticipants

    -- Notify the leaving participant
    TriggerClientEvent("phone:endCall", source, callid)

    -- If more than one participant remains, just notify them
    if #remainingParticipants > 1 then
      for _, participant in ipairs(remainingParticipants) do
        TriggerClientEvent("phone:participantLeft", participant, callid, source)
      end
      return -- Don't end the entire call
    elseif #remainingParticipants == 1 then
      -- Last participant has no one left to talk to (already unlinked above for yaca) - end their call too
      local lastParticipant = remainingParticipants[1]

      if Config.VOIP:match('salt') then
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
  local phone = GetPlayerPhone(source)
  local target = GetPlayerPhone(GetPlayerFromPhone(call.started))

  local startedCall = false
  if call.started == phone.getNumber() then
    startedCall = true
    target = GetPlayerPhone(GetPlayerFromPhone(call.to))
  end

  -- Tear down the voice link between the two actual call participants (single call for the real pair, not a self-pair)
  if target then
    if Config.VOIP == 'yaca' then
      exports["yaca-voice"]:callPlayer(source, target.source, false)
      print(string.format("[YACA Integration] Ended call between players %d and %d", source, target.source))
    elseif Config.VOIP:match('salt') then
      exports[Config.VOIP]:RemovePlayerFromCall(callid, source)
      exports[Config.VOIP]:RemovePlayerFromCall(callid, target.source)
    end
  elseif Config.VOIP:match('salt') then
    exports[Config.VOIP]:RemovePlayerFromCall(callid, source)
  end

  -- Gespraechsdauer + Kosten (Anrufer) fuer die Anrufliste
  -- (muss vor FinishCallBilling berechnet werden, das raeumt den Timer weg)
  local duration = 0
  if call.answeredAt then
    duration = os.time() - call.answeredAt
  end
  local callerCost = duration > 0 and GetCallCost(callid) or 0

  if startedCall then
    phone.addToCallhistory(call.logAs or call.to, os.time(), false, false, true, duration, callerCost, true)

    if target then
      target.addToCallhistory(call.started, os.time(), missed, phone and phone.settings.hideNumber or false, not missed, duration, 0, false)

      -- If call was missed, trigger voicemail
      if missed and Config.MailboxSystem.enabled and Config.MailboxSystem.voicemailEnabled then
        print("[Voicemail] Call missed, triggering voicemail for call " .. callid)
        TriggerClientEvent("phone:startVoicemail", target.source, callid, phone.getNumber())
      end
    end
  else
    phone.addToCallhistory(call.started, os.time(), missed, target and target.settings.hideNumber or false, not missed, duration, 0, false)

    if target then
      target.addToCallhistory(call.logAs or call.to, os.time(), false, false, true, duration, callerCost, true)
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
    exports["yaca-voice"]:enablePhoneSpeaker(source, speaker == true)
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
    -- Link the new participant with EVERYONE already in the call (full mesh),
    -- not just with whoever tapped "add" - otherwise only that one pair can hear the newcomer.
    if Config.VOIP == 'yaca' then
      for _, existingParticipant in ipairs(GroupCalls[callid]) do
        exports["yaca-voice"]:callPlayer(existingParticipant, targetPlayer, true)
        print(string.format("[YACA Integration] Linked participant %d with %d in group call %d", targetPlayer, existingParticipant, callid))
      end
    elseif Config.VOIP:match('salt') then
      exports[Config.VOIP]:AddPlayerToCall(callid, targetPlayer)
    end

    -- Add to group call
    table.insert(GroupCalls[callid], targetPlayer)

    -- Notify the new participant
    local targetPhone = GetPlayerPhone(targetPlayer)
    TriggerClientEvent("phone:call", targetPlayer, { 
      app = "phone", 
      title = "Gruppenanruf",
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
    DeductSimBalance(timer.callerSimId, cost)

    local callerSrc = GetPlayerFromIdentifier(timer.callerIdentifier)
    if callerSrc then
      TriggerClientEvent("phone:notify", callerSrc, {
        title = "Handy",
        description = string.format("Anruf beendet. Gesamtkosten: $%.2f (%d Minuten)", minutes * Config.BalanceSystem.callCostPerMinute, minutes),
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
      contact.name = 'Unbekannte Nummer'
    end
    formattedCalls[#formattedCalls + 1] = {
      id = v.id,
      contact = contact,
      hidden = v.hidden,
      date = v.time,
      missed = v.missed,
      duration = v.duration or 0,
      cost = v.cost or 0,
      outgoing = v.outgoing or false
    }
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
    -- Offline mode: save voicemail on the SIM with this number
    print("[Voicemail] Processing offline voicemail for: " .. targetNumber)
    if audioUrl and audioUrl ~= "" then
      SaveVoicemailWithAudio(targetNumber, phone.getNumber(), duration or 1, os.time(), audioUrl)
      print("[Voicemail] Voicemail saved for offline player: " .. targetNumber)
    else
      print("[Voicemail] Error: No audio URL received for offline voicemail")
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
