local ESX = exports["es_extended"]:getSharedObject()
local hasValidTicket = false
local ticketExpiryTime = nil

-- Function to check if player has a valid ticket when boarding transportation
function CheckTicketValidity()
    ESX.TriggerServerCallback('DarkRoses_Transport:checkTicket', function(valid, expiryTime)
        hasValidTicket = valid
        ticketExpiryTime = expiryTime
        
        if Config.Debug then
            if valid then
                print('[DarkRoses_Transport] Player has valid ticket. Expiry value: ' .. tostring(expiryTime))
            else
                print('[DarkRoses_Transport] Player does not have a valid ticket')
            end
        end
    end)
end

-- Check ticket when resource starts
Citizen.CreateThread(function()
    Citizen.Wait(2000) -- Wait for everything to initialize
    CheckTicketValidity()
end)

-- Function to safely format ticket message
local function GetTicketMessage()
    if not hasValidTicket then
        return Config.Locales[Config.Locale]['ticket_status_invalid']
    end
    
    if ticketExpiryTime and ticketExpiryTime ~= "nil" and ticketExpiryTime ~= "" and ticketExpiryTime ~= "Unbekannt" then
        return string.format(Config.Locales[Config.Locale]['ticket_valid_until'], ticketExpiryTime)
    else
        return Config.Locales[Config.Locale]['ticket_valid_until_unknown']
    end
end

-- Function to handle fare evasion detection
function CheckForFareEvasion(vehicleType, stopCoords)
    if not hasValidTicket then
        -- Player doesn't have a ticket, chance for fare evasion detection
        TriggerServerEvent('DarkRoses_Transport:fareEvasionDetected', stopCoords)
        
        -- Notify player there's a risk of being caught
        exports['DarkRoses_Notify']:Notify(
            Config.Locales[Config.Locale]['fare_evasion_title'],
            Config.Locales[Config.Locale]['fare_evasion_warning'],
            'warning',
            7000,
            'fas fa-exclamation-triangle',
            'warning.ogg'
        )
    else
        -- Player has a valid ticket, show expiry time
        exports['DarkRoses_Notify']:Notify(
            Config.Locales[Config.Locale]['ticket_title'],
            GetTicketMessage(),
            'primary',
            5000,
            'fas fa-ticket-alt',
            'click.ogg'
        )
    end
end

-- Event to verify ticket when boarding bus
RegisterNetEvent('DarkRoses_Transport:verifyTicketOnBoarding')
AddEventHandler('DarkRoses_Transport:verifyTicketOnBoarding', function(transportType, stopCoords)
    -- Refresh ticket status before verification
    ESX.TriggerServerCallback('DarkRoses_Transport:checkTicket', function(valid, expiryTime)
        hasValidTicket = valid
        ticketExpiryTime = expiryTime
        
        if Config.Debug then
            print('[DarkRoses_Transport] Ticket verified. Valid: ' .. tostring(valid) .. ', Expiry: ' .. tostring(expiryTime))
        end
        
        -- Perform fare evasion check
        CheckForFareEvasion(transportType, stopCoords)
    end)
end)