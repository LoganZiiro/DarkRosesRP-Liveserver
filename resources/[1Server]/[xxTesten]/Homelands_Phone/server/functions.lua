-- Handy-Daten (SIM-unabhaengig): Accounts, Galerie, Mail, Notizen, Apps, Position
local savePhoneQuery = -1
MySQL.Async.store("UPDATE homelands_phones SET accounts=?, gallery=?, mail=?, notes=?, apps=?, phone_position=? WHERE identifier=?"
  , function(storeId) savePhoneQuery = storeId end)

-- SIM-Daten: Kontakte, SMS, Anrufliste, Voicemails
local saveSimQuery = -1
MySQL.Async.store("UPDATE homelands_phone_sims SET contacts=?, messages=?, call_history=?, voicemails=? WHERE id=?"
  , function(storeId) saveSimQuery = storeId end)

function GetPlayerPhone(src)
  if not Phones[src] then
    return nil
  end

  return Phones[src]
end

function GenerateNumber()
  while true do
    Wait(1)
    local num1 = tostring(math.random(100, 900))
    local num2 = tostring(math.random(100, 900))
    local formattedNumber = Config.StartingDigits .. num1 .. num2
    if not DoesNumberExist(formattedNumber) then
      return formattedNumber
    end
  end
end

-- Standard-Kontakte (Leitstelle/Gewerbe) duerfen nicht in Gruppen oder Freigaben landen
function IsDefaultContactNumber(number)
  if not number then return false end
  number = tostring(number)
  for _, contact in ipairs(Config.DefaultContacts or {}) do
    if tostring(contact.number) == number then
      return true
    end
  end
  return false
end

function DoesNumberExist(number)
  local p = promise.new()
  MySQL.Async.fetchScalar("SELECT (SELECT COUNT(1) FROM homelands_phone_sims WHERE phone_number=@number) + (SELECT COUNT(1) FROM homelands_phones WHERE phone_number=@number)",
    {
      ["@number"] = number
    }, function(count)
    if count > 0 then
      p:resolve(true)
    else
      p:resolve(false)
    end
  end)
  return Citizen.Await(p)
end

function GetPlayerFromPhone(number)
  for k, v in pairs(Phones) do
    if v.number == number then
      return k
    end
  end
end

function GetPlayerFromIdentifier(identifier)
  for k, v in pairs(Phones) do
    if v.identifier == identifier then
      return k
    end
  end
end

function GetIdentifierFromPhone(number)
  local p = promise.new()
  MySQL.Async.fetchScalar("SELECT owner_identifier FROM homelands_phone_sims WHERE phone_number=@number", {
    ["@number"] = number
  }, function(identifier)
    p:resolve(identifier)
  end)
  return Citizen.Await(p)
end

-- Verpasster Anruf wird auf der SIM mit dieser Nummer gespeichert
-- (Besitzer offline oder SIM gerade nicht aktiv)
function AddMissedCallOffline(number, callerNumber, timestamp, hidden)
  local p = promise.new()
  MySQL.Async.fetchAll("SELECT id, call_history FROM homelands_phone_sims WHERE phone_number=@number", {
    ["@number"] = number
  }, function(result)
    if #result > 0 then
      local callHistory = result[1].call_history and json.decode(result[1].call_history) or {}
      table.insert(callHistory, {
        id = #callHistory + 1,
        number = callerNumber,
        hidden = hidden,
        time = timestamp,
        missed = true,
        read = false,
        duration = 0,
        cost = 0,
        outgoing = false
      })

      MySQL.Async.execute("UPDATE homelands_phone_sims SET call_history=@call_history WHERE id=@id", {
        ["@call_history"] = json.encode(callHistory),
        ["@id"] = result[1].id
      }, function()
        p:resolve(true)
      end)
    else
      p:resolve(false)
    end
  end)
  return Citizen.Await(p)
end

function GetPhones()
  local phones = {}
  for k, v in pairs(Phones) do
    phones[#phones + 1] = v
  end
  return phones
end

-- Speichert die Daten der aktiven SIM (Kontakte, SMS, Anrufliste, Voicemails)
function SaveActiveSim(phone, cb)
  if not phone.activeSimId then
    if cb then
      cb()
    end
    return
  end

  MySQL.Async.execute(saveSimQuery, {
    json.encode(phone.contacts),
    json.encode(phone.messages),
    json.encode(phone.callHistory),
    json.encode(phone.voicemails),
    phone.activeSimId
  }, function()
    if cb then
      cb()
    end
  end)
end

function SavePhone(phone, cb)
  local parameters = {
    json.encode(phone.accounts),
    json.encode(phone.gallery),
    json.encode(phone.mail),
    json.encode(phone.notes),
    json.encode(phone.apps),
    json.encode(phone.phonePosition),
    phone.identifier
  }

  MySQL.Async.execute(savePhoneQuery, parameters, function()
    SaveActiveSim(phone, function()
      print(('[^4Phone^7] Saved phone ^5"%s^7"'):format(tostring(phone.number or phone.identifier)))
      if cb then
        cb()
      end
    end)
  end)
end

function SavePhones()
  local phones = GetPhones()
  if #phones > 0 then
    for i = 1, #phones do
      local done = promise.new()
      SavePhone(phones[i], function()
        done:resolve()
      end)
      Citizen.Await(done)
    end

    print("[^4Phone^7] Saved All Phones")
  end
end

local function StartSync()
  CreateThread(function()
    while true do
      Wait(Config.SaveInterval * 60 * 1000)
      SavePhones()
    end
  end)
end

StartSync()

-- Balance System Functions (Guthaben liegt auf der SIM-Karte)
function GetSimBalance(simId)
  if not simId then
    return 0
  end

  local p = promise.new()
  MySQL.Async.fetchScalar("SELECT balance FROM homelands_phone_sims WHERE id=@id",
    {
      ["@id"] = simId
    }, function(balance)
    p:resolve(tonumber(balance) or 0)
  end)
  return Citizen.Await(p)
end

function SetSimBalance(simId, balance)
  MySQL.Async.execute("UPDATE homelands_phone_sims SET balance=@balance WHERE id=@id",
    {
      ["@id"] = simId,
      ["@balance"] = balance
    })

  -- In-Memory-Daten + Client des Besitzers aktualisieren (falls online)
  for src, phone in pairs(Phones) do
    for _, sim in pairs(phone.getSims()) do
      if sim.id == simId then
        phone.updateSimBalance(simId, balance)
        if phone.getActiveSimId() == simId then
          TriggerClientEvent("phone:updateBalance", src, balance)
        end
      end
    end
  end
end

function DeductSimBalance(simId, amount)
  if not simId then
    return false, 0
  end

  local currentBalance = GetSimBalance(simId)
  if currentBalance >= amount then
    SetSimBalance(simId, currentBalance - amount)
    return true, currentBalance - amount
  end
  return false, currentBalance
end

function AddSimBalance(simId, amount)
  if not simId then
    return 0
  end

  local currentBalance = GetSimBalance(simId)
  SetSimBalance(simId, currentBalance + amount)
  return currentBalance + amount
end

-- SIM-Karten Helper -----------------------------------------------------

-- Alle SIMs eines Spielers (leichte Liste fuer UI/Verwaltung)
function LoadPlayerSims(identifier)
  local p = promise.new()
  MySQL.Async.fetchAll("SELECT id, phone_number, balance, active FROM homelands_phone_sims WHERE owner_identifier=@identifier ORDER BY id ASC", {
    ["@identifier"] = identifier
  }, function(result)
    local sims = {}
    for _, row in ipairs(result) do
      sims[#sims + 1] = {
        id = row.id,
        number = row.phone_number,
        balance = tonumber(row.balance) or 0,
        active = (row.active == 1 or row.active == true)
      }
    end
    p:resolve(sims)
  end)
  return Citizen.Await(p)
end

-- Komplette SIM-Zeile inkl. Kontakte/SMS/Anrufliste/Voicemails
function LoadSimRow(simId)
  local p = promise.new()
  MySQL.Async.fetchAll("SELECT * FROM homelands_phone_sims WHERE id=@id", {
    ["@id"] = simId
  }, function(result)
    p:resolve(result[1])
  end)
  return Citizen.Await(p)
end

-- Neue SIM mit frischer Nummer + Startguthaben anlegen
function CreateSimForPlayer(identifier, credit)
  local number = GenerateNumber()
  local p = promise.new()
  MySQL.Async.insert("INSERT INTO homelands_phone_sims (owner_identifier, phone_number, balance) VALUES (@identifier, @number, @balance)", {
    ["@identifier"] = identifier,
    ["@number"] = number,
    ["@balance"] = credit
  }, function(insertId)
    p:resolve(insertId)
  end)
  local simId = Citizen.Await(p)
  return simId, number
end

-- homelands_phones.phone_number synchron halten (fuer externe Ressourcen)
function SyncPhoneNumberColumn(phone)
  MySQL.Async.execute("UPDATE homelands_phones SET phone_number=@number WHERE identifier=@identifier", {
    ["@number"] = phone.number or '',
    ["@identifier"] = phone.identifier
  })
end

-- SIM aktivieren: aktuelle SIM-Daten sichern, Flags umsetzen, neue Daten laden
function ActivateSim(phone, simId)
  local saved = promise.new()
  SaveActiveSim(phone, function()
    saved:resolve()
  end)
  Citizen.Await(saved)

  local deactivated = promise.new()
  MySQL.Async.execute("UPDATE homelands_phone_sims SET active=0 WHERE owner_identifier=@identifier", {
    ["@identifier"] = phone.identifier
  }, function()
    deactivated:resolve()
  end)
  Citizen.Await(deactivated)

  local activated = promise.new()
  MySQL.Async.execute("UPDATE homelands_phone_sims SET active=1 WHERE id=@id AND owner_identifier=@identifier", {
    ["@id"] = simId,
    ["@identifier"] = phone.identifier
  }, function()
    activated:resolve()
  end)
  Citizen.Await(activated)

  local row = LoadSimRow(simId)
  if not row then
    return false
  end

  phone.setActiveSimData(row)
  SyncPhoneNumberColumn(phone)

  -- Offline empfangene Nachrichten beim Absender als zugestellt markieren (✓✓)
  if AckPendingDeliveries then
    AckPendingDeliveries(phone)
  end

  return true
end

function IsNumberFree(number)
  if not Config.BalanceSystem.enabled then
    return true
  end
  
  for _, freeNum in ipairs(Config.BalanceSystem.freeNumbers) do
    if number == freeNum then
      return true
    end
  end
  
  -- Check if it's a job number from default contacts
  for _, contact in ipairs(Config.DefaultContacts) do
    if number == contact.number then
      return true
    end
  end
  
  return false
end
