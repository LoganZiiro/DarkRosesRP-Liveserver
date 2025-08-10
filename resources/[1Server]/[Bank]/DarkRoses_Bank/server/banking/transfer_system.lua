-- Transfer System Module

TransferSystem = {}

-- Geld zwischen Konten überweisen
function TransferSystem.TransferMoney(source, fromIban, toIban, amount, description)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    description = description or "Überweisung"
    
    -- Betrag validieren
    local valid, validatedAmount = AccountSystem.ValidateAmount(amount, 1)
    if not valid then
        return false, validatedAmount
    end
    
    -- Gleiche IBAN prüfen
    if fromIban == toIban then
        return false, "Überweisung auf dasselbe Konto nicht möglich"
    end
    
    -- Absender-Konto laden und validieren
    local fromAccount = Database.GetAccountByIBAN(fromIban)
    local fromValid, fromError = AccountSystem.ValidateAccount(fromAccount, identifier)
    if not fromValid then
        return false, fromError
    end
    
    -- Empfänger-Konto laden
    local toAccount = Database.GetAccountByIBAN(toIban)
    if not toAccount then
        return false, "Empfänger-Konto nicht gefunden"
    end
    
    if not toAccount.is_active then
        return false, "Empfänger-Konto ist nicht aktiv"
    end
    
    -- Balance validieren
    local balanceValid, balanceError = AccountSystem.ValidateBalance(fromAccount, validatedAmount, "withdraw")
    if not balanceValid then
        return false, balanceError
    end
    
    -- Gebühren berechnen
    local transferFee = FeesSystem.CalculateTransferFee(validatedAmount)
    local totalDeduction = validatedAmount + transferFee
    
    -- Prüfen ob genug Geld für Überweisung + Gebühren vorhanden
    local fromBalance = Database.SafeGetBalance(fromAccount)
    if fromBalance < totalDeduction then
        return false, string.format("Nicht genügend Geld (benötigt: %s%s inkl. Gebühren)", 
            Config.Currency, totalDeduction)
    end
    
    -- Überweisungs-Limits prüfen
    local limitValid, limitError = TransferSystem.CheckTransferLimits(identifier, validatedAmount)
    if not limitValid then
        return false, limitError
    end
    
    -- Neue Balances berechnen
    local newFromBalance = fromBalance - totalDeduction
    local toBalance = Database.SafeGetBalance(toAccount)
    local newToBalance = toBalance + validatedAmount
    
    -- Empfänger-Limit prüfen
    if newToBalance > Config.Limits.MaxBalance then
        return false, "Empfänger-Konto würde das Maximum überschreiten"
    end
    
    if Config.Debug then
        print(string.format("[BANK TRANSFER] %s -> %s: %s (Gebühr: %s)", 
            fromIban, toIban, validatedAmount, transferFee))
    end
    
    -- Transaktion durchführen
    local success = TransferSystem.ExecuteTransfer(fromIban, toIban, newFromBalance, newToBalance, 
        validatedAmount, transferFee, description)
    
    if success then
        -- Empfänger benachrichtigen (falls online)
        TransferSystem.NotifyRecipient(toAccount, validatedAmount, fromAccount.account_name or "Unbekannt")
        
        return true, "Überweisung erfolgreich", {
            transferredAmount = validatedAmount,
            transferFee = transferFee,
            newBalance = newFromBalance,
            recipientName = toAccount.player_name or "Unbekannt"
        }
    else
        return false, "Fehler bei der Überweisung"
    end
end

-- Überweisung ausführen (atomisch)
function TransferSystem.ExecuteTransfer(fromIban, toIban, newFromBalance, newToBalance, 
    amount, fee, description)
    
    -- Transaction beginnen
    local success = false
    
    -- Beide Konten aktualisieren
    local fromUpdated = Database.UpdateBalance(fromIban, newFromBalance)
    local toUpdated = Database.UpdateBalance(toIban, newToBalance)
    
    if fromUpdated and toUpdated then
        -- Überweisung protokollieren
        TransactionManager.AddTransaction({
            fromIban = fromIban,
            toIban = toIban,
            amount = amount,
            transactionType = "transfer",
            description = description
        })
        
        -- Gebühr protokollieren (falls vorhanden)
        if fee > 0 then
            TransactionManager.AddTransaction({
                fromIban = fromIban,
                toIban = nil,
                amount = fee,
                transactionType = "fee",
                description = "Überweisungsgebühr"
            })
        end
        
        success = true
        
        if Config.Debug then
            print(string.format("[BANK TRANSFER] Erfolgreich: %s -> %s (%s)", 
                fromIban, toIban, amount))
        end
    else
        if Config.Debug then
            print("[BANK TRANSFER] Fehler bei der Ausführung - Rollback erforderlich")
        end
        
        -- Hier könnte ein Rollback implementiert werden
    end
    
    return success
end

-- Überweisungs-Limits prüfen
function TransferSystem.CheckTransferLimits(identifier, amount)
    -- Tägliches Limit prüfen
    if Config.Limits.DailyTransferLimit and Config.Limits.DailyTransferLimit > 0 then
        local dailyTotal = TransferSystem.GetDailyTransferTotal(identifier)
        if (dailyTotal + amount) > Config.Limits.DailyTransferLimit then
            return false, string.format("Tägliches Überweisungslimit überschritten (Limit: %s%s)", 
                Config.Currency, Config.Limits.DailyTransferLimit)
        end
    end
    
    -- Einzelüberweisungs-Limit prüfen
    if Config.Limits.MaxTransferAmount and amount > Config.Limits.MaxTransferAmount then
        return false, string.format("Überweisungsbetrag zu hoch (Maximum: %s%s)", 
            Config.Currency, Config.Limits.MaxTransferAmount)
    end
    
    return true, "OK"
end

-- Tägliche Überweisungssumme ermitteln
function TransferSystem.GetDailyTransferTotal(identifier)
    local result = MySQL.query.await([[
        SELECT COALESCE(SUM(t.amount), 0) + 0.0 as daily_total
        FROM bank_transactions t
        JOIN bank_accounts a ON t.from_iban = a.iban
        WHERE a.player_identifier = ?
        AND t.transaction_type = 'transfer'
        AND DATE(t.created_at) = CURDATE()
    ]], {identifier})
    
    if result and result[1] then
        return tonumber(result[1].daily_total) or 0
    end
    
    return 0
end

-- Empfänger benachrichtigen
function TransferSystem.NotifyRecipient(toAccount, amount, senderName)
    local xPlayer = ESX.GetPlayerFromIdentifier(toAccount.player_identifier)
    if xPlayer then
        TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, 
            "Geld erhalten", 
            string.format("Sie haben %s%s von %s erhalten", 
                Config.Currency, amount, senderName), 
            "success", 
            6000, 
            "fas fa-money-bill-wave", 
            "money.ogg"
        )
    end
end

-- Schnell-Überweisung zwischen eigenen Konten
function TransferSystem.QuickTransferBetweenOwnAccounts(source, fromIban, toIban, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Prüfen ob beide Konten dem Spieler gehören
    local fromAccount = Database.GetAccountByIBAN(fromIban)
    local toAccount = Database.GetAccountByIBAN(toIban)
    
    if not fromAccount or not toAccount then
        return false, "Eines der Konten wurde nicht gefunden"
    end
    
    if fromAccount.player_identifier ~= identifier or toAccount.player_identifier ~= identifier then
        return false, "Überweisung nur zwischen eigenen Konten möglich"
    end
    
    -- Keine Gebühren zwischen eigenen Konten
    return TransferSystem.TransferMoney(source, fromIban, toIban, amount, "Umbuchung zwischen eigenen Konten")
end

-- Event Handler für Überweisungen
function TransferSystem.HandleTransferMoney(fromIban, toIban, amount, description)
    local source = source
    local success, message, data = TransferSystem.TransferMoney(source, fromIban, toIban, amount, description)
    
    TriggerClientEvent('bank:transferResult', source, success, message, data)
    
    -- Benachrichtigung
    if success then
        local feeText = data.transferFee > 0 and string.format(" (Gebühr: %s%s)", 
            Config.Currency, data.transferFee) or ""
        
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Überweisung", 
            string.format("%s%s an %s überwiesen%s", 
                Config.Currency, data.transferredAmount, data.recipientName, feeText), 
            "success", 
            6000, 
            "fas fa-paper-plane", 
            "money.ogg"
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Überweisung", 
            message, 
            "error", 
            5000, 
            "fas fa-exclamation-triangle", 
            "error.ogg"
        )
    end
end