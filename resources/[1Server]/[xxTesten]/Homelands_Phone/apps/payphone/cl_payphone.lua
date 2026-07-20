-- Telefonzellen (Payphones) - Clientseite
-- ox_target auf den Props oeffnet ein eigenes Retro-UI (web/src/components/Payphone.tsx)

if not Config.Payphone or not Config.Payphone.enabled then
  return
end

PayphoneActive = false -- global: blockiert u.a. OpenPhone (client/functions.lua)

local currentBox = nil -- { coords }
local onPayphoneCall = false

-- ========== Animation ==========

local function StartPayphoneAnim()
  LoadAnimDict('cellphone@', function()
    TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_call_listen_base', 3.0, 3.0, -1, 49, 0, false, false, false)
  end)
end

local function StopPayphoneAnim()
  StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_call_listen_base', 3.0)
end

-- ========== Oeffnen / Schliessen ==========

function ClosePayphone(sendNui)
  if not PayphoneActive then return end

  PayphoneActive = false
  SetNuiFocus(false, false)
  SetNuiFocusKeepInput(false)

  if sendNui then
    SendNUIMessage({ type = "payphone:close" })
  end

  Phone.API.TriggerServerEvent("payphone:close")

  StopPayphoneAnim()
  onPayphoneCall = false
  currentBox = nil
end

function OpenPayphone(entity)
  if PayphoneActive then return end

  -- kein Zellen-Telefonat, wenn bereits mit dem Handy telefoniert wird
  if onCall or calling then
    Notify({ app = "phone", title = "Telefonzelle", content = Locales.payphoneOwnCall or "Du telefonierst bereits." })
    return
  end

  if Phone.Open then
    ClosePhone(true)
  end

  local coords = GetEntityCoords(entity)
  local result = Phone.API.TriggerServerEvent("payphone:open", { x = coords.x, y = coords.y, z = coords.z })

  if not result then return end

  if result.busy then
    Notify({ app = "phone", title = "Telefonzelle", content = Locales.payphoneInUse or "Diese Telefonzelle wird gerade benutzt." })
    return
  end

  PayphoneActive = true
  currentBox = { coords = coords }

  TaskTurnPedToFaceEntity(PlayerPedId(), entity, 800)

  -- ox_target raeumt nach onSelect seinen eigenen NUI-Fokus/Keep-Input auf,
  -- deshalb kurz warten und den Fokus danach selbst setzen
  Wait(150)
  SetNuiFocus(true, true)
  SetNuiFocusKeepInput(true)

  SendNUIMessage({
    type = "payphone:open",
    data = {
      number = result.number,
      credit = result.credit,
      incoming = result.incoming,
      currency = Config.Payphone.currency,
      costPerMinute = Config.Payphone.costPerMinute,
      insertAmounts = Config.Payphone.insertAmounts,
      maxCredit = Config.Payphone.maxCredit,
      refund = Config.Payphone.refundRemaining
    }
  })

  -- Game-Input blockieren, solange das UI offen ist (nur Push-to-Talk bleibt aktiv,
  -- damit man waehrend des Gespraechs reden kann)
  CreateThread(function()
    while PayphoneActive do
      DisableAllControlActions(0)
      DisableAllControlActions(2)
      EnableControlAction(0, 249, true) -- Push to Talk
      Wait(0)
    end
  end)

  -- Distanz-/Todes-Check + Fokus-Wachhund (falls ox_target den Fokus wegnimmt)
  CreateThread(function()
    while PayphoneActive and currentBox do
      Wait(500)
      local ped = PlayerPedId()
      if #(GetEntityCoords(ped) - currentBox.coords) > Config.Payphone.maxUseDistance or IsEntityDead(ped) then
        ClosePayphone(true)
        break
      end
      if PayphoneActive and not IsNuiFocused() then
        SetNuiFocus(true, true)
        SetNuiFocusKeepInput(true)
      end
    end
  end)
end

-- ========== ox_target ==========

CreateThread(function()
  while GetResourceState('ox_target') ~= 'started' do
    Wait(500)
  end

  exports.ox_target:addModel(Config.Payphone.props, {
    {
      name = 'payphone_use',
      icon = 'fa-solid fa-phone-volume',
      label = Locales.payphoneUse or 'Telefonzelle benutzen',
      distance = Config.Payphone.targetDistance,
      onSelect = function(data)
        -- eigener Thread, da OpenPayphone auf eine Server-Antwort wartet (Citizen.Await)
        CreateThread(function()
          OpenPayphone(data.entity)
        end)
      end
    }
  })
end)

-- ========== NUI Callbacks ==========

RegisterNUICallback("payphone:insertMoney", function(data, cb)
  cb(Phone.API.TriggerServerEvent("payphone:insertMoney", tonumber(data.amount)))
end)

RegisterNUICallback("payphone:call", function(data, cb)
  cb(Phone.API.TriggerServerEvent("payphone:call", tostring(data.number)))
end)

RegisterNUICallback("payphone:hangup", function(data, cb)
  Phone.API.TriggerServerEvent("payphone:hangup")
  cb("OK")
end)

RegisterNUICallback("payphone:answer", function(data, cb)
  cb(Phone.API.TriggerServerEvent("payphone:answer"))
end)

RegisterNUICallback("payphone:toggleSpeaker", function(data, cb)
  Phone.API.TriggerServerEvent("payphone:toggleSpeaker", data.state == true)
  cb("OK")
end)

RegisterNUICallback("payphone:close", function(data, cb)
  ClosePayphone(false)
  cb("OK")
end)

-- ========== Server Events ==========

RegisterNetEvent("payphone:connected", function(callid)
  onPayphoneCall = true
  StartPayphoneAnim()

  -- pma-voice/mumblevoip verbinden clientseitig
  if Config.VOIP ~= 'yaca' and not Config.VOIP:match('salt') then
    exports[Config.VOIP]:addPlayerToCall(callid)
  end

  SendNUIMessage({ type = "payphone:connected" })
end)

RegisterNetEvent("payphone:callEnded", function(reason, credit)
  if onPayphoneCall then
    if Config.VOIP ~= 'yaca' and not Config.VOIP:match('salt') then
      exports[Config.VOIP]:removePlayerFromCall()
    end
  end

  onPayphoneCall = false
  StopPayphoneAnim()

  SendNUIMessage({ type = "payphone:callEnded", reason = reason, credit = credit })
end)

RegisterNetEvent("payphone:updateCredit", function(credit)
  SendNUIMessage({ type = "payphone:updateCredit", credit = credit })
end)

-- Klingelnde Zelle: Glocke fuer Spieler in der Naehe (Lautstaerke nach Entfernung)
local activeRings = {}

RegisterNetEvent("payphone:ring", function(boxId, coords, state)
  if not state then
    activeRings[boxId] = nil
    SendNUIMessage({ type = "payphone:ringSound", id = boxId, state = false })
    return
  end

  if activeRings[boxId] then return end
  activeRings[boxId] = true

  local ringCoords = vector3(coords.x, coords.y, coords.z)

  CreateThread(function()
    local maxDist = Config.Payphone.ringDistance
    local audible = false
    local started = GetGameTimer()

    while activeRings[boxId] do
      -- Sicherheitsnetz: nie laenger als 60s klingeln
      if GetGameTimer() - started > 60000 then
        activeRings[boxId] = nil
        break
      end

      local dist = #(GetEntityCoords(PlayerPedId()) - ringCoords)
      if dist <= maxDist then
        local vol = 1.0 - (dist / maxDist)
        SendNUIMessage({ type = "payphone:ringSound", id = boxId, state = true, volume = vol })
        audible = true
      elseif audible then
        SendNUIMessage({ type = "payphone:ringSound", id = boxId, state = false })
        audible = false
      end

      Wait(400)
    end

    if audible then
      SendNUIMessage({ type = "payphone:ringSound", id = boxId, state = false })
    end
  end)
end)
