-- Transaction Handler Client Module

TransactionHandler = {}

-- NUI Callbacks für Transaktionen registrieren
function TransactionHandler.RegisterCallbacks()
    -- Einzahlung
    RegisterNUICallback('depositMoney', function(data, cb)
        TransactionHandler.DepositMoney(data.iban, data.amount)
        cb('ok')
    end)
    
    -- Abhebung
    RegisterNUICallback('withdrawMoney', function(data, cb)
        TransactionHandler.WithdrawMoney(data.iban, data.amount)
        cb('ok')
    end)
    
    -- Überweisung
    RegisterNUICallback('transferMoney', function(data, cb)
        TransactionHandler.TransferMoney(data.fromIban, data.toIban, data.amount, data.description)
        cb('ok')
    end)
    
    -- Transaktionshistorie abrufen
    RegisterNUICallback('getTransactionHistory', function(data, cb)
        TransactionHandler.GetTransactionHistory(data.iban, data.limit)
        cb('ok')
    end)
end

-- Geld einzahlen
function TransactionHandler.DepositMoney(iban, amount)
    -- Client-seitige Validierung
    local valid, error = TransactionHandler.ValidateAmount(amount)
    if not valid then
        UIManager.ShowNotification(error, "error")
        return
    end
    
    UIManager.SetLoading(true)
    
    if Config.Debug then
        print(string.format("[BANK TRANSACTION] Einzahlung: %s -> %s", amount, iban))
    end
    
    TriggerServerEvent('bank:depositMoney', iban, amount)
end

-- Geld abheben
function TransactionHandler.WithdrawMoney(iban, amount)
    -- Client-seitige Validierung
    local valid, error = TransactionHandler.ValidateAmount(amount)
    if not valid then
        UIManager.ShowNotification(error, "error")
        return
    end
    
    UIManager.SetLoading(true)
    
    if Config.Debug then
        print(string.format("[BANK TRANSACTION] Abhebung: %s -> %s", amount, iban))
    end
    
    TriggerServerEvent('bank:withdrawMoney', iban, amount)
end

-- Geld überweisen
function TransactionHandler.TransferMoney(fromIban, toIban, amount, description)
    -- Client-seitige Validierung
    local valid, error = TransactionHandler.ValidateAmount(amount)
    if not valid then
        UIManager.ShowNotification(error, "error")
        return
    end
    
    if not toIban or toIban == "" then
        UIManager.ShowNotification("Ziel-IBAN muss angegeben werden", "error")
        return
    end
    
    if fromIban == toIban then
        UIManager.ShowNotification("Überweisung auf das gleiche Konto nicht möglich", "error")
        return
    end
    
    -- IBAN Format validieren
    if not TransactionHandler.ValidateIBAN(toIban) then
        UIManager.ShowNotification("Ungültiges IBAN-Format", "error")
        return
    end
    
    UIManager.SetLoading(true)
    
    if Config.Debug then
        print(string.format("[BANK TRANSACTION] Überweisung: %s von %s an %s", amount, fromIban, toIban))
    end
    
    TriggerServerEvent('bank:transferMoney', fromIban, toIban, amount, description)
end

-- Transaktionshistorie abrufen
function TransactionHandler.GetTransactionHistory(iban, limit)
    if not iban then
        UIManager.ShowNotification("Keine IBAN ausgewählt", "error")
        return
    end
    
    TriggerServerEvent('bank:getTransactionHistory', iban, limit or 50)
end

-- Betrag validieren
function TransactionHandler.ValidateAmount(amount)
    amount = tonumber(amount)
    
    if not amount then
        return false, "Ungültiger Betrag"
    end
    
    if amount <= 0 then
        return false, "Betrag muss größer als 0 sein"
    end
    
    if amount > 999999999 then
        return false, "Betrag zu hoch"
    end
    
    -- Nur ganze Zahlen erlauben
    if amount % 1 ~= 0 then
        return false, "Nur ganze Beträge erlaubt"
    end
    
    return true, amount
end

-- IBAN validieren
function TransactionHandler.ValidateIBAN(iban)
    if not iban or type(iban) ~= "string" then
        return false
    end
    
    -- Leerzeichen entfernen
    iban = iban:gsub("%s", "")
    
    -- Format prüfen: LS + 6 Zahlen
    if not iban:match("^LS%d%d%d%d%d%d$") then
        return false
    end
    
    return true
end

-- IBAN formatieren für Anzeige
function TransactionHandler.FormatIBANForDisplay(iban)
    if not iban then return "" end
    
    -- Leerzeichen entfernen
    iban = iban:gsub("%s", "")
    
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

-- Transaktionstyp Icon ermitteln
function TransactionHandler.GetTransactionIcon(transactionType, isIncoming)
    local icons = {
        deposit = "fas fa-plus-circle",
        withdraw = "fas fa-minus-circle",
        transfer = isIncoming and "fas fa-arrow-down" or "fas fa-arrow-up",
        fee = "fas fa-university",
        interest = "fas fa-percent"
    }
    
    return icons[transactionType] or "fas fa-exchange-alt"
end

-- Transaktionstyp Farbe ermitteln
function TransactionHandler.GetTransactionColor(transactionType, isIncoming)
    if transactionType == "transfer" then
        return isIncoming and "#00ff88" or "#ff6b6b"
    elseif transactionType == "deposit" or transactionType == "interest" then
        return "#00ff88"
    elseif transactionType == "withdraw" or transactionType == "fee" then
        return "#ff6b6b"
    end
    
    return "#ffffff"
end

-- Transaktionsbeschreibung generieren
function TransactionHandler.GetFriendlyDescription(transaction, currentIban)
    local desc = transaction.description or ""
    local type = transaction.transaction_type
    local isIncoming = (transaction.to_iban == currentIban)
    
    if type == "deposit" then
        return "Bargeld eingezahlt"
    elseif type == "withdraw" then
        return "Bargeld abgehoben"
    elseif type == "transfer" then
        if isIncoming then
            return string.format("Überweisung von %s", transaction.from_player_name or "Unbekannt")
        else
            return string.format("Überweisung an %s", transaction.to_player_name or "Unbekannt")
        end
    elseif type == "fee" then
        if desc:find("Kontoführung") then
            return "Wöchentliche Kontogebühr"
        elseif desc:find("Eröffnung") then
            return "Kontoeröffnungsgebühr"
        else
            return "Bankgebühr"
        end
    elseif type == "interest" then
        if desc:find("Sparbuch") then
            return "Sparbuch-Zinsen"
        else
            return "Zinsgutschrift"
        end
    end
    
    return desc
end

-- Transaktionsdaten für UI aufbereiten
function TransactionHandler.FormatTransactionsForUI(transactions, currentIban)
    local formattedTransactions = {}
    
    for _, transaction in ipairs(transactions) do
        local isIncoming = (transaction.to_iban == currentIban)
        local isOutgoing = (transaction.from_iban == currentIban)
        
        table.insert(formattedTransactions, {
            id = transaction.id,
            amount = transaction.amount,
            formattedAmount = AccountManager.FormatCurrency(transaction.amount),
            transactionType = transaction.transaction_type,
            description = TransactionHandler.GetFriendlyDescription(transaction, currentIban),
            originalDescription = transaction.description,
            date = transaction.created_at,
            formattedDate = TransactionHandler.FormatDate(transaction.created_at),
            isIncoming = isIncoming,
            isOutgoing = isOutgoing,
            icon = TransactionHandler.GetTransactionIcon(transaction.transaction_type, isIncoming),
            color = TransactionHandler.GetTransactionColor(transaction.transaction_type, isIncoming),
            fromIban = transaction.from_iban,
            toIban = transaction.to_iban,
            fromPlayer = transaction.from_player_name,
            toPlayer = transaction.to_player_name
        })
    end
    
    return formattedTransactions
end

-- Datum formatieren
function TransactionHandler.FormatDate(dateString)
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
    
    return os.date("%d.%m.%Y %H:%M", timestamp)
end

-- Transaktionslimits prüfen
function TransactionHandler.CheckTransactionLimits(amount, transactionType)
    -- Einzeltransaktion-Limits
    local maxSingleTransaction = 100000 -- Kann in Config ausgelagert werden
    
    if amount > maxSingleTransaction then
        return false, string.format("Maximaler Einzelbetrag: %s%d", Config.Currency, maxSingleTransaction)
    end
    
    -- Hier könnten weitere Limits geprüft werden (täglich, wöchentlich, etc.)
    
    return true, "OK"
end

-- Überweisungsvorlage speichern (für zukünftige Erweiterungen)
function TransactionHandler.SaveTransferTemplate(name, toIban, amount, description)
    -- Client-seitig in localStorage speichern (falls erlaubt)
    -- Oder an Server senden für persistente Speicherung
    
    if Config.Debug then
        print(string.format("[BANK TRANSACTION] Vorlage gespeichert: %s -> %s", name, toIban))
    end
end

-- Schnellüberweisungen für häufige Empfänger
function TransactionHandler.GetFrequentRecipients(iban)
    -- Häufige Empfänger basierend auf Transaktionshistorie ermitteln
    TriggerServerEvent('bank:getFrequentRecipients', iban)
end

-- Initialisierung
Citizen.CreateThread(function()
    TransactionHandler.RegisterCallbacks()
    
    if Config.Debug then
        print("[BANK TRANSACTION] Transaction Handler initialisiert")
    end
end)