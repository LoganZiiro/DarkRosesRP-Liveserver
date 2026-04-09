-- ══════════════════════════════════════════════════════════════════════════
-- App: Telefon — Client
-- ══════════════════════════════════════════════════════════════════════════

-- ── NUI Callbacks (JS → Lua) ──────────────────────────────────────────────

RegisterNUICallback('phone:getMyNumber', function(_, cb)
    TriggerServerEvent('homelands_phone:phone:getMyNumber')
    cb({ ok = true })
end)

RegisterNUICallback('phone:call', function(data, cb)
    local number = tostring(data.number or '')
    if number == '' then cb({ ok = false }) return end
    TriggerServerEvent('homelands_phone:phone:call', number)
    cb({ ok = true })
end)

RegisterNUICallback('phone:accept', function(_, cb)
    TriggerServerEvent('homelands_phone:phone:accept')
    cb({ ok = true })
end)

RegisterNUICallback('phone:decline', function(_, cb)
    TriggerServerEvent('homelands_phone:phone:decline')
    cb({ ok = true })
end)

RegisterNUICallback('phone:hangup', function(_, cb)
    TriggerServerEvent('homelands_phone:phone:hangup')
    cb({ ok = true })
end)

RegisterNUICallback('phone:getRecents', function(_, cb)
    TriggerServerEvent('homelands_phone:phone:getRecents')
    cb({ ok = true })
end)

-- ── Server → Client Events ────────────────────────────────────────────────

RegisterNetEvent('homelands_phone:phone:myNumber', function(number)
    SendNUIMessage({ action = 'phone:myNumber', data = { number = number } })
end)

RegisterNetEvent('homelands_phone:phone:incoming', function(name, number)
    SendNUIMessage({ action = 'phone:incoming', data = { name = name, number = number } })
end)

RegisterNetEvent('homelands_phone:phone:calling', function(number)
    SendNUIMessage({ action = 'phone:calling', data = { number = number } })
end)

RegisterNetEvent('homelands_phone:phone:callConnected', function(startTime)
    SendNUIMessage({ action = 'phone:callConnected', data = { startTime = startTime } })
end)

RegisterNetEvent('homelands_phone:phone:callEnded', function(reason)
    SendNUIMessage({ action = 'phone:callEnded', data = { reason = reason } })
end)

RegisterNetEvent('homelands_phone:phone:callFailed', function(reason)
    SendNUIMessage({ action = 'phone:callFailed', data = { reason = reason } })
end)

RegisterNetEvent('homelands_phone:phone:receiveRecents', function(recents)
    SendNUIMessage({ action = 'phone:receiveRecents', data = { recents = recents } })
end)
