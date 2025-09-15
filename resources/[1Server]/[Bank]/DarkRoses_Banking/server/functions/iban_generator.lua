IBANGenerator = {}

-- Cache für bereits generierte IBANs (Performance)
local generatedIBANs = {}

-- Lädt existierende IBANs beim Start
local function LoadExistingIBANs()
    local result = MySQL.query.await('SELECT iban FROM darkroses_bank_accounts', {})
    for i = 1, #result do
        generatedIBANs[result[i].iban] = true
    end
    print('^2[DarkRoses Banking]^7 ' .. #result .. ' IBANs in Cache geladen')
end

-- Generiert eine eindeutige IBAN
function IBANGenerator.Generate()
    local iban
    local attempts = 0
    local maxAttempts = 100
    
    repeat
        -- Generiere zufällige Zahlen
        local numbers = ''
        for i = 1, Config.Banking.ibanLength do
            numbers = numbers .. tostring(math.random(0, 9))
        end
        
        iban = Config.Banking.ibanPrefix .. numbers
        attempts = attempts + 1
        
        -- Sicherheitscheck gegen Endlosschleife
        if attempts >= maxAttempts then
            print('^1[DarkRoses Banking]^7 FEHLER: Konnte keine eindeutige IBAN generieren!')
            return nil
        end
    until not generatedIBANs[iban]
    
    -- Füge zur Cache hinzu
    generatedIBANs[iban] = true
    
    return iban
end

-- Validiert IBAN Format
function IBANGenerator.Validate(iban)
    if type(iban) ~= 'string' then return false end
    
    -- Prüfe Länge
    local expectedLength = #Config.Banking.ibanPrefix + Config.Banking.ibanLength
    if #iban ~= expectedLength then return false end
    
    -- Prüfe Prefix
    if string.sub(iban, 1, #Config.Banking.ibanPrefix) ~= Config.Banking.ibanPrefix then 
        return false 
    end
    
    -- Prüfe ob Rest nur Zahlen sind
    local numbers = string.sub(iban, #Config.Banking.ibanPrefix + 1)
    if not string.match(numbers, '^%d+$') then return false end
    
    return true
end

-- Entfernt IBAN aus Cache (bei Kontolöschung)
function IBANGenerator.RemoveFromCache(iban)
    if generatedIBANs[iban] then
        generatedIBANs[iban] = nil
    end
end

-- Initialisiere beim Start
CreateThread(function()
    Wait(2000) -- Warte bis Datenbank bereit
    LoadExistingIBANs()
end)

-- Export Funktionen
exports('GenerateIBAN', IBANGenerator.Generate)
exports('ValidateIBAN', IBANGenerator.Validate)