-- DarkRoses Sirenen System
-- Server-seitiges Script für Sound-Synchronisation

-- ============================================
-- SIRENEN SYNCHRONISATION
-- ============================================

-- Sirene starten
RegisterNetEvent('DarkRoses_Sirene:StartSiren')
AddEventHandler('DarkRoses_Sirene:StartSiren', function(netId, sirenSound)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:PlaySirenSound', -1, source, netId, sirenSound)
end)

-- Sirene stoppen
RegisterNetEvent('DarkRoses_Sirene:StopSiren')
AddEventHandler('DarkRoses_Sirene:StopSiren', function(netId)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:StopSirenSound', -1, source, netId)
end)

-- Sirenen-Modus wechseln
RegisterNetEvent('DarkRoses_Sirene:ChangeSirenMode')
AddEventHandler('DarkRoses_Sirene:ChangeSirenMode', function(netId, sirenSound)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:ChangeSirenSound', -1, source, netId, sirenSound)
end)

-- ============================================
-- HORN SYNCHRONISATION
-- ============================================

-- Horn starten
RegisterNetEvent('DarkRoses_Sirene:PlayHorn')
AddEventHandler('DarkRoses_Sirene:PlayHorn', function(netId, hornSound)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:PlayHornSound', -1, source, netId, hornSound)
end)

-- Horn stoppen
RegisterNetEvent('DarkRoses_Sirene:StopHorn')
AddEventHandler('DarkRoses_Sirene:StopHorn', function(netId)
    local source = source
    TriggerClientEvent('DarkRoses_Sirene:StopHornSound', -1, source, netId)
end)

