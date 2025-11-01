-- ========================================
-- DARKROSES ELEKTROFAHRZEUG LADESYSTEM
-- Server-Side Script
-- Nutzt das bestehende Bezahlsystem!
-- ========================================

-- HINWEIS: Dieses Script ist minimal, da:
-- 1. Die Batterie über VehicleFuel gespeichert wird (wie beim Tanken)
-- 2. Das Bezahlsystem von server.lua wiederverwendet wird
-- 3. Der Ladevorgang komplett client-seitig läuft

ESX = exports['es_extended']:getSharedObject()

-- ========================================
-- LOGGING (Optional)
-- ========================================

-- Event für Lade-Logs (optional, für Statistiken)
RegisterNetEvent('darkroses_charging:logCharging', function(data)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    if ChargingConfig.DebugMode then
        print(string.format('[CHARGING LOG] %s (%s) - Fahrzeug: %s | Geladen: %.1f%% | Kosten: $%d', 
            xPlayer.getName(),
            xPlayer.identifier,
            data.vehicle or 'Unbekannt',
            data.chargedAmount or 0,
            data.cost or 0
        ))
    end
    
    -- Hier könntest du optional in eine Datenbank loggen:
    -- MySQL.Async.execute('INSERT INTO charging_logs ...', {...})
end)

-- ========================================
-- INFO
-- ========================================

print('[CHARGING] Server-seitiges Ladesystem geladen')
print('[CHARGING] Nutzt bestehende Bezahlsystem-Callbacks von server.lua')
print('[CHARGING] Batterie wird über VehicleFuel System gespeichert')
