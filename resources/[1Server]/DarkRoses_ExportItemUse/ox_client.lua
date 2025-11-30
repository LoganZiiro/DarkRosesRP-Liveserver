-- client-side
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
      name = "handcuff_ankletracker",
      icon = "fa-solid fa-link",
      distance = 2.5,
      label = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local hasAnkletracker = exports.msk_handcuffs:getHasAnkletracker({source = targetId})
              return hasAnkletracker and "Fuss Tracker entfernen" or "Fuss Tracker anlegen"
            end
          end
        end
        return "Fuss Tracker anlegen"
      end,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local targetPlayerInstance = GetPlayerFromServerId(targetId)
              if targetPlayerInstance then
                TriggerEvent('msk_handcuffs:setAnkletracker', targetPlayerInstance)
              end
            end
          end
        end
      end
    },
    {
      name = "handcuff_headbag",
      icon = "fa-solid fa-mask",
      distance = 2.5,
      label = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local hasHeadbag = exports.msk_handcuffs:getHasHeadbag({source = targetId})
              return hasHeadbag and "Sack über Kopf entfernen" or "Sack über Kopf anlegen"
            end
          end
        end
        return "Sack über Kopf anlegen"
      end,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local targetPlayerInstance = GetPlayerFromServerId(targetId)
              if targetPlayerInstance then
                TriggerEvent('msk_handcuffs:setHeadbag', targetPlayerInstance)
              end
            end
          end
        end
      end
    },
    {
      name = "handcuff_tape",
      icon = "fa-solid fa-tape",
      distance = 2.5,
      label = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local hasTape = exports.msk_handcuffs:getHasTape({source = targetId})
              return hasTape and "Klebeband entfernen" or "Klebeband anlegen"
            end
          end
        end
        return "Klebeband anlegen"
      end,
      onSelect = function(data)
        local targetPed = data.entity
        if targetPed and DoesEntityExist(targetPed) then
          local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
          if targetPlayer ~= -1 and targetPlayer ~= false then
            local targetId = GetPlayerServerId(targetPlayer)
            if targetId and targetId > 0 then
              local targetPlayerInstance = GetPlayerFromServerId(targetId)
              if targetPlayerInstance then
                TriggerEvent('msk_handcuffs:setTape', targetPlayerInstance)
              end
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
