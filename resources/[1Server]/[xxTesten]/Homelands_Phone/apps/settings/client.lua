-- ══════════════════════════════════════════════════════════════════════════
-- App: Einstellungen — Client
-- YaCA wird hier NICHT mehr verwendet — nur für Telefonate (apps/phone/)
-- ══════════════════════════════════════════════════════════════════════════

RegisterNUICallback('settings:save', function(data, cb)
    TriggerServerEvent('homelands_phone:settings:save', data)
    cb({ ok = true })
end)

RegisterNUICallback('settings:load', function(_, cb)
    TriggerServerEvent('homelands_phone:settings:get')
    cb({ ok = true })
end)

RegisterNetEvent('homelands_phone:settings:receive', function(settings)
    SendNUIMessage({ action = 'settings:receive', data = settings })
end)
