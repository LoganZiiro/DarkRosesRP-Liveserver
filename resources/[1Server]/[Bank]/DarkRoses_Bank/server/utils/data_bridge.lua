-- ===========================
-- DATA BRIDGE - Datenstruktur Kompatibilität
-- Löst Konflikte zwischen Frontend und Backend
-- ===========================

DataBridge = {}

-- ===========================
-- ACCOUNT DATA MAPPING
-- ===========================

-- Konvertiert Database-Account zu Frontend-Format
function DataBridge.FormatAccountForFrontend(dbAccount)
    if not dbAccount then return nil end
    
    return {
        -- Frontend-kompatible Felder
        id = dbAccount.id or dbAccount.account_id,
        account_name = dbAccount.account_name or dbAccount.accountName,
        iban = dbAccount.account_number or dbAccount.iban or dbAccount.accountNumber,
        balance = tonumber(dbAccount.balance) or 0.00,
        account_type = dbAccount.account_type or 'checking',
        created_at = dbAccount.created_at or dbAccount.createdAt,
        
        -- Backward compatibility
        accountName = dbAccount.account_name or dbAccount.accountName,
        accountNumber = dbAccount.account_number or dbAccount.iban,
        accountId = dbAccount.id or dbAccount.account_id,
        
        -- UI spezifische Felder
        formattedBalance = string.format("$%.2f", tonumber(dbAccount.balance) or 0),
        accountTypeDisplay = DataBridge.GetAccountTypeDisplay(dbAccount.account_type or 'checking')
    }
end

-- Konvertiert Array von Database-Accounts zu Frontend-Format
function DataBridge.FormatAccountsForFrontend(dbAccounts)
    if not dbAccounts or type(dbAccounts) ~= 'table' then 
        return {} 
    end
    
    local formattedAccounts = {}
    for i, account in ipairs(dbAccounts) do
        local formattedAccount = DataBridge.FormatAccountForFrontend(account)
        if formattedAccount then
            table.insert(formattedAccounts, formattedAccount)
        end
    end
    
    return formattedAccounts
end

-- ===========================
-- SAVINGS DATA MAPPING  
-- ===========================

-- Konvertiert Database-Savings zu Frontend-Format
function DataBridge.FormatSavingsForFrontend(dbSavings)
    if not dbSavings then return nil end
    
    return {
        -- Frontend-kompatible Felder
        id = dbSavings.id or dbSavings.savings_id,
        savings_name = dbSavings.savings_name or dbSavings.savingsName,
        savings_number = dbSavings.savings_number or dbSavings.savingsNumber,
        balance = tonumber(dbSavings.balance) or 0.00,
        interest_rate = tonumber(dbSavings.interest_rate) or 0.02,
        created_at = dbSavings.created_at or dbSavings.createdAt,
        maturity_date = dbSavings.maturity_date or dbSavings.maturityDate,
        is_matured = dbSavings.is_matured or false,
        
        -- Backward compatibility
        savingsName = dbSavings.savings_name or dbSavings.savingsName,
        savingsNumber = dbSavings.savings_number or dbSavings.savingsNumber,
        savingsId = dbSavings.id or dbSavings.savings_id,
        interestRate = tonumber(dbSavings.interest_rate) or 0.02,
        
        -- Berechnete Felder
        formattedBalance = string.format("$%.2f", tonumber(dbSavings.balance) or 0),
        formattedInterestRate = string.format("%.1f%%", (tonumber(dbSavings.interest_rate) or 0.02) * 100),
        potentialInterest = DataBridge.CalculatePotentialInterest(dbSavings),
        
        -- UI Datum-Formatierung
        created_at_formatted = DataBridge.FormatDateForUI(dbSavings.created_at),
        maturity_date_formatted = DataBridge.FormatDateForUI(dbSavings.maturity_date)
    }
end

-- Konvertiert Array von Database-Savings zu Frontend-Format
function DataBridge.FormatSavingsForFrontend(dbSavingsArray)
    if not dbSavingsArray or type(dbSavingsArray) ~= 'table' then 
        return {} 
    end
    
    local formattedSavings = {}
    for i, savings in ipairs(dbSavingsArray) do
        local formattedSaving = DataBridge.FormatSavingsForFrontend(savings)
        if formattedSaving then
            table.insert(formattedSavings, formattedSaving)
        end
    end
    
    return formattedSavings
end

-- ===========================
-- TRANSACTION DATA MAPPING
-- ===========================

-- Konvertiert Database-Transaction zu Frontend-Format
function DataBridge.FormatTransactionForFrontend(dbTransaction)
    if not dbTransaction then return nil end
    
    return {
        -- Frontend-kompatible Felder
        id = dbTransaction.id,
        transaction_type = dbTransaction.transaction_type or dbTransaction.transactionType,
        amount = tonumber(dbTransaction.amount) or 0.00,
        balance_before = tonumber(dbTransaction.balance_before) or 0.00,
        balance_after = tonumber(dbTransaction.balance_after) or 0.00,
        description = dbTransaction.description or "",
        reference_account = dbTransaction.reference_account or dbTransaction.referenceAccount,
        created_at = dbTransaction.created_at or dbTransaction.createdAt,
        
        -- Formatierte Felder für UI
        formattedAmount = DataBridge.FormatAmountForUI(dbTransaction.amount, dbTransaction.transaction_type),
        formattedDate = DataBridge.FormatDateForUI(dbTransaction.created_at),
        typeIcon = DataBridge.GetTransactionIcon(dbTransaction.transaction_type),
        typeColor = DataBridge.GetTransactionColor(dbTransaction.transaction_type)
    }
end

-- ===========================
-- HELPER FUNCTIONS
-- ===========================

-- Account Type Display Namen
function DataBridge.GetAccountTypeDisplay(accountType)
    local types = {
        checking = "Girokonto",
        savings = "Sparbuch", 
        business = "Geschäftskonto",
        joint = "Gemeinschaftskonto"
    }
    return types[accountType] or "Girokonto"
end

-- Potentielle Zinsen berechnen
function DataBridge.CalculatePotentialInterest(savings)
    if not savings then return 0 end
    
    local balance = tonumber(savings.balance) or 0
    local interestRate = tonumber(savings.interest_rate) or 0.02
    
    return math.floor((balance * interestRate) * 100) / 100
end

-- Datum für UI formatieren
function DataBridge.FormatDateForUI(dateValue)
    if not dateValue then return "Unbekannt" end
    
    -- Verschiedene Datumsformate unterstützen
    if type(dateValue) == "number" then
        return os.date("%d.%m.%Y %H:%M", dateValue)
    elseif type(dateValue) == "string" then
        -- MySQL DateTime Format parsen
        local year, month, day, hour, min, sec = dateValue:match("(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
        if year then
            local timestamp = os.time({
                year = tonumber(year),
                month = tonumber(month),
                day = tonumber(day),
                hour = tonumber(hour),
                min = tonumber(min),
                sec = tonumber(sec)
            })
            return os.date("%d.%m.%Y %H:%M", timestamp)
        end
    end
    
    return tostring(dateValue)
end

-- Betrag für UI formatieren
function DataBridge.FormatAmountForUI(amount, transactionType)
    local numAmount = tonumber(amount) or 0
    local formatted = string.format("%.2f", math.abs(numAmount))
    
    -- Vorzeichen basierend auf Transaction Type
    if transactionType == "deposit" or transactionType == "interest" or transactionType == "transfer_in" then
        return "+" .. formatted
    elseif transactionType == "withdraw" or transactionType == "fee" or transactionType == "transfer_out" then
        return "-" .. formatted
    end
    
    return formatted
end

-- Transaction Icons
function DataBridge.GetTransactionIcon(transactionType)
    local icons = {
        deposit = "fas fa-arrow-down",
        withdraw = "fas fa-arrow-up", 
        transfer_in = "fas fa-arrow-right",
        transfer_out = "fas fa-arrow-left",
        interest = "fas fa-percent",
        fee = "fas fa-minus-circle"
    }
    return icons[transactionType] or "fas fa-exchange-alt"
end

-- Transaction Colors
function DataBridge.GetTransactionColor(transactionType)
    local colors = {
        deposit = "success",
        withdraw = "warning",
        transfer_in = "success", 
        transfer_out = "warning",
        interest = "info",
        fee = "danger"
    }
    return colors[transactionType] or "secondary"
end

-- ===========================
-- VALIDATION FUNCTIONS
-- ===========================

-- Validiert Account-Daten
function DataBridge.ValidateAccountData(accountData)
    if not accountData then return false, "Keine Account-Daten" end
    if not accountData.account_name or accountData.account_name == "" then 
        return false, "Account-Name fehlt" 
    end
    if not accountData.account_number or accountData.account_number == "" then 
        return false, "Account-Nummer fehlt" 
    end
    return true, "OK"
end

-- Validiert Savings-Daten  
function DataBridge.ValidateSavingsData(savingsData)
    if not savingsData then return false, "Keine Savings-Daten" end
    if not savingsData.savings_name or savingsData.savings_name == "" then 
        return false, "Savings-Name fehlt" 
    end
    if not savingsData.savings_number or savingsData.savings_number == "" then 
        return false, "Savings-Nummer fehlt" 
    end
    return true, "OK"
end

if Config.Debug then
    print("^2[BANK] DataBridge loaded - Datenkompatibilität hergestellt^7")
end