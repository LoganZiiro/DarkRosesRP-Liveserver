-- DarkRoses Sirenen System
-- Server-seitiges Script für Sound- und UI-Synchronisation

-- ============================================
-- SIRENEN SYNCHRONISATION
-- ============================================

-- Sirene starten
RegisterNetEvent('DarkRoses_Sirene:StartSiren')
AddEventHandler('DarkRoses_Sirene:StartSiren', function(netId, sirenSound, modeName)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:PlaySirenSound', -1, source, netId, sirenSound)
    -- UI Sync für Fahrzeug-Insassen
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'siren', true, modeName)
end)

-- Sirene stoppen
RegisterNetEvent('DarkRoses_Sirene:StopSiren')
AddEventHandler('DarkRoses_Sirene:StopSiren', function(netId)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:StopSirenSound', -1, source, netId)
    -- UI Sync
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'siren', false, nil)
end)

-- Sirenen-Modus wechseln
RegisterNetEvent('DarkRoses_Sirene:ChangeSirenMode')
AddEventHandler('DarkRoses_Sirene:ChangeSirenMode', function(netId, sirenSound, modeName)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:ChangeSirenSound', -1, source, netId, sirenSound)
    -- UI Sync
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'mode', nil, modeName)
end)

-- ============================================
-- LICHTER SYNCHRONISATION
-- ============================================

RegisterNetEvent('DarkRoses_Sirene:ToggleLights')
AddEventHandler('DarkRoses_Sirene:ToggleLights', function(netId, state)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'lights', state, nil)
end)

-- ============================================
-- HORN SYNCHRONISATION
-- ============================================

-- Horn starten
RegisterNetEvent('DarkRoses_Sirene:PlayHorn')
AddEventHandler('DarkRoses_Sirene:PlayHorn', function(netId, hornSound)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:PlayHornSound', -1, source, netId, hornSound)
    -- UI Sync
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'horn', true, nil)
end)

-- Horn stoppen
RegisterNetEvent('DarkRoses_Sirene:StopHorn')
AddEventHandler('DarkRoses_Sirene:StopHorn', function(netId)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:StopHornSound', -1, source, netId)
    -- UI Sync
    TriggerClientEvent('DarkRoses_Sirene:SyncUI', -1, source, netId, 'horn', false, nil)
end)

