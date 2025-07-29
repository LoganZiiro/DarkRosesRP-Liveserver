Citizen.CreateThread(function()
    while true do
        Citizen.Wait(24 * 60 * 60 * 1000) -- Einmal täglich
        
        MySQL.Async.execute('DELETE FROM dmv_theory_results WHERE date < DATE_SUB(NOW(), INTERVAL 30 DAY) AND passed = 0', {}, function()
            print('[DMV] Alte Theorie-Ergebnisse bereinigt')
        end)
    end
end)