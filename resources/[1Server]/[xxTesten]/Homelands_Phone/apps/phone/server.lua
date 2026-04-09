-- ══════════════════════════════════════════════════════════════════════════
-- App: Telefon — Server
-- ══════════════════════════════════════════════════════════════════════════

local activeCalls = {}   -- { [callerId] = targetId }

-- ─── Anruflisten pro Spieler ────────────────────────────────────────────

local recentCalls = {}   -- { [src] = { { name, number, type, time }, ... } }

local function GetRecents(src)
    if not recentCalls[src] then recentCalls[src] = {} end
    return recentCalls[src]
end

local function AddRecent(src, entry)
    local list = GetRecents(src)
    table.insert(list, 1, entry)     -- neueste zuerst
    if #list > 20 then table.remove(list) end
end

-- ─── Spieler leitungen ─────────────────────────────────────────────────

AddEventHandler('playerDropped', function()
    local src = source
    activeCalls[src]  = nil
    recentCalls[src]  = nil
end)

-- ─── Events ────────────────────────────────────────────────────────────

-- Anruf starten
RegisterNetEvent('homelands_phone:phone:call', function(number)
    local src = source
    -- TODO: Spieler per Nummer suchen, für jetzt nur Log
    print(('[Homelands_Phone] %s ruft %s an'):format(src, number))

    AddRecent(src, {
        name   = number,
        number = number,
        type   = 'outgoing',
        time   = os.time(),
    })
end)

-- Anruf beenden
RegisterNetEvent('homelands_phone:phone:hangup', function()
    local src = source
    local target = activeCalls[src]
    if target then
        activeCalls[src]    = nil
        activeCalls[target] = nil
        TriggerClientEvent('homelands_phone:phone:hangup', target)
    end
end)

-- Letzte Anrufe senden
RegisterNetEvent('homelands_phone:phone:getRecents', function()
    local src = source
    TriggerClientEvent('homelands_phone:phone:receiveRecents', src, GetRecents(src))
end)
