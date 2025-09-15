ESX = exports['es_extended']:getSharedObject()

-- Register Events

-- Konto erstellen
RegisterNetEvent('DarkRoses_Banking:createAccount')
AddEventHandler('DarkRoses_Banking:createAccount', function(accountName)
    local source = source
    local success, result = AccountCreation.CreateAccount(source, accountName)
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            'Konto erfolgreich erstellt! IBAN: ' .. result,
            'success',
            5000,
            'fas fa-check-circle'
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Einzahlung
RegisterNetEvent('DarkRoses_Banking:deposit')
AddEventHandler('DarkRoses_Banking:deposit', function(iban, amount)
    local source = source
    local success, result = AccountManagement.Deposit(source, iban, amount)
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            'Erfolgreich $' .. amount .. ' eingezahlt. Neuer Kontostand: $' .. result,
            'success',
            5000,
            'fas fa-arrow-circle-down'
        )
        TriggerClientEvent('DarkRoses_Banking:updateUI', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Auszahlung
RegisterNetEvent('DarkRoses_Banking:withdraw')
AddEventHandler('DarkRoses_Banking:withdraw', function(iban, amount)
    local source = source
    local success, result = AccountManagement.Withdraw(source, iban, amount)
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            'Erfolgreich $' .. amount .. ' abgehoben. Neuer Kontostand: $' .. result,
            'success',
            5000,
            'fas fa-arrow-circle-up'
        )
        TriggerClientEvent('DarkRoses_Banking:updateUI', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Überweisung
RegisterNetEvent('DarkRoses_Banking:transfer')
AddEventHandler('DarkRoses_Banking:transfer', function(fromIban, toIban, amount, description)
    local source = source
    local success, result = AccountManagement.Transfer(source, fromIban, toIban, amount, description)
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            'Überweisung von $' .. amount .. ' erfolgreich durchgeführt',
            'success',
            5000,
            'fas fa-exchange-alt'
        )
        TriggerClientEvent('DarkRoses_Banking:updateUI', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Konto löschen
RegisterNetEvent('DarkRoses_Banking:deleteAccount')
AddEventHandler('DarkRoses_Banking:deleteAccount', function(iban)
    local source = source
    local success, result = AccountCreation.DeleteAccount(source, iban)
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'success',
            5000,
            'fas fa-trash'
        )
        TriggerClientEvent('DarkRoses_Banking:updateUI', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Konto entsperren
RegisterNetEvent('DarkRoses_Banking:unfreezeAccount')
AddEventHandler('DarkRoses_Banking:unfreezeAccount', function(iban)
    local source = source
    local success, result = FeeSystem.UnfreezeAccount(source, iban)
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'success',
            5000,
            'fas fa-unlock'
        )
        TriggerClientEvent('DarkRoses_Banking:updateUI', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Admin Commands
if Config.Admin.enabled then
    -- Admin Panel Command
    RegisterCommand(Config.Admin.commands.adminPanel, function(source)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        local group = xPlayer.getGroup()
        local isAdmin = false
        for i = 1, #Config.Admin.groups do
            if group == Config.Admin.groups[i] then
                isAdmin = true
                break
            end
        end
        
        if isAdmin then
            TriggerClientEvent('DarkRoses_Banking:openAdminPanel', source)
        else
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'System',
                'Keine Berechtigung',
                'error',
                3000
            )
        end
    end, false)
    
    -- Force Fees Command
    RegisterCommand(Config.Admin.commands.forceFees, function(source)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        local group = xPlayer.getGroup()
        local isAdmin = false
        for i = 1, #Config.Admin.groups do
            if group == Config.Admin.groups[i] then
                isAdmin = true
                break
            end
        end
        
        if isAdmin then
            local processed, total = FeeSystem.ProcessAllFees()
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'Admin',
                'Gebühren verarbeitet: ' .. processed .. ' Konten, $' .. total .. ' gesamt',
                'success',
                5000
            )
        else
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'System',
                'Keine Berechtigung',
                'error',
                3000
            )
        end
    end, false)
    
    -- Reset Player Banking
    RegisterCommand(Config.Admin.commands.resetPlayer, function(source, args)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        local group = xPlayer.getGroup()
        local isAdmin = false
        for i = 1, #Config.Admin.groups do
            if group == Config.Admin.groups[i] then
                isAdmin = true
                break
            end
        end
        
        if not isAdmin then
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'System',
                'Keine Berechtigung',
                'error',
                3000
            )
            return
        end
        
        if not args[1] then
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'Admin',
                'Verwendung: /' .. Config.Admin.commands.resetPlayer .. ' [spieler-id]',
                'error',
                3000
            )
            return
        end
        
        local targetId = tonumber(args[1])
        local targetPlayer = ESX.GetPlayerFromId(targetId)
        
        if not targetPlayer then
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'Admin',
                'Spieler nicht gefunden',
                'error',
                3000
            )
            return
        end
        
        -- Lösche alle Konten des Spielers
        MySQL.update.await(
            'DELETE FROM darkroses_bank_accounts WHERE owner = ?',
            {targetPlayer.identifier}
        )
        
        Database.InvalidateCache(targetPlayer.identifier)
        
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Admin',
            'Banking-Daten von Spieler ' .. targetId .. ' zurückgesetzt',
            'success',
            5000
        )
        
        TriggerClientEvent('DarkRoses_Notify:Notify', targetId,
            'Bank',
            'Deine Banking-Daten wurden zurückgesetzt',
            'warning',
            5000
        )
    end, false)
end

-- Spieler Commands
RegisterCommand('banking', function(source)
    TriggerClientEvent('DarkRoses_Banking:openUI', source)
end, false)

RegisterCommand('myaccounts', function(source)
    local success, accounts = AccountManagement.GetAllAccounts(source)
    if success and accounts then
        TriggerClientEvent('DarkRoses_Banking:showAccounts', source, accounts)
    end
end, false)

print('^2[DarkRoses Banking]^7 System geladen und bereit!')