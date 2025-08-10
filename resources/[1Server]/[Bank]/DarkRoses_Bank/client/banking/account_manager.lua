-- Account Manager Client Module

AccountManager = {}

-- NUI Callbacks für Account-Management
function AccountManager.RegisterCallbacks()
    -- Konto erstellen
    RegisterNUICallback('createAccount', function(data, cb)
        AccountManager.CreateAccount(data.accountName)
        cb('ok')
    end)
    
    -- Account-Info abrufen
    RegisterNUICallback('getAccountInfo', function(data, cb)
        AccountManager.GetAccountInfo(data.iban)
        cb('ok')
    end)
    
    -- Konten neu laden
    RegisterNUICallback('refreshAccounts', function(data, cb)
        AccountManager.RefreshAccounts()
        cb('ok')
    end)
end

-- Konto erstellen
function AccountManager.CreateAccount(accountName)
    if not accountName or accountName == "" then
        UIManager.ShowNotification("Bitte geben Sie einen Kontonamen ein", "error")
        return
    end
    
    if string.len(accountName) < 3 then
        UIManager.ShowNotification("Kontoname muss mindestens 3 Zeichen lang sein", "error")
        return
    end
    
    if string.len(accountName) > 50 then
        UIManager.ShowNotification("Kontoname darf maximal 50 Zeichen lang sein", "error")
        return
    end
    
    UIManager.SetLoading(true)
    
    if Config.Debug then
        print("[BANK ACCOUNT] Sende createAccount Request...")
    end
    
    TriggerServerEvent('bank:createAccount', accountName)
end

-- Account-Info abrufen
function AccountManager.GetAccountInfo(iban)
    if not iban then
        if Config.Debug then
            print("[BANK ACCOUNT] Keine IBAN für Account-Info angegeben")
        end
        return
    end
    
    TriggerServerEvent('bank:getAccountInfo', iban)
end

-- Konten neu laden
function AccountManager.RefreshAccounts()
    TriggerServerEvent('bank:requestAccounts')
end

-- Account-Validierung
function AccountManager.ValidateAccountName(name)
    if not name or type(name) ~= "string" then
        return false, "Kontoname muss angegeben werden"
    end
    
    -- Whitespace entfernen
    name = name:gsub("^%s*(.-)%s*$", "%1")
    
    if string.len(name) < 3 then
        return false, "Kontoname muss mindestens 3 Zeichen lang sein"
    end
    
    if string.len(name) > 50 then
        return false, "Kontoname darf maximal 50 Zeichen lang sein"
    end
    
    -- Unerlaubte Zeichen prüfen
    if not name:match("^[%w%s%-_%.]+$") then
        return false, "Kontoname enthält unerlaubte Zeichen"
    end
    
    return true, name
end

-- Account-Statistiken berechnen
function AccountManager.CalculateAccountStats(accounts)
    local stats = {
        totalBalance = 0,
        accountCount = #accounts,
        weeklyFees = 0,
        accountTypes = {
            standard = 0,
            premium = 0
        }
    }
    
    for _, account in ipairs(accounts) do
        stats.totalBalance = stats.totalBalance + (account.balance or 0)
        
        -- Wöchentliche Gebühren
        if account.account_type == "standard" then
            stats.weeklyFees = stats.weeklyFees + 10
            stats.accountTypes.standard = stats.accountTypes.standard + 1
        else
            stats.weeklyFees = stats.weeklyFees + 15
            stats.accountTypes.premium = stats.accountTypes.premium + 1
        end
    end
    
    return stats
end

-- Account-Daten formatieren für UI
function AccountManager.FormatAccountsForUI(accounts)
    local formattedAccounts = {}
    
    for _, account in ipairs(accounts) do
        table.insert(formattedAccounts, {
            id = account.id,
            iban = account.iban,
            accountName = account.account_name,
            balance = account.balance or 0,
            formattedBalance = AccountManager.FormatCurrency(account.balance or 0),
            accountType = account.account_type,
            created = account.created_at,
            weeklyFee = account.account_type == "standard" and 10 or 15,
            isActive = account.is_active or false
        })
    end
    
    return formattedAccounts
end

-- Währung formatieren
function AccountManager.FormatCurrency(amount)
    if not amount or amount == 0 then
        return Config.Currency .. "0"
    end
    
    -- Tausendertrennzeichen hinzufügen
    local formatted = tostring(math.floor(amount))
    local k = 0
    local result = ""
    
    for i = string.len(formatted), 1, -1 do
        k = k + 1
        result = string.sub(formatted, i, i) .. result
        if k % 3 == 0 and i > 1 then
            result = "." .. result
        end
    end
    
    return Config.Currency .. result
end

-- IBAN formatieren (mit Leerzeichen)
function AccountManager.FormatIBAN(iban)
    if not iban then return "" end
    
    -- Alle 4 Zeichen ein Leerzeichen einfügen
    local formatted = ""
    for i = 1, string.len(iban) do
        if i > 1 and (i - 1) % 4 == 0 then
            formatted = formatted .. " "
        end
        formatted = formatted .. string.sub(iban, i, i)
    end
    
    return formatted
end

-- Account-Typ Icon ermitteln
function AccountManager.GetAccountTypeIcon(accountType)
    local icons = {
        standard = "fas fa-credit-card",
        premium = "fas fa-gem"
    }
    
    return icons[accountType] or icons.standard
end

-- Account-Typ Farbe ermitteln
function AccountManager.GetAccountTypeColor(accountType)
    local colors = {
        standard = "#0096ff",
        premium = "#ffd700"
    }
    
    return colors[accountType] or colors.standard
end

-- Konto-Erstellungskosten berechnen
function AccountManager.CalculateCreationCost(currentAccountCount)
    if currentAccountCount == 0 then
        return 0 -- Erstes Konto kostenlos
    else
        return 500 -- Weitere Konten kosten 500$
    end
end

-- Initialisierung
Citizen.CreateThread(function()
    AccountManager.RegisterCallbacks()
    
    if Config.Debug then
        print("[BANK ACCOUNT] Account Manager initialisiert")
    end
end)