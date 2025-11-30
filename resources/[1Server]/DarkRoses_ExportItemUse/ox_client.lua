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
        local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
        local targetId = GetPlayerServerId(targetPlayer)
        TriggerServerEvent('msk_handcuffs:server:cuff', targetId)
      end
    },
    {
      label = "Hart fesseln",
      name = "handcuff_hardcuff",
      icon = "fa-solid fa-handcuffs",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
        local targetId = GetPlayerServerId(targetPlayer)
        TriggerServerEvent('msk_handcuffs:server:hardcuff', targetId)
      end
    },
    {
      label = "Entfesseln",
      name = "handcuff_uncuff",
      icon = "fa-solid fa-unlock",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
        local targetId = GetPlayerServerId(targetPlayer)
        TriggerServerEvent('msk_handcuffs:server:uncuff', targetId)
      end
    },
    {
      label = "Fuss Tracker anlegen",
      name = "handcuff_ankletracker",
      icon = "fa-solid fa-link",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
        local targetId = GetPlayerServerId(targetPlayer)
        TriggerServerEvent('msk_handcuffs:server:setAnkletracker', targetId)
      end
    },
    {
      label = "Sack über Kopf",
      name = "handcuff_headbag",
      icon = "fa-solid fa-mask",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
        local targetId = GetPlayerServerId(targetPlayer)
        TriggerServerEvent('msk_handcuffs:server:setHeadbag', targetId)
      end
    },
    {
      label = "Klebeband anlegen",
      name = "handcuff_tape",
      icon = "fa-solid fa-tape",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
        local targetId = GetPlayerServerId(targetPlayer)
        TriggerServerEvent('msk_handcuffs:server:setTape', targetId)
      end
    },
    {
      label = "Ziehen",
      name = "handcuff_drag",
      icon = "fa-solid fa-hand",
      distance = 2.5,
      onSelect = function(data)
        local targetPed = data.entity
        local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed)
        local targetId = GetPlayerServerId(targetPlayer)
        TriggerServerEvent('msk_handcuffs:setDrag', targetId)
      end
    }
  })
end)
