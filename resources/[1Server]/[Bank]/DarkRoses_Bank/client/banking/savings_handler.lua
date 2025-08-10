-- Savings Handler Client Module

SavingsHandler = {}

-- NUI Callbacks für Sparbücher registrieren
function SavingsHandler.RegisterCallbacks()
    -- Sparbuch erstellen
    RegisterNUICallback('createSavings', function(data, cb)
        SavingsHandler.CreateSavings(data.accountIban, data.savingsName, data.amount)
        cb('ok')
    end)
    
    -- Sparbücher neu laden
    RegisterNUICallback('requestSavings', function(data, cb)
        SavingsHandler.RequestSavings()
        cb('ok')
    end)
    
    -- Sparbuch auflösen
    RegisterNUICallback('withdrawSavings', function(data, cb)
        SavingsHandler.WithdrawSavings(data.savingsId)
        cb('ok')
    end)
    
    -- Sparbuch-Info abrufen
    RegisterNUICallback('getSavingsInfo', function(data, cb)
        SavingsHandler.GetSavingsInfo(data.savingsId)
        cb('ok')
    end)
    
    -- Sparbuch-Vorschau berechnen
    RegisterNUICallback('calculateSavingsPreview', function(data, cb)
        local preview = SavingsHandler.CalculatePreview(data.amount, data.savingsType)
        cb(preview)
    end)
end

-- Sparbuch erstellen
function SavingsHandler.CreateSavings(accountIban, savingsName, amount)
    -- Client-seitige Validierung
    local valid, error = SavingsHandler.ValidateSavingsCreation(accountIban, savingsName, amount)
    if not valid then
        UIManager.ShowNotification(error, "error")
        return
    end
    
    UIManager.SetLoading(true)
    
    if Config.Debug then
        print(string.format("[BANK SAVINGS] Sparbuch-Erstellung: %s, %s, %s", accountIban, savingsName, amount))
    end
    
    TriggerServerEvent('bank:createSavings', accountIban, savingsName, amount)
end

-- Sparbücher neu laden
function SavingsHandler.RequestSavings()
    TriggerServerEvent('bank:requestSavings')
end

-- Sparbuch auflösen
function SavingsHandler.WithdrawSavings(savingsId)
    if not savingsId then
        UIManager.ShowNotification("Kein Sparbuch ausgewählt", "error")
        return
    end
    
    UIManager.SetLoading(true)
    
    if Config.Debug then
        print("[BANK SAVINGS] Sparbuch-Auflösung: ID=" .. savingsId)
    end
    
    TriggerServerEvent('bank:withdrawSavings', savingsId)
end

-- Sparbuch-Info abrufen
function SavingsHandler.GetSavingsInfo(savingsId)
    if not savingsId then
        UIManager.ShowNotification("Kein Sparbuch ausgewählt", "error")
        return
    end
    
    TriggerServerEvent('bank:getSavingsInfo', savingsId)
end

-- Sparbuch-Erstellung validieren
function SavingsHandler.ValidateSavingsCreation(accountIban, savingsName, amount)
    -- IBAN prüfen
    if not accountIban or accountIban == "" then
        return false, "Bitte wählen Sie ein Konto aus"
    end
    
    -- Name prüfen
    if not savingsName or savingsName == "" then
        return false, "Bitte geben Sie einen Namen ein"
    end
    
    if string.len(savingsName) < 3 then
        return false, "Sparbuch-Name muss mindestens 3 Zeichen lang sein"
    end
    
    if string.len(savingsName) > 50 then
        return false, "Sparbuch-Name darf maximal 50 Zeichen lang sein"
    end
    
    -- Betrag prüfen
    amount = tonumber(amount)
    if not amount then
        return false, "Ungültiger Betrag"
    end
    
    if amount < 100 then
        return false, "Mindestbetrag: " .. Config.Currency .. "100"
    end
    
    if amount > 50000 then
        return false, "Maximalbetrag: " .. Config.Currency .. "50.000"
    end
    
    return true, "OK"
end

-- Sparbuch-Vorschau berechnen
function SavingsHandler.CalculatePreview(amount, savingsType)
    amount = tonumber(amount) or 0
    savingsType = savingsType or "standard"
    
    if amount < 100 then
        return {
            initialAmount = 0,
            interestAmount = 0,
            totalAmount = 0,
            maturityDate = "",
            valid = false
        }
    end
    
    local interestRate = 0.01 -- 1% Standard
    local lockPeriod = 30 -- 30 Tage
    
    -- Verschiedene Sparbuch-Typen (falls konfiguriert)
    if Config.SavingsTypes and Config.SavingsTypes[savingsType] then
        interestRate = Config.SavingsTypes[savingsType].interestRate
        lockPeriod = Config.SavingsTypes[savingsType].lockPeriod
    elseif Config.Savings then
        interestRate = Config.Savings.InterestRate
        lockPeriod = Config.Savings.LockPeriod
    end
    
    local interestAmount = amount * interestRate
    local totalAmount = amount + interestAmount
    local maturityDate = os.time() + (lockPeriod * 24 * 60 * 60)
    
    return {
        initialAmount = amount,
        interestAmount = math.floor(interestAmount * 100) / 100,
        totalAmount = math.floor(totalAmount * 100) / 100,
        interestRate = interestRate,
        interestRatePercent = math.floor(interestRate * 10000) / 100, -- z.B. 1.20%
        lockPeriod = lockPeriod,
        maturityDate = os.date("%d.%m.%Y", maturityDate),
        maturityTimestamp = maturityDate,
        valid = true
    }
end

-- Sparbücher für UI formatieren
function SavingsHandler.FormatSavingsForUI(savings)
    local formattedSavings = {}
    
    for _, saving in ipairs(savings) do
        local daysRemaining = math.max(0, saving.days_remaining or 0)
        local progressPercent = math.min(100, ((30 - daysRemaining) / 30) * 100)
        
        table.insert(formattedSavings, {
            id = saving.id,
            savingsName = saving.savings_name,
            initialAmount = saving.initial_amount or 0,
            currentAmount = saving.current_amount or 0,
            formattedInitialAmount = AccountManager.FormatCurrency(saving.initial_amount or 0),
            formattedCurrentAmount = AccountManager.FormatCurrency(saving.current_amount or 0),
            interestRate = saving.interest_rate or 0,
            interestRatePercent = math.floor((saving.interest_rate or 0) * 10000) / 100,
            accountIban = saving.account_iban,
            accountName = saving.account_name or "Unbekannt",
            createdAt = saving.created_at,
            maturityDate = saving.maturity_date,
            createdAtFormatted = SavingsHandler.FormatDate(saving.created_at),
            maturityDateFormatted = SavingsHandler.FormatDate(saving.maturity_date),
            daysRemaining = daysRemaining,
            progressPercent = progressPercent,
            isReadyForWithdrawal = saving.is_ready_for_withdrawal or false,
            isMatured = saving.is_matured or false,
            status = SavingsHandler.GetSavingsStatus(saving),
            statusClass = SavingsHandler.GetSavingsStatusClass(saving),
            potentialInterest = saving.potential_interest or 0,
            totalAmountWithInterest = saving.total_amount_with_interest or saving.current_amount,
            formattedPotentialInterest = AccountManager.FormatCurrency(saving.potential_interest or 0),
            formattedTotalWithInterest = AccountManager.FormatCurrency(saving.total_amount_with_interest or saving.current_amount)
        })
    end
    
    return formattedSavings
end

-- Sparbuch-Status ermitteln
function SavingsHandler.GetSavingsStatus(saving)
    if saving.is_ready_for_withdrawal then
        return "FÄLLIG"
    else
        local daysRemaining = math.max(0, saving.days_remaining or 0)
        if daysRemaining <= 3 then
            return "BALD FÄLLIG"
        else
            return "GESPERRT"
        end
    end
end

-- Sparbuch-Status CSS-Klasse ermitteln
function SavingsHandler.GetSavingsStatusClass(saving)
    if saving.is_ready_for_withdrawal then
        return "ready"
    else
        local daysRemaining = math.max(0, saving.days_remaining or 0)
        if daysRemaining <= 3 then
            return "warning"
        else
            return "locked"
        end
    end
end

-- Datum formatieren
function SavingsHandler.FormatDate(dateString)
    if not dateString then return "Unbekannt" end
    
    -- MySQL TIMESTAMP zu Lua-Zeit konvertieren
    local year, month, day, hour, min, sec = dateString:match("(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
    if not year then return dateString end
    
    local timestamp = os.time({
        year = tonumber(year),
        month = tonumber(month),
        day = tonumber(day),
        hour = tonumber(hour),
        min = tonumber(min),
        sec = tonumber(sec)
    })
    
    return os.date("%d.%m.%Y", timestamp)
end

-- Sparbuch-Statistiken berechnen
function SavingsHandler.CalculateSavingsStats(savings)
    local stats = {
        totalSavings = #savings,
        totalInvested = 0,
        totalCurrentValue = 0,
        totalPotentialEarnings = 0,
        readyCount = 0,
        lockedCount = 0
    }
    
    for _, saving in ipairs(savings) do
        stats.totalInvested = stats.totalInvested + (saving.initial_amount or 0)
        stats.totalCurrentValue = stats.totalCurrentValue + (saving.current_amount or 0)
        stats.totalPotentialEarnings = stats.totalPotentialEarnings + (saving.total_amount_with_interest or saving.current_amount)
        
        if saving.is_ready_for_withdrawal then
            stats.readyCount = stats.readyCount + 1
        else
            stats.lockedCount = stats.lockedCount + 1
        end
    end
    
    stats.totalInterestEarned = stats.totalCurrentValue - stats.totalInvested
    stats.potentialInterestGain = stats.totalPotentialEarnings - stats.totalCurrentValue
    
    return stats
end

-- Sparbuch-Benachrichtigungen verwalten
function SavingsHandler.CheckSavingsNotifications(savings)
    for _, saving in ipairs(savings) do
        local daysRemaining = math.max(0, saving.days_remaining or 0)
        
        -- Benachrichtigung für bald fällige Sparbücher
        if daysRemaining <= 3 and daysRemaining > 0 and not saving.is_ready_for_withdrawal then
            SavingsHandler.ShowMaturityReminder(saving, daysRemaining)
        end
        
        -- Benachrichtigung für fällige Sparbücher
        if saving.is_ready_for_withdrawal and not saving.notified then
            SavingsHandler.ShowMaturityNotification(saving)
            saving.notified = true -- Prevent spam
        end
    end
end

-- Erinnerung für bald fällige Sparbücher
function SavingsHandler.ShowMaturityReminder(saving, daysRemaining)
    UIManager.ShowNotification(
        string.format("Sparbuch '%s' wird in %d Tag(en) fällig!", saving.savings_name, daysRemaining),
        "warning"
    )
end

-- Benachrichtigung für fällige Sparbücher
function SavingsHandler.ShowMaturityNotification(saving)
    UIManager.ShowNotification(
        string.format("Sparbuch '%s' ist jetzt fällig und kann mit Zinsen abgehoben werden!", saving.savings_name),
        "success"
    )
end

-- Verfügbare Sparbuch-Typen abrufen (für zukünftige Erweiterungen)
function SavingsHandler.GetAvailableSavingsTypes()
    if Config.SavingsTypes then
        local types = {}
        for key, typeData in pairs(Config.SavingsTypes) do
            table.insert(types, {
                key = key,
                name = typeData.name,
                minAmount = typeData.minAmount,
                maxAmount = typeData.maxAmount,
                interestRate = typeData.interestRate,
                lockPeriod = typeData.lockPeriod,
                icon = typeData.icon or "fas fa-piggy-bank"
            })
        end
        return types
    end
    
    return {{
        key = "standard",
        name = "Standard Sparbuch",
        minAmount = 100,
        maxAmount = 50000,
        interestRate = 0.01,
        lockPeriod = 30,
        icon = "fas fa-piggy-bank"
    }}
end

-- Initialisierung
Citizen.CreateThread(function()
    SavingsHandler.RegisterCallbacks()
    
    if Config.Debug then
        print("[BANK SAVINGS] Savings Handler initialisiert")
    end
end)