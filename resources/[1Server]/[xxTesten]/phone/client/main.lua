Phone.Open = false
Phone.Device = "phone" -- aktuell ausgefahrenes Geraet: "phone" | "tablet"
Phone.Loaded = false
Phone.Setup = false
Phone.SetupNeeded = true
Phone.Model = nil
Phone.Timeout = false
Phone.Apps = {}
Phone.Data = {}
Phone.SpamLock = false
Phone.Locked = false
Phone.Balance = nil -- Store phone balance

if Config.MultiCharacterSupport then
  if Config.UsingESX then
    RegisterNetEvent(Events.onLoaded, function()
      Wait(0)
      Phone.API.TriggerServerEvent("loadPhone")
    end)

    RegisterNetEvent(Events.onUnload, function()
      ClosePhone()
      Reset()
    end)
  elseif Config.UsingQB then
    RegisterNetEvent(Events.onLoaded, function()
      Wait(0)
      Phone.API.TriggerServerEvent("loadPhone")
    end)

    RegisterNetEvent(Events.onUnload, function()
      ClosePhone()
      Reset()
      Phone.API.TriggerServerEvent('phone:unload')
    end)
  end
else
  CreateThread(function()
    while not NetworkIsPlayerActive(PlayerId()) do
      Wait(200)
    end

    Phone.API.TriggerServerEvent("loadPhone")

    if Config.DebugMode then
      OpenPhone()
    end
  end)
end

RegisterCommand("phone", function()
  OpenPhone()
end)

RegisterCommand("resetPhoneHud", function()
  ClosePhone(true)
end)

RegisterNetEvent("phone:notify", function(notification)
  Notify(notification)
end)

RegisterNetEvent("phone:loaded", function(data, balance)
  if data.accounts['main'] then
    Phone.SetupNeeded = false
    -- Load settings from database when phone is loaded
    local dbSettings = LoadSettingsFromDatabase()
    
    Phone.Data = data
    Phone.Balance = balance
    Phone.Loaded = true
    Wait(250)
    
    -- Boot phone with loaded settings
    BootPhone(dbSettings)
  else
    ResetSettings()
    
    Phone.Data = data
    Phone.Balance = balance
    Phone.Loaded = true
    Wait(250)
    BootPhone()
  end
end)

RegisterNetEvent("phone:setPosition", function(position)
  -- Save phone position to KVP for UI usage
  SetResourceKvp("uiPosition", json.encode({x = position.x, y = position.y}))
  SetResourceKvp("uiScale", tostring(tonumber(position.scale) or 1.0))
  
  -- Apply position to phone model if it exists
  if Phone.Model then
    local ped = PlayerPedId()
    local bone = GetPedBoneIndex(ped, 28422)
    DetachEntity(Phone.Model, true, true)
    AttachEntityToEntity(Phone.Model, ped, bone, position.x, position.y, position.z, position.rx, position.ry, position.rz, 1, 1, 0, 0, 2, 1)
  end
end)

RegisterNetEvent("phone:updateBalance", function(newBalance)
  Phone.Balance = newBalance
  -- Send balance update to NUI
  SendReactMessage("updateBalance", newBalance)
end)

-- Player Death Check Thread wurde entfernt - wird jetzt über Export vom Medicsystem gesteuert
-- Export: exports['Homelands_Phone']:onPlayerDied() oder exports['Homelands_Phone']:onPlayerRevived()

-- Export-Funktion für andere Resources (z.B. Medicsystem) um Tod/Wiederbelebung zu melden
function OnPlayerDied()
  TriggerEvent('phone:playerDied')
end

function OnPlayerRevived()
  TriggerEvent('phone:playerRevived')
end

exports('onPlayerDied', OnPlayerDied)
exports('onPlayerRevived', OnPlayerRevived)

if not Config.OpenPhoneWhilstDead then
  AddEventHandler('phone:playerDied', function()
    ClosePhone(true)
  end)
end

-- enable certain controls
if Config.WalkWhenOpen then
  CreateThread(function()
    while true do
      if Phone.Open then
        Wait(0)
        if not cameraFocus then
          DisableAllControlActions(0)
          DisableAllControlActions(2)
        end


        EnableControlAction(0, 32, true)
        EnableControlAction(0, 34, true)
        EnableControlAction(0, 31, true)
        EnableControlAction(0, 30, true)
        EnableControlAction(0, 22, true)
        EnableControlAction(0, 21, true)

        -- car
        EnableControlAction(0, 71, true)
        EnableControlAction(0, 72, true)
        EnableControlAction(0, 59, true)

        -- push to talk
        EnableControlAction(0, 249, true)
      else
        Wait(500) -- Nur alle 500ms prüfen wenn Handy geschlossen
      end
    end
  end)
end

-- Oeffnen-Taste: Handy oeffnen. Ist das Handy ausgeschaltet (Config.PowerSystem),
-- faehrt es mit schwarzem Power-Screen heraus (Einschalt-Button, siehe OpenPhone
-- + apps/power/cl_power.lua + web/src/components/PowerScreen.tsx).
RegisterKeyMapping("phone", "Phone", "keyboard", Config.OpenKey)
