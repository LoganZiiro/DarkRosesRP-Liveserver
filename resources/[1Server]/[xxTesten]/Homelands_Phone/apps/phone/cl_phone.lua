onCall = nil
calling = false
gettingCalled = 0

local function RefreshNotifications()
  local notifications = Phone.API.TriggerServerEvent("phone:getNotifications")
  SetNotifications("phone", notifications)
end

AddEventHandler("phone:open", function()
  RefreshNotifications()
end)

RegisterNUICallback("getCallHistory", function(data, cb)
  local callHistory = Phone.API.TriggerServerEvent("phone:getCallHistory")
  RefreshNotifications()
  cb(callHistory)
end)

RegisterNUICallback("deleteCallLog", function(data, cb)
  Phone.API.TriggerServerEvent("phone:deleteCallLog", data.id)
  cb("OK")
end)

RegisterNUICallback("getMissedCalls", function(data, cb)
  local notifications = Phone.API.TriggerServerEvent("phone:getNotifications")
  cb(notifications)
end)

RegisterNUICallback("call", function(data, cb)
  if onCall then return end
  if calling then return end

  if GetLengthOfLiteralString(data.number) < 1 then
    return
  end

  if Phone.Data.number == data.number then
    return
  end

  calling = true
  local callResult = Phone.API.TriggerServerEvent("phone:call", data.number)

  -- Server hat den Anruf abgelehnt (keine SIM / kein Guthaben)
  if callResult == false then
    calling = false
    cb("OK")
    return
  end

  if IsPedInAnyVehicle(PlayerPedId(), true) then
    StopAnimTask(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_in', 3.0)
    LoadAnimDict('cellphone@', function()
      TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0, 1.0, -1, 50, 0, false, false, false)
    end)
  else
    StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_text_in', 3.0)
    LoadAnimDict('cellphone@', function()
      TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0, 1.0, -1, 50, 0, false, false, false)
    end)
  end

  cb("OK")
end)

RegisterNUICallback("answerCall", function(data, cb)
  if onCall then
    Phone.API.TriggerServerEvent("phone:endCall", onCall)
  end

  Phone.API.TriggerServerEvent("phone:answerCall", data.callid)
  cb("OK")
end)

RegisterNUICallback("endCall", function(data, cb)
  Phone.API.TriggerServerEvent("phone:endCall", data.callid, toboolean(data.missed))
  RefreshNotifications()
  cb("OK")
end)

RegisterNetEvent("phone:answerCall", function(callid)
  gettingCalled = gettingCalled - 1

  if calling then
    calling = false
  end

  if not Phone.Model then
    AddPhone()
  end

  if not onCall then
    if IsPedInAnyVehicle(PlayerPedId(), true) then
      StopAnimTask(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_in', 3.0)
      LoadAnimDict('cellphone@', function()
        TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0, 1.0, -1, 50, 0, false, false, false)
      end)
    else
      StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_text_in', 3.0)
      LoadAnimDict('cellphone@', function()
        TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0, 1.0, -1, 50, 0, false, false, false)
      end)
    end
  end

  onCall = callid

  -- handle VOIP
  if Config.VOIP == 'yaca' then
    -- YACA Voice is handled server-side with callPlayer export
    print(string.format("[YACA Client] Call %d handled server-side", callid))
  elseif not Config.VOIP:match('salt') then
    exports[Config.VOIP]:addPlayerToCall(callid)
  end

  SendNUIMessage({
    type = "answerCall:" .. callid,
  })
end)

RegisterNetEvent("phone:endCall", function(callid)
  cancel = false
  
  -- Prevent gettingCalled from going negative
  if gettingCalled > 0 then
    gettingCalled = gettingCalled - 1
  end

  -- Always reset calling state when a call ends
  if calling then
    calling = false
    cancel = true
  end

  -- Reset onCall if it matches or if we were in a call state
  if onCall == callid or onCall then
    onCall = nil
    cancel = true
  end

  -- handle VOIP
  if Config.VOIP == 'yaca' then
    -- YACA Voice is handled server-side with callPlayer export
    print(string.format("[YACA Client] Call %d ended server-side", callid))
  elseif not Config.VOIP:match('salt') then
    exports[Config.VOIP]:removePlayerFromCall()
  end

  if cancel then
    if PhoneCallStowed then
      -- Handy war waehrend des Anrufs weggesteckt (Lautsprecher-Modus) ->
      -- es ist bereits verstaut, also keine weitere Animation abspielen
      PhoneCallStowed = false
    elseif Phone.Open then
      if IsPedInAnyVehicle(PlayerPedId(), true) then
        LoadAnimDict('anim@cellphone@in_car@ps', function()
          TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_call_to_text', 3.0, 3.0, -1, 50, 1.0, false, false, false)
        end)
      else
        LoadAnimDict('cellphone@', function()
          TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_call_to_text', 3.0, 3.0, -1, 50, 1.0, false, false, false)
        end)
      end
    else
      if IsPedInAnyVehicle(PlayerPedId(), true) then
        StopAnimTask(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0)
      else
        StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0)
      end
      PhoneAnimation(false)
    end
  end

  SendNUIMessage({
    type = "endCall:" .. callid,
  })
end)

RegisterNetEvent("phone:call", function(notify)
  gettingCalled = gettingCalled + 1
  Notify(notify)

  -- Umstehende sollen das Klingeln hoeren - aber nur, wenn das Handy
  -- tatsaechlich klingelt (gleiche Bedingungen wie Notify in client/functions.lua)
  if notify.incoming and Config.RingSound and Config.RingSound.enabled then
    if Phone.Loaded and Phone.Setup and not (IsBatteryEmpty and IsBatteryEmpty()) and (IsPhonePoweredOn == nil or IsPhonePoweredOn()) then
      Phone.API.TriggerServerEvent("phone:ringingStarted", notify.CallID)
    end
  end
end)

-- Klingelndes Handy in der Naehe: Klingelton fuer Umstehende
-- (Lautstaerke nach Entfernung, gleiches Muster wie payphone:ring)
local nearbyRings = {}

RegisterNetEvent("phone:nearbyRing", function(serverId, state, file)
  -- Das eigene Handy klingelt bereits hoerbar ueber die Call-UI
  if serverId == GetPlayerServerId(PlayerId()) then return end
  if not Config.RingSound or not Config.RingSound.enabled then return end

  if not state then
    nearbyRings[serverId] = nil
    SendNUIMessage({ type = "phone:nearbyRing", id = serverId, state = false })
    return
  end

  if nearbyRings[serverId] then return end
  nearbyRings[serverId] = true

  CreateThread(function()
    local maxDist = Config.RingSound.distance
    local audible = false
    local started = GetGameTimer()

    while nearbyRings[serverId] do
      -- Sicherheitsnetz: nie laenger als 60s klingeln
      if GetGameTimer() - started > 60000 then
        nearbyRings[serverId] = nil
        break
      end

      local player = GetPlayerFromServerId(serverId)
      local dist = nil
      if player ~= -1 then
        dist = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(GetPlayerPed(player)))
      end

      if dist and dist <= maxDist then
        local vol = 1.0 - (dist / maxDist)
        SendNUIMessage({ type = "phone:nearbyRing", id = serverId, state = true, volume = vol, file = file })
        audible = true
      elseif audible then
        SendNUIMessage({ type = "phone:nearbyRing", id = serverId, state = false })
        audible = false
      end

      Wait(400)
    end

    if audible then
      SendNUIMessage({ type = "phone:nearbyRing", id = serverId, state = false })
    end
  end)
end)

RegisterCommand('answerCall', function()
  if gettingCalled < 2 then
    SendNUIMessage({
      type = "answerCallBtn",
    })
  end
end)

RegisterCommand('declineCall', function()
  if gettingCalled < 2 then
    SendNUIMessage({
      type = "declineCallBtn",
    })
  end
end)

RegisterCommand('muteCall', function()
  if onCall then
    -- For YACA-Voice, mute is handled server-side
    if Config.VOIP == 'yaca' then
      print("[Phone] YACA mute handled server-side")
    end
    
    SendNUIMessage({
      type = "muteCallBtn",
    })
  end
end)

RegisterKeyMapping('answerCall', 'Anruf annehmen', 'keyboard', Config.AnswerCallKey)
RegisterKeyMapping('declineCall', 'Anruf ablehnen', 'keyboard', Config.StopCallKey)
RegisterKeyMapping('muteCall', 'Anruf stumm/laut schalten', 'keyboard', Config.MuteCallKey)

-- Mute/Unmute handler
RegisterNUICallback("phone:toggleMute", function(data, cb)
  -- Handle YACA-Voice mute functionality
  if Config.VOIP == 'yaca' then
    local success = pcall(function()
      -- Use the direct server call for UI-triggered mute
      local playerId = GetPlayerServerId(PlayerId())
      TriggerServerEvent('yaca:muteOnPhone', playerId, data.muted)
      print(string.format("[Phone] YACA mute set via UI to: %s", tostring(data.muted)))
    end)
    
    if not success then
      print("[Phone] Failed to trigger YACA muteOnPhone via UI")
    end
  end
  
  -- Also trigger server event for other systems
  Phone.API.TriggerServerEvent("phone:toggleMute", data.callid, data.muted)
  cb("OK")
end)

-- Speaker toggle handler
RegisterNUICallback("phone:toggleSpeaker", function(data, cb)
  Phone.API.TriggerServerEvent("phone:toggleSpeaker", data.callid, data.speaker)
  cb("OK")
end)

-- Add participant handler
RegisterNUICallback("phone:addParticipant", function(data, cb)
  Phone.API.TriggerServerEvent("phone:addParticipant", data.callid, data.participant)
  cb("OK")
end)

-- Handle participant muted event
RegisterNetEvent("phone:participantMuted", function(participant, muted)
  SendNUIMessage({
    type = "participantMuted",
    participant = participant,
    muted = muted
  })
end)

-- Handle participant left event
RegisterNetEvent("phone:participantLeft", function(callid, participant)
  SendNUIMessage({
    type = "participantLeft:" .. callid,
    participant = participant
  })
end)

-- Handle participant added event
RegisterNetEvent("phone:participantAdded", function(callid, participant)
  SendNUIMessage({
    type = "participantAdded:" .. callid,
    participant = participant
  })
end)

-- Yaca mute state listener (if using Yaca)
if Config.VOIP == 'yaca' then
  -- Listen for Yaca mute state changes
  AddEventHandler('yaca:external:microphoneMuteStateChanged', function(muted)
    SendNUIMessage({
      type = "yaca:external:microphoneMuteStateChanged",
      muted = muted
    })
  end)
end

-- fix walking when call is started from vehicle
CreateThread(function()
  while true do
    if (calling or onCall) and not PhoneCallStowed then
      Wait(100) -- Prüfe alle 100ms während eines Anrufs (ausreichend für Animation-Check)
      if GetIsTaskActive(PlayerPedId(), 160) then
        StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0)
        LoadAnimDict('cellphone@', function()
          TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0, 1.0, -1, 50, 0, false, false, false)
        end)
      elseif GetIsTaskActive(PlayerPedId(), 2) then
        StopAnimTask(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0)
        LoadAnimDict('cellphone@', function()
          TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0, 1.0, -1, 50, 0, false, false, false)
        end)
      end
    else
      Wait(1000) -- Nur alle Sekunde prüfen wenn nicht am Telefonieren
    end
  end
end)

if not Config.OpenPhoneWhilstDead then
  AddEventHandler('phone:playerDied', function()
    SendNUIMessage({
      type = "declineCallBtn",
    })
  end)
end

-- Voicemail handlers
local pendingVoicemail = nil

local function startVoicemailUI(callid, callerNumber, isOfflineMode)
  -- Reset call states before starting voicemail UI
  calling = false
  
  SendNUIMessage({
    type = "startVoicemail",
    callid = callid,
    callerNumber = callerNumber,
    isOfflineMode = isOfflineMode or false
  })

  Phone.API.TriggerServerEvent("phone:startVoicemailRecording", callid)
end

-- Emergency reset command for stuck call state
RegisterCommand('resetcall', function()
  calling = false
  onCall = nil
  gettingCalled = 0
  PhoneCallStowed = false

  -- Reset animations
  StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0)
  StopAnimTask(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0)
  
  if Phone.Open then
    PhoneAnimation(true)
  else
    PhoneAnimation(false)
  end
  
  print("[Phone] Call state has been reset")
end, false)

RegisterNetEvent("phone:startVoicemail", function(callid, callerNumber, isOfflineMode)
  print("[Voicemail] Client received startVoicemail event: " .. callid .. " from " .. callerNumber .. " offline: " .. tostring(isOfflineMode))

  if isOfflineMode then
    pendingVoicemail = { callid = callid, callerNumber = callerNumber, isOfflineMode = true }
  else
    startVoicemailUI(callid, callerNumber, isOfflineMode)
  end
end)

RegisterNetEvent("phone:callEnded", function(callid)
  if pendingVoicemail and pendingVoicemail.callid == callid then
    startVoicemailUI(pendingVoicemail.callid, pendingVoicemail.callerNumber, true)
    pendingVoicemail = nil
  end
end)

RegisterNUICallback("endVoicemailRecording", function(data, cb)
  print("[Voicemail] Client sending endVoicemailRecording: " .. data.callid .. " offline: " .. tostring(data.isOfflineMode))
  
  -- Reset call states to prevent being stuck
  calling = false
  onCall = nil
  
  -- Reset animation
  if Phone.Open then
    if IsPedInAnyVehicle(PlayerPedId(), true) then
      LoadAnimDict('anim@cellphone@in_car@ps', function()
        TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_call_to_text', 3.0, 3.0, -1, 50, 1.0, false, false, false)
      end)
    else
      LoadAnimDict('cellphone@', function()
        TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_call_to_text', 3.0, 3.0, -1, 50, 1.0, false, false, false)
      end)
    end
  else
    if IsPedInAnyVehicle(PlayerPedId(), true) then
      StopAnimTask(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0)
    else
      StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0)
    end
    PhoneAnimation(false)
  end
  
  Phone.API.TriggerServerEvent("phone:endVoicemailRecording", data.callid, data.audioUrl, data.duration, data.isOfflineMode, data.targetNumber, data.audioFormat)
  cb("OK")
end)

RegisterNetEvent("phone:voicemailAdded")
AddEventHandler("phone:voicemailAdded", function(voicemailData)
  print("[Voicemail] Received voicemailAdded event")
  SendNUIMessage({
    type = "voicemailAdded",
    data = voicemailData
  })
end)

RegisterNetEvent("phone:callEndedForVoicemail")
AddEventHandler("phone:callEndedForVoicemail", function(callid)
  if pendingVoicemail and pendingVoicemail.callid == callid then
    startVoicemailUI(pendingVoicemail.callid, pendingVoicemail.callerNumber, true)
    pendingVoicemail = nil
  end
end)

RegisterNUICallback("getVoicemails", function(data, cb)
  local voicemails = Phone.API.TriggerServerEvent("phone:getVoicemails")
  cb(voicemails)
end)

RegisterNUICallback("deleteVoicemail", function(data, cb)
  Phone.API.TriggerServerEvent("phone:deleteVoicemail", data.voicemailId)
  cb("OK")
end)

RegisterNUICallback("markVoicemailListened", function(data, cb)
  Phone.API.TriggerServerEvent("phone:markVoicemailListened", data.voicemailId)
  cb("OK")
end)