-- Transaction History Module

TransactionHistory = {}

-- Transaktions-Historie für Konto abrufen
function TransactionHistory.GetTransactionHistory(iban, limit, offset)
    limit = limit or 50
    offset = offset or 0
    
    local result = MySQL.query.await([[
        SELECT 
            t.*,
            fa.player_name as from_player_name,
            fa.account_name as from_account_name,
            ta.player_name as to_player_name,
            ta.account_name as to_account_name
        FROM bank_transactions t
        LEFT JOIN bank_accounts fa ON t.from_iban = fa.iban
        LEFT JOIN bank_accounts ta ON t.to_iban = ta.iban
        WHERE t.from_iban = ? OR t.to_iban = ? 
        ORDER BY t.created_at DESC 
        LIMIT ? OFFSET ?
    ]], {iban, iban, limit, offset})
    
    -- Zusätzliche Informationen hinzufügen
    if result then
        for _, transaction in ipairs(result) do
            transaction.is_incoming = (transaction.to_iban == iban)
            transaction.is_outgoing = (transaction.from_iban == iban)
            
            -- Freundliche Beschreibung generieren
            transaction.friendly_description = TransactionHistory.GenerateFriendlyDescription(transaction, iban)
            
            -- Formatierte Daten
            transaction.formatted_amount = TransactionHistory.FormatAmount(transaction.amount)
            transaction.formatted_date = TransactionHistory.FormatDate(transaction.created_at)
        end
    end
    
    return result or {}
end

-- Event Handler für Transaktionshistorie
function TransactionHistory.HandleGetTransactionHistory(iban, limit)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Konto validieren
    local account = Database.GetAccountByIBAN(iban)
    local accountValid, accountError = AccountSystem.ValidateAccount(account, identifier)
    if not accountValid then
        TriggerClientEvent('bank:receiveTransactionHistory', source, {})
        return
    end
    
    local transactions = TransactionHistory.GetTransactionHistory(iban, limit)
    TriggerClientEvent('bank:receiveTransactionHistory', source, transactions)
end

-- Freundliche Beschreibung generieren
function TransactionHistory.GenerateFriendlyDescription(transaction, currentIban)
    local desc = transaction.description or ""
    local type = transaction.transaction_type
    local isIncoming = (transaction.to_iban == currentIban)
    
    if type == "deposit" then
        return "Bargeld eingezahlt"
    elseif type == "withdraw" then
        return "Bargeld abgehoben"
    elseif type == "transfer" then
        if isIncoming then
            return string.format("Überweisung von %s", transaction.from_player_name or "Unbekannt")
        else
            return string.format("Überweisung an %s", transaction.to_player_name or "Unbekannt")
        end
    elseif type == "fee" then
        if desc:find("Kontoführung") then
            return "Wöchentliche Kontogebühr"
        elseif desc:find("Eröffnung") then
            return "Kontoeröffnungsgebühr"
        else
            return "Bankgebühr"
        end
    elseif type == "interest" then
        if desc:find("Sparbuch") then
            return "Sparbuch-Zinsen"
        else
            return "Zinsgutschrift"
        end
    end
    
    return desc
end

-- Betrag formatieren
function TransactionHistory.FormatAmount(amount)
    return string.format("%s%.2f", Config.Currency, amount)
end

-- Datum formatieren
function TransactionHistory.FormatDate(dateString)
    if not dateString then return "Unbekannt" end
    
    -- MySQL TIMESTAMP zu Lua-Zeit konvertieren
    local year, month, day, hour, min, sec = dateString:match("(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
    if not year then return dateString end
    
    local timestamp = os.time({
        year = tonumber(year),
        month = tonumber(month),
        day = tonumber(day),
        hour = tonumber(hour),
        min = tonumber(min),
        sec = tonumber(sec)
    })
    
    return os.date("%d.%m.%Y %H:%M", timestamp)
end

-- Transaktionsstatistiken für ein Konto
function TransactionHistory.GetAccountStatistics(iban, days)
    days = days or 30
    
    local stats = MySQL.query.await([[
        SELECT 
            transaction_type,
            COUNT(*) as count,
            SUM(CASE WHEN to_iban = ? THEN amount ELSE 0 END) as total_incoming,
            SUM(CASE WHEN from_iban = ? THEN amount ELSE 0 END) as total_outgoing
        FROM bank_transactions 
        WHERE (from_iban = ? OR to_iban = ?) 
        AND created_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
        GROUP BY transaction_type
    ]], {iban, iban, iban, iban, days})
    
    local result = {
        period_days = days,
        total_transactions = 0,
        total_incoming = 0,
        total_outgoing = 0,
        by_type = {}
    }
    
    if stats then
        for _, stat in ipairs(stats) do
            result.total_transactions = result.total_transactions + stat.count
            result.total_incoming = result.total_incoming + stat.total_incoming
            result.total_outgoing = result.total_outgoing + stat.total_outgoing
            
            result.by_type[stat.transaction_type] = {
                count = stat.count,
                incoming = stat.total_incoming,
                outgoing = stat.total_outgoing
            }
        end
    end
    
    result.net_change = result.total_incoming - result.total_outgoing
    
    return result
end

-- Transaktionen nach Kriterien suchen
function TransactionHistory.SearchTransactions(iban, criteria)
    local whereClause = "WHERE (from_iban = ? OR to_iban = ?)"
    local params = {iban, iban}
    
    if criteria.type then
        whereClause = whereClause .. " AND transaction_type = ?"
        table.insert(params, criteria.type)
    end
    
    if criteria.min_amount then
        whereClause = whereClause .. " AND amount >= ?"
        table.insert(params, criteria.min_amount)
    end
    
    if criteria.max_amount then
        whereClause = whereClause .. " AND amount <= ?"
        table.insert(params, criteria.max_amount)
    end
    
    if criteria.date_from then
        whereClause = whereClause .. " AND created_at >= ?"
        table.insert(params, criteria.date_from)
    end
    
    if criteria.date_to then
        whereClause = whereClause .. " AND created_at <= ?"
        table.insert(params, criteria.date_to)
    end
    
    if criteria.description then
        whereClause = whereClause .. " AND description LIKE ?"
        table.insert(params, "%" .. criteria.description .. "%")
    end
    
    local query = string.format([[
        SELECT 
            t.*,
            fa.player_name as from_player_name,
            fa.account_name as from_account_name,
            ta.player_name as to_player_name,
            ta.account_name as to_account_name
        FROM bank_transactions t
        LEFT JOIN bank_accounts fa ON t.from_iban = fa.iban
        LEFT JOIN bank_accounts ta ON t.to_iban = ta.iban
        %s
        ORDER BY t.created_at DESC 
        LIMIT %d
    ]], whereClause, criteria.limit or 100)
    
    local result = MySQL.query.await(query, params)
    
    return result or {}
end

-- Monatsauszug generieren
function TransactionHistory.GenerateMonthlyStatement(iban, year, month)
    local startDate = string.format("%04d-%02d-01", year, month)
    local endDate = string.format("%04d-%02d-31", year, month) -- MySQL begrenzt automatisch auf letzten Tag
    
    local transactions = MySQL.query.await([[
        SELECT 
            t.*,
            fa.player_name as from_player_name,
            ta.player_name as to_player_name
        FROM bank_transactions t
        LEFT JOIN bank_accounts fa ON t.from_iban = fa.iban
        LEFT JOIN bank_accounts ta ON t.to_iban = ta.iban
        WHERE (t.from_iban = ? OR t.to_iban = ?)
        AND DATE(t.created_at) >= ? 
        AND DATE(t.created_at) <= ?
        ORDER BY t.created_at ASC
    ]], {iban, iban, startDate, endDate})
    
    -- Kontostand am Monatsanfang berechnen
    local startBalance = MySQL.scalar.await([[
        SELECT 
            (SELECT COALESCE(SUM(amount), 0) FROM bank_transactions WHERE to_iban = ? AND created_at < ?) -
            (SELECT COALESCE(SUM(amount), 0) FROM bank_transactions WHERE from_iban = ? AND created_at < ?)
    ]], {iban, startDate, iban, startDate}) or 0
    
    return {
        iban = iban,
        period = {
            year = year,
            month = month,
            start_date = startDate,
            end_date = endDate
        },
        start_balance = startBalance,
        transactions = transactions or {},
        generated_at = os.date("%Y-%m-%d %H:%M:%S")
    }
end