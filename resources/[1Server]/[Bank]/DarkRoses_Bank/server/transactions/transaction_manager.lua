-- Transaction Manager Module

TransactionManager = {}

-- Transaktion hinzufügen
function TransactionManager.AddTransaction(data)
    local insertId = MySQL.insert.await([[
        INSERT INTO bank_transactions 
        (from_iban, to_iban, amount, transaction_type, description, created_at) 
        VALUES (?, ?, ?, ?, ?, NOW())
    ]], {
        data.fromIban,
        data.toIban,
        data.amount,
        data.transactionType,
        data.description
    })
    
    if Config.Debug and insertId then
        print(string.format("[BANK TRANSACTION] Transaktion hinzugefügt: ID=%d, Typ=%s, Betrag=%s", 
            insertId, data.transactionType, data.amount))
    end
    
    return insertId
end

-- Geld zwischen Konten transferieren
function TransactionManager.TransferMoney(source, fromIban, toIban, amount, description)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Betrag validieren
    local valid, validatedAmount = AccountSystem.ValidateAmount(amount, 1, Config.Limits.MaxTransfer)
    if not valid then
        return false, validatedAmount -- Error message
    end
    
    -- Quellkonto laden und validieren
    local fromAccount = Database.GetAccountByIBAN(fromIban)
    local fromValid, fromError = AccountSystem.ValidateAccount(fromAccount, identifier)
    if not fromValid then
        return false, fromError
    end
    
    -- Zielkonto laden
    local toAccount = Database.GetAccountByIBAN(toIban)
    if not toAccount or not toAccount.is_active then
        return false, "Zielkonto nicht gefunden oder nicht aktiv"
    end
    
    -- Selbst-Transfer verhindern
    if fromIban == toIban then
        return false, "Transfer auf das gleiche Konto nicht möglich"
    end
    
    -- Balance validierung für Quellkonto
    local balanceValid, balanceError = AccountSystem.ValidateBalance(fromAccount, validatedAmount, "withdraw")
    if not balanceValid then
        return false, balanceError
    end
    
    -- Balance validierung für Zielkonto
    local toBalanceValid, toBalanceError = AccountSystem.ValidateBalance(toAccount, validatedAmount, "deposit")
    if not toBalanceValid then
        return false, "Zielkonto: " .. toBalanceError
    end
    
    -- Balances berechnen
    local fromCurrentBalance = Database.SafeGetBalance(fromAccount)
    local toCurrentBalance = Database.SafeGetBalance(toAccount)
    local fromNewBalance = fromCurrentBalance - validatedAmount
    local toNewBalance = toCurrentBalance + validatedAmount
    
    if Config.Debug then
        print(string.format("[BANK TRANSFER] %s -> %s: %s (Von: %s->%s, Zu: %s->%s)", 
            fromIban, toIban, validatedAmount, fromCurrentBalance, fromNewBalance, toCurrentBalance, toNewBalance))
    end
    
    -- Transaktion durchführen (Atomisch)
    MySQL.transaction.await({
        {
            query = 'UPDATE bank_accounts SET balance = ? WHERE iban = ?',
            values = {fromNewBalance, fromIban}
        },
        {
            query = 'UPDATE bank_accounts SET balance = ? WHERE iban = ?',
            values = {toNewBalance, toIban}
        }
    })
    
    -- Transaktion protokollieren
    TransactionManager.AddTransaction({
        fromIban = fromIban,
        toIban = toIban,
        amount = validatedAmount,
        transactionType = "transfer",
        description = description or "Überweisung"
    })
    
    -- Benachrichtigung an Empfänger (falls online)
    local toPlayerIdentifier = toAccount.player_identifier
    local toPlayer = ESX.GetPlayerFromIdentifier(toPlayerIdentifier)
    if toPlayer then
        NotificationManager.Send(toPlayer.source, {
            title = "Überweisung erhalten",
            message = string.format("%s%s von %s erhalten", Config.Currency, validatedAmount, fromAccount.player_name),
            type = "success",
            duration = 6000,
            icon = "fas fa-arrow-down",
            sound = "money.ogg"
        })
    end
    
    if Config.Debug then
        print(string.format("[BANK TRANSFER] Erfolgreich: %s -> %s (%s)", fromIban, toIban, validatedAmount))
    end
    
    return true, "Überweisung erfolgreich", {
        fromNewBalance = fromNewBalance,
        toNewBalance = toNewBalance,
        amount = validatedAmount,
        toAccountName = toAccount.account_name,
        toPlayerName = toAccount.player_name
    }
end

-- Transaktion stornieren (nur für bestimmte Typen und zeitnah)
function TransactionManager.ReverseTransaction(source, transactionId, reason)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    -- Nur Admins können Transaktionen stornieren
    if not IsPlayerAceAllowed(source, "bank.admin") then
        return false, "Keine Berechtigung"
    end
    
    local transaction = MySQL.query.await([[
        SELECT * FROM bank_transactions 
        WHERE id = ? AND created_at > DATE_SUB(NOW(), INTERVAL 1 HOUR)
    ]], {transactionId})
    
    if not transaction[1] then
        return false, "Transaktion nicht gefunden oder zu alt (max. 1 Stunde)"
    end
    
    local trans = transaction[1]
    
    -- Nur bestimmte Typen können storniert werden
    if trans.transaction_type == "fee" or trans.transaction_type == "interest" then
        return false, "Dieser Transaktionstyp kann nicht storniert werden"
    end
    
    -- Reverse-Transaktion durchführen
    if trans.transaction_type == "transfer" then
        -- Transfer umkehren
        return TransactionManager.TransferMoney(source, trans.to_iban, trans.from_iban, trans.amount, "Stornierung: " .. reason)
    elseif trans.transaction_type == "deposit" then
        -- Einzahlung umkehren (Abhebung)
        return BalanceOperations.WithdrawMoney(source, trans.to_iban, trans.amount)
    elseif trans.transaction_type == "withdraw" then
        -- Abhebung umkehren (Einzahlung)
        return BalanceOperations.DepositMoney(source, trans.from_iban, trans.amount)
    end
    
    return false, "Unbekannter Transaktionstyp"
end

-- Transaktionsgebühren berechnen (für zukünftige Erweiterungen)
function TransactionManager.CalculateTransactionFee(amount, transactionType)
    -- Standard: Keine Gebühren
    if transactionType == "transfer" then
        if amount > 10000 then
            return math.floor(amount * 0.001) -- 0.1% für große Überweisungen
        end
    end
    
    return 0
end

-- Tägliche Transaktionslimits prüfen (für zukünftige Erweiterungen)
function TransactionManager.CheckDailyLimit(identifier, amount, transactionType)
    local dailyTotal = MySQL.scalar.await([[
        SELECT COALESCE(SUM(amount), 0) 
        FROM bank_transactions t
        JOIN bank_accounts a ON (t.from_iban = a.iban OR t.to_iban = a.iban)
        WHERE a.player_identifier = ? 
        AND t.transaction_type = ? 
        AND DATE(t.created_at) = CURDATE()
    ]], {identifier, transactionType})
    
    local dailyLimit = Config.Limits.DailyTransactionLimit or 500000
    
    if (dailyTotal + amount) > dailyLimit then
        return false, "Tägliches Transaktionslimit überschritten"
    end
    
    return true, "OK"
end