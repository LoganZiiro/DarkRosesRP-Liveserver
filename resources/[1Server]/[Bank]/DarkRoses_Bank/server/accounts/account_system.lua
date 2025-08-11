-- ===========================
-- BANK SYSTEM - ACCOUNT SYSTEM (MODULAR) - KORRIGIERT
-- ===========================

AccountSystem = {}
AccountSystem.__index = AccountSystem

-- ===========================
-- HILFSFUNKTIONEN
-- ===========================

-- Einzigartige Kontonummer generieren
local function GenerateAccountNumber()
    local timestamp = os.time()
    local random = math.random(100, 999)
    return string.format("%d%03d", timestamp % 1000000, random)
end

-- Prüfen ob Kontonummer bereits existiert
local function IsAccountNumberUnique(accountNumber, callback)
    if Database and Database.AccountNumberExists then
        Database.AccountNumberExists(accountNumber, function(exists)
            callback(not exists)
        end)
    else
        -- Fallback wenn Database nicht verfügbar
        callback(true)
    end
end

-- ===========================
-- ACCOUNT CREATION
-- ===========================
function AccountSystem.CreateAccount(identifier, accountName, callback)
    if Config.Debug then
        print("^3[ACCOUNT SYSTEM] Erstelle Konto für: " .. identifier .. "^7")
    end
    
    -- Eingabe validieren
    if not identifier or not accountName then
        callback(false, "Ungültige Eingabe", nil)
        return
    end
    
    -- Account Name bereinigen
    accountName = string.gsub(accountName, "[^%w%s%-_]", "")
    accountName = string.sub(accountName, 1, 50)
    
    if string.len(accountName) < 3 then
        callback(false, "Kontoname muss mindestens 3 Zeichen lang sein", nil)
        return
    end
    
    -- Prüfen ob Spieler bereits zu viele Konten hat
    if Database and Database.GetPlayerAccounts then
        Database.GetPlayerAccounts(identifier, function(existingAccounts)
            if #existingAccounts >= (Config.Accounts.MaxAccountsPerPlayer or 5) then
                callback(false, "Maximale Anzahl Konten erreicht", nil)
                return
            end
            
            -- Einzigartige Kontonummer generieren
            local function tryCreateAccount(attempts)
                attempts = attempts or 0
                
                if attempts > 10 then
                    callback(false, "Fehler beim Erstellen der Kontonummer", nil)
                    return
                end
                
                local accountNumber = GenerateAccountNumber()
                
                IsAccountNumberUnique(accountNumber, function(isUnique)
                    if isUnique then
                        -- Konto in Datenbank erstellen
                        if Database and Database.CreateAccount then
                            Database.CreateAccount(identifier, accountName, accountNumber, function(success, accountId)
                                if success then
                                    local newAccount = {
                                        id = accountId,
                                        accountName = accountName,
                                        accountNumber = accountNumber,
                                        balance = 0.00,
                                        accountType = 'checking',
                                        createdAt = os.date('%Y-%m-%d %H:%M:%S')
                                    }
                                    
                                    if Config.Debug then
                                        print("^2[ACCOUNT SYSTEM] Konto erfolgreich erstellt: " .. accountNumber .. "^7")
                                    end
                                    
                                    callback(true, "Konto erfolgreich erstellt", newAccount)
                                else
                                    callback(false, "Datenbankfehler beim Erstellen", nil)
                                end
                            end)
                        else
                            callback(false, "Database.CreateAccount nicht verfügbar", nil)
                        end
                    else
                        -- Kontonummer bereits vergeben, erneut versuchen
                        tryCreateAccount(attempts + 1)
                    end
                end)
            end
            
            tryCreateAccount()
        end)
    else
        callback(false, "Database.GetPlayerAccounts nicht verfügbar", nil)
    end
end

-- ===========================
-- ACCOUNT MANAGEMENT
-- ===========================
function AccountSystem.DeleteAccount(identifier, accountId, callback)
    if Config.Debug then
        print("^3[ACCOUNT SYSTEM] Lösche Konto: " .. accountId .. " für: " .. identifier .. "^7")
    end
    
    if not identifier or not accountId then
        callback(false, "Ungültige Eingabe")
        return
    end
    
    -- Erst prüfen ob das Konto dem Spieler gehört
    if Database and Database.GetAccountById then
        Database.GetAccountById(accountId, function(account)
            if not account or account.player_identifier ~= identifier then
                callback(false, "Konto nicht gefunden oder nicht berechtigt")
                return
            end
            
            -- Prüfen ob noch Geld auf dem Konto ist
            if tonumber(account.balance) > 0 then
                callback(false, "Konto kann nicht gelöscht werden - noch Geld vorhanden")
                return
            end
            
            -- Konto löschen
            if Database and Database.DeleteAccount then
                Database.DeleteAccount(accountId, function(success)
                    if success then
                        if Config.Debug then
                            print("^2[ACCOUNT SYSTEM] Konto erfolgreich gelöscht: " .. accountId .. "^7")
                        end
                        callback(true, "Konto erfolgreich gelöscht")
                    else
                        callback(false, "Fehler beim Löschen des Kontos")
                    end
                end)
            else
                callback(false, "Database.DeleteAccount nicht verfügbar")
            end
        end)
    else
        callback(false, "Database.GetAccountById nicht verfügbar")
    end
end

-- ===========================
-- ACCOUNT QUERIES
-- ===========================
function AccountSystem.GetPlayerAccounts(identifier, callback)
    if Config.Debug then
        print("^3[ACCOUNT SYSTEM] Lade Konten für: " .. identifier .. "^7")
    end
    
    if Database and Database.GetPlayerAccounts then
        Database.GetPlayerAccounts(identifier, callback)
    else
        if Config.Debug then
            print("^1[ACCOUNT SYSTEM] Database.GetPlayerAccounts nicht verfügbar^7")
        end
        callback({})
    end
end

function AccountSystem.GetAccountByNumber(accountNumber, callback)
    if Database and Database.GetAccountByNumber then
        Database.GetAccountByNumber(accountNumber, callback)
    else
        callback(nil)
    end
end

function AccountSystem.GetAccountById(accountId, callback)
    if Database and Database.GetAccountById then
        Database.GetAccountById(accountId, callback)
    else
        callback(nil)
    end
end

-- ===========================
-- ACCOUNT VALIDATION
-- ===========================
function AccountSystem.ValidateAccountAccess(identifier, accountId, callback)
    AccountSystem.GetAccountById(accountId, function(account)
        if account and account.player_identifier == identifier then
            callback(true, account)
        else
            callback(false, nil)
        end
    end)
end

-- ===========================
-- INITIALIZATION
-- ===========================
function AccountSystem.Initialize()
    if Config.Debug then
        print("^2[ACCOUNT SYSTEM] Account System initialisiert^7")
    end
    
    return true
end

-- Resource Start Handler
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Citizen.SetTimeout(1500, function()
            AccountSystem.Initialize()
        end)
    end
end)