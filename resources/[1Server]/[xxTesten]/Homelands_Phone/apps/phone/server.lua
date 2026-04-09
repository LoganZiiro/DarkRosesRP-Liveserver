-- ══════════════════════════════════════════════════════════════════════════
-- App: Telefon — Server (YaCA Integration)
-- ══════════════════════════════════════════════════════════════════════════

-- ─── Nummern-Index ─────────────────────────────────────────────────────────
-- Bildet Telefonnummer → Source ab (nur online-Spieler)
local numberIndex = {}

-- ─── Anruf-Zustand ─────────────────────────────────────────────────────────
local pendingOut = {}   -- { [callerSrc]  = targetSrc }   (Anrufer wartet)
local pendingIn  = {}   -- { [targetSrc]  = callerSrc }   (Ziel klingelt)
local active     = {}   -- { [srcA]       = srcB }        (beide Seiten)
local callStart  = {}   -- { [src]        = os.time() }   (beide Seiten)

-- ─── YaCA Wrapper ──────────────────────────────────────────────────────────

local function YacaCall(caller, target, state)
    if not Config.YaCA.Enabled then return end
    pcall(function()
        exports['yaca']:callPlayer(caller, target, state)
    end)
end

-- ─── Hilfsfunktionen ───────────────────────────────────────────────────────

--- Gibt die Telefonnummer eines online-Spielers zurück
local function GetNumberBySrc(src)
    for num, s in pairs(numberIndex) do
        if s == src then return num end
    end
    return nil
end

--- Gibt den Source-Player anhand Telefonnummer zurück (oder nil)
local function FindSrcByNumber(number)
    return numberIndex[number]
end

--- Beendet einen aktiven Anruf: YaCA deaktivieren + State löschen
--- Gibt die Anrufdauer in Sekunden zurück
local function EndActiveCall(srcA, srcB)
    YacaCall(srcA, srcB, false)
    local dur = os.time() - (callStart[srcA] or os.time())
    active[srcA]    = nil
    active[srcB]    = nil
    callStart[srcA] = nil
    callStart[srcB] = nil
    return dur
end

--- Speichert einen Anruf in der Datenbank
local function SaveRecent(src, partnerName, partnerNum, callType, duration)
    local identifier = GetIdentifier(src)
    exports.oxmysql:execute(
        'INSERT INTO `phone_recents` (`owner`, `name`, `number`, `call_type`, `duration`) VALUES (?, ?, ?, ?, ?)',
        { identifier, partnerName, partnerNum or '', callType, duration or 0 }
    )
end

--- Räumt alle Anrufe eines Spielers auf (bei Disconnect)
local function CleanupPlayer(src)
    -- Nummer aus Index entfernen
    local num = GetNumberBySrc(src)
    if num then numberIndex[num] = nil end

    -- Aktiven Anruf beenden
    local partner = active[src]
    if partner then
        EndActiveCall(src, partner)
        TriggerClientEvent('homelands_phone:phone:callEnded', partner, 'disconnect')
    end

    -- Ausgehenden Pending-Anruf abbrechen
    local outTarget = pendingOut[src]
    if outTarget then
        pendingIn[outTarget] = nil
        pendingOut[src]      = nil
        TriggerClientEvent('homelands_phone:phone:callEnded', outTarget, 'hangup')
    end

    -- Eingehenden Pending-Anruf abbrechen
    local inCaller = pendingIn[src]
    if inCaller then
        pendingOut[inCaller] = nil
        pendingIn[src]       = nil
        TriggerClientEvent('homelands_phone:phone:callEnded', inCaller, 'disconnect')
    end
end

-- ─── Telefonnummer laden / generieren ──────────────────────────────────────

local function LoadOrCreateNumber(src, cb)
    local identifier = GetIdentifier(src)
    exports.oxmysql:scalar(
        'SELECT `number` FROM `phone_players` WHERE `owner` = ?',
        { identifier },
        function(number)
            if number then
                numberIndex[number] = src
                cb(number)
                return
            end

            -- Neue zufällige 5-stellige Nummer generieren
            local attempts = 0
            local function tryGenerate()
                attempts = attempts + 1
                if attempts > 30 then
                    print('[Homelands_Phone] FEHLER: Konnte keine freie Nummer generieren für ' .. identifier)
                    cb(nil)
                    return
                end

                local newNum = tostring(math.random(10000, 99999))
                exports.oxmysql:scalar(
                    'SELECT COUNT(*) FROM `phone_players` WHERE `number` = ?',
                    { newNum },
                    function(count)
                        if count and count > 0 then
                            tryGenerate()
                        else
                            exports.oxmysql:execute(
                                'INSERT INTO `phone_players` (`owner`, `number`) VALUES (?, ?)',
                                { identifier, newNum },
                                function()
                                    numberIndex[newNum] = src
                                    cb(newNum)
                                end
                            )
                        end
                    end
                )
            end
            tryGenerate()
        end
    )
end

-- ─── Player-Lifecycle ───────────────────────────────────────────────────────

AddEventHandler('playerDropped', function()
    CleanupPlayer(source)
end)

-- ─── Netz-Events ────────────────────────────────────────────────────────────

-- Eigene Nummer anfordern (oder erzeugen)
RegisterNetEvent('homelands_phone:phone:getMyNumber', function()
    local src = source
    LoadOrCreateNumber(src, function(num)
        TriggerClientEvent('homelands_phone:phone:myNumber', src, num or '')
    end)
end)

-- Anruf starten
RegisterNetEvent('homelands_phone:phone:call', function(number)
    local src    = source
    local target = FindSrcByNumber(tostring(number))

    -- Ziel nicht online oder sich selbst anrufen
    if not target or target == src then
        TriggerClientEvent('homelands_phone:phone:callFailed', src, 'unavailable')
        return
    end

    -- Caller ist bereits in einem Anruf
    if active[src] or pendingOut[src] or pendingIn[src] then return end

    -- Ziel ist bereits beschäftigt
    if active[target] or pendingIn[target] or pendingOut[target] then
        TriggerClientEvent('homelands_phone:phone:callFailed', src, 'busy')
        return
    end

    pendingOut[src]   = target
    pendingIn[target] = src

    local callerName   = GetPlayerName(src) or 'Unbekannt'
    local callerNumber = GetNumberBySrc(src) or '?'

    TriggerClientEvent('homelands_phone:phone:incoming', target, callerName, callerNumber)
    TriggerClientEvent('homelands_phone:phone:calling',  src,    tostring(number))
end)

-- Anruf annehmen
RegisterNetEvent('homelands_phone:phone:accept', function()
    local target = source
    local caller  = pendingIn[target]
    if not caller then return end

    pendingIn[target]  = nil
    pendingOut[caller] = nil

    active[caller] = target
    active[target] = caller

    local now = os.time()
    callStart[caller] = now
    callStart[target] = now

    YacaCall(caller, target, true)

    TriggerClientEvent('homelands_phone:phone:callConnected', caller, now)
    TriggerClientEvent('homelands_phone:phone:callConnected', target, now)
end)

-- Anruf ablehnen
RegisterNetEvent('homelands_phone:phone:decline', function()
    local target = source
    local caller  = pendingIn[target]
    if not caller then return end

    pendingIn[target]  = nil
    pendingOut[caller] = nil

    -- Verpassten Anruf beim Anrufer speichern
    local tgtName = GetPlayerName(target) or 'Unbekannt'
    local tgtNum  = GetNumberBySrc(target) or '?'
    SaveRecent(caller, tgtName, tgtNum, 'missed', 0)

    TriggerClientEvent('homelands_phone:phone:callEnded', caller, 'declined')
    TriggerClientEvent('homelands_phone:phone:callEnded', target, 'declined')
end)

-- Auflegen
RegisterNetEvent('homelands_phone:phone:hangup', function()
    local src = source

    -- Aktiven Anruf beenden
    local partner = active[src]
    if partner then
        local duration = EndActiveCall(src, partner)
        local srcName  = GetPlayerName(src)     or 'Unbekannt'
        local prtName  = GetPlayerName(partner) or 'Unbekannt'
        local srcNum   = GetNumberBySrc(src)     or '?'
        local prtNum   = GetNumberBySrc(partner) or '?'

        SaveRecent(src,     prtName, prtNum, 'outgoing', duration)
        SaveRecent(partner, srcName, srcNum, 'incoming', duration)

        TriggerClientEvent('homelands_phone:phone:callEnded', partner, 'hangup')
        TriggerClientEvent('homelands_phone:phone:callEnded', src,     'hangup')
        return
    end

    -- Ausgehenden Pending-Anruf abbrechen (Anrufer legt auf während klingelt)
    local outTarget = pendingOut[src]
    if outTarget then
        pendingIn[outTarget] = nil
        pendingOut[src]      = nil

        local tgtName = GetPlayerName(outTarget) or 'Unbekannt'
        local tgtNum  = GetNumberBySrc(outTarget) or '?'
        SaveRecent(src, tgtName, tgtNum, 'outgoing', 0)

        TriggerClientEvent('homelands_phone:phone:callEnded', outTarget, 'hangup')
        TriggerClientEvent('homelands_phone:phone:callEnded', src,       'hangup')
        return
    end

    -- Eingehenden Pending-Anruf ablehnen (Ziel legt auf während klingelt)
    local inCaller = pendingIn[src]
    if inCaller then
        pendingOut[inCaller] = nil
        pendingIn[src]       = nil

        local srcName = GetPlayerName(src) or 'Unbekannt'
        local srcNum  = GetNumberBySrc(src) or '?'
        SaveRecent(inCaller, srcName, srcNum, 'missed', 0)

        TriggerClientEvent('homelands_phone:phone:callEnded', inCaller, 'hangup')
        TriggerClientEvent('homelands_phone:phone:callEnded', src,      'hangup')
        return
    end
end)

-- Letzte Anrufe abrufen
RegisterNetEvent('homelands_phone:phone:getRecents', function()
    local src        = source
    local identifier = GetIdentifier(src)
    exports.oxmysql:fetch(
        'SELECT `name`, `number`, `call_type`, `duration`, UNIX_TIMESTAMP(`created_at`) AS `time` FROM `phone_recents` WHERE `owner` = ? ORDER BY `created_at` DESC LIMIT 20',
        { identifier },
        function(rows)
            TriggerClientEvent('homelands_phone:phone:receiveRecents', src, rows or {})
        end
    )
end)
