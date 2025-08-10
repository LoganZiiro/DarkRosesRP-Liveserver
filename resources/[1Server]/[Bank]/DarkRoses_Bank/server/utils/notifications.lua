-- Server Notifications Utility

Notifications = {}

-- Standard Bank Notification senden
function Notifications.SendBankNotification(source, title, message, type, duration, icon, sound)
    type = type or "info"
    duration = duration or 5000
    icon = icon or "fas fa-university"
    sound = sound or "default.ogg"
    
    TriggerClientEvent('DarkRoses_Notify:Notify', source, 
        title or "Bank", 
        message or "", 
        type, 
        duration, 
        icon, 
        sound
    )
end

-- Erfolgs-Notification
function Notifications.SendSuccess(source, title, message, duration, sound)
    Notifications.SendBankNotification(source, title, message, "success", 
        duration or 4000, "fas fa-check-circle", sound or "success.ogg")
end

-- Fehler-Notification
function Notifications.SendError(source, title, message, duration, sound)
    Notifications.SendBankNotification(source, title, message, "error", 
        duration or 5000, "fas fa-exclamation-triangle", sound or "error.ogg")
end

-- Warnung-Notification
function Notifications.SendWarning(source, title, message, duration, sound)
    Notifications.SendBankNotification(source, title, message, "warning", 
        duration or 5000, "fas fa-exclamation-circle", sound or "warning.ogg")
end

-- Info-Notification
function Notifications.SendInfo(source, title, message, duration, sound)
    Notifications.SendBankNotification(source, title, message, "info", 
        duration or 4000, "fas fa-info-circle", sound or "info.ogg")
end

-- Geld-bezogene Notifications
function Notifications.SendMoneyNotification(source, title, message, type, amount, duration)
    local icon = "fas fa-money-bill-wave"
    local sound = "money.ogg"
    
    if type == "deposit" then
        icon = "fas fa-plus-circle"
    elseif type == "withdraw" then
        icon = "fas fa-minus-circle"
    elseif type == "transfer" then
        icon = "fas fa-paper-plane"
    end
    
    Notifications.SendBankNotification(source, title, message, "success", 
        duration or 4000, icon, sound)
end

-- Konto-bezogene Notifications
function Notifications.SendAccountNotification(source, title, message, type, duration)
    local icon = "fas fa-user-circle"
    local sound = "chime.ogg"
    
    if type == "created" then
        icon = "fas fa-plus-circle"
    elseif type == "closed" then
        icon = "fas fa-times-circle"
    elseif type == "updated" then
        icon = "fas fa-edit"
    end
    
    Notifications.SendBankNotification(source, title, message, "success", 
        duration or 5000, icon, sound)
end

-- Sparbuch-bezogene Notifications
function Notifications.SendSavingsNotification(source, title, message, type, duration)
    local icon = "fas fa-piggy-bank"
    local sound = "chime.ogg"
    
    if type == "matured" then
        icon = "fas fa-gift"
        sound = "level_up.ogg"
    elseif type == "created" then
        icon = "fas fa-plus-circle"
    elseif type == "withdrawn" then
        icon = "fas fa-coins"
        sound = "money.ogg"
    end
    
    Notifications.SendBankNotification(source, title, message, "success", 
        duration or 6000, icon, sound)
end

-- Gebühren-Notification
function Notifications.SendFeeNotification(source, amount, accountName)
    local message = string.format("Kontoführungsgebühr von %s%s wurde von '%s' abgebucht", 
        Config.Currency, amount, accountName or "Ihrem Konto")
    
    Notifications.SendBankNotification(source, "Kontogebühr", message, "warning", 
        6000, "fas fa-credit-card", "warning.ogg")
end

-- Zinsen-Notification
function Notifications.SendInterestNotification(source, amount, savingsName)
    local message = string.format("Zinsen von %s%s für Sparbuch '%s' gutgeschrieben", 
        Config.Currency, amount, savingsName or "Sparbuch")
    
    Notifications.SendBankNotification(source, "Zinsen erhalten", message, "success", 
        8000, "fas fa-percentage", "chime.ogg")
end

-- Überweisung erhalten Notification
function Notifications.SendTransferReceivedNotification(source, amount, senderName, description)
    local message = string.format("%s%s von %s erhalten", 
        Config.Currency, amount, senderName or "Unbekannt")
    
    if description and description ~= "" then
        message = message .. string.format("\nVerwendungszweck: %s", description)
    end
    
    Notifications.SendBankNotification(source, "Geld erhalten", message, "success", 
        6000, "fas fa-money-bill-wave", "money.ogg")
end

-- Überweisung gesendet Notification
function Notifications.SendTransferSentNotification(source, amount, recipientName, fee, description)
    local message = string.format("%s%s an %s überwiesen", 
        Config.Currency, amount, recipientName or "Unbekannt")
    
    if fee and fee > 0 then
        message = message .. string.format(" (Gebühr: %s%s)", Config.Currency, fee)
    end
    
    Notifications.SendBankNotification(source, "Überweisung", message, "success", 
        6000, "fas fa-paper-plane", "money.ogg")
end

-- Limit-Warnung Notification
function Notifications.SendLimitWarning(source, limitType, currentAmount, maxAmount)
    local message = ""
    
    if limitType == "balance" then
        message = string.format("Kontostand erreicht fast das Limit (%s%s von %s%s)", 
            Config.Currency, currentAmount, Config.Currency, maxAmount)
    elseif limitType == "transfer" then
        message = string.format("Tägliches Überweisungslimit fast erreicht (%s%s von %s%s)", 
            Config.Currency, currentAmount, Config.Currency, maxAmount)
    end
    
    Notifications.SendBankNotification(source, "Limit-Warnung", message, "warning", 
        7000, "fas fa-exclamation-triangle", "warning.ogg")
end

-- Admin Notification (für wichtige System-Events)
function Notifications.SendAdminNotification(title, message, type)
    -- An alle Online-Admins senden
    local xPlayers = ESX.GetPlayers()
    
    for i = 1, #xPlayers do
        local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
        if xPlayer and xPlayer.getGroup() == 'admin' then
            Notifications.SendBankNotification(xPlayer.source, "[ADMIN] " .. title, message, 
                type or "warning", 8000, "fas fa-shield-alt", "admin.ogg")
        end
    end
end

-- Massen-Notification (z.B. für System-Wartungen)
function Notifications.SendBroadcastNotification(title, message, type, duration)
    local xPlayers = ESX.GetPlayers()
    
    for i = 1, #xPlayers do
        local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
        if xPlayer then
            Notifications.SendBankNotification(xPlayer.source, title, message, 
                type or "info", duration or 10000, "fas fa-bullhorn", "broadcast.ogg")
        end
    end
end

-- Debug Notification (nur im Debug-Modus)
function Notifications.SendDebugNotification(source, message, data)
    if Config.Debug and source then
        local debugMessage = "[DEBUG] " .. tostring(message)
        if data then
            debugMessage = debugMessage .. "\nData: " .. json.encode(data)
        end
        
        Notifications.SendBankNotification(source, "Debug", debugMessage, "info", 
            3000, "fas fa-bug", "default.ogg")
    end
end

-- Notification mit Custom Icon und Sound
function Notifications.SendCustomNotification(source, title, message, type, duration, icon, sound, color)
    -- Erweiterte Notification mit benutzerdefinierten Optionen
    TriggerClientEvent('DarkRoses_Notify:Notify', source, 
        title or "Bank", 
        message or "", 
        type or "info", 
        duration or 5000, 
        icon or "fas fa-university", 
        sound or "default.ogg",
        color
    )
end

return Notifications