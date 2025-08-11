-- ===========================
-- BANK SYSTEM - SAVINGS CREATION (MODULAR) - KORRIGIERT
-- ===========================

SavingsCreation = {}
SavingsCreation.__index = SavingsCreation

-- ===========================
-- HILFSFUNKTIONEN
-- ===========================

-- Einzigartige Sparbuch-Nummer generieren
local function GenerateSavingsNumber()
    local timestamp = os.time()
    local random = math.random(1000, 9999)
    return string.format("SAV%d%04d", timestamp % 1000000, random)
end

-- Prüfen ob Sparbuch-Nummer bereits existiert
local function IsSavingsNumberUnique(savingsNumber, callback)
    if Database and Database.SavingsNumberExists then
        Database.SavingsNumberExists(savingsNumber, function(exists)
            callback(not exists)
        end)
    else
        callback(true)
    end
end

-- ===========================
-- SPARBUCH CREATION
-- ===========================
function SavingsCreation.CreateSavings(identifier, savingsName, callback)
    if Config.Debug then
        print("^3[SAVINGS CREATION] Erstelle Sparbuch für: " .. identifier .. "^7")
    end
    
    -- Eingabe validieren
    if not identifier or not savingsName then
        callback(false, "Ungültige Eingabe")
        return
    end
    
    -- Sparbuch Name bereinigen
    savingsName = string.gsub(savingsName, "[^%w%s%-_]", "")
    savingsName = string.sub(savingsName, 1, 50)
    
    if string.len(savingsName) < 3 then
        callback(false, "Sparbuch-Name muss mindestens 3 Zeichen lang sein")
        return
    end
    
    -- Prüfen ob Spieler bereits zu viele Sparbücher hat
    if Database and Database.GetPlayerSavings then
        Database.GetPlayerSavings(identifier, function(existingSavings)
            if #existingSavings >= (Config.Savings.MaxSavingsPerPlayer or 3) then
                callback(false, "Maximale Anzahl Sparbücher erreicht")
                return
            end
            
            -- Einzigartige Sparbuch-Nummer generieren
            local function tryCreateSavings(attempts)
                attempts = attempts or 0
                
                if attempts > 10 then
                    callback(false, "Fehler beim Erstellen der Sparbuch-Nummer")
                    return
                end
                
                local savingsNumber = GenerateSavingsNumber()
                
                IsSavingsNumberUnique(savingsNumber, function(isUnique)
                    if isUnique then
                        -- Sparbuch in Datenbank erstellen
                        if Database and Database.CreateSavings then
                            Database.CreateSavings(identifier, savingsName, savingsNumber, function(success, savingsId)
                                if success then
                                    if Config.Debug then
                                        print("^2[SAVINGS CREATION] Sparbuch erfolgreich erstellt: " .. savingsNumber .. "^7")
                                    end
                                    
                                    callback(true, "Sparbuch erfolgreich erstellt")
                                else
                                    callback(false, "Datenbankfehler beim Erstellen")
                                end
                            end)
                        else
                            callback(false, "Database.CreateSavings nicht verfügbar")
                        end
                    else
                        -- Sparbuch-Nummer bereits vergeben, erneut versuchen
                        tryCreateSavings(attempts + 1)
                    end
                end)
            end
            
            tryCreateSavings()
        end)
    else
        callback(false, "Database.GetPlayerSavings nicht verfügbar")
    end
end

-- ===========================
-- SPARBUCH OPERATIONS
-- ===========================
function SavingsCreation.DepositToSavings(identifier, savingsId, amount, callback)
    if Config.Debug then
        print(string.format("^3[SAVINGS CREATION] Sparbuch-Einzahlung: $%.2f auf Sparbuch %d^7", amount, savingsId))
    end
    
    -- Eingabe validieren
    amount = tonumber(amount)
    savingsId = tonumber(savingsId)
    
    if not amount or amount <= 0 or not savingsId then
        callback(false, "Ungültige Eingabe")
        return
    end
    
    -- TODO: Implementierung der Sparbuch-Einzahlung
    callback(false, "Sparbuch-Einzahlung noch nicht implementiert")
end

function SavingsCreation.WithdrawFromSavings(identifier, savingsId, amount, callback)
    if Config.Debug then
        print(string.format("^3[SAVINGS CREATION] Sparbuch-Abhebung: $%.2f von Sparbuch %d^7", amount, savingsId))
    end
    
    -- Eingabe validieren
    amount = tonumber(amount)
    savingsId = tonumber(savingsId)
    
    if not amount or amount <= 0 or not savingsId then
        callback(false, "Ungültige Eingabe")
        return
    end
    
    -- TODO: Implementierung der Sparbuch-Abhebung
    callback(false, "Sparbuch-Abhebung noch nicht implementiert")
end

-- ===========================
-- INITIALIZATION
-- ===========================
function SavingsCreation.Initialize()
    if Config.Debug then
        print("^2[SAVINGS CREATION] Savings Creation initialisiert^7")
    end
    
    return true
end

-- Resource Start Handler
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Citizen.SetTimeout(2500, function()
            SavingsCreation.Initialize()
        end)
    end
end)