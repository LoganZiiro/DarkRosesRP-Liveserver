-- Admin Commands Module

AdminCommands = {}

-- Manual Gebühreneinziehung (für Admins)
RegisterCommand('bank:collectfees', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local processedCount, errorCount = FeesSystem.ProcessWeeklyFees()
        
        local message = string.format("Gebühreneinziehung abgeschlossen: %d erfolgreich, %d Fehler", 
            processedCount, errorCount)
        
        if source ~= 0 then
            NotificationManager.Send(source, {
                title = "Bank Admin",
                message = message,
                type = "success",
                duration = 5000,
                icon = "fas fa-user-shield",
                sound = "chime.ogg"
            })
        else
            print("[BANK ADMIN] " .. message)
        end
    end
end, false)

-- Manual Sparbuch-Verarbeitung (für Admins)
RegisterCommand('bank:processsavings', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local processedCount = SavingsInterest.ProcessMatureSavings()
        
        local message = string.format("%d Sparbücher verarbeitet", processedCount)
        
        if source ~= 0 then
            NotificationManager.Send(source, {
                title = "Bank Admin",
                message = message,
                type = "success",
                duration = 5000,
                icon = "fas fa-user-shield",
                sound = "chime.ogg"
            })
        else
            print("[BANK ADMIN] " .. message)
        end
    end
end, false)

-- Bank-Statistiken anzeigen
RegisterCommand('bank:stats', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        -- Konten-Statistiken
        local accountCount = MySQL.scalar.await("SELECT COUNT(*) FROM bank_accounts WHERE is_active = TRUE") or 0
        local totalBalance = MySQL.scalar.await("SELECT SUM(balance) FROM bank_accounts WHERE is_active = TRUE") or 0
        
        -- Sparbuch-Statistiken
        local savingsCount = MySQL.scalar.await("SELECT COUNT(*) FROM bank_savings WHERE is_active = TRUE") or 0
        local totalSavings = MySQL.scalar.await("SELECT SUM(current_amount) FROM bank_savings WHERE is_active = TRUE") or 0
        
        -- Transaktions-Statistiken (letzte 7 Tage)
        local recentTransactions = MySQL.scalar.await([[
            SELECT COUNT(*) FROM bank_transactions 
            WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
        ]]) or 0
        
        local stats = string.format([[
^2[BANK STATISTIKEN]^0
Aktive Konten: %d
Gesamtes Kontoguthaben: %s%s
Aktive Sparbücher: %d
Gesamtes Sparguthaben: %s%s
Transaktionen (7 Tage): %d
        ]], accountCount, Config.Currency, totalBalance, 
            savingsCount, Config.Currency, totalSavings, recentTransactions)
        
        if source ~= 0 then
            TriggerClientEvent('chat:addMessage', source, {
                color = {0, 255, 0},
                multiline = true,
                args = {"Bank System", stats}
            })
        else
            print(stats)
        end
    end
end, false)

-- Spieler-Konten anzeigen
RegisterCommand('bank:player', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local targetId = tonumber(args[1])
        if not targetId then
            local message = "Usage: /bank:player [player_id]"
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local xPlayer = ESX.GetPlayerFromId(targetId)
        if not xPlayer then
            local message = "Spieler nicht gefunden"
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local identifier = xPlayer.getIdentifier()
        local accounts = Database.GetPlayerAccounts(identifier)
        local savings = SavingsSystem.GetPlayerSavings(identifier)
        
        local info = string.format([[
^3[SPIELER: %s]^0
Identifier: %s
Konten: %d
Sparbücher: %d
        ]], xPlayer.getName(), identifier, #accounts, #savings)
        
        for i, account in ipairs(accounts) do
            info = info .. string.format("  Konto %d: %s (%s%s)\n", 
                i, account.iban, Config.Currency, account.balance)
        end
        
        for i, saving in ipairs(savings) do
            info = info .. string.format("  Sparbuch %d: %s (%s%s)\n", 
                i, saving.savings_name, Config.Currency, saving.current_amount)
        end
        
        if source ~= 0 then
            TriggerClientEvent('chat:addMessage', source, {
                color = {255, 255, 0},
                multiline = true,
                args = {"Bank Admin", info}
            })
        else
            print(info)
        end
    end
end, false)

-- Konto erstellen (Admin)
RegisterCommand('bank:createaccount', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local targetId = tonumber(args[1])
        local accountName = args[2]
        
        if not targetId or not accountName then
            local message = "Usage: /bank:createaccount [player_id] [account_name]"
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local success, message, accountData = AccountCreation.CreateAccount(targetId, accountName)
        
        local resultMessage = string.format("Konto-Erstellung für Spieler %d: %s", targetId, message)
        
        if source ~= 0 then
            NotificationManager.Send(source, {
                title = "Bank Admin",
                message = resultMessage,
                type = success and "success" or "error",
                duration = 5000,
                icon = "fas fa-user-shield",
                sound = success and "chime.ogg" or "error.ogg"
            })
        else
            print("[BANK ADMIN] " .. resultMessage)
        end
    end
end, false)

-- Balance setzen (Admin)
RegisterCommand('bank:setbalance', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local iban = args[1]
        local amount = tonumber(args[2])
        
        if not iban or not amount then
            local message = "Usage: /bank:setbalance [iban] [amount]"
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local account = Database.GetAccountByIBAN(iban)
        if not account then
            local message = "Konto nicht gefunden: " .. iban
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local oldBalance = Database.SafeGetBalance(account)
        local success = Database.UpdateBalance(iban, amount)
        
        if success then
            -- Transaktion protokollieren
            TransactionManager.AddTransaction({
                fromIban = amount > oldBalance and nil or iban,
                toIban = amount > oldBalance and iban or nil,
                amount = math.abs(amount - oldBalance),
                transactionType = "fee",
                description = string.format("Admin-Anpassung: %s -> %s", oldBalance, amount)
            })
            
            local message = string.format("Balance geändert für %s: %s%s -> %s%s", 
                iban, Config.Currency, oldBalance, Config.Currency, amount)
            
            if source ~= 0 then
                NotificationManager.Send(source, {
                    title = "Bank Admin",
                    message = message,
                    type = "success",
                    duration = 5000,
                    icon = "fas fa-user-shield",
                    sound = "chime.ogg"
                })
            else
                print("[BANK ADMIN] " .. message)
            end
        else
            local message = "Fehler beim Setzen der Balance"
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
        end
    end
end, false)

-- Konto deaktivieren/aktivieren
RegisterCommand('bank:toggleaccount', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local iban = args[1]
        local reason = table.concat(args, " ", 2) or "Admin-Aktion"
        
        if not iban then
            local message = "Usage: /bank:toggleaccount [iban] [reason]"
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local account = Database.GetAccountByIBAN(iban)
        if not account then
            local message = "Konto nicht gefunden: " .. iban
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local success, message
        if account.is_active then
            success = AccountManagement.DeactivateAccount(iban, reason)
            message = success and "Konto deaktiviert" or "Fehler beim Deaktivieren"
        else
            success = AccountManagement.ReactivateAccount(iban)
            message = success and "Konto reaktiviert" or "Fehler beim Reaktivieren"
        end
        
        if source ~= 0 then
            NotificationManager.Send(source, {
                title = "Bank Admin",
                message = string.format("%s: %s", message, iban),
                type = success and "success" or "error",
                duration = 5000,
                icon = "fas fa-user-shield",
                sound = success and "chime.ogg" or "error.ogg"
            })
        else
            print(string.format("[BANK ADMIN] %s: %s", message, iban))
        end
    end
end, false)

-- Globale Zinssatz-Anpassung
RegisterCommand('bank:adjustrates', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local multiplier = tonumber(args[1])
        local reason = table.concat(args, " ", 2) or "Admin-Anpassung"
        
        if not multiplier then
            local message = "Usage: /bank:adjustrates [multiplier] [reason]"
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local success, affectedRows = SavingsInterest.AdjustGlobalInterestRates(multiplier, reason)
        
        local message = success and 
            string.format("%d Sparbücher angepasst (Faktor: %s)", affectedRows, multiplier) or
            "Fehler bei der Zinssatz-Anpassung"
        
        if source ~= 0 then
            NotificationManager.Send(source, {
                title = "Bank Admin",
                message = message,
                type = success and "success" or "error",
                duration = 5000,
                icon = "fas fa-user-shield",
                sound = success and "chime.ogg" or "error.ogg"
            })
        else
            print("[BANK ADMIN] " .. message)
        end
    end
end, false)

-- Gebühren erlassen
RegisterCommand('bank:waivefees', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local iban = args[1]
        local reason = table.concat(args, " ", 2) or "Admin-Erlass"
        
        if not iban then
            local message = "Usage: /bank:waivefees [iban] [reason]"
            if source ~= 0 then
                TriggerClientEvent('chat:addMessage', source, {args = {"Bank Admin", message}})
            else
                print(message)
            end
            return
        end
        
        local success = FeesSystem.WaiveFees(iban, reason)
        local message = success and "Gebühren erfolgreich erlassen" or "Fehler beim Erlassen der Gebühren"
        
        if source ~= 0 then
            NotificationManager.Send(source, {
                title = "Bank Admin",
                message = string.format("%s: %s", message, iban),
                type = success and "success" or "error",
                duration = 5000,
                icon = "fas fa-user-shield",
                sound = success and "chime.ogg" or "error.ogg"
            })
        else
            print(string.format("[BANK ADMIN] %s: %s", message, iban))
        end
    end
end, false)

-- TEST: Gebühren-Datum zurücksetzen (nur für Debug)
RegisterCommand('bank:testfees', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        MySQL.update.await([[
            UPDATE bank_accounts 
            SET last_fee_payment = DATE_SUB(NOW(), INTERVAL 8 DAY) 
            WHERE is_active = TRUE
        ]])
        
        local message = "Alle Konten auf 8 Tage alte Gebühren-Zahlung gesetzt (TEST)"
        
        if source ~= 0 then
            NotificationManager.Send(source, {
                title = "Bank Admin",
                message = message,
                type = "warning",
                duration = 5000,
                icon = "fas fa-user-shield",
                sound = "warning.ogg"
            })
        else
            print("[BANK TEST] " .. message)
        end
    end
end, false)