-- client-side
-- Client-Events für die Exports
RegisterNetEvent('msk_handcuffs:client:ankleTrackerPlayer')
AddEventHandler('msk_handcuffs:client:ankleTrackerPlayer', function(targetId)
    local targetPlayerInstance = GetPlayerFromServerId(targetId)
    if targetPlayerInstance then
        -- Prüfe Status und toggle
        local hasAnkletracker = exports.msk_handcuffs:getHasAnkletracker({source = targetId})
        if hasAnkletracker then
            -- Entfernen
            TriggerEvent('msk_handcuffs:setAnkletracker', targetPlayerInstance)
        else
            -- Anlegen
            exports.msk_handcuffs:ankleTrackerPlayer(targetPlayerInstance)
        end
    end
end)

RegisterNetEvent('msk_handcuffs:client:headbagPlayer')
AddEventHandler('msk_handcuffs:client:headbagPlayer', function(targetId)
    local targetPlayerInstance = GetPlayerFromServerId(targetId)
    if targetPlayerInstance then
        -- Prüfe Status und toggle
        local hasHeadbag = exports.msk_handcuffs:getHasHeadbag({source = targetId})
        if hasHeadbag then
            -- Entfernen
            TriggerEvent('msk_handcuffs:setHeadbag', targetPlayerInstance)
        else
            -- Anlegen
            exports.msk_handcuffs:headbagPlayer(targetPlayerInstance)
        end
    end
end)

RegisterNetEvent('msk_handcuffs:client:tapePlayer')
AddEventHandler('msk_handcuffs:client:tapePlayer', function(targetId)
    local targetPlayerInstance = GetPlayerFromServerId(targetId)
    if targetPlayerInstance then
        -- Prüfe Status und toggle
        local hasTape = exports.msk_handcuffs:getHasTape({source = targetId})
        if hasTape then
            -- Entfernen
            TriggerEvent('msk_handcuffs:setTape', targetPlayerInstance)
        else
            -- Anlegen
            exports.msk_handcuffs:tapePlayer(targetPlayerInstance)
        end
    end
end)

CreateThread(function()
  exports.ox_target:addGlobalPlayer({
    {
      label = "Hallo sagen",
      name = "say_hi",
      icon = "fa-solid fa-hand-wave",
      distance = 2.5,
      onSelect = function(data)
         local target = data.entity  -- Entity-ID des anvisierten Spielers
         print("1")
      end
    },
    {
      label = "Hallo sagen 2",
      name = "say_hi",
      icon = "fa-solid fa-hand-wave",
      distance = 2.5,
      onSelect = function(data)
         local target = data.entity  -- Entity-ID des anvisierten Spielers
         print("2")
      end
    },
    -- Handcuff Optionen
    {
      label = "Fesseln",
      name = "handcuff_cuff",
      icon = "fa-solid fa-handcuffs",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local targetPlayerInstance = GetPlayerFromServerId(targetId)
              if targetPlayerInstance then
                TriggerEvent('msk_handcuffs:cuff', nil, targetPlayerInstance)
              end
            end
          end
        end
      end
    },
    {
      label = "Hart fesseln",
      name = "handcuff_hardcuff",
      icon = "fa-solid fa-handcuffs",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local targetPlayerInstance = GetPlayerFromServerId(targetId)
              if targetPlayerInstance then
                TriggerEvent('msk_handcuffs:hardcuff', nil, targetPlayerInstance)
              end
            end
          end
        end
      end
    },
    {
      label = "Entfesseln",
      name = "handcuff_uncuff",
      icon = "fa-solid fa-unlock",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local targetPlayerInstance = GetPlayerFromServerId(targetId)
              if targetPlayerInstance then
                TriggerEvent('msk_handcuffs:uncuff', nil, targetPlayerInstance)
              end
            end
          end
        end
      end
    },
    {
      label = "Fuss Tracker anlegen/entfernen",
      name = "handcuff_ankletracker",
      icon = "fa-solid fa-link",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              -- Export über Server-Event aufrufen
              TriggerServerEvent('msk_handcuffs:server:ankleTrackerPlayer', targetId)
            end
          end
        end
      end
    },
    {
      label = "Sack über Kopf anlegen/entfernen",
      name = "handcuff_headbag",
      icon = "fa-solid fa-mask",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              -- Export über Server-Event aufrufen
              TriggerServerEvent('msk_handcuffs:server:headbagPlayer', targetId)
            end
          end
        end
      end
    },
    {
      label = "Klebeband anlegen/entfernen",
      name = "handcuff_tape",
      icon = "fa-solid fa-tape",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              -- Export über Server-Event aufrufen
              TriggerServerEvent('msk_handcuffs:server:tapePlayer', targetId)
            end
          end
        end
      end
    },
    {
      label = "Ziehen",
      name = "handcuff_drag",
      icon = "fa-solid fa-hand",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              TriggerServerEvent('msk_handcuffs:setDrag', targetId)
            end
          end
        end
      end
    }
  })
end)
