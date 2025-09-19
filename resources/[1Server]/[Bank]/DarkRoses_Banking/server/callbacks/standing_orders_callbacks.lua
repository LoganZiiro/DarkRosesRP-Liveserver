-- server/callbacks/standing_orders_callbacks.lua
-- Füge zu server/callbacks.lua hinzu

-- Hole alle Daueraufträge eines Spielers
ESX.RegisterServerCallback('DarkRoses_Banking:getStandingOrders', function(source, cb)
    local success, orders = StandingOrders.GetPlayerStandingOrders(source)
    if success then
        cb(orders)
    else
        cb(nil)
    end
end)

-- Validiere Dauerauftrag-Daten
ESX.RegisterServerCallback('DarkRoses_Banking:validateStandingOrder', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(false, 'Spieler nicht gefunden')
        return
    end
    
    -- Validierung
    if not data.fromIban or not data.toIban or not data.amount or not data.interval then
        cb(false, 'Fehlende Daten')
        return
    end
    
    local amount = tonumber(data.amount)
    if not amount or amount < Config.StandingOrders.minAmount or amount > Config.StandingOrders.maxAmount then
        cb(false, 'Betrag außerhalb der Limits (' .. Config.StandingOrders.minAmount .. ' - ' .. Config.StandingOrders.maxAmount .. ')')
        return
    end
    
    if data.fromIban == data.toIban then
        cb(false, 'Kann nicht an dasselbe Konto überweisen')
        return
    end
    
    -- Prüfe gültige Intervalle
    if not Config.StandingOrders.intervals[data.interval] then
        cb(false, 'Ungültiges Intervall')
        return
    end
    
    -- Prüfe Absender-Konto
    local fromAccount = Database.GetAccountByIBAN(data.fromIban)
    if not fromAccount then
        cb(false, 'Absender-Konto nicht gefunden')
        return
    end
    
    if fromAccount.owner ~= xPlayer.identifier then
        cb(false, 'Nicht dein Konto')
        return
    end
    
    if fromAccount.is_frozen == 1 then
        cb(false, 'Konto ist eingefroren')
        return
    end
    
    -- Prüfe Empfänger-Konto
    local toAccount = Database.GetAccountByIBAN(data.toIban)
    if not toAccount then
        cb(false, 'Empfänger-IBAN ungültig')
        return
    end
    
    if toAccount.is_frozen == 1 then
        cb(false, 'Empfänger-Konto ist eingefroren')
        return
    end
    
    -- Prüfe maximale Anzahl Daueraufträge
    local existingOrders = MySQL.query.await(
        'SELECT COUNT(*) as count FROM darkroses_standing_orders WHERE from_iban = ? AND status = "active"',
        {data.fromIban}
    )
    
    if existingOrders and existingOrders[1] and existingOrders[1].count >= Config.StandingOrders.maxOrdersPerAccount then
        cb(false, 'Maximale Anzahl Daueraufträge erreicht (' .. Config.StandingOrders.maxOrdersPerAccount .. ')')
        return
    end
    
    cb(true, {
        fromAccountName = fromAccount.account_name,
        toAccountName = toAccount.account_name,
        intervalName = Config.StandingOrders.intervals[data.interval].name
    })
end)

-- Admin: Hole alle Daueraufträge
ESX.RegisterServerCallback('DarkRoses_Banking:getAllStandingOrdersAdmin', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(nil)
        return
    end
    
    local group = xPlayer.getGroup()
    local isAdmin = false
    for i = 1, #Config.Admin.groups do
        if group == Config.Admin.groups[i] then
            isAdmin = true
            break
        end
    end
    
    if not isAdmin then
        cb(nil)
        return
    end
    
    local orders = MySQL.query.await([[
        SELECT so.*, 
               fa.account_name as from_account_name,
               ta.account_name as to_account_name,
               so.created_by as owner_identifier
        FROM darkroses_standing_orders so
        LEFT JOIN darkroses_bank_accounts fa ON so.from_iban = fa.iban
        LEFT JOIN darkroses_bank_accounts ta ON so.to_iban = ta.iban
        ORDER BY so.created_at DESC
    ]])
    
    cb(orders or {})
end)

-- Dauerauftrag Details abrufen
ESX.RegisterServerCallback('DarkRoses_Banking:getStandingOrderDetails', function(source, cb, orderId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(nil)
        return
    end
    
    local order = MySQL.single.await([[
        SELECT so.*, 
               fa.account_name as from_account_name, fa.balance as from_balance,
               ta.account_name as to_account_name
        FROM darkroses_standing_orders so
        LEFT JOIN darkroses_bank_accounts fa ON so.from_iban = fa.iban
        LEFT JOIN darkroses_bank_accounts ta ON so.to_iban = ta.iban
        WHERE so.id = ? AND so.created_by = ?
    ]], {orderId, xPlayer.identifier})
    
    if order then
        -- Hole letzte Ausführungen
        local executions = MySQL.query.await(
            'SELECT * FROM darkroses_standing_order_logs WHERE standing_order_id = ? ORDER BY execution_date DESC LIMIT 10',
            {orderId}
        )
        
        order.recent_executions = executions or {}
        cb(order)
    else
        cb(nil)
    end
end)