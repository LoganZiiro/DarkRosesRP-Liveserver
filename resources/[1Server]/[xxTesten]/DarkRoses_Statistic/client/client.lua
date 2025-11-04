-- Statistik System Client-seitig

-- Export-Funktion für andere Resources (Client-seitig)
exports('sendStats', function(title, number)
    if not title or not number then
        print("^1[DarkRoses_Statistic]^7 Fehler: Titel und Nummer müssen angegeben werden!")
        return false
    end
    
    -- An Server weiterleiten
    TriggerServerEvent('DarkRoses_Statistic:sendStats', title, number)
    
    return true
end)

print("^2[DarkRoses_Statistic]^7 Client-Script geladen!")

