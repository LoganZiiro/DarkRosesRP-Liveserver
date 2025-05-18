if SConfig.UsetxAdmin then

    AddEventHandler('txAdmin:events:scheduledRestart', function(eventData)
        if eventData.secondsRemaining == 60 then
            CreateThread(function()
                Wait(45000)
                print("[^2sqz_duty^0]: ^215 seconds before restart... saving all player duty data!")
                TriggerEvent('sqz_duty:saveEmployes')
            end)
        end
    end)

else

    Citizen.CreateThread(function()
    
        while true do
            Wait(6 * 60 * 60 * 1000) -- 6 hours
            print("[^2sqz_duty^0]: ^2Saving all player data and sending messages to Discord!")
            TriggerEvent('sqz_duty:saveEmployes')
        end
    end)

end

function GetNameOfPlayer(identifier)
    local name = MySQL.Sync.fetchAll('SELECT firstname, lastname FROM `users` WHERE `identifier` = @identifier', {
        ['@identifier'] = identifier
    })

    return name[1].firstname..' '..name[1].lastname
end

offDutyJobPrefix = 'OFF-Duty' -- It is the prefix of off duty job that will be created in your database:
-- If you have : Ambulance -> It will create: OFF-Duty Ambulance
-- You can change to it to everything you want to