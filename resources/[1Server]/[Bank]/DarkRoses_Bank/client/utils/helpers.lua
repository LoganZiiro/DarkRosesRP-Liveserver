-- Client Utility Helpers

Helpers = {}

-- Formatiert Geldbeträge
function Helpers.FormatMoney(amount)
    if not amount then return "0" end
    
    local formatted = tostring(math.floor(amount * 100) / 100)
    local k = 1
    while k > 0 do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
    end
    
    return Config.Currency .. formatted
end

-- Validiert IBAN Format
function Helpers.ValidateIBAN(iban)
    if not iban or type(iban) ~= "string" then
        return false, "Ungültige IBAN"
    end
    
    if string.len(iban) ~= 22 then
        return false, "IBAN muss 22 Zeichen lang sein"
    end
    
    if not string.match(iban, "^[A-Z0-9]+$") then
        return false, "IBAN darf nur Buchstaben und Zahlen enthalten"
    end
    
    return true, "OK"
end

-- Validiert Geldbeträge
function Helpers.ValidateAmount(amount)
    local num = tonumber(amount)
    if not num or num <= 0 then
        return false, "Ungültiger Betrag"
    end
    
    if num > 999999999 then
        return false, "Betrag zu hoch"
    end
    
    return true, num
end

-- Zeigt Notification
function Helpers.ShowNotification(title, message, type, duration, icon, sound)
    TriggerEvent('DarkRoses_Notify:Notify', 
        title or "Bank", 
        message or "", 
        type or "info", 
        duration or 5000, 
        icon or "fas fa-university", 
        sound or "default.ogg"
    )
end

-- Debug Ausgabe
function Helpers.Debug(message, data)
    if Config.Debug then
        print("[BANK CLIENT] " .. tostring(message))
        if data then
            print("  Data: " .. json.encode(data))
        end
    end
end

-- Formatiert Datum
function Helpers.FormatDate(dateString)
    if not dateString then return "Unbekannt" end
    
    local year, month, day = string.match(dateString, "(%d%d%d%d)-(%d%d)-(%d%d)")
    if year and month and day then
        return string.format("%s.%s.%s", day, month, year)
    end
    
    return dateString
end

-- Berechnet Tage zwischen Daten
function Helpers.GetDaysDifference(dateString)
    if not dateString then return 0 end
    
    local year, month, day = string.match(dateString, "(%d%d%d%d)-(%d%d)-(%d%d)")
    if year and month and day then
        local targetTime = os.time({year = year, month = month, day = day})
        local currentTime = os.time()
        local difference = math.ceil((targetTime - currentTime) / 86400)
        return math.max(0, difference)
    end
    
    return 0
end

-- Kopiert Text in Zwischenablage (falls möglich)
function Helpers.CopyToClipboard(text)
    if text then
        SendNUIMessage({
            type = "copyToClipboard",
            text = tostring(text)
        })
        Helpers.ShowNotification("Kopiert", "Text in Zwischenablage kopiert", "success", 3000)
    end
end

-- Spielt Sound ab
function Helpers.PlaySound(soundFile)
    if soundFile and Config.Sounds and Config.Sounds.Enabled then
        SendNUIMessage({
            type = "playSound",
            sound = soundFile
        })
    end
end

-- Formatiert Kontoname
function Helpers.FormatAccountName(accountName)
    if not accountName or accountName == "" then
        return "Standardkonto"
    end
    
    -- Erste Buchstaben groß schreiben
    return string.gsub(accountName, "(%a)([%w_']*)", function(first, rest)
        return string.upper(first) .. string.lower(rest)
    end)
end

-- Formatiert Spielername
function Helpers.FormatPlayerName(firstName, lastName)
    if not firstName and not lastName then
        return "Unbekannt"
    end
    
    local formattedFirst = firstName and Helpers.CapitalizeFirst(firstName) or ""
    local formattedLast = lastName and Helpers.CapitalizeFirst(lastName) or ""
    
    if formattedFirst ~= "" and formattedLast ~= "" then
        return formattedFirst .. " " .. formattedLast
    elseif formattedFirst ~= "" then
        return formattedFirst
    else
        return formattedLast
    end
end

-- Erstes Zeichen groß schreiben
function Helpers.CapitalizeFirst(str)
    if not str or str == "" then return "" end
    return string.upper(string.sub(str, 1, 1)) .. string.lower(string.sub(str, 2))
end

-- Prüft ob Spieler ausreichend Bargeld hat
function Helpers.HasEnoughCash(amount)
    local playerData = ESX.GetPlayerData()
    if playerData and playerData.money then
        return playerData.money >= amount
    end
    return false
end

-- Formatiert Transaktionstyp für Anzeige
function Helpers.FormatTransactionType(transactionType)
    local types = {
        deposit = "Einzahlung",
        withdraw = "Abhebung",
        transfer = "Überweisung",
        fee = "Gebühr",
        interest = "Zinsen",
        savings_deposit = "Sparbuch-Einzahlung",
        savings_withdraw = "Sparbuch-Auflösung"
    }
    
    return types[transactionType] or transactionType
end

-- Formatiert Transaktionsrichtung für Styling
function Helpers.GetTransactionDirection(transactionType, fromIban, toIban, playerIban)
    if transactionType == "deposit" or transactionType == "interest" or transactionType == "savings_withdraw" then
        return "incoming"
    elseif transactionType == "withdraw" or transactionType == "fee" or transactionType == "savings_deposit" then
        return "outgoing"
    elseif transactionType == "transfer" then
        if fromIban == playerIban then
            return "outgoing"
        elseif toIban == playerIban then
            return "incoming"
        end
    end
    
    return "neutral"
end

-- Erstellt Transaktions-Icon basierend auf Typ
function Helpers.GetTransactionIcon(transactionType, direction)
    local icons = {
        deposit = "fas fa-plus-circle",
        withdraw = "fas fa-minus-circle",
        transfer = direction == "incoming" and "fas fa-arrow-down" or "fas fa-arrow-up",
        fee = "fas fa-credit-card",
        interest = "fas fa-percentage",
        savings_deposit = "fas fa-piggy-bank",
        savings_withdraw = "fas fa-coins"
    }
    
    return icons[transactionType] or "fas fa-exchange-alt"
end

-- Validiert Sparbuch-Name
function Helpers.ValidateSavingsName(name)
    if not name or name == "" then
        return false, "Sparbuch-Name darf nicht leer sein"
    end
    
    if string.len(name) < 3 then
        return false, "Sparbuch-Name muss mindestens 3 Zeichen lang sein"
    end
    
    if string.len(name) > 50 then
        return false, "Sparbuch-Name darf maximal 50 Zeichen lang sein"
    end
    
    if not string.match(name, "^[a-zA-ZäöüÄÖÜß0-9 %-_]+$") then
        return false, "Sparbuch-Name enthält ungültige Zeichen"
    end
    
    return true, "OK"
end

-- Berechnet erwartete Zinsen
function Helpers.CalculateExpectedInterest(amount, interestRate, days)
    days = days or 30
    interestRate = interestRate or Config.Savings.InterestRate
    amount = tonumber(amount) or 0
    
    local dailyRate = interestRate / 30
    local totalInterest = amount * dailyRate * days
    
    return math.floor(totalInterest * 100) / 100
end

-- Formatiert Zeitdifferenz
function Helpers.FormatTimeDifference(seconds)
    if not seconds or seconds <= 0 then
        return "Jetzt"
    end
    
    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    
    if days > 0 then
        return string.format("%d Tag%s", days, days == 1 and "" or "e")
    elseif hours > 0 then
        return string.format("%d Stunde%s", hours, hours == 1 and "" or "n")
    elseif minutes > 0 then
        return string.format("%d Minute%s", minutes, minutes == 1 and "" or "n")
    else
        return "Weniger als 1 Minute"
    end
end

-- Konvertiert RGB zu Hex
function Helpers.RGBToHex(r, g, b)
    return string.format("#%02X%02X%02X", r, g, b)
end

-- Generiert zufällige Farbe für Konto-Avatare
function Helpers.GenerateAccountColor(iban)
    if not iban then return "#0096ff" end
    
    local colors = {
        "#0096ff", "#00ff88", "#ff9f40", "#ff6b6b", 
        "#ffd700", "#9b59b6", "#1abc9c", "#e74c3c",
        "#f39c12", "#2ecc71", "#3498db", "#e67e22"
    }
    
    local hash = 0
    for i = 1, string.len(iban) do
        hash = hash + string.byte(iban, i)
    end
    
    local index = (hash % #colors) + 1
    return colors[index]
end

return Helpers