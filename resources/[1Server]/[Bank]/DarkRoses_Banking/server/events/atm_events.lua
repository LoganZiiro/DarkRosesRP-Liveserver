-- ATM Server Events

-- ATM Einzahlung
RegisterNetEvent('DarkRoses_Banking:atmDeposit')
AddEventHandler('DarkRoses_Banking:atmDeposit', function(iban, amount, atmId)
    local source = source
    local success, result = ATMSystem.Deposit(source, iban, amount, atmId)
    
    if success then
        -- Notification entfernt
        TriggerClientEvent('DarkRoses_Banking:updateATMUI', source)
    else
        -- Notification entfernt
    end
end)

-- ATM Auszahlung
RegisterNetEvent('DarkRoses_Banking:atmWithdraw')
AddEventHandler('DarkRoses_Banking:atmWithdraw', function(iban, amount, atmId)
    local source = source
    local success, result = ATMSystem.Withdraw(source, iban, amount, atmId)
    
    if success then
        -- Notification entfernt
        TriggerClientEvent('DarkRoses_Banking:updateATMUI', source)
    else
        -- Notification entfernt
    end
end)

-- ATM Überweisung
RegisterNetEvent('DarkRoses_Banking:atmTransfer')
AddEventHandler('DarkRoses_Banking:atmTransfer', function(fromIban, toIban, amount, description, atmId)
    local source = source
    local success, result = ATMSystem.Transfer(source, fromIban, toIban, amount, description, atmId)
    
    if success then
        -- Notification entfernt
        TriggerClientEvent('DarkRoses_Banking:updateATMUI', source)
    else
        -- Notification entfernt
    end
end)

-- ATM Balance Check (für Logging)
RegisterNetEvent('DarkRoses_Banking:atmBalanceCheck')
AddEventHandler('DarkRoses_Banking:atmBalanceCheck', function(iban, atmId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    -- Log Balance Check
    MySQL.insert.await(
        'INSERT INTO darkroses_bank_atm_logs (atm_id, player_identifier, transaction_type, iban, description) VALUES (?, ?, ?, ?, ?)',
        {atmId, xPlayer.identifier, 'balance_check', iban, 'Kontostand abgefragt'}
    )
end)

-- ATM Admin Commands
if Config.Admin.enabled then
    -- ATM Wartung setzen
    RegisterCommand('atm_maintenance', function(source, args)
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
            TriggerClientEvent('chat:addMessage', source, {
                color = {255, 0, 0},
                multiline = false,
                args = {'System', 'Keine Berechtigung'}
            })
            return
        end
        
        if not args[1] then
            TriggerClientEvent('chat:addMessage', source, {
                color = {255, 0, 0},
                multiline = true,
                args = {'Admin', 'Verwendung: /atm_maintenance [atm_id] [status] [grund]'}
            })
            return
        end
        
        local atmId = args[1]
        local status = args[2] or 'maintenance'
        local reason = table.concat(args, ' ', 3) or 'Admin Wartung'
        
        if not (status == 'active' or status == 'maintenance' or status == 'disabled') then
            TriggerClientEvent('chat:addMessage', source, {
                color = {255, 0, 0},
                multiline = false,
                args = {'Admin', 'Ungültiger Status. Verwende: active, maintenance, disabled'}
            })
            return
        end
        
        ATMDatabase.SetATMStatus(atmId, status, reason)
        
        TriggerClientEvent('chat:addMessage', source, {
            color = {46, 204, 113},
            multiline = false,
            args = {'Admin', 'ATM ' .. atmId .. ' Status auf "' .. status .. '" gesetzt'}
        })
    end, false)
    
    -- ATM Statistiken
    RegisterCommand('atm_stats', function(source)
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
            TriggerClientEvent('chat:addMessage', source, {
                color = {255, 0, 0},
                multiline = false,
                args = {'System', 'Keine Berechtigung'}
            })
            return
        end
        
        local stats = ATMDatabase.GetATMStats()
        
        TriggerEvent('chat:addMessage', {
            source = source,
            color = {46, 204, 113},
            multiline = true,
            args = {
                '🏧 ATM Statistiken',
                string.format(
                    'ATMs: %d gesamt (%d aktiv, %d Wartung, %d deaktiviert)\n' ..
                    'Transaktionen (30 Tage): %d gesamt\n' ..
                    '  - Einzahlungen: %d ($%s)\n' ..
                    '  - Auszahlungen: %d ($%s)\n' ..
                    '  - Überweisungen: %d',
                    stats.atms.total_atms,
                    stats.atms.active_atms,
                    stats.atms.maintenance_atms,
                    stats.atms.disabled_atms,
                    stats.transactions.total_transactions,
                    stats.transactions.deposits,
                    ESX.Math.GroupDigits(stats.transactions.total_deposits),
                    stats.transactions.withdrawals,
                    ESX.Math.GroupDigits(stats.transactions.total_withdrawals),
                    stats.transactions.transfers
                )
            }
        })
    end, false)
end

print('^2[DarkRoses Banking]^7 ATM Events geladen!')