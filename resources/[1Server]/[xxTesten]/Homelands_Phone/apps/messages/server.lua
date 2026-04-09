-- ══════════════════════════════════════════════════════════════════════════
-- App: Nachrichten — Server
-- ══════════════════════════════════════════════════════════════════════════

local messages = {}   -- { [src] = { { from, name, text, time }, ... } }

-- ─── Hilfsfunktionen ────────────────────────────────────────────────────

local function GetList(src)
    if not messages[src] then messages[src] = {} end
    return messages[src]
end

local function Store(src, msg)
    local list = GetList(src)
    table.insert(list, msg)
    if #list > 200 then table.remove(list, 1) end
end

-- ─── Spieler-Lifecycle ──────────────────────────────────────────────────

AddEventHandler('playerJoining', function()
    messages[source] = {}
    -- TODO: Aus DB laden
end)

AddEventHandler('playerDropped', function()
    messages[source] = nil
end)

-- ─── Events ─────────────────────────────────────────────────────────────

-- Nachrichten senden
RegisterNetEvent('homelands_phone:messages:get', function()
    local src = source
    TriggerClientEvent('homelands_phone:messages:receive', src, GetList(src))
end)

-- Nachricht verschicken
RegisterNetEvent('homelands_phone:messages:send', function(targetId, text)
    local src = source

    if not GetPlayerName(targetId) then return end

    local msg = {
        from = src,
        name = GetPlayerName(src),
        text = text,
        time = os.time(),
    }

    -- An Empfänger
    Store(targetId, msg)
    TriggerClientEvent('homelands_phone:messages:incoming', targetId, msg)

    -- Kopie für Sender
    Store(src, msg)
    -- TODO: In DB schreiben
end)
