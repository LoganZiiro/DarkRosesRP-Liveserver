local saveUserLog = -1
MySQL.Async.store("UPDATE homelands_phones SET contacts=?, messages=?, accounts=?, gallery=?, mail=?, notes=?, apps=?, call_history=?, phone_position=? WHERE identifier=?"
  , function(storeId) saveUserLog = storeId end)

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

function DoesNumberExist(number)
  local p = promise.new()
  MySQL.Async.fetchScalar("SELECT COUNT(1) FROM homelands_phones WHERE phone_number=@number",
    {
      ["@number"] = formattedNumber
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
  MySQL.Async.fetchScalar("SELECT identifier FROM homelands_phones WHERE phone_number=@number", {
    ["@number"] = number
  }, function(identifier)
    p:resolve(identifier)
  end)
  return Citizen.Await(p)
end

function AddMissedCallOffline(identifier, callerNumber, timestamp, hidden)
  local p = promise.new()
  MySQL.Async.fetchAll("SELECT call_history FROM homelands_phones WHERE identifier=@identifier", {
    ["@identifier"] = identifier
  }, function(result)
    if #result > 0 then
      local callHistory = json.decode(result[1].call_history) or {}
      table.insert(callHistory, {
        id = #callHistory + 1,
        number = callerNumber,
        hidden = hidden,
        time = timestamp,
        missed = true,
        read = false
      })
      
      MySQL.Async.execute("UPDATE homelands_phones SET call_history=@call_history WHERE identifier=@identifier", {
        ["@call_history"] = json.encode(callHistory),
        ["@identifier"] = identifier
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

function SavePhone(phone, cb)
  local parameters = {
    json.encode(phone.contacts),
    json.encode(phone.messages),
    json.encode(phone.accounts),
    json.encode(phone.gallery),
    json.encode(phone.mail),
    json.encode(phone.notes),
    json.encode(phone.apps),
    json.encode(phone.callHistory),
    json.encode(phone.phonePosition),
    phone.identifier
  }

  MySQL.Async.execute(saveUserLog, parameters, function()
    print(('[^4Phone^7] Saved phone ^5"%s^7"'):format(phone.number))
    if cb then
      cb()
    end
  end)
end

function SavePhones()
  local phones = GetPhones()
  if #phones > 0 then
    for i = 1, #phones do
      local done = promise.new()
      local phone = phones[i]
      parameters = {
        json.encode(phone.contacts),
        json.encode(phone.messages),
        json.encode(phone.accounts),
        json.encode(phone.gallery),
        json.encode(phone.mail),
        json.encode(phone.notes),
        json.encode(phone.apps),
        json.encode(phone.callHistory),
        phone.identifier
      }

      MySQL.Async.execute(saveUserLog, parameters, function()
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

-- Balance System Functions
function GetPlayerBalance(identifier)
  local p = promise.new()
  MySQL.Async.fetchScalar("SELECT balance FROM homelands_phone_balances WHERE identifier=@identifier",
    {
      ["@identifier"] = identifier
    }, function(balance)
    if balance then
      p:resolve(tonumber(balance) or 0)
    else
      -- Create new balance record with starting balance
      MySQL.Async.execute("INSERT INTO homelands_phone_balances (identifier, balance) VALUES (@identifier, @balance)",
        {
          ["@identifier"] = identifier,
          ["@balance"] = Config.BalanceSystem.startingBalance
        }, function()
        p:resolve(Config.BalanceSystem.startingBalance)
      end)
    end
  end)
  return Citizen.Await(p)
end

function SetPlayerBalance(identifier, balance)
  MySQL.Async.execute("INSERT INTO homelands_phone_balances (identifier, balance) VALUES (@identifier, @balance) ON DUPLICATE KEY UPDATE balance = @balance",
    {
      ["@identifier"] = identifier,
      ["@balance"] = balance
    })
end

function DeductBalance(identifier, amount)
  local currentBalance = GetPlayerBalance(identifier)
  if currentBalance >= amount then
    SetPlayerBalance(identifier, currentBalance - amount)
    return true, currentBalance - amount
  end
  return false, currentBalance
end

function AddBalance(identifier, amount)
  local currentBalance = GetPlayerBalance(identifier)
  SetPlayerBalance(identifier, currentBalance + amount)
  return currentBalance + amount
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
