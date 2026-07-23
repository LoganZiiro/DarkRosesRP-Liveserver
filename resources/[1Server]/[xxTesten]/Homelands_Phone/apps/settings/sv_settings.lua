Phone.API.RegisterServerEvent("settings:getProfile", function(source)
  local phone = GetPlayerPhone(source)
  local account = phone.getAccount('main')
  
  local profile = { avatar = account.avatar, name = account.name, email = account.email, number = phone.getNumber() }

  -- Add balance if balance system is enabled (Guthaben der aktiven SIM)
  if Config.BalanceSystem.enabled then
    profile.balance = tonumber(phone.getSimBalance()) or 0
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
    return Locales.incorrectPassword or 'Falsches Passwort'
  end

  account.password = newPass
  phone.setAccount('main', account)
  MySQL.Sync.execute("UPDATE homelands_phone_accounts SET password=@password WHERE email=@email", {
    ["@email"] = account.email,
    ["@password"] = newPass
  })
end)

-- Settings Management Functions
Phone.API.RegisterServerEvent("settings:getSettings", function(source)
  local phone = GetPlayerPhone(source)
  
  -- Check if phone exists (player might be in character selection)
  if not phone then
    -- Return default settings if phone doesn't exist yet
    return {
      background = './backgrounds/default.jpg',
      darkMode = true,
      animations = true,
      brightness = 100,
      notifications = true,
      volume = 15,
      ringtone = 'default',
      hideNumber = false,
      flightMode = false,
      twitterMentions = true,
      uiPosition = {x = 0, y = 0},
      uiScale = 1.0
    }
  end

  local identifier = phone.identifier

  local result = MySQL.Sync.fetchAll("SELECT * FROM homelands_phone_settings WHERE identifier=@identifier", {
    ["@identifier"] = identifier
  })

  -- Get UI position from phone_position (3D model position is used for UI position)
  local phonePosition = phone.getPhonePosition()
  local uiPosition = {x = phonePosition.x, y = phonePosition.y}
  local uiScale = tonumber(phonePosition.scale) or 1.0
  
  if result and result[1] then
    local settings = result[1]
    
    -- Debug: Print raw database values
    print('[^4Phone Settings^7] Raw DB values for ' .. identifier .. ':')
    print('  dark_mode (raw): ' .. tostring(settings.dark_mode) .. ' (type: ' .. type(settings.dark_mode) .. ')')
    print('  animations (raw): ' .. tostring(settings.animations) .. ' (type: ' .. type(settings.animations) .. ')')
    print('  notifications (raw): ' .. tostring(settings.notifications) .. ' (type: ' .. type(settings.notifications) .. ')')
    print('  hide_number (raw): ' .. tostring(settings.hide_number) .. ' (type: ' .. type(settings.hide_number) .. ')')
    print('  flight_mode (raw): ' .. tostring(settings.flight_mode) .. ' (type: ' .. type(settings.flight_mode) .. ')')
    
    -- Convert to boolean properly (handle both number and boolean types)
    local function toBool(value)
      if type(value) == "boolean" then
        return value
      elseif type(value) == "number" then
        return value == 1 or value == true
      elseif type(value) == "string" then
        return value == "1" or value == "true"
      end
      return false
    end
    
    local returnSettings = {
      background = settings.background or './backgrounds/default.jpg',
      darkMode = toBool(settings.dark_mode),
      animations = toBool(settings.animations),
      brightness = settings.brightness or 100,
      notifications = toBool(settings.notifications),
      volume = settings.volume or 15,
      ringtone = settings.ringtone or 'default',
      hideNumber = toBool(settings.hide_number),
      flightMode = toBool(settings.flight_mode),
      twitterMentions = toBool(settings.twitter_mentions),
      uiPosition = uiPosition,
      uiScale = uiScale
    }
    
    print('[^4Phone Settings^7] Converted settings:')
    print('  Dark Mode: ' .. tostring(returnSettings.darkMode))
    print('  Animations: ' .. tostring(returnSettings.animations))
    print('  Brightness: ' .. tostring(returnSettings.brightness))
    print('  Notifications: ' .. tostring(returnSettings.notifications))
    print('  Volume: ' .. tostring(returnSettings.volume))
    print('  Hide Number: ' .. tostring(returnSettings.hideNumber))
    print('  Flight Mode: ' .. tostring(returnSettings.flightMode))
    print('  Background: ' .. returnSettings.background)
    
    return returnSettings
  else
    -- Create default settings in database for new users
    local defaultSettings = {
      background = './backgrounds/default.jpg',
      darkMode = true,
      animations = true,
      brightness = 100,
      notifications = true,
      volume = 15,
      ringtone = 'default',
      hideNumber = false,
      flightMode = false,
      twitterMentions = true,
      uiPosition = uiPosition,
      uiScale = uiScale
    }
    
    -- Insert default settings into database
    MySQL.Sync.execute([[
      INSERT INTO homelands_phone_settings 
      (identifier, background, dark_mode, animations, brightness, notifications, 
       volume, ringtone, hide_number, flight_mode, twitter_mentions)
      VALUES (@identifier, @background, @dark_mode, @animations, @brightness, 
              @notifications, @volume, @ringtone, @hide_number, @flight_mode, 
              @twitter_mentions)
    ]], {
      ["@identifier"] = identifier,
      ["@background"] = defaultSettings.background,
      ["@dark_mode"] = defaultSettings.darkMode and 1 or 0,
      ["@animations"] = defaultSettings.animations and 1 or 0,
      ["@brightness"] = defaultSettings.brightness,
      ["@notifications"] = defaultSettings.notifications and 1 or 0,
      ["@volume"] = defaultSettings.volume,
      ["@ringtone"] = defaultSettings.ringtone,
      ["@hide_number"] = defaultSettings.hideNumber and 1 or 0,
      ["@flight_mode"] = defaultSettings.flightMode and 1 or 0,
      ["@twitter_mentions"] = defaultSettings.twitterMentions and 1 or 0
    })
    
    return defaultSettings
  end
end)

Phone.API.RegisterServerEvent("settings:saveSettings", function(source, settings)
  local phone = GetPlayerPhone(source)
  
  -- Check if phone exists (player might be in character selection)
  if not phone then
    return false
  end
  
  local identifier = phone.identifier
  
  -- Convert settings to database format (excluding ui_position as it's stored in phone_position)
  local dbSettings = {
    background = settings.background or './backgrounds/default.jpg',
    dark_mode = settings.darkMode and 1 or 0,
    animations = settings.animations and 1 or 0,
    brightness = settings.brightness or 100,
    notifications = settings.notifications and 1 or 0,
    volume = settings.volume or 15,
    ringtone = settings.ringtone or 'default',
    hide_number = settings.hideNumber and 1 or 0,
    flight_mode = settings.flightMode and 1 or 0,
    twitter_mentions = settings.twitterMentions and 1 or 0
  }
  
  -- Check if settings already exist
  local existing = MySQL.Sync.fetchAll("SELECT id FROM homelands_phone_settings WHERE identifier=@identifier", {
    ["@identifier"] = identifier
  })
  
  if existing and existing[1] then
    -- Update existing settings
    MySQL.Sync.execute([[
      UPDATE homelands_phone_settings 
      SET background=@background, dark_mode=@dark_mode, animations=@animations, 
          brightness=@brightness, notifications=@notifications, volume=@volume, 
          ringtone=@ringtone, hide_number=@hide_number, flight_mode=@flight_mode, 
          twitter_mentions=@twitter_mentions, updated_at=NOW()
      WHERE identifier=@identifier
    ]], {
      ["@identifier"] = identifier,
      ["@background"] = dbSettings.background,
      ["@dark_mode"] = dbSettings.dark_mode,
      ["@animations"] = dbSettings.animations,
      ["@brightness"] = dbSettings.brightness,
      ["@notifications"] = dbSettings.notifications,
      ["@volume"] = dbSettings.volume,
      ["@ringtone"] = dbSettings.ringtone,
      ["@hide_number"] = dbSettings.hide_number,
      ["@flight_mode"] = dbSettings.flight_mode,
      ["@twitter_mentions"] = dbSettings.twitter_mentions
    })
  else
    -- Insert new settings
    MySQL.Sync.execute([[
      INSERT INTO homelands_phone_settings 
      (identifier, background, dark_mode, animations, brightness, notifications, 
       volume, ringtone, hide_number, flight_mode, twitter_mentions)
      VALUES (@identifier, @background, @dark_mode, @animations, @brightness, 
              @notifications, @volume, @ringtone, @hide_number, @flight_mode, 
              @twitter_mentions)
    ]], {
      ["@identifier"] = identifier,
      ["@background"] = dbSettings.background,
      ["@dark_mode"] = dbSettings.dark_mode,
      ["@animations"] = dbSettings.animations,
      ["@brightness"] = dbSettings.brightness,
      ["@notifications"] = dbSettings.notifications,
      ["@volume"] = dbSettings.volume,
      ["@ringtone"] = dbSettings.ringtone,
      ["@hide_number"] = dbSettings.hide_number,
      ["@flight_mode"] = dbSettings.flight_mode,
      ["@twitter_mentions"] = dbSettings.twitter_mentions
    })
  end
  
  return true
end)