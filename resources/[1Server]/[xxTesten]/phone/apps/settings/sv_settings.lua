Phone.API.RegisterServerEvent("settings:getProfile", function(source)
  local phone = GetPlayerPhone(source)
  local account = phone.getAccount('main')
  
  local profile = { avatar = account.avatar, name = account.name, email = account.email, number = phone.getNumber() }
  
  -- Add balance if balance system is enabled
  if Config.BalanceSystem.enabled then
    profile.balance = tonumber(GetPlayerBalance(phone.identifier)) or 0
    profile.balanceConfig = {
      enabled = true,
      callCostPerMinute = Config.BalanceSystem.callCostPerMinute,
      smsCost = Config.BalanceSystem.smsCost
    }
  end

  return profile
end)

Phone.API.RegisterServerEvent("settings:setAvatar", function(source, avatar)
  local phone = GetPlayerPhone(source)
  local account = phone.getAccount('main')
  account.avatar = avatar
  phone.setAccount('main', account)

  MySQL.Sync.execute("UPDATE homelands_phone_accounts SET avatar=@avatar WHERE email=@email", {
    ["@email"] = account.email,
    ["@avatar"] = avatar
  })
end)

Phone.API.RegisterServerEvent("phone:changePassword", function(source, oldPass, newPass)
  local phone = GetPlayerPhone(source)
  local account = phone.getAccount('main')

  if not account then return end

  if account.password ~= oldPass then
    return 'Incorrect Password'
  end

  account.password = newPass
  phone.setAccount('main', account)
  MySQL.Sync.execute("UPDATE homelands_phone_accounts SET password=@password WHERE email=@email", {
    ["@email"] = account.email,
    ["@password"] = newPass
  })
end)

Phone.API.RegisterServerEvent("settings:getPhonePosition", function(source)
  local phone = GetPlayerPhone(source)
  local identifier = phone.identifier
  
  local result = MySQL.Sync.fetchAll("SELECT phone_position FROM homelands_phones WHERE identifier = @identifier", {
    ["@identifier"] = identifier
  })
  
  if result[1] and result[1].phone_position then
    return json.decode(result[1].phone_position)
  else
    -- Return default position if none is saved
    return {
      x = 0.0,
      y = 0.0,
      z = 0.0,
      rx = 0.0,
      ry = 0.0,
      rz = 0.0
    }
  end
end)

Phone.API.RegisterServerEvent("settings:setPhonePosition", function(source, position)
  local phone = GetPlayerPhone(source)
  local identifier = phone.identifier
  
  -- Update the phone position in the database
  MySQL.Sync.execute("UPDATE homelands_phones SET phone_position = @position WHERE identifier = @identifier", {
    ["@identifier"] = identifier,
    ["@position"] = json.encode(position)
  })
  
  -- Send the position to the client for real-time adjustment
  TriggerClientEvent("phone:updatePhonePosition", source, position)
end)

Phone.API.RegisterServerEvent("settings:savePhonePosition", function(source, position)
  local phone = GetPlayerPhone(source)
  local identifier = phone.identifier
  
  -- Save the phone position to the database
  MySQL.Sync.execute("UPDATE homelands_phones SET phone_position = @position WHERE identifier = @identifier", {
    ["@identifier"] = identifier,
    ["@position"] = json.encode(position)
  })
end)

Phone.API.RegisterServerEvent("settings:startPhonePositionAdjustment", function(source)
  -- Enable position adjustment mode on the client
  TriggerClientEvent("phone:startPositionAdjustment", source)
end)

Phone.API.RegisterServerEvent("settings:stopPhonePositionAdjustment", function(source)
  -- Disable position adjustment mode on the client
  TriggerClientEvent("phone:stopPositionAdjustment", source)
end)

Phone.API.RegisterServerEvent("settings:previewPhonePosition", function(source, position)
  -- Send preview position to client without saving to database
  TriggerClientEvent("phone:updatePhonePosition", source, position)
end)