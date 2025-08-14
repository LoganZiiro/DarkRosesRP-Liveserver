AccountManagement = {}

-- Geld einzahlen
function AccountManagement.Deposit(source, iban, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Validierung
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, 'Ungültiger Betrag'
    end
    
    if amount < Config.Banking.minDeposit or amount > Config.Banking.maxDeposit then
        return false, 'Betrag außerhalb der Limits'
    end
    
    local account = Database.GetAccountByIBAN(iban)
    if not account then
        return false, 'Konto nicht gefunden'
    end
    
    if account.owner ~= xPlayer.identifier then
        return false, 'Nicht dein Konto'
    end
    
    if account.is_frozen == 1 then
        return false, 'Konto ist eingefroren'
    end
    
    local cash = xPlayer.getMoney()
    if cash < amount then
        return false, 'Nicht genug Bargeld'
    end
    
    -- Transaktion durchführen
    xPlayer.removeMoney(amount)
    local newBalance = account.balance + amount
    Database.UpdateBalance(iban, newBalance)
    
    -- Log Transaktion
    Database.AddTransaction({
        from_iban = nil,
        to_iban = iban,
        amount = amount,
        description = 'Bareinzahlung',
        transaction_type = 'deposit'
    })
    
    -- Cache invalidieren
    Database.InvalidateCache(xPlayer.identifier)
    
    return true, newBalance
end

-- Geld abheben
function AccountManagement.Withdraw(source, iban, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Validierung
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, 'Ungültiger Betrag'
    end
    
    if amount < Config.Banking.minWithdraw or amount > Config.Banking.maxWithdraw then
        return false, 'Betrag außerhalb der Limits'
    end
    
    local account = Database.GetAccountByIBAN(iban)
    if not account then
        return false, 'Konto nicht gefunden'
    end
    
    if account.owner ~= xPlayer.identifier then
        return false, 'Nicht dein Konto'
    end
    
    if account.is_frozen == 1 then
        return false, 'Konto ist eingefroren'
    end
    
    if account.balance < amount then
        return false, 'Nicht genug Guthaben'
    end
    
    -- Transaktion durchführen
    local newBalance = account.balance - amount
    Database.UpdateBalance(iban, newBalance)
    xPlayer.addMoney(amount)
    
    -- Log Transaktion
    Database.AddTransaction({
        from_iban = iban,
        to_iban = nil,
        amount = amount,
        description = 'Barauszahlung',
        transaction_type = 'withdraw'
    })
    
    -- Cache invalidieren
    Database.InvalidateCache(xPlayer.identifier)
    
    return true, newBalance
end

-- Überweisung
function AccountManagement.Transfer(source, fromIban, toIban, amount, description)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Validierung
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, 'Ungültiger Betrag'
    end
    
    if fromIban == toIban then
        return false, 'Kann nicht an dasselbe Konto überweisen'
    end
    
    -- Prüfe Absender-Konto
    local fromAccount = Database.GetAccountByIBAN(fromIban)
    if not fromAccount then
        return false, 'Absender-Konto nicht gefunden'
    end
    
    if fromAccount.owner ~= xPlayer.identifier then
        return false, 'Nicht dein Konto'
    end
    
    if fromAccount.is_frozen == 1 then
        return false, 'Konto ist eingefroren'
    end
    
    if fromAccount.balance < amount then
        return false, 'Nicht genug Guthaben'
    end
    
    -- Prüfe Empfänger-Konto
    local toAccount = Database.GetAccountByIBAN(toIban)
    if not toAccount then
        return false, 'Empfänger-IBAN ungültig'
    end
    
    if toAccount.is_frozen == 1 then
        return false, 'Empfänger-Konto ist eingefroren'
    end
    
    -- Transaktion durchführen (Atomare Operation)
    MySQL.transaction.await({
        'UPDATE darkroses_bank_accounts SET balance = balance - ' .. amount .. ' WHERE iban = "' .. fromIban .. '"',
        'UPDATE darkroses_bank_accounts SET balance = balance + ' .. amount .. ' WHERE iban = "' .. toIban .. '"'
    })
    
    -- Log Transaktion
    Database.AddTransaction({
        from_iban = fromIban,
        to_iban = toIban,
        amount = amount,
        description = description or 'Überweisung',
        transaction_type = 'transfer'
    })
    
    -- Cache invalidieren
    Database.InvalidateCache(xPlayer.identifier)
    Database.InvalidateCache(toAccount.owner)
    
    -- Benachrichtige Empfänger wenn online
    local targetPlayer = ESX.GetPlayerFromIdentifier(toAccount.owner)
    if targetPlayer then
        TriggerClientEvent('DarkRoses_Notify:Notify', targetPlayer.source, 
            'Bank', 
            'Du hast $' .. amount .. ' von ' .. fromIban .. ' erhalten', 
            'success', 
            5000, 
            'fas fa-money-bill-wave'
        )
    end
    
    return true, 'Überweisung erfolgreich'
end

-- Kontostand abrufen
function AccountManagement.GetBalance(source, iban)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    local account = Database.GetAccountByIBAN(iban)
    if not account then
        return false, 'Konto nicht gefunden'
    end
    
    if account.owner ~= xPlayer.identifier then
        return false, 'Nicht dein Konto'
    end
    
    return true, account.balance
end

-- Alle Konten eines Spielers abrufen
function AccountManagement.GetAllAccounts(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    local accounts = Database.GetPlayerAccounts(xPlayer.identifier, true)
    return true, accounts
end

-- Export Funktionen
exports('DepositMoney', AccountManagement.Deposit)
exports('WithdrawMoney', AccountManagement.Withdraw)
exports('TransferMoney', AccountManagement.Transfer)
exports('GetAccountBalance', AccountManagement.GetBalance)