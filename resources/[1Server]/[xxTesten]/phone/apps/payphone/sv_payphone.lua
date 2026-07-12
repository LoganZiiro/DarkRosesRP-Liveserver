-- Telefonzellen (Payphones) - Serverseite
-- Nutzt die bestehende Call-Infrastruktur aus apps/phone/sv_phone.lua
-- (globale Tabellen Calls/CallID/CallTimers sowie StartCallBilling/FinishCallBilling).

if not Config.Payphone or not Config.Payphone.enabled then
  return
end

Payphones = {}      -- [id] = { id, number, coords, credit }
PayphoneCalls = {}  -- [callid] = { fromSrc, fromBoxId, toBoxId, toSrc, callerSrc, answeredBy, connected, free }

local payphoneSessions = {} -- [src] = { boxId, callid }
local boxUser = {}          -- [boxId] = src (Spieler, der die Zelle gerade benutzt)
local boxRinging = {}       -- [boxId] = callid (Zelle klingelt gerade)

-- ========== Bargeld ==========

local function getCash(src)
  if Config.UsingESX then
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and (tonumber(xPlayer.getMoney()) or 0) or 0
  elseif Config.UsingQB then
    local player = QBCore.Functions.GetPlayer(src)
    return player and (tonumber(player.PlayerData.money['cash']) or 0) or 0
  end
  return 0
end

local function removeCash(src, amount)
  if Config.UsingESX then
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then xPlayer.removeMoney(amount, 'Telefonzelle') end
  elseif Config.UsingQB then
    local player = QBCore.Functions.GetPlayer(src)
    if player then player.Functions.RemoveMoney('cash', amount, 'payphone') end
  end
end

local function addCash(src, amount)
  if Config.UsingESX then
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then xPlayer.addMoney(amount, 'Telefonzelle') end
  elseif Config.UsingQB then
    local player = QBCore.Functions.GetPlayer(src)
    if player then player.Functions.AddMoney('cash', amount, 'payphone') end
  end
end

-- ========== Laden / Anlegen ==========

local function payphoneNumberExists(number)
  local p = promise.new()
  MySQL.Async.fetchScalar(
    "SELECT (SELECT COUNT(1) FROM homelands_phones WHERE phone_number=@number) + (SELECT COUNT(1) FROM homelands_payphones WHERE phone_number=@number)",
    { ["@number"] = number },
    function(count)
      p:resolve((tonumber(count) or 0) > 0)
    end
  )
  return Citizen.Await(p)
end

local function generatePayphoneNumber()
  while true do
    local number = Config.Payphone.startingDigits
      .. tostring(math.random(100, 999))
      .. tostring(math.random(100, 999))
    if not payphoneNumberExists(number) then
      return number
    end
    Wait(0)
  end
end

CreateThread(function()
  local p = promise.new()
  MySQL.Async.fetchAll("SELECT * FROM homelands_payphones", {}, function(rows)
    p:resolve(rows or {})
  end)
  local rows = Citizen.Await(p)
  for _, row in ipairs(rows) do
    Payphones[row.id] = {
      id = row.id,
      number = tostring(row.phone_number),
      coords = vector3(row.x + 0.0, row.y + 0.0, row.z + 0.0),
      credit = tonumber(row.credit) or 0
    }
  end
  print(('[^4Phone^7] %d Telefonzellen geladen'):format(#rows))
end)

-- Das eingeworfene Geld haengt an der Zelle (nicht an der Session) und wird gespeichert
local function saveBoxCredit(box)
  MySQL.Async.execute("UPDATE homelands_payphones SET credit=@credit WHERE id=@id", {
    ["@credit"] = box.credit,
    ["@id"] = box.id
  })
end

local function getPayphoneByCoords(coords)
  for _, box in pairs(Payphones) do
    if #(box.coords - coords) < 1.0 then
      return box
    end
  end
  return nil
end

local function createPayphone(coords)
  local number = generatePayphoneNumber()
  local p = promise.new()
  MySQL.Async.insert("INSERT INTO homelands_payphones (phone_number, x, y, z) VALUES (@number, @x, @y, @z)", {
    ["@number"] = number,
    ["@x"] = coords.x,
    ["@y"] = coords.y,
    ["@z"] = coords.z
  }, function(id)
    p:resolve(id)
  end)
  local id = Citizen.Await(p)
  Payphones[id] = { id = id, number = number, coords = coords, credit = 0 }
  print(('[^4Phone^7] Neue Telefonzelle ^5"%s"^7 angelegt'):format(number))
  return Payphones[id]
end

-- Kostenlose Nummern (Notruf etc.) - unabhaengig davon, ob das Handy-Balance-System aktiv ist
local function isFreeNumber(number)
  for _, freeNum in ipairs(Config.BalanceSystem.freeNumbers or {}) do
    if number == freeNum then return true end
  end
  for _, contact in ipairs(Config.DefaultContacts or {}) do
    if number == contact.number then return true end
  end
  return false
end

-- Wird auch von apps/phone/sv_phone.lua benutzt, um Zellen-Nummern zu erkennen
function IsPayphoneNumber(number)
  number = tostring(number)
  for _, box in pairs(Payphones) do
    if box.number == number then
      return box
    end
  end
  return nil
end

-- ========== Voice ==========

local function connectVoice(a, b, callid)
  if Config.VOIP == 'yaca' then
    exports["yaca-voice"]:callPlayer(a, b, true)
  elseif Config.VOIP:match('salt') then
    exports[Config.VOIP]:AddPlayerToCall(callid, a)
    exports[Config.VOIP]:AddPlayerToCall(callid, b)
  end
  -- pma-voice/mumblevoip laufen clientseitig (phone:answerCall / payphone:connected)
end

local function disconnectVoice(src, callid)
  if Config.VOIP == 'yaca' then
    exports["yaca-voice"]:callPlayer(src, src, false)
  elseif Config.VOIP:match('salt') then
    exports[Config.VOIP]:RemovePlayerFromCall(callid, src)
  end
end

-- ========== Klingeln (Sound in der Naehe der Zelle) ==========

local function setRinging(box, callid)
  boxRinging[box.id] = callid
  TriggerClientEvent("payphone:ring", -1, box.id, { x = box.coords.x, y = box.coords.y, z = box.coords.z }, true)
end

local function stopRinging(boxId)
  if not boxRinging[boxId] then return end
  boxRinging[boxId] = nil
  TriggerClientEvent("payphone:ring", -1, boxId, nil, false)
end

-- ========== Abrechnung (Muenzguthaben der Zelle) ==========

local function startCreditBilling(callid)
  local pc = PayphoneCalls[callid]
  if not pc or pc.free or not pc.fromSrc then return end

  CreateThread(function()
    local src = pc.fromSrc
    local box = Payphones[pc.fromBoxId]
    while true do
      local current = PayphoneCalls[callid]
      if not current or not current.connected or not box then break end

      if box.credit < Config.Payphone.costPerMinute then
        PayphoneEndCall(src, callid, false, 'nocredit')
        break
      end

      box.credit = box.credit - Config.Payphone.costPerMinute
      saveBoxCredit(box)
      TriggerClientEvent("payphone:updateCredit", src, box.credit)

      Wait(60000)
    end
  end)
end

-- ========== Anruf-Lebenszyklus ==========

function PayphoneEndCall(src, callid, missed, reason)
  local pc = PayphoneCalls[callid]
  local call = Calls[callid]
  if not pc then return end

  local wasConnected = pc.connected == true
  PayphoneCalls[callid] = nil
  Calls[callid] = nil

  -- Klingeln stoppen, falls die Ziel-Zelle noch klingelt
  if pc.toBoxId and boxRinging[pc.toBoxId] == callid then
    stopRinging(pc.toBoxId)
  end

  -- Klingelndes Handy: Sound fuer Umstehende beenden (apps/phone)
  if StopNearbyRingForCall then
    StopNearbyRingForCall(callid)
  end

  -- Gespraechsdauer + bisherige Handy-Kosten fuer die Anrufliste
  -- (vor FinishCallBilling berechnen, das raeumt den Timer weg)
  local duration = 0
  if wasConnected and pc.connectedAt then
    duration = os.time() - pc.connectedAt
  end
  local phoneCost = (duration > 0 and GetCallCost) and GetCallCost(callid) or 0

  -- Handy-Minutenabrechnung abschliessen (falls ein Handy die Zelle angerufen hat)
  if FinishCallBilling then
    FinishCallBilling(callid)
  end

  -- Beteiligte an Telefonzellen benachrichtigen
  local users = {}
  if pc.fromSrc then users[#users + 1] = pc.fromSrc end
  if pc.answeredBy then users[#users + 1] = pc.answeredBy end

  for _, u in ipairs(users) do
    if wasConnected then
      disconnectVoice(u, callid)
    end
    local s = payphoneSessions[u]
    if s then s.callid = nil end
    local ubox = s and Payphones[s.boxId] or nil
    TriggerClientEvent("payphone:callEnded", u, reason or 'ended', ubox and ubox.credit or nil)
  end

  -- Steht jemand mit offenem UI an der (noch nicht abgehobenen) Ziel-Zelle,
  -- soll sein Display ebenfalls zurueckgesetzt werden
  if pc.toBoxId and not pc.answeredBy then
    local watcher = boxUser[pc.toBoxId]
    if watcher then
      local wbox = Payphones[pc.toBoxId]
      TriggerClientEvent("payphone:callEnded", watcher, 'ended', wbox and wbox.credit or nil)
    end
  end

  -- Beteiligte Handys benachrichtigen + Anrufliste pflegen
  if pc.callerSrc then -- Handy hat die Zelle angerufen
    if wasConnected then disconnectVoice(pc.callerSrc, callid) end
    TriggerClientEvent("phone:endCall", pc.callerSrc, callid)
    local callerPhone = GetPlayerPhone(pc.callerSrc)
    if callerPhone and call then
      callerPhone.addToCallhistory(call.to, os.time(), false, false, true, duration, phoneCost, true)
    end
  end

  if pc.toSrc then -- die Zelle hat ein Handy angerufen
    if wasConnected then disconnectVoice(pc.toSrc, callid) end
    TriggerClientEvent("phone:endCall", pc.toSrc, callid)
    local targetPhone = GetPlayerPhone(pc.toSrc)
    if targetPhone and call then
      targetPhone.addToCallhistory(call.started, os.time(), not wasConnected, false, wasConnected, duration, 0, false)
    end
  end
end

-- Handy-Nutzer nimmt einen Anruf an, der von einer Telefonzelle kommt
function PayphoneAnswerFromMobile(src, callid)
  local pc = PayphoneCalls[callid]
  if not pc or pc.connected then return end
  if pc.toSrc ~= src then return end

  pc.connected = true
  pc.connectedAt = os.time()

  TriggerClientEvent("phone:answerCall", src, callid)
  connectVoice(src, pc.fromSrc, callid)
  TriggerClientEvent("payphone:connected", pc.fromSrc, callid)

  startCreditBilling(callid)
end

-- Handy ruft eine Telefonzellen-Nummer an (Hook aus phone:call)
function PayphoneStartIncoming(callerSrc, callerPhone, number)
  local box = IsPayphoneNumber(number)
  if not box then return false end

  -- Zelle besetzt oder klingelt bereits
  if boxUser[box.id] or boxRinging[box.id] then
    TriggerClientEvent("phone:notify", callerSrc, {
      title = "Phone",
      description = Locales.payphoneBusy or "Besetzt.",
      type = "error"
    })
    TriggerClientEvent("phone:endCall", callerSrc, -1)
    return true
  end

  CallID = CallID + 1
  local callid = CallID
  Calls[callid] = { started = callerPhone.getNumber(), to = number, payphone = true }
  PayphoneCalls[callid] = { callerSrc = callerSrc, toBoxId = box.id }

  TriggerClientEvent("phone:call", callerSrc, {
    app = "phone",
    title = callerPhone.findContact(number).name,
    incoming = false,
    CallID = callid
  })

  setRinging(box, callid)

  SetTimeout(Config.Payphone.ringTimeout * 1000, function()
    local pc = PayphoneCalls[callid]
    if pc and not pc.connected then
      PayphoneEndCall(nil, callid, true, 'noanswer')
    end
  end)

  return true
end

-- ========== Sessions ==========

local function closeSession(src)
  local s = payphoneSessions[src]
  if not s then return 0 end

  if s.callid then
    PayphoneEndCall(src, s.callid, false, 'ended')
  end

  -- Restguthaben: bleibt normalerweise in der Zelle gespeichert;
  -- bei refundRemaining=true bekommt der Spieler es beim Verlassen zurueck
  local refunded = 0
  local box = Payphones[s.boxId]
  if Config.Payphone.refundRemaining and box and box.credit > 0 then
    refunded = box.credit
    box.credit = 0
    saveBoxCredit(box)
    addCash(src, refunded)
  end

  if boxUser[s.boxId] == src then
    boxUser[s.boxId] = nil
  end
  payphoneSessions[src] = nil

  return refunded
end

-- ========== Events ==========

Phone.API.RegisterServerEvent("payphone:open", function(src, pos)
  if type(pos) ~= "table" then return nil end
  local coords = vector3(tonumber(pos.x) or 0.0, tonumber(pos.y) or 0.0, tonumber(pos.z) or 0.0)

  -- Spieler muss wirklich an der Zelle stehen
  local ped = GetPlayerPed(src)
  if not ped or ped == 0 or #(GetEntityCoords(ped) - coords) > 10.0 then
    return nil
  end

  local box = getPayphoneByCoords(coords)
  if not box then
    box = createPayphone(coords)
  end

  if boxUser[box.id] and boxUser[box.id] ~= src then
    return { busy = true }
  end

  -- alte Session an einer anderen Zelle aufraeumen
  local old = payphoneSessions[src]
  if old and old.boxId ~= box.id then
    closeSession(src)
  end

  if not payphoneSessions[src] then
    payphoneSessions[src] = { boxId = box.id, callid = nil }
  end
  boxUser[box.id] = src

  return {
    number = box.number,
    credit = box.credit,
    incoming = boxRinging[box.id] ~= nil
  }
end)

Phone.API.RegisterServerEvent("payphone:close", function(src)
  return { refunded = closeSession(src) }
end)

Phone.API.RegisterServerEvent("payphone:insertMoney", function(src, amount)
  local s = payphoneSessions[src]
  amount = math.floor(tonumber(amount) or 0)
  if not s or amount <= 0 then return { error = 'invalid' } end

  local box = Payphones[s.boxId]
  if not box then return { error = 'invalid' } end

  local allowed = false
  for _, v in ipairs(Config.Payphone.insertAmounts) do
    if v == amount then
      allowed = true
      break
    end
  end
  if not allowed then return { error = 'invalid', credit = box.credit } end

  if box.credit + amount > Config.Payphone.maxCredit then
    return { error = 'max', credit = box.credit }
  end

  if getCash(src) < amount then
    return { error = 'nocash', credit = box.credit }
  end

  removeCash(src, amount)
  box.credit = box.credit + amount
  saveBoxCredit(box)

  return { credit = box.credit }
end)

Phone.API.RegisterServerEvent("payphone:call", function(src, number)
  local s = payphoneSessions[src]
  if not s then return { error = 'nosession' } end
  if s.callid then return { error = 'oncall' } end

  local box = Payphones[s.boxId]
  if not box then return { error = 'nosession' } end

  number = tostring(number or ""):gsub("%s", "")
  if #number < 2 then return { error = 'invalid' } end
  if number == box.number then return { error = 'self' } end

  local free = isFreeNumber(number)
  if not free and box.credit < Config.Payphone.costPerMinute then
    return { error = 'nocredit' }
  end

  local targetBox = IsPayphoneNumber(number)
  local targetSrc = nil

  if targetBox then
    if boxUser[targetBox.id] or boxRinging[targetBox.id] then
      return { error = 'busy' }
    end
  else
    targetSrc = GetPlayerFromPhone(number)
    if not targetSrc then
      return { error = 'unavailable' }
    end
  end

  CallID = CallID + 1
  local callid = CallID
  Calls[callid] = { started = box.number, to = number, payphone = true }
  PayphoneCalls[callid] = { fromSrc = src, fromBoxId = box.id, free = free }
  s.callid = callid

  if targetBox then
    PayphoneCalls[callid].toBoxId = targetBox.id
    setRinging(targetBox, callid)
  else
    PayphoneCalls[callid].toSrc = targetSrc
    local targetPhone = GetPlayerPhone(targetSrc)
    TriggerClientEvent("phone:call", targetSrc, {
      app = "phone",
      title = targetPhone.findContact(box.number).name,
      incoming = true,
      CallID = callid
    })
  end

  SetTimeout(Config.Payphone.ringTimeout * 1000, function()
    local pc = PayphoneCalls[callid]
    if pc and not pc.connected then
      PayphoneEndCall(src, callid, true, 'noanswer')
    end
  end)

  return { ok = true, callid = callid, free = free }
end)

-- Klingelnde Zelle abheben
Phone.API.RegisterServerEvent("payphone:answer", function(src)
  local s = payphoneSessions[src]
  if not s then return { error = 'nosession' } end

  local callid = boxRinging[s.boxId]
  if not callid then return { error = 'noring' } end

  local pc = PayphoneCalls[callid]
  if not pc then
    boxRinging[s.boxId] = nil
    return { error = 'noring' }
  end

  stopRinging(s.boxId)

  pc.connected = true
  pc.connectedAt = os.time()
  pc.answeredBy = src
  s.callid = callid

  local otherSrc = pc.fromSrc or pc.callerSrc
  connectVoice(src, otherSrc, callid)

  if pc.callerSrc then
    -- Handy-Anrufer: dessen UI verbinden + normale Minutenabrechnung (Handy-Guthaben)
    TriggerClientEvent("phone:answerCall", pc.callerSrc, callid)
    if StartCallBilling and Calls[callid] then
      StartCallBilling(callid, Calls[callid])
    end
  end

  if pc.fromSrc then
    -- Zelle-zu-Zelle: Anrufer-Zelle verbinden + Muenzguthaben-Abrechnung
    TriggerClientEvent("payphone:connected", pc.fromSrc, callid)
    startCreditBilling(callid)
  end

  TriggerClientEvent("payphone:connected", src, callid)

  return { ok = true }
end)

Phone.API.RegisterServerEvent("payphone:hangup", function(src)
  local s = payphoneSessions[src]
  if not s then return end

  local callid = s.callid or boxRinging[s.boxId]
  if callid then
    PayphoneEndCall(src, callid, false, 'ended')
  end
end)

Phone.API.RegisterServerEvent("payphone:toggleSpeaker", function(src, state)
  local s = payphoneSessions[src]
  if not s then return end

  if Config.VOIP == 'yaca' then
    TriggerEvent('server:yaca:enablePhoneSpeaker', src, state == true)
  elseif Config.VOIP:match('salt') then
    if exports[Config.VOIP].SetPlayerSpeakerphone then
      exports[Config.VOIP]:SetPlayerSpeakerphone(src, state == true)
    end
  end
end)

AddEventHandler('playerDropped', function()
  local src = source
  local s = payphoneSessions[src]
  if s then
    if s.callid then
      PayphoneEndCall(src, s.callid, false, 'ended')
    end
    if boxUser[s.boxId] == src then
      boxUser[s.boxId] = nil
    end
    payphoneSessions[src] = nil
  end
end)
