ATMSystem = {}

-- ATM Cache für Performance
local atmCache = {}
local atmTransactionLogs = {}

-- ATM Prop Models
local ATM_MODELS = {
    'prop_atm_01',
    'prop_atm_02',
    'prop_atm_03',
    'prop_fleeca_atm'
}

-- Generiert eine einzigartige ATM ID basierend auf Position
local function GenerateATMID(coords)
    local x = math.floor(coords.x * 100)
    local y = math.floor(coords.y * 100)
    local z = math.floor(coords.z * 100)
    return string.format("ATM_%d_%d_%d", x, y, z)
end

-- Registriert alle ATMs in der Datenbank
function ATMSystem.RegisterATMs()
    local registeredCount = 0
    
    -- Hole alle ATM Props in der Welt
    for i = 1, #ATM_MODELS do
        local model = ATM_MODELS[i]
        local hash = GetHashKey(model)
        
        -- Suche alle Entities mit diesem Model
        local entities = {}
        local handle, entity = FindFirstObject()
        local finished = false
        
        repeat
            if DoesEntityExist(entity) and GetEntityModel(entity) == hash then
                local coords = GetEntityCoords(entity)
                table.insert(entities, {
                    entity = entity,
                    coords = vector3(coords.x, coords.y, coords.z)
                })
            end
            finished, entity = FindNextObject(handle)
        until not finished
        
        EndFindObject(handle)
        
        -- Registriere gefundene ATMs
        for j = 1, #entities do
            local atmData = entities[j]
            local atmId = GenerateATMID(atmData.coords)
            
            -- Prüfe ob ATM bereits existiert
            local existingATM = MySQL.single.await(
                'SELECT id FROM darkroses_bank_atms WHERE atm_id = ?',
                {atmId}
            )
            
            if not existingATM then
                MySQL.insert.await(
                    'INSERT INTO darkroses_bank_atms (atm_id, coords_x, coords_y, coords_z, model, status) VALUES (?, ?, ?, ?, ?, ?)',
                    {atmId, atmData.coords.x, atmData.coords.y, atmData.coords.z, model, 'active'}
                )
                registeredCount = registeredCount + 1
            end
            
            -- Cache ATM
            atmCache[atmId] = {
                id = atmData.id,  -- Verwende normale Datenbank-ID
                atm_id = atmData.atm_id,  -- Behalte atm_id für Kompatibilität
                coords = atmData.coords,
                model = model,
                status = 'active'
            }
        end
    end
    
    -- Registriere auch konfigurierte ATM Positionen
    for i = 1, #Config.Locations.atms do
        local coords = Config.Locations.atms[i]
        local atmId = GenerateATMID(coords)
        
        local existingATM = MySQL.single.await(
            'SELECT id FROM darkroses_bank_atms WHERE atm_id = ?',
            {atmId}
        )
        
        if not existingATM then
            MySQL.insert.await(
                'INSERT INTO darkroses_bank_atms (atm_id, coords_x, coords_y, coords_z, model, status) VALUES (?, ?, ?, ?, ?, ?)',
                {atmId, coords.x, coords.y, coords.z, 'manual', 'active'}
            )
            registeredCount = registeredCount + 1
        end
        
        atmCache[atmId] = {
            id = atmData.id,  -- Verwende normale Datenbank-ID
            atm_id = atmData.atm_id,  -- Behalte atm_id für Kompatibilität
            coords = coords,
            model = 'manual',
            status = 'active'
        }
    end
    
    print('^2[DarkRoses Banking]^7 ' .. registeredCount .. ' neue ATMs registriert')
    print('^2[DarkRoses Banking]^7 Insgesamt ' .. table.length(atmCache) .. ' ATMs im Cache')
end

-- Hole ATM Daten
function ATMSystem.GetATMData(atmId)
    if atmCache[atmId] then
        return atmCache[atmId]
    end
    
    local atmData = MySQL.single.await(
        'SELECT * FROM darkroses_bank_atms WHERE atm_id = ?',
        {atmId}
    )
    
    if atmData then
        atmCache[atmId] = {
            id = atmData.id,  -- Verwende normale Datenbank-ID statt atm_id
            atm_id = atmData.atm_id,  -- Behalte atm_id für Kompatibilität
            coords = vector3(atmData.coords_x, atmData.coords_y, atmData.coords_z),
            model = atmData.model,
            status = atmData.status
        }
        return atmCache[atmId]
    end
    
    return nil
end

-- ATM Einzahlung
function ATMSystem.Deposit(source, iban, amount, atmId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Validierung
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, 'Ungültiger Betrag'
    end
    
    if amount < Config.ATM.minDeposit or amount > Config.ATM.maxDeposit then
        return false, 'Betrag außerhalb der ATM-Limits'
    end
    
    -- Prüfe ATM Status
    local atmData = ATMSystem.GetATMData(atmId)
    if not atmData or atmData.status ~= 'active' then
        return false, 'ATM nicht verfügbar'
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
    
    -- Log Transaktion mit ATM ID
    local transactionId = Database.AddTransaction({
        from_iban = nil,
        to_iban = iban,
        amount = amount,
        description = 'ATM Einzahlung (ID: ' .. atmId .. ')',
        transaction_type = 'deposit',
        atm_id = atmId
    })
    
    -- ATM Transaction Log
    MySQL.insert.await(
        'INSERT INTO darkroses_bank_atm_logs (atm_id, player_identifier, transaction_type, iban, amount, transaction_id) VALUES (?, ?, ?, ?, ?, ?)',
        {atmId, xPlayer.identifier, 'deposit', iban, amount, transactionId}
    )
    
    -- Cache invalidieren
    Database.InvalidateCache(xPlayer.identifier)
    
    return true, newBalance
end

-- ATM Auszahlung
function ATMSystem.Withdraw(source, iban, amount, atmId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Validierung
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, 'Ungültiger Betrag'
    end
    
    if amount < Config.ATM.minWithdraw or amount > Config.ATM.maxWithdraw then
        return false, 'Betrag außerhalb der ATM-Limits'
    end
    
    -- Prüfe ATM Status
    local atmData = ATMSystem.GetATMData(atmId)
    if not atmData or atmData.status ~= 'active' then
        return false, 'ATM nicht verfügbar'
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
    
    -- Log Transaktion mit ATM ID
    local transactionId = Database.AddTransaction({
        from_iban = iban,
        to_iban = nil,
        amount = amount,
        description = 'ATM Auszahlung (ID: ' .. atmId .. ')',
        transaction_type = 'withdraw',
        atm_id = atmId
    })
    
    -- ATM Transaction Log
    MySQL.insert.await(
        'INSERT INTO darkroses_bank_atm_logs (atm_id, player_identifier, transaction_type, iban, amount, transaction_id) VALUES (?, ?, ?, ?, ?, ?)',
        {atmId, xPlayer.identifier, 'withdraw', iban, amount, transactionId}
    )
    
    -- Cache invalidieren
    Database.InvalidateCache(xPlayer.identifier)
    
    return true, newBalance
end

-- ATM Überweisung
function ATMSystem.Transfer(source, fromIban, toIban, amount, description, atmId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Validierung
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, 'Ungültiger Betrag'
    end
    
    if amount > Config.ATM.maxTransfer then
        return false, 'Betrag überschreitet ATM-Transferlimit'
    end
    
    -- Prüfe ATM Status
    local atmData = ATMSystem.GetATMData(atmId)
    if not atmData or atmData.status ~= 'active' then
        return false, 'ATM nicht verfügbar'
    end
    
    -- Nutze normale Transfer-Logik von AccountManagement
    local success, result = AccountManagement.Transfer(source, fromIban, toIban, amount, description or 'ATM Überweisung')
    
    if success then
        -- Zusätzliches ATM Log
        MySQL.insert.await(
            'INSERT INTO darkroses_bank_atm_logs (atm_id, player_identifier, transaction_type, iban, amount, description) VALUES (?, ?, ?, ?, ?, ?)',
            {atmId, xPlayer.identifier, 'transfer', fromIban, amount, 'Transfer zu ' .. toIban .. ' (ID: ' .. atmId .. ')'}
        )
    end
    
    return success, result
end

-- Hole ATM Transaktionshistorie
function ATMSystem.GetATMTransactions(atmId, limit)
    limit = limit or 50
    return MySQL.query.await(
        'SELECT * FROM darkroses_bank_atm_logs WHERE atm_id = ? ORDER BY created_at DESC LIMIT ?',
        {atmId, limit}
    ) or {}
end

-- Admin: Hole alle ATMs
function ATMSystem.GetAllATMs()
    return MySQL.query.await(
        'SELECT *, (SELECT COUNT(*) FROM darkroses_bank_atm_logs WHERE atm_id = a.atm_id) as transaction_count FROM darkroses_bank_atms a ORDER BY a.atm_id',
        {}
    ) or {}
end

-- Initialisierung
CreateThread(function()
    Wait(5000) -- Warte bis alle Entities geladen sind
    ATMSystem.RegisterATMs()
end)

-- Export Funktionen
exports('DepositATM', ATMSystem.Deposit)
exports('WithdrawATM', ATMSystem.Withdraw)
exports('TransferATM', ATMSystem.Transfer)