AddEventHandler('esx:onPlayerDeath', function(data)
    if Config.MaxDeath ~= 0 then
    ESX.TriggerServerCallback('myMultichar:getDeathCount', function(deathCount)
        if deathCount >= Config.MaxDeath then
            Config.notify(framework_Locale("diedtoomuch"), source, false)
            TriggerServerEvent('myMultichar:deleteCharacteronDeath')
            end
        end)
    end
end)