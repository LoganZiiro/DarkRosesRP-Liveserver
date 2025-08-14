Notifications = {}

-- Zeige Notification
function Notifications.Show(message, type, duration)
    -- Nutze DarkRoses_Notify wenn verfügbar
    if exports['DarkRoses_Notify'] then
        exports['DarkRoses_Notify']:Notify(
            'Bank',
            message,
            type or 'primary',
            duration or Config.Notifications.duration,
            'fas fa-university'
        )
    else
        -- Fallback zu NUI Notification
        SendNUIMessage({
            action = 'notification',
            message = message,
            type = type or 'primary',
            duration = duration or Config.Notifications.duration
        })
    end
end

-- Zeige Erfolg
function Notifications.Success(message, duration)
    Notifications.Show(message, 'success', duration)
end

-- Zeige Fehler
function Notifications.Error(message, duration)
    Notifications.Show(message, 'error', duration)
end

-- Zeige Warnung
function Notifications.Warning(message, duration)
    Notifications.Show(message, 'warning', duration)
end

-- Zeige Info
function Notifications.Info(message, duration)
    Notifications.Show(message, 'primary', duration)
end

-- Export Funktionen
exports('ShowNotification', Notifications.Show)
exports('ShowSuccess', Notifications.Success)
exports('ShowError', Notifications.Error)