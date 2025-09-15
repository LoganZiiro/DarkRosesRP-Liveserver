FeeSystem = {}

-- Berechnet wöchentliche Gebühren
function FeeSystem.CalculateFee(accountType)
    if accountType == 'primary' then
        return Config.Banking.weeklyFeePrimary
    else
        return Config.Banking.weeklyFeeSecondary
    end
end

-- Prozessiert Gebühren für alle Konten
function FeeSystem.ProcessAllFees()
    local processedCount = 0
    local totalFees = 0
    
    -- Hole alle Konten die Gebühren zahlen müssen (älter als 7 Tage seit letzter Zahlung)
    local accounts = MySQL.query.await([[
        SELECT * FROM darkroses_bank_accounts 
        WHERE TIMESTAMPDIFF(DAY, last_fee_paid, NOW()) >= 7
        AND is_frozen = 0
    ]])
    
    for i = 1, #accounts do
        local account = accounts[i]
        local fee = FeeSystem.CalculateFee(account.account_type)
        
        if account.balance >= fee then
            -- Gebühr abziehen
            local newBalance = account.balance - fee
            
            MySQL.update.await(
                'UPDATE darkroses_bank_accounts SET balance = ?, last_fee_paid = NOW() WHERE iban = ?',
                {newBalance, account.iban}
            )
            
            -- Log Transaktion
            Database.AddTransaction({
                from_iban = account.iban,
                to_iban = nil,
                amount = fee,
                description = 'Wöchentliche Kontoführungsgebühr',
                transaction_type = 'fee'
            })
            
            -- Log in Gebührentabelle
            MySQL.insert.await(
                'INSERT INTO darkroses_bank_fees (iban, fee_amount, fee_type) VALUES (?, ?, ?)',
                {account.iban, fee, 'weekly'}
            )
            
            processedCount = processedCount + 1
            totalFees = totalFees + fee
            
            -- Benachrichtige Spieler wenn online
            local xPlayer = ESX.GetPlayerFromIdentifier(account.owner)
            if xPlayer then
                TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source,
                    'Bank',
                    'Wöchentliche Gebühr von $' .. fee .. ' wurde von Konto ' .. account.iban .. ' abgebucht',
                    'warning',
                    5000,
                    'fas fa-receipt'
                )
            end
        else
            -- Konto einfrieren wenn nicht genug Geld
            MySQL.update.await(
                'UPDATE darkroses_bank_accounts SET is_frozen = 1 WHERE iban = ?',
                {account.iban}
            )
            
            -- Benachrichtige Spieler
            local xPlayer = ESX.GetPlayerFromIdentifier(account.owner)
            if xPlayer then
                TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source,
                    'Bank',
                    'Konto ' .. account.iban .. ' wurde wegen fehlender Deckung eingefroren!',
                    'error',
                    10000,
                    'fas fa-exclamation-triangle'
                )
            end
        end
        
        -- Cache invalidieren
        Database.InvalidateCache(account.owner)
    end
    
    print('^2[DarkRoses Banking]^7 Gebühren verarbeitet: ' .. processedCount .. ' Konten, $' .. totalFees .. ' Gesamtgebühren')
    return processedCount, totalFees
end

-- Einzelnes Konto entsperren (nach Gebührenzahlung)
function FeeSystem.UnfreezeAccount(source, iban)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    local account = Database.GetAccountByIBAN(iban)
    if not account then
        return false, 'Konto nicht gefunden'
    end
    
    if account.owner ~= xPlayer.identifier then
        return false, 'Nicht dein Konto'
    end
    
    if account.is_frozen == 0 then
        return false, 'Konto ist nicht eingefroren'
    end
    
    -- Berechne ausstehende Gebühren
    local daysSinceLastPayment = MySQL.scalar.await(
        'SELECT TIMESTAMPDIFF(DAY, last_fee_paid, NOW()) FROM darkroses_bank_accounts WHERE iban = ?',
        {iban}
    )
    
    local weeksOwed = math.floor(daysSinceLastPayment / 7)
    local fee = FeeSystem.CalculateFee(account.account_type)
    local totalOwed = fee * math.max(1, weeksOwed)
    
    -- Prüfe ob Spieler genug Geld hat
    if xPlayer.getMoney() < totalOwed then
        return false, 'Nicht genug Bargeld ($' .. totalOwed .. ' benötigt)'
    end
    
    -- Zahle Gebühren
    xPlayer.removeMoney(totalOwed)
    
    -- Entsperre Konto und aktualisiere last_fee_paid
    MySQL.update.await(
        'UPDATE darkroses_bank_accounts SET is_frozen = 0, last_fee_paid = NOW() WHERE iban = ?',
        {iban}
    )
    
    -- Log
    Database.AddTransaction({
        from_iban = nil,
        to_iban = iban,
        amount = totalOwed,
        description = 'Nachzahlung Kontoführungsgebühren',
        transaction_type = 'fee'
    })
    
    Database.InvalidateCache(xPlayer.identifier)
    
    return true, 'Konto entsperrt'
end

-- Automatischer Gebührenprozess (alle 24 Stunden)
CreateThread(function()
    while true do
        Wait(24 * 60 * 60 * 1000) -- 24 Stunden
        FeeSystem.ProcessAllFees()
    end
end)

-- Export Funktionen
exports('ProcessBankFees', FeeSystem.ProcessAllFees)
exports('UnfreezeBankAccount', FeeSystem.UnfreezeAccount)