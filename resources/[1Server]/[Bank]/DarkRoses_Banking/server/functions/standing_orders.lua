-- server/functions/standing_orders.lua
StandingOrders = {}

-- Dauerauftrag erstellen
function StandingOrders.CreateStandingOrder(source, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Validierung
    if not data.fromIban or not data.toIban or not data.amount or not data.interval then
        return false, 'Fehlende Daten'
    end
    
    local amount = tonumber(data.amount)
    if not amount or amount <= 0 then
        return false, 'Ungültiger Betrag'
    end
    
    if data.fromIban == data.toIban then
        return false, 'Kann nicht an dasselbe Konto überweisen'
    end
    
    -- Prüfe gültige Intervalle
    local validIntervals = {'daily', 'weekly', 'biweekly', 'monthly'}
    local isValidInterval = false
    for i = 1, #validIntervals do
        if data.interval == validIntervals[i] then
            isValidInterval = true
            break
        end
    end
    
    if not isValidInterval then
        return false, 'Ungültiges Intervall'
    end
    
    -- Prüfe Absender-Konto
    local fromAccount = Database.GetAccountByIBAN(data.fromIban)
    if not fromAccount then
        return false, 'Absender-Konto nicht gefunden'
    end
    
    if fromAccount.owner ~= xPlayer.identifier then
        return false, 'Nicht dein Konto'
    end
    
    if fromAccount.is_frozen == 1 then
        return false, 'Konto ist eingefroren'
    end
    
    -- Prüfe Empfänger-Konto
    local toAccount = Database.GetAccountByIBAN(data.toIban)
    if not toAccount then
        return false, 'Empfänger-IBAN ungültig'
    end
    
    if toAccount.is_frozen == 1 then
        return false, 'Empfänger-Konto ist eingefroren'
    end
    
    -- Prüfe maximale Anzahl Daueraufträge pro Konto
    local existingOrders = MySQL.query.await(
        'SELECT COUNT(*) as count FROM darkroses_standing_orders WHERE from_iban = ? AND status = "active"',
        {data.fromIban}
    )
    
    if existingOrders and existingOrders[1] and existingOrders[1].count >= Config.StandingOrders.maxOrdersPerAccount then
        return false, 'Maximale Anzahl Daueraufträge erreicht'
    end
    
    -- Berechne nächstes Ausführungsdatum
    local nextExecution = StandingOrders.CalculateNextExecution(data.interval)
    
    -- Erstelle Dauerauftrag
    local orderId = MySQL.insert.await([[
        INSERT INTO darkroses_standing_orders 
        (from_iban, to_iban, amount, description, interval_type, next_execution, created_by, status) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    ]], {
        data.fromIban,
        data.toIban,
        amount,
        data.description or 'Dauerauftrag',
        data.interval,
        nextExecution,
        xPlayer.identifier,
        'active'
    })
    
    if orderId then
        -- Log erstellen
        Database.AddTransaction({
            from_iban = data.fromIban,
            to_iban = data.toIban,
            amount = 0,
            description = 'Dauerauftrag erstellt (ID: ' .. orderId .. ')',
            transaction_type = 'standing_order_created'
        })
        
        return true, orderId
    end
    
    return false, 'Datenbankfehler'
end

-- Berechne nächstes Ausführungsdatum
function StandingOrders.CalculateNextExecution(interval)
    local now = os.time()
    local tomorrow = now + (24 * 60 * 60) -- 24 Stunden später
    
    -- Setze auf 7:00 Uhr morgen
    local date = os.date("*t", tomorrow)
    date.hour = 7
    date.min = 0
    date.sec = 0
    
    local nextExecution = os.time(date)
    
    -- Wenn es bereits nach 7 Uhr heute ist, starte morgen
    local currentDate = os.date("*t", now)
    if currentDate.hour >= 7 then
        nextExecution = nextExecution + (24 * 60 * 60)
    end
    
    return os.date("%Y-%m-%d %H:%M:%S", nextExecution)
end

-- Berechne übernächstes Ausführungsdatum basierend auf Intervall
function StandingOrders.CalculateNextExecutionFromLast(lastExecution, interval)
    local lastTime = StandingOrders.ParseDateString(lastExecution)
    local nextTime
    
    if interval == 'daily' then
        nextTime = lastTime + (24 * 60 * 60) -- 1 Tag
    elseif interval == 'weekly' then
        nextTime = lastTime + (7 * 24 * 60 * 60) -- 7 Tage
    elseif interval == 'biweekly' then
        nextTime = lastTime + (14 * 24 * 60 * 60) -- 14 Tage
    elseif interval == 'monthly' then
        local date = os.date("*t", lastTime)
        date.month = date.month + 1
        if date.month > 12 then
            date.month = 1
            date.year = date.year + 1
        end
        nextTime = os.time(date)
    else
        nextTime = lastTime + (24 * 60 * 60) -- Fallback: 1 Tag
    end
    
    return os.date("%Y-%m-%d %H:%M:%S", nextTime)
end

-- Parse Datum String zu Timestamp
function StandingOrders.ParseDateString(dateString)
    local pattern = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"
    local year, month, day, hour, min, sec = dateString:match(pattern)
    
    if year and month and day and hour and min and sec then
        return os.time({
            year = tonumber(year),
            month = tonumber(month),
            day = tonumber(day),
            hour = tonumber(hour),
            min = tonumber(min),
            sec = tonumber(sec)
        })
    end
    
    return os.time() -- Fallback
end

-- Alle fälligen Daueraufträge ausführen
function StandingOrders.ProcessDueOrders()
    local currentTime = os.date("%Y-%m-%d %H:%M:%S")
    
    -- Hole alle fälligen Daueraufträge
    local dueOrders = MySQL.query.await([[
        SELECT so.*, fa.balance as from_balance, fa.is_frozen as from_frozen, ta.is_frozen as to_frozen
        FROM darkroses_standing_orders so
        JOIN darkroses_bank_accounts fa ON so.from_iban = fa.iban
        JOIN darkroses_bank_accounts ta ON so.to_iban = ta.iban
        WHERE so.status = 'active' 
        AND so.next_execution <= ?
        ORDER BY so.next_execution ASC
    ]], {currentTime})
    
    if not dueOrders then return 0, 0 end
    
    local processed = 0
    local failed = 0
    local totalAmount = 0
    
    for i = 1, #dueOrders do
        local order = dueOrders[i]
        
        -- Prüfe Konten-Status
        if order.from_frozen == 1 or order.to_frozen == 1 then
            -- Pausiere Dauerauftrag bei eingefrorenen Konten
            MySQL.update.await(
                'UPDATE darkroses_standing_orders SET status = "paused", pause_reason = ? WHERE id = ?',
                {'Konto eingefroren', order.id}
            )
            failed = failed + 1
        elseif order.from_balance < order.amount then
            -- Pausiere bei unzureichender Deckung
            MySQL.update.await(
                'UPDATE darkroses_standing_orders SET status = "paused", pause_reason = ? WHERE id = ?',
                {'Unzureichende Deckung', order.id}
            )
            failed = failed + 1
        else
            -- Führe Überweisung aus
            local success = StandingOrders.ExecuteStandingOrderTransfer(order)
            
            if success then
                -- Berechne nächste Ausführung
                local nextExecution = StandingOrders.CalculateNextExecutionFromLast(
                    order.next_execution, 
                    order.interval_type
                )
                
                -- Update Dauerauftrag
                MySQL.update.await(
                    'UPDATE darkroses_standing_orders SET next_execution = ?, last_execution = NOW(), execution_count = execution_count + 1 WHERE id = ?',
                    {nextExecution, order.id}
                )
                
                processed = processed + 1
                totalAmount = totalAmount + order.amount
            else
                failed = failed + 1
            end
        end
    end
    
    if processed > 0 or failed > 0 then
        print(string.format(
            '^2[DarkRoses Banking - Daueraufträge]^7 Verarbeitet: %d erfolgreich, %d fehlgeschlagen. Gesamtbetrag: $%d',
            processed, failed, totalAmount
        ))
    end
    
    return processed, failed
end

-- Führe einzelne Dauerauftrag-Überweisung aus
function StandingOrders.ExecuteStandingOrderTransfer(order)
    -- Atomare Transaktion
    local success = MySQL.transaction.await({
        'UPDATE darkroses_bank_accounts SET balance = balance - ' .. order.amount .. ' WHERE iban = "' .. order.from_iban .. '"',
        'UPDATE darkroses_bank_accounts SET balance = balance + ' .. order.amount .. ' WHERE iban = "' .. order.to_iban .. '"'
    })
    
    if success then
        -- Log Transaktion
        Database.AddTransaction({
            from_iban = order.from_iban,
            to_iban = order.to_iban,
            amount = order.amount,
            description = order.description .. ' (Dauerauftrag #' .. order.id .. ')',
            transaction_type = 'standing_order'
        })
        
        -- Benachrichtige Empfänger wenn online
        local toAccount = Database.GetAccountByIBAN(order.to_iban)
        if toAccount then
            local targetPlayer = ESX.GetPlayerFromIdentifier(toAccount.owner)
            if targetPlayer then
                TriggerClientEvent('DarkRoses_Notify:Notify', targetPlayer.source,
                    'Bank',
                    'Dauerauftrag erhalten: $' .. order.amount .. ' von ' .. order.from_iban,
                    'success',
                    5000,
                    'fas fa-calendar-check'
                )
            end
        end
        
        -- Cache invalidieren
        Database.InvalidateCache(order.created_by)
        Database.InvalidateCache(toAccount.owner)
        
        return true
    end
    
    return false
end

-- Hole Daueraufträge eines Spielers
function StandingOrders.GetPlayerStandingOrders(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    local orders = MySQL.query.await([[
        SELECT so.*, ta.account_name as to_account_name
        FROM darkroses_standing_orders so
        LEFT JOIN darkroses_bank_accounts ta ON so.to_iban = ta.iban
        WHERE so.created_by = ?
        ORDER BY so.created_at DESC
    ]], {xPlayer.identifier})
    
    return true, orders or {}
end

-- Dauerauftrag löschen
function StandingOrders.DeleteStandingOrder(source, orderId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Prüfe Berechtigung
    local order = MySQL.single.await(
        'SELECT * FROM darkroses_standing_orders WHERE id = ? AND created_by = ?',
        {orderId, xPlayer.identifier}
    )
    
    if not order then
        return false, 'Dauerauftrag nicht gefunden'
    end
    
    -- Lösche Dauerauftrag
    MySQL.update.await(
        'UPDATE darkroses_standing_orders SET status = "cancelled" WHERE id = ?',
        {orderId}
    )
    
    -- Log
    Database.AddTransaction({
        from_iban = order.from_iban,
        to_iban = order.to_iban,
        amount = 0,
        description = 'Dauerauftrag gelöscht (ID: ' .. orderId .. ')',
        transaction_type = 'standing_order_cancelled'
    })
    
    return true, 'Dauerauftrag gelöscht'
end

-- Dauerauftrag pausieren/aktivieren
function StandingOrders.ToggleStandingOrder(source, orderId, action)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Prüfe Berechtigung
    local order = MySQL.single.await(
        'SELECT * FROM darkroses_standing_orders WHERE id = ? AND created_by = ?',
        {orderId, xPlayer.identifier}
    )
    
    if not order then
        return false, 'Dauerauftrag nicht gefunden'
    end
    
    local newStatus = action == 'pause' and 'paused' or 'active'
    local reason = action == 'pause' and 'Manuell pausiert' or nil
    
    if action == 'resume' and order.status == 'paused' then
        -- Bei Wiederaufnahme nächste Ausführung neu berechnen
        local nextExecution = StandingOrders.CalculateNextExecution(order.interval_type)
        MySQL.update.await(
            'UPDATE darkroses_standing_orders SET status = ?, pause_reason = NULL, next_execution = ? WHERE id = ?',
            {newStatus, nextExecution, orderId}
        )
    else
        MySQL.update.await(
            'UPDATE darkroses_standing_orders SET status = ?, pause_reason = ? WHERE id = ?',
            {newStatus, reason, orderId}
        )
    end
    
    local actionText = action == 'pause' and 'pausiert' or 'aktiviert'
    return true, 'Dauerauftrag ' .. actionText
end

-- Automatische Verarbeitung alle 10 Minuten (um sicherzustellen, dass nichts verpasst wird)
CreateThread(function()
    while true do
        Wait(10 * 60 * 1000) -- 10 Minuten
        
        local currentHour = tonumber(os.date("%H"))
        -- Führe nur zwischen 7-8 Uhr aus (mit 10-Minuten-Checks)
        if currentHour == 7 then
            StandingOrders.ProcessDueOrders()
        end
    end
end)

-- Einmalige tägliche Verarbeitung um 7:05 Uhr (Fallback)
CreateThread(function()
    while true do
        local now = os.time()
        local date = os.date("*t", now)
        
        -- Berechne Zeit bis 7:05 Uhr morgen
        local tomorrow = now + (24 * 60 * 60)
        local targetDate = os.date("*t", tomorrow)
        targetDate.hour = 7
        targetDate.min = 5
        targetDate.sec = 0
        
        local targetTime = os.time(targetDate)
        local waitTime = (targetTime - now) * 1000
        
        if waitTime > 0 then
            Wait(waitTime)
        end
        
        print('^2[DarkRoses Banking]^7 Tägliche Dauerauftrag-Verarbeitung gestartet')
        local processed, failed = StandingOrders.ProcessDueOrders()
        
        if processed > 0 or failed > 0 then
            print(string.format(
                '^2[DarkRoses Banking]^7 Tägliche Verarbeitung abgeschlossen: %d erfolgreich, %d fehlgeschlagen',
                processed, failed
            ))
        end
        
        -- Warte bis zum nächsten Tag
        Wait(23 * 60 * 60 * 1000) -- 23 Stunden
    end
end)

-- Export Funktionen
exports('CreateStandingOrder', StandingOrders.CreateStandingOrder)
exports('ProcessStandingOrders', StandingOrders.ProcessDueOrders)
exports('GetPlayerStandingOrders', StandingOrders.GetPlayerStandingOrders)