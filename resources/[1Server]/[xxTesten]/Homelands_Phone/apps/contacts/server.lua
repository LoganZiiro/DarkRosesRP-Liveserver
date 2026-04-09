-- ══════════════════════════════════════════════════════════════════════════
-- App: Kontakte — Server
-- ══════════════════════════════════════════════════════════════════════════

local contacts = {}   -- { [src] = { { id, name, number }, ... } }

-- ─── Hilfsfunktionen ────────────────────────────────────────────────────

local function GetList(src)
    if not contacts[src] then contacts[src] = {} end
    return contacts[src]
end

local function Send(src)
    TriggerClientEvent('homelands_phone:contacts:receive', src, GetList(src))
end

-- ─── Spieler-Lifecycle ──────────────────────────────────────────────────

AddEventHandler('playerJoining', function()
    contacts[source] = {}
    -- TODO: Aus DB laden
    -- MySQL.query('SELECT * FROM phone_contacts WHERE owner = ?', { source }, function(rows)
    --     contacts[source] = rows or {}
    -- end)
end)

AddEventHandler('playerDropped', function()
    contacts[source] = nil
end)

-- ─── Events ─────────────────────────────────────────────────────────────

-- Kontakte senden
RegisterNetEvent('homelands_phone:contacts:get', function()
    Send(source)
end)

-- Kontakt anlegen
RegisterNetEvent('homelands_phone:contacts:save', function(contact)
    local src  = source
    local list = GetList(src)
    contact.id = #list + 1
    table.insert(list, contact)
    -- TODO: In DB schreiben
    Send(src)
end)

-- Kontakt löschen
RegisterNetEvent('homelands_phone:contacts:delete', function(id)
    local src  = source
    local list = GetList(src)
    for i, c in ipairs(list) do
        if c.id == id then
            table.remove(list, i)
            break
        end
    end
    -- TODO: Aus DB löschen
    Send(src)
end)
