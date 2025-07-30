-- Sparbuch System Module - Vollständig korrigierte Version

SavingsSystem = {}

-- Sparbuch erstellen
function SavingsSystem.CreateSavingsAccount(source, accountIban, savingsName, amount)
    if Config.Debug then
        print("[BANK SAVINGS] Sparbuch-Erstellung angefordert von Spieler " .. source)
    end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    local playerName = xPlayer.getName()
    
    -- Validierung
    amount = tonumber(amount)
    if not amount or amount < Config.Savings.MinAmount then
        return false, string.format("Mindestbetrag für Sparbuch: %s%d", Config.Currency, Config.Savings.MinAmount)
    end
    
    if amount > Config.Savings.MaxAmount then
        return false, string.format("Maximalbetrag für Sparbuch: %s%d", Config.Currency, Config.Savings.MaxAmount)
    end
    
    -- Prüfen ob Konto existiert und dem Spieler gehört
    local account = Database.GetAccountByIBAN(accountIban)
    if not account or account.player_identifier ~= identifier then
        return false, "Konto nicht gefunden oder nicht berechtigt"
    end
    
    -- Kontostand prüfen
    local currentBalance = tonumber(account.balance) or 0
    if currentBalance < amount then
        return false, "Nicht genügend Geld auf dem Konto"
    end
    
    -- Prüfen maximale Anzahl Sparbücher
    local currentSavings = Database.GetPlayerSavings(identifier)
    if #currentSavings >= Config.Savings.MaxSavingsPerPlayer then
        return false, string.format("Maximum Anzahl Sparbücher erreicht (%d)", Config.Savings.MaxSavingsPerPlayer)
    end
    
    -- Name validieren
    if not savingsName or string.len(savingsName) < 3 then
        return false, "Sparbuch-Name muss mindestens 3 Zeichen lang sein"
    end
    
    if string.len(savingsName) > 50 then
        return false, "Sparbuch-Name darf maximal 50 Zeichen lang sein"
    end
    
    -- Geld vom Konto abziehen
    local newBalance = currentBalance - amount
    if not Database.UpdateBalance(accountIban, newBalance) then
        return false, "Fehler beim Abbuchen vom Konto"
    end
    
    -- Sparbuch erstellen
    local savingsData = {
        accountIban = accountIban,
        playerIdentifier = identifier,
        playerName = playerName,
        savingsName = savingsName,
        amount = amount,
        interestRate = Config.Savings.InterestRate
    }
    
    local savingsId = Database.CreateSavingsAccount(savingsData)
    
    if savingsId then
        -- Transaktion protokollieren
        Database.AddTransaction({
            fromIban = accountIban,
            toIban = nil,
            amount = amount,
            transactionType = "withdraw",
            description = string.format("Sparbuch eröffnet: %s", savingsName)
        })
        
        if Config.Debug then
            print(string.format("[BANK SAVINGS] Sparbuch erstellt: ID=%d, Name=%s, Betrag=%s", 
                savingsId, savingsName, amount))
        end
        
        return true, "Sparbuch erfolgreich erstellt", {
            id = savingsId,
            savingsName = savingsName,
            amount = amount,
            accountIban = accountIban,
            maturityDate = os.date("%d.%m.%Y", os.time() + (30 * 24 * 60 * 60)), -- 30 Tage später
            interestRate = Config.Savings.InterestRate
        }
    else
        -- Rollback: Geld zurück aufs Konto
        Database.UpdateBalance(accountIban, currentBalance)
        return false, "Fehler beim Erstellen des Sparbuchs"
    end
end

-- Alle Sparbücher eines Spielers laden
function SavingsSystem.GetPlayerSavings(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local identifier = xPlayer.getIdentifier()
    local savings = Database.GetPlayerSavings(identifier)
    
    -- Daten für Frontend formatieren
    for i, saving in ipairs(savings) do
        -- Sichere Datum-Formatierung
        saving.maturity_date_formatted = SavingsSystem.FormatDate(saving.maturity_date)
        saving.created_at_formatted = SavingsSystem.FormatDate(saving.created_at)
        
        -- Potentielle Zinsen berechnen
        if saving.is_ready_for_withdrawal and not saving.is_matured then
            saving.potential_interest = math.floor((saving.initial_amount * saving.interest_rate) * 100) / 100
            saving.total_amount_with_interest = saving.current_amount + saving.potential_interest
        else
            saving.potential_interest = 0
            saving.total_amount_with_interest = saving.current_amount
        end
    end
    
    return savings
end

-- Sparbuch auflösen/abheben - KOMPLETT KORRIGIERTE VERSION
function SavingsSystem.WithdrawSavings(source, savingsId)
    if Config.Debug then
        print("[BANK SAVINGS] Sparbuch-Abhebung angefordert: ID=" .. tostring(savingsId))
    end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Sparbuch laden
    local savings = Database.GetSavingsById(savingsId)
    if not savings then
        return false, "Sparbuch nicht gefunden"
    end
    
    -- Berechtigung prüfen
    if savings.player_identifier ~= identifier then
        return false, "Nicht berechtigt, dieses Sparbuch aufzulösen"
    end
    
    -- WICHTIG: Prüfen ob das Sparbuch fällig ist
    local isMatured = savings.is_ready_for_withdrawal
    local finalAmount
    local interestEarned = 0
    
    if Config.Debug then
        print(string.format("[BANK SAVINGS] Sparbuch-Status: ID=%d, Fällig=%s, Ausgereift=%s, Tage_verbleibend=%s", 
            savingsId, tostring(isMatured), tostring(savings.is_matured), tostring(savings.days_remaining)))
    end
    
    if isMatured then
        -- FÄLLIGES SPARBUCH: Mit Zinsen
        if not savings.is_matured then
            -- Zinsen berechnen
            interestEarned = savings.initial_amount * savings.interest_rate
            finalAmount = savings.initial_amount + interestEarned
            
            -- Sparbuch als ausgereift markieren
            MySQL.update.await([[
                UPDATE bank_savings 
                SET current_amount = ?, is_matured = TRUE 
                WHERE id = ?
            ]], {finalAmount, savingsId})
        else
            -- Bereits ausgereift
            finalAmount = savings.current_amount
            interestEarned = finalAmount - savings.initial_amount
        end
        
        if Config.Debug then
            print(string.format("[BANK SAVINGS] Fälliges Sparbuch: Ursprung=%s, Zinsen=%s, Final=%s", 
                savings.initial_amount, interestEarned, finalAmount))
        end
    else
        -- VORZEITIGE AUFLÖSUNG: Nur ursprünglicher Betrag, KEINE ZINSEN
        finalAmount = savings.initial_amount
        interestEarned = 0
        
        if Config.Debug then
            print(string.format("[BANK SAVINGS] Vorzeitige Auflösung: Nur Ursprungsbetrag %s (keine Zinsen)", 
                finalAmount))
        end
    end
    
    -- Sparbuch als abgehoben markieren
    MySQL.update.await([[
        UPDATE bank_savings 
        SET is_active = FALSE, withdrawn_at = NOW() 
        WHERE id = ?
    ]], {savingsId})
    
    -- Geld aufs ursprüngliche Konto zurück
    local account = Database.GetAccountByIBAN(savings.account_iban)
    if account then
        local currentBalance = tonumber(account.balance) or 0
        local newBalance = currentBalance + finalAmount
        
        if Database.UpdateBalance(savings.account_iban, newBalance) then
            -- Transaktion protokollieren - UNTERSCHIEDLICHE BESCHREIBUNGEN
            local description
            if isMatured then
                description = string.format("Sparbuch aufgelöst mit Zinsen: %s (Zinsen: %s%s)", 
                    savings.savings_name, Config.Currency, math.floor(interestEarned * 100) / 100)
            else
                description = string.format("Sparbuch vorzeitig aufgelöst: %s (keine Zinsen)", 
                    savings.savings_name)
            end
            
            Database.AddTransaction({
                fromIban = nil,
                toIban = savings.account_iban,
                amount = finalAmount,
                transactionType = "deposit",
                description = description
            })
            
            if Config.Debug then
                print(string.format("[BANK SAVINGS] Sparbuch abgehoben: ID=%d, Betrag=%s, Zinsen=%s, Fällig=%s", 
                    savingsId, finalAmount, interestEarned, tostring(isMatured)))
            end
            
            return true, "Sparbuch erfolgreich aufgelöst", {
                finalAmount = finalAmount,
                initialAmount = savings.initial_amount,
                interestEarned = interestEarned,
                wasMatured = isMatured,
                savingsName = savings.savings_name,
                accountIban = savings.account_iban
            }
        else
            return false, "Fehler beim Gutschreiben auf das Konto"
        end
    else
        return false, "Ursprüngliches Konto nicht mehr vorhanden"
    end
end

-- Sparbuch-Informationen für Frontend
function SavingsSystem.GetSavingsInfo(savingsId)
    local savings = Database.GetSavingsById(savingsId)
    if not savings then return nil end
    
    -- Sichere Datum-Formatierung
    savings.maturity_date_formatted = SavingsSystem.FormatDate(savings.maturity_date)
    savings.created_at_formatted = SavingsSystem.FormatDate(savings.created_at)
    
    -- Potentielle Zinsen berechnen
    if savings.is_ready_for_withdrawal and not savings.is_matured then
        savings.potential_interest = math.floor((savings.initial_amount * savings.interest_rate) * 100) / 100
        savings.total_amount_with_interest = savings.current_amount + savings.potential_interest
    else
        savings.potential_interest = 0
        savings.total_amount_with_interest = savings.current_amount
    end
    
    return savings
end

-- Sichere Datum-Formatierung (funktioniert mit Timestamps und DateTime-Strings)
function SavingsSystem.FormatDate(dateValue)
    if not dateValue then return "Unbekannt" end
    
    -- Wenn es eine Zahl ist (Unix-Timestamp), direkt verwenden
    if type(dateValue) == "number" then
        return os.date("%d.%m.%Y %H:%M", dateValue)
    end
    
    -- Wenn es ein String ist, versuchen zu parsen
    if type(dateValue) == "string" then
        local timestamp = SavingsSystem.ParseMySQLDateTime(dateValue)
        if timestamp then
            return os.date("%d.%m.%Y %H:%M", timestamp)
        end
    end
    
    -- Fallback
    return tostring(dateValue)
end

-- MySQL DateTime zu Timestamp konvertieren (nur wenn String)
function SavingsSystem.ParseMySQLDateTime(mysqlDateTime)
    if type(mysqlDateTime) ~= "string" then
        return nil
    end
    
    local year, month, day, hour, min, sec = mysqlDateTime:match("(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
    if not year then return nil end
    
    return os.time({
        year = tonumber(year),
        month = tonumber(month),
        day = tonumber(day),
        hour = tonumber(hour),
        min = tonumber(min),
        sec = tonumber(sec)
    })
end

-- Timer für automatische Zinsberechnung (täglich prüfen)
Citizen.CreateThread(function()
    while true do
        local currentTime = os.date("*t")
        
        -- Täglich um 6:00 Uhr prüfen
        if currentTime.hour == 6 and currentTime.min == 0 then
            if Config.Debug then
                print("[BANK SAVINGS] Starte automatische Sparbuch-Verarbeitung...")
            end
            
            Database.ProcessMatureSavings()
            
            -- 1 Stunde warten, um doppelte Ausführung zu vermeiden
            Citizen.Wait(3600000)
        else
            -- Jede Minute prüfen
            Citizen.Wait(60000)
        end
    end
end)

-- Manual Sparbuch-Verarbeitung (für Admins)
RegisterCommand('bank:processsavings', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local processedCount = Database.ProcessMatureSavings()
        
        if source ~= 0 then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, 
                "Bank Admin", 
                string.format("%d Sparbücher verarbeitet", processedCount), 
                "success", 
                5000, 
                "fas fa-user-shield", 
                "chime.ogg"
            )
        else
            print(string.format("[BANK SAVINGS] Manuell %d Sparbücher verarbeitet", processedCount))
        end
    end
end, false)

-- DEBUG: Sparbuch-Status prüfen
RegisterCommand('bank:checksavings', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local savingsId = tonumber(args[1])
        if not savingsId then
            print("Usage: /bank:checksavings [savingsId]")
            return
        end
        
        local savings = Database.GetSavingsById(savingsId)
        if savings then
            print("=== SPARBUCH DEBUG ===")
            print("ID:", savings.id)
            print("Name:", savings.savings_name)
            print("Initial Amount:", savings.initial_amount)
            print("Current Amount:", savings.current_amount)
            print("Is Ready for Withdrawal:", tostring(savings.is_ready_for_withdrawal))
            print("Is Matured:", tostring(savings.is_matured))
            print("Days Remaining:", savings.days_remaining or "N/A")
            print("Interest Rate:", savings.interest_rate)
            print("Created At:", savings.created_at)
            print("Maturity Date:", savings.maturity_date)
            print("=====================")
        else
            print("Sparbuch nicht gefunden!")
        end
    end
end, false)

-- DEBUG: Alle aktiven Sparbücher anzeigen
RegisterCommand('bank:listallsavings', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        local result = MySQL.query.await([[
            SELECT id, savings_name, initial_amount, current_amount, 
                   DATEDIFF(maturity_date, NOW()) as days_remaining,
                   CASE WHEN NOW() >= maturity_date THEN TRUE ELSE FALSE END as is_ready,
                   is_matured, created_at, maturity_date
            FROM bank_savings 
            WHERE is_active = TRUE 
            ORDER BY created_at DESC
        ]])
        
        if result and #result > 0 then
            print("=== ALLE AKTIVEN SPARBÜCHER ===")
            for i, saving in ipairs(result) do
                print(string.format("ID: %d | Name: %s | Betrag: %s | Tage: %s | Fällig: %s | Ausgereift: %s", 
                    saving.id, saving.savings_name, saving.initial_amount, 
                    saving.days_remaining or "N/A", tostring(saving.is_ready == 1), tostring(saving.is_matured == 1)))
            end
            print("================================")
        else
            print("Keine aktiven Sparbücher gefunden!")
        end
    end
end, false)