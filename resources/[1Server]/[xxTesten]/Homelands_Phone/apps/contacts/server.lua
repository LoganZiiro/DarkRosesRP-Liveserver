-- ══════════════════════════════════════════════════════════════════════════
-- App: Kontakte — Server
-- ══════════════════════════════════════════════════════════════════════════

-- ─── Hilfsfunktion ──────────────────────────────────────────────────────

--- Lädt alle Kontakte eines Spielers aus der DB und sendet sie zurück.
---@param src number
local function SendContacts(src)
    local owner = GetIdentifier(src)
    exports.oxmysql:fetch(
        'SELECT `id`, `name`, `number` FROM `phone_contacts` WHERE `owner` = ? ORDER BY `name` ASC',
        { owner },
        function(rows)
            TriggerClientEvent('homelands_phone:contacts:receive', src, rows or {})
        end
    )
end

-- ─── Events ─────────────────────────────────────────────────────────────

-- Kontakte laden
RegisterNetEvent('homelands_phone:contacts:get', function()
    SendContacts(source)
end)

-- Kontakt speichern
RegisterNetEvent('homelands_phone:contacts:save', function(contact)
    local src   = source
    local owner = GetIdentifier(src)

    if not contact.name or contact.name == '' then return end

    exports.oxmysql:insert(
        'INSERT INTO `phone_contacts` (`owner`, `name`, `number`) VALUES (?, ?, ?)',
        { owner, contact.name:sub(1, 100), (contact.number or ''):sub(1, 20) },
        function()
            SendContacts(src)
        end
    )
end)

-- Kontakt löschen
RegisterNetEvent('homelands_phone:contacts:delete', function(contactId)
    local src   = source
    local owner = GetIdentifier(src)

    -- owner-Check verhindert, dass fremde Kontakte gelöscht werden
    exports.oxmysql:execute(
        'DELETE FROM `phone_contacts` WHERE `id` = ? AND `owner` = ?',
        { tonumber(contactId), owner },
        function()
            SendContacts(src)
        end
    )
end)
