-- ══════════════════════════════════════════════════════════════════════════
-- Homelands Phone — Client Kern
-- Nur: Öffnen, Schließen, Keybind, Spielerdaten
-- App-spezifische Logik → apps/{app}/client.lua
-- ══════════════════════════════════════════════════════════════════════════

local phoneOpen = false

-- ─── Öffnen ─────────────────────────────────────────────────────────────

local function OpenPhone()
    if phoneOpen then return end
    phoneOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        data   = {
            time    = GetGameTime(),
            modules = Config.Modules,
        }
    })
end

-- ─── Schließen ──────────────────────────────────────────────────────────

local function ClosePhone()
    if not phoneOpen then return end
    phoneOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- ─── Keybind & Command ──────────────────────────────────────────────────

RegisterCommand('handy', function()
    if phoneOpen then ClosePhone() else OpenPhone() end
end, false)

-- ─── NUI Callbacks (Kern) ───────────────────────────────────────────────

-- UI fordert Schließen an
RegisterNUICallback('close', function(_, cb)
    ClosePhone()
    cb({ ok = true })
end)

-- Spielerdaten
RegisterNUICallback('getPlayerData', function(_, cb)
    cb({
        name     = GetPlayerName(PlayerId()),
        serverId = GetPlayerServerId(PlayerId()),
    })
end)

-- ─── ESC schließt das Handy ─────────────────────────────────────────────

CreateThread(function()
    while true do
        Wait(0)
        if phoneOpen and IsControlJustPressed(0, 200) then
            ClosePhone()
        end
    end
end)

-- ─── Spielzeit aktualisieren ────────────────────────────────────────────

CreateThread(function()
    while true do
        Wait(30000)
        if phoneOpen then
            SendNUIMessage({
                action = 'updateTime',
                data   = { time = GetGameTime() }
            })
        end
    end
end)
