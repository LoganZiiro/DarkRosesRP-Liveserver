--[[
    EXPORT BEISPIEL: SMS an Spieler senden
    
    Dieser Export ermöglicht es anderen Resources, SMS an Spieler zu senden.
    
    Export-Name: sendSMS
    Resource-Name: Homelands_Phone

    Verwendung:
    exports['Homelands_Phone']:sendSMS(target, fromNumber, message, gps, images)
    
    Parameter:
    - target: Spieler-ID (source) oder Telefonnummer (string)
    - fromNumber: Absendernummer (optional, Standard: "System")
    - message: Nachrichtentext (erforderlich)
    - gps: GPS-Koordinaten (optional, Format: {x, y, z})
    - images: Bilder-Array (optional)
    
    Rückgabewert:
    - true bei Erfolg
    - false bei Fehler
]]

-- Beispiel 1: SMS an Spieler per Spieler-ID senden
local playerId = 1
local success = exports['Homelands_Phone']:sendSMS(playerId, "Bank", "Ihr Konto wurde belastet: $500", nil, nil)

if success then
    print("SMS erfolgreich gesendet!")
else
    print("Fehler beim Senden der SMS!")
end

-- Beispiel 2: SMS an Spieler per Telefonnummer senden
local phoneNumber = "555123456"
local success = exports['Homelands_Phone']:sendSMS(phoneNumber, "Polizei", "Ihr Fahrzeug wurde beschlagnahmt.", nil, nil)

-- Beispiel 3: SMS mit GPS-Koordinaten senden
local playerId = 1
local gpsCoords = {x = 123.45, y = 678.90, z = 12.34}
local success = exports['Homelands_Phone']:sendSMS(playerId, "Job", "Neue Aufgabe verfügbar!", gpsCoords, nil)

-- Beispiel 4: SMS mit System-Absender (Standard)
local playerId = 1
local success = exports['Homelands_Phone']:sendSMS(playerId, nil, "Willkommen auf dem Server!", nil, nil)
-- Gleichbedeutend mit:
-- exports['Homelands_Phone']:sendSMS(playerId, "System", "Willkommen auf dem Server!", nil, nil)

-- Beispiel 5: SMS von einer anderen Resource (z.B. Bank-System)
RegisterServerEvent('bank:sendTransactionNotification')
AddEventHandler('bank:sendTransactionNotification', function(playerId, amount, transactionType)
    local message = string.format("Transaktion: %s $%d", transactionType, amount)
    exports['Homelands_Phone']:sendSMS(playerId, "Bank", message, nil, nil)
end)

