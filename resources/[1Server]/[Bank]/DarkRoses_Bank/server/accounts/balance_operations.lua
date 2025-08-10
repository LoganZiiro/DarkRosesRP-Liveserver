-- Balance Operations Module

BalanceOperations = {}

-- Geld einzahlen
function BalanceOperations.DepositMoney(source, iban, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Betrag validieren
    local valid, validatedAmount = AccountSystem.ValidateAmount(amount, 1)
    if not valid then
        return false, validatedAmount -- Error message
    end
    
    -- Spieler-Bargeld prüfen
    if xPlayer.getMoney() < validatedAmount then
        return false, "Nicht genügend Bargeld"
    end
    
    -- Konto laden und validieren
    local account = Database.GetAccountByIBAN(iban)
    local accountValid, accountError = AccountSystem.ValidateAccount(account, identifier)
    if not accountValid then
        return false, accountError
    end
    
    -- Balance validieren
    local balanceValid, balanceError = AccountSystem.ValidateBalance(account, validatedAmount, "deposit")
    if not balanceValid then
        return false, balanceError
    end
    
    -- Balance als Zahl konvertieren
    local currentBalance = Database.SafeGetBalance(account)
    local newBalance = currentBalance + validatedAmount
    
    if Config.Debug then
        print(string.format("[BANK DEPOSIT] IBAN: %s, Aktuell: %s, Einzahlung: %s, Neu: %s", 
            iban, currentBalance, validatedAmount, newBalance))
    end
    
    -- Transaktion durchführen
    if Database.UpdateBalance(iban, newBalance) then
        xPlayer.removeMoney(validatedAmount)
        
        -- Transaktion protokollieren
        TransactionManager.AddTransaction({
            fromIban = nil,
            toIban = iban,
            amount = validatedAmount,
            transactionType = "deposit",
            description = "Bargeld-Einzahlung"
        })
        
        if Config.Debug then
            print(string.format("[BANK DEPOSIT] Erfolgreich: %s -> %s", validatedAmount, newBalance))
        end
        
        return true, "Geld erfolgreich eingezahlt", newBalance
    else
        return false, "Fehler bei der Einzahlung"
    end
end

-- Geld abheben
function BalanceOperations.WithdrawMoney(source, iban, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Betrag validieren
    local valid, validatedAmount = AccountSystem.ValidateAmount(amount, 1)
    if not valid then
        return false, validatedAmount -- Error message
    end
    
    -- Konto laden und validieren
    local account = Database.GetAccountByIBAN(iban)
    local accountValid, accountError = AccountSystem.ValidateAccount(account, identifier)
    if not accountValid then
        return false, accountError
    end
    
    -- Balance validieren
    local balanceValid, balanceError = AccountSystem.ValidateBalance(account, validatedAmount, "withdraw")
    if not balanceValid then
        return false, balanceError
    end
    
    -- Balance als Zahl konvertieren
    local currentBalance = Database.SafeGetBalance(account)
    local newBalance = currentBalance - validatedAmount
    
    if Config.Debug then
        print(string.format("[BANK WITHDRAW] IBAN: %s, Aktuell: %s, Abhebung: %s, Neu: %s", 
            iban, currentBalance, validatedAmount, newBalance))
    end
    
    -- Transaktion durchführen
    if Database.UpdateBalance(iban, newBalance) then
        xPlayer.addMoney(validatedAmount)
        
        -- Transaktion protokollieren
        TransactionManager.AddTransaction({
            fromIban = iban,
            toIban = nil,
            amount = validatedAmount,
            transactionType = "withdraw",
            description = "Bargeld-Abhebung"
        })
        
        if Config.Debug then
            print(string.format("[BANK WITHDRAW] Erfolgreich: %s -> %s", validatedAmount, newBalance))
        end
        
        return true, "Geld erfolgreich abgehoben", newBalance
    else
        return false, "Fehler bei der Abhebung"
    end
end

-- Event Handler für Einzahlungen
function BalanceOperations.HandleDepositMoney(iban, amount)
    local source = source
    local success, message, newBalance = BalanceOperations.DepositMoney(source, iban, amount)
    
    TriggerClientEvent('bank:transactionResult', source, success, message, newBalance, 'deposit')
    
    -- Benachrichtigung
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Einzahlung", 
            Config.Currency .. amount .. " erfolgreich eingezahlt", 
            "success", 
            4000, 
            "fas fa-plus-circle", 
            "money.ogg"
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Einzahlung", 
            message, 
            "error", 
            5000, 
            "fas fa-exclamation-triangle", 
            "error.ogg"
        )
    end
end

-- Event Handler für Abhebungen
function BalanceOperations.HandleWithdrawMoney(iban, amount)
    local source = source
    local success, message, newBalance = BalanceOperations.WithdrawMoney(source, iban, amount)
    
    TriggerClientEvent('bank:transactionResult', source, success, message, newBalance, 'withdraw')
    
    -- Benachrichtigung
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Abhebung", 
            Config.Currency .. amount .. " erfolgreich abgehoben", 
            "success", 
            4000, 
            "fas fa-minus-circle", 
            "money.ogg"
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Abhebung", 
            message, 
            "error", 
            5000, 
            "fas fa-exclamation-triangle", 
            "error.ogg"
        )
    end
end