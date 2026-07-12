Phones = {}

CreateThread(function()
  if GetCurrentResourceName() ~= 'phone' then
    print(('[^4Phone^7] ^1Please rename resource ^7%s^1 to ^7phone^7'):format(GetCurrentResourceName()))
  end
end)

if Config.MultiCharacterSupport then
  if Config.UsingESX then
    AddEventHandler(Events.onLogout, function(src)
      local phone = GetPlayerPhone(src)

      if phone then
        SavePhone(phone, function()
          Phones[src] = nil
        end)
      end
    end)
  elseif Config.UsingQB then
    Phone.API.RegisterServerEvent('phone:unload', function(src)
      local phone = GetPlayerPhone(src)

      if phone then
        SavePhone(phone, function()
          Phones[src] = nil
        end)
      end
    end)
  end
end

Phone.API.RegisterServerEvent("loadPhone", function(source)
  if not Phones[source] then
    local identifier = GetUserLicense(source)

    if Config.MultiCharacterSupport then
      if Config.UsingESX then
        local xPlayer = ESX.GetPlayerFromId(source)
        identifier = xPlayer.getIdentifier()
      elseif Config.UsingQB then
        local player = QBCore.Functions.GetPlayer(source)
        identifier = player.PlayerData.citizenid
      end
    end

    local p = promise.new()
    MySQL.Async.fetchAll("SELECT * FROM homelands_phones WHERE identifier=@identifier", {
      ["@identifier"] = identifier
    }, function(result)
      if #result > 0 then
        p:resolve(result[1])
      else
        p:resolve(nil)
      end
    end)

    local phoneData = Citizen.Await(p)

    if phoneData then
      -- Kontakte/SMS/Anrufliste/Voicemails + Nummer kommen von der aktiven SIM
      Phones[source] = CreatePhone(
        source,
        identifier,
        nil,
        phoneData.avatar,
        nil,
        nil,
        phoneData.accounts,
        phoneData.mail,
        phoneData.notes,
        phoneData.apps,
        phoneData.gallery,
        nil,
        phoneData.phone_position,
        nil
      )
    else
      -- Prepaid: keine automatische Nummer mehr - Nummer gibt es erst mit SIM-Karte
      local createdInDb = promise.new()
      MySQL.Async.execute("INSERT INTO homelands_phones (identifier) VALUES (@identifier)",
        {
          ["@identifier"] = identifier
        }, function()
        createdInDb:resolve()
      end)
      Citizen.Await(createdInDb)
      Phones[source] = CreatePhone(source, identifier, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil)
    end

    -- SIM-Karten des Spielers laden und aktive SIM einlegen
    local sims = LoadPlayerSims(identifier)
    Phones[source].setSims(sims)

    local activeSim = nil
    for _, sim in ipairs(sims) do
      if sim.active then
        activeSim = sim
        break
      end
    end

    -- Falls SIMs vorhanden, aber keine aktiv (sollte nicht passieren): erste aktivieren
    if not activeSim and #sims > 0 then
      ActivateSim(Phones[source], sims[1].id)
    elseif activeSim then
      local simRow = LoadSimRow(activeSim.id)
      if simRow then
        Phones[source].setActiveSimData(simRow)
      end
    end

    -- Legacy-Spalte synchron halten (externe Ressourcen lesen ggf. homelands_phones)
    SyncPhoneNumberColumn(Phones[source])

    -- Offline empfangene Nachrichten beim Absender als zugestellt markieren (✓✓)
    if AckPendingDeliveries then
      AckPendingDeliveries(Phones[source])
    end

    print(('[^4Phone^7] Phone Loaded ^5"%s^7"'):format(tostring(Phones[source].number or 'Keine SIM')))

    -- Get and send balance if balance system is enabled
    local balance = nil
    if Config.BalanceSystem.enabled then
      balance = Phones[source].getSimBalance()
    end
    
    -- Send phone position to client
    TriggerClientEvent("phone:setPosition", source, Phones[source].getPhonePosition())
    
    TriggerClientEvent("phone:loaded", source, Phones[source], balance)
  end
end)

Phone.API.RegisterServerEvent('phone:syncSettings', function(source, settings)
  local phone = GetPlayerPhone(source)
  if phone then
    phone.setSettings(settings)
    -- Update phone position if provided in settings
    if settings and settings.uiPosition then
      local currentScale = tonumber(settings.uiScale) or tonumber(phone.getPhonePosition().scale) or 1.0
      phone.setPhonePosition({x = settings.uiPosition.x, y = settings.uiPosition.y, z = 0, rx = 0, ry = 0, rz = 0, scale = currentScale})
    end
  end
end)

Phone.API.RegisterServerEvent('phone:updatePosition', function(source, position)
  local phone = GetPlayerPhone(source)
  if phone and position then
    local currentScale = tonumber(phone.getPhonePosition().scale) or 1.0
    phone.setPhonePosition({x = position.x, y = position.y, z = 0, rx = 0, ry = 0, rz = 0, scale = currentScale})
    -- Save immediately to database
    SavePhone(phone)
  end
end)

Phone.API.RegisterServerEvent('phone:updateScale', function(source, scale)
  local phone = GetPlayerPhone(source)
  scale = tonumber(scale)
  if phone and scale and scale > 0 then
    local position = phone.getPhonePosition()
    position.scale = scale
    phone.setPhonePosition(position)
    -- Save immediately to database
    SavePhone(phone)
  end
end)

function GetPlayerName(source)
  local firstName = "Unknown"
  local lastName = "Player"
  
  if Config.UsingESX then
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
      local identifier = xPlayer.getIdentifier()
      
      -- Query database for player name
      local p = promise.new()
      MySQL.Async.fetchAll("SELECT firstname, lastname FROM users WHERE identifier = @identifier", {
        ["@identifier"] = identifier
      }, function(result)
        if result[1] then
          firstName = result[1].firstname or "Unknown"
          lastName = result[1].lastname or "Player"
        end
        p:resolve()
      end)
      Citizen.Await(p)
    end
  elseif Config.UsingQB then
    local player = QBCore.Functions.GetPlayer(source)
    if player then
      local charInfo = player.PlayerData.charinfo
      if charInfo and charInfo.firstname and charInfo.lastname then
        firstName = charInfo.firstname
        lastName = charInfo.lastname
      end
    end
  end
  
  return firstName, lastName
end

Phone.API.RegisterServerEvent('phone:createAccount', function(source, account)
  local phone = GetPlayerPhone(source)

  -- Get player name from framework and generate email automatically
  local firstName, lastName = GetPlayerName(source)
  local fullName = firstName .. " " .. lastName
  local email = firstName .. "." .. lastName .. "@los-santos.us"

  -- Check to see if email is being used
  local p = promise.new()
  MySQL.Async.fetchAll("SELECT email FROM homelands_phone_accounts WHERE email=@email", { ["@email"] = email },
    function(result)
      if result[1] then
        p:resolve(true)
        return
      end
      p:resolve(false)
    end)

  local found = Citizen.Await(p)

  if found then
    return Locales.emailInUse
  end


  local p = promise.new()
  MySQL.Async.execute("INSERT INTO homelands_phone_accounts (email, name, password) VALUES (@email, @name, @password)", {
    ["@email"] = email,
    ["@name"] = fullName,
    ["@password"] = account.password
  }, function()
    p:resolve(true)
  end)

  Citizen.Await(p)

  phone.setAccount('main', { name = fullName, email = email })

  return false
end)

Phone.API.RegisterServerEvent('phone:getPlayerData', function(source)
  local firstName, lastName = GetPlayerName(source)
  local fullName = firstName .. " " .. lastName
  local email = firstName .. "." .. lastName .. "@los-santos.us"
  
  return {
    name = fullName,
    email = email
  }
end)

Phone.API.RegisterServerEvent('phone:login', function(source, account)
  local phone = GetPlayerPhone(source)

  local status = promise.new()
  MySQL.Async.fetchAll("SELECT * FROM homelands_phone_accounts WHERE email=@email", {
    ["@email"] = account.email,
  }, function(result)
    if result[1] then
      if result[1].password == account.password then
        status:resolve(result[1])
        return
      end
    end
    status:resolve(false)
  end)

  local account = Citizen.Await(status)

  if account then
    phone.setAccount('main', account)
  end

  return account
end)

Phone.API.RegisterServerEvent('phone:reset', function(source)
  local phone = GetPlayerPhone(source)
  phone.reset()
end)

AddEventHandler('playerDropped', function()
  local src = source
  local phone = GetPlayerPhone(src)

  if phone then
    SavePhone(phone, function()
      Phones[src] = nil
    end)
  end
end)

Phone.API.RegisterServerEvent('phone:sync', function(src, settings)
  local phone = GetPlayerPhone(src)
  local saving = promise.new()
  SavePhone(phone, function()
    SetTimeout(1000, function()
      saving:resolve()
    end)
  end)
  return Citizen.Await(saving)
end)

Phone.API.RegisterServerEvent('phone:hasPhone', function(src)
  local player = nil
  local phoneItem = nil

  if Config.UsingESX then
    player = ESX.GetPlayerFromId(src)
    if player.getInventoryItem('phone') then
      if player.getInventoryItem('phone').count > 0 then
        phoneItem = true
      end
    end
  elseif Config.UsingQB then
    player = QBCore.Functions.GetPlayer(src)
    phoneItem = player.Functions.GetItemByName("phone")
  end

  if not phoneItem then
    return false
  end

  return true
end)

AddEventHandler('txAdmin:events:scheduledRestart', function(eventData)
  if eventData.secondsRemaining == 60 then
    CreateThread(function()
      Wait(50000)
      SavePhones()
    end)
  end
end)

-- Balance System Events (Guthaben liegt auf der aktiven SIM)
Phone.API.RegisterServerEvent('phone:getBalance', function(src)
  if not Config.BalanceSystem.enabled then
    return nil
  end

  local phone = GetPlayerPhone(src)
  if phone then
    return phone.getSimBalance()
  end
  return nil
end)

Phone.API.RegisterServerEvent('phone:addBalance', function(src, amount)
  if not Config.BalanceSystem.enabled then
    return false
  end

  local phone = GetPlayerPhone(src)
  if phone and phone.getActiveSimId() and amount > 0 then
    local newBalance = AddSimBalance(phone.getActiveSimId(), amount)
    TriggerClientEvent("phone:updateBalance", src, newBalance)
    return true
  end
  return false
end)

-- Export for other resources to handle player death/revive (server-side)
exports('onPlayerDied', function(source)
  TriggerClientEvent('phone:playerDied', source)
end)

exports('onPlayerRevived', function(source)
  TriggerClientEvent('phone:playerRevived', source)
end)

-- Export for other resources to add balance (auf die aktive SIM)
exports('addPhoneBalance', function(source, amount)
  if not Config.BalanceSystem.enabled then
    return false
  end

  local phone = GetPlayerPhone(source)
  if phone and phone.getActiveSimId() and amount > 0 then
    local newBalance = AddSimBalance(phone.getActiveSimId(), amount)
    TriggerClientEvent("phone:updateBalance", source, newBalance)
    return true
  end
  return false
end)
