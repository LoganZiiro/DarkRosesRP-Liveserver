-- ===========================
-- BANK SYSTEM - BALANCE OPERATIONS (MODULAR) - KORRIGIERT
-- ===========================

BalanceOperations = {}
BalanceOperations.__index = BalanceOperations

-- ===========================
-- GELD EINZAHLEN
-- ===========================
function BalanceOperations.DepositMoney(identifier, accountId, amount, callback)
    if Config.Debug then
        print(string.format("^3[BALANCE OPS] Einzahlung: $%.2f auf Konto %d für %s^7", amount, accountId, identifier))
    end
    
    -- Eingabe validieren
    amount = tonumber(amount)
    accountId = tonumber(accountId)
    
    if not amount or amount <= 0 or not accountId then
        callback(false, "Ungültige Eingabe")
        return
    end
    
    if amount > (Config.Accounts.MaxSingleTransaction or 1000000) then
        callback(false, "Betrag zu hoch für eine Transaktion")
        return
    end
    
    -- Konto validieren
    if AccountSystem and AccountSystem.ValidateAccountAccess then
        AccountSystem.ValidateAccountAccess(identifier, accountId, function(hasAccess, account)
            if not hasAccess then
                callback(false, "Kein Zugriff auf das Konto")
                return
            end
            
            -- Spieler-Bargeld prüfen
            local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
            if not xPlayer then
                callback(false, "Spieler nicht gefunden")
                return
            end
            
            local playerMoney = xPlayer.getMoney()
            if playerMoney < amount then
                callback(false, "Nicht genug Bargeld")
                return
            end
            
            -- Neuen Kontostand berechnen
            local currentBalance = tonumber(account.balance) or 0
            local newBalance = currentBalance + amount
            
            -- Maximal-Guthaben prüfen
            if newBalance > (Config.Accounts.MaxAccountBalance or 10000000) then
                callback(false, "Maximales Kontoguthaben würde überschritten")
                return
            end
            
            -- Transaktion durchführen
            if Database and Database.UpdateAccountBalance then
                Database.UpdateAccountBalance(accountId, newBalance, function(success)
                    if success then
                        -- Bargeld vom Spieler abziehen
                        xPlayer.removeMoney(amount)
                        
                        -- Transaktion aufzeichnen
                        if Database and Database.AddTransaction then
                            Database.AddTransaction(
                                identifier,
                                accountId,
                                nil, -- kein savings_id
                                'deposit',
                                amount,
                                newBalance,
                                nil, -- keine reference_account
                                'Bargeld-Einzahlung',
                                function() end
                            )
                        end
                        
                        if Config.Debug then
                            print(string.format("^2[BALANCE OPS] Einzahlung erfolgreich: $%.2f, neuer Stand: $%.2f^7", amount, newBalance))
                        end
                        
                        callback(true, string.format("Erfolgreich $%.2f eingezahlt", amount))
                    else
                        callback(false, "Datenbankfehler bei der Einzahlung")
                    end
                end)
            else
                callback(false, "Database.UpdateAccountBalance nicht verfügbar")
            end
        end)
    else
        callback(false, "AccountSystem.ValidateAccountAccess nicht verfügbar")
    end
end

-- ===========================
-- GELD ABHEBEN
-- ===========================
function BalanceOperations.WithdrawMoney(identifier, accountId, amount, callback)
    if Config.Debug then
        print(string.format("^3[BALANCE OPS] Abhebung: $%.2f von Konto %d für %s^7", amount, accountId, identifier))
    end
    
    -- Eingabe validieren
    amount = tonumber(amount)
    accountId = tonumber(accountId)
    
    if not amount or amount <= 0 or not accountId then
        callback(false, "Ungültige Eingabe")
        return
    end
    
    if amount > (Config.Accounts.MaxSingleTransaction or 1000000) then
        callback(false, "Betrag zu hoch für eine Transaktion")
        return
    end
    
    -- Konto validieren
    if AccountSystem and AccountSystem.ValidateAccountAccess then
        AccountSystem.ValidateAccountAccess(identifier, accountId, function(hasAccess, account)
            if not hasAccess then
                callback(false, "Kein Zugriff auf das Konto")
                return
            end
            
            -- Kontostand prüfen
            local currentBalance = tonumber(account.balance) or 0
            if currentBalance < amount then
                callback(false, "Nicht genug Guthaben auf dem Konto")
                return
            end
            
            -- Abhebungsgebühr berechnen (falls konfiguriert)
            local fee = 0
            if Config.Fees and Config.Fees.WithdrawFee and Config.Fees.WithdrawFee > 0 then
                fee = math.min(amount * (Config.Fees.WithdrawFee / 100), Config.Fees.MaxWithdrawFee or 50)
            end
            
            local totalDeduction = amount + fee
            
            if currentBalance < totalDeduction then
                callback(false, string.format("Nicht genug Guthaben (inkl. Gebühr: $%.2f)", fee))
                return
            end
            
            -- Spieler finden
            local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
            if not xPlayer then
                callback(false, "Spieler nicht gefunden")
                return
            end
            
            -- Neuen Kontostand berechnen
            local newBalance = currentBalance - totalDeduction
            
            -- Transaktion durchführen
            if Database and Database.UpdateAccountBalance then
                Database.UpdateAccountBalance(accountId, newBalance, function(success)
                    if success then
                        -- Bargeld zum Spieler hinzufügen
                        xPlayer.addMoney(amount)
                        
                        -- Transaktionen aufzeichnen
                        if Database and Database.AddTransaction then
                            -- Haupttransaktion
                            Database.AddTransaction(
                                identifier,
                                accountId,
                                nil, -- kein savings_id
                                'withdraw',
                                amount,
                                newBalance + fee, -- Balance vor Gebühr
                                nil, -- keine reference_account
                                'Bargeld-Abhebung',
                                function() end
                            )
                            
                            -- Gebührentransaktion (falls vorhanden)
                            if fee > 0 then
                                Database.AddTransaction(
                                    identifier,
                                    accountId,
                                    nil,
                                    'fee',
                                    fee,
                                    newBalance,
                                    nil,
                                    'Abhebungsgebühr',
                                    function() end
                                )
                            end
                        end
                        
                        if Config.Debug then
                            print(string.format("^2[BALANCE OPS] Abhebung erfolgreich: $%.2f (Gebühr: $%.2f), neuer Stand: $%.2f^7", amount, fee, newBalance))
                        end
                        
                        local message = string.format("Erfolgreich $%.2f abgehoben", amount)
                        if fee > 0 then
                            message = message .. string.format(" (Gebühr: $%.2f)", fee)
                        end
                        
                        callback(true, message)
                    else
                        callback(false, "Datenbankfehler bei der Abhebung")
                    end
                end)
            else
                callback(false, "Database.UpdateAccountBalance nicht verfügbar")
            end
        end)
    else
        callback(false, "AccountSystem.ValidateAccountAccess nicht verfügbar")
    end
end

-- ===========================
-- GELD ÜBERWEISEN
-- ===========================
function BalanceOperations.TransferMoney(senderIdentifier, fromAccountId, toAccountNumber, amount, callback)
    if Config.Debug then
        print(string.format("^3[BALANCE OPS] Überweisung: $%.2f von Konto %d zu %s^7", amount, fromAccountId, toAccountNumber))
    end
    
    -- Eingabe validieren
    amount = tonumber(amount)
    fromAccountId = tonumber(fromAccountId)
    
    if not amount or amount <= 0 or not fromAccountId or not toAccountNumber then
        callback(false, "Ungültige Eingabe")
        return
    end
    
    if amount > (Config.Accounts.MaxSingleTransaction or 1000000) then
        callback(false, "Betrag zu hoch für eine Transaktion")
        return
    end
    
    -- Sender-Konto validieren
    if AccountSystem and AccountSystem.ValidateAccountAccess then
        AccountSystem.ValidateAccountAccess(senderIdentifier, fromAccountId, function(hasAccess, senderAccount)
            if not hasAccess then
                callback(false, "Kein Zugriff auf das Sender-Konto")
                return
            end
            
            -- Ziel-Konto finden
            if AccountSystem and AccountSystem.GetAccountByNumber then
                AccountSystem.GetAccountByNumber(toAccountNumber, function(receiverAccount)
                    if not receiverAccount then
                        callback(false, "Ziel-Konto nicht gefunden")
                        return
                    end
                    
                    -- Nicht an sich selbst überweisen
                    if senderAccount.account_number == toAccountNumber then
                        callback(false, "Überweisung an das gleiche Konto nicht möglich")
                        return
                    end
                    
                    -- Sender-Kontostand prüfen
                    local senderBalance = tonumber(senderAccount.balance) or 0
                    
                    -- Überweisungsgebühr berechnen
                    local fee = 0
                    if Config.Fees and Config.Fees.TransferFee and Config.Fees.TransferFee > 0 then
                        fee = math.min(amount * (Config.Fees.TransferFee / 100), Config.Fees.MaxTransferFee or 100)
                    end
                    
                    local totalDeduction = amount + fee
                    
                    if senderBalance < totalDeduction then
                        callback(false, string.format("Nicht genug Guthaben (inkl. Gebühr: $%.2f)", fee))
                        return
                    end
                    
                    -- Neue Kontostände berechnen
                    local newSenderBalance = senderBalance - totalDeduction
                    local newReceiverBalance = (tonumber(receiverAccount.balance) or 0) + amount
                    
                    -- Receiver Balance Limit prüfen
                    if newReceiverBalance > (Config.Accounts.MaxAccountBalance or 10000000) then
                        callback(false, "Maximales Guthaben des Ziel-Kontos würde überschritten")
                        return
                    end
                    
                    -- Beide Kontostände aktualisieren
                    if Database and Database.UpdateAccountBalance then
                        Database.UpdateAccountBalance(fromAccountId, newSenderBalance, function(senderSuccess)
                            if senderSuccess then
                                Database.UpdateAccountBalance(receiverAccount.id, newReceiverBalance, function(receiverSuccess)
                                    if receiverSuccess then
                                        -- Transaktionen aufzeichnen
                                        if Database and Database.AddTransaction then
                                            -- Sender-Transaktion
                                            Database.AddTransaction(
                                                senderIdentifier,
                                                fromAccountId,
                                                nil,
                                                'transfer_out',
                                                amount,
                                                newSenderBalance + fee, -- Balance vor Gebühr
                                                toAccountNumber,
                                                'Überweisung an ' .. toAccountNumber,
                                                function() end
                                            )
                                            
                                            -- Receiver-Transaktion
                                            Database.AddTransaction(
                                                receiverAccount.player_identifier,
                                                receiverAccount.id,
                                                nil,
                                                'transfer_in',
                                                amount,
                                                newReceiverBalance,
                                                senderAccount.account_number,
                                                'Überweisung von ' .. senderAccount.account_number,
                                                function() end
                                            )
                                            
                                            -- Gebührentransaktion (falls vorhanden)
                                            if fee > 0 then
                                                Database.AddTransaction(
                                                    senderIdentifier,
                                                    fromAccountId,
                                                    nil,
                                                    'fee',
                                                    fee,
                                                    newSenderBalance,
                                                    nil,
                                                    'Überweisungsgebühr',
                                                    function() end
                                                )
                                            end
                                        end
                                        
                                        if Config.Debug then
                                            print(string.format("^2[BALANCE OPS] Überweisung erfolgreich: $%.2f (Gebühr: $%.2f)^7", amount, fee))
                                        end
                                        
                                        local message = string.format("Erfolgreich $%.2f an %s überwiesen", amount, toAccountNumber)
                                        if fee > 0 then
                                            message = message .. string.format(" (Gebühr: $%.2f)", fee)
                                        end
                                        
                                        callback(true, message)
                                    else
                                        -- Rollback bei Receiver-Fehler
                                        Database.UpdateAccountBalance(fromAccountId, senderBalance, function() end)
                                        callback(false, "Fehler beim Gutschreiben auf Ziel-Konto")
                                    end
                                end)
                            else
                                callback(false, "Fehler beim Abbuchen vom Sender-Konto")
                            end
                        end)
                    else
                        callback(false, "Database.UpdateAccountBalance nicht verfügbar")
                    end
                end)
            else
                callback(false, "AccountSystem.GetAccountByNumber nicht verfügbar")
            end
        end)
    else
        callback(false, "AccountSystem.ValidateAccountAccess nicht verfügbar")
    end
end

-- ===========================
-- INITIALIZATION
-- ===========================
function BalanceOperations.Initialize()
    if Config.Debug then
        print("^2[BALANCE OPS] Balance Operations initialisiert^7")
    end
    
    return true
end

-- Resource Start Handler
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Citizen.SetTimeout(2000, function()
            BalanceOperations.Initialize()
        end)
    end
end)