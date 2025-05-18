RegisterNetEvent('sqz_duty:ShowNotification', function(msg)
    ESX.ShowNotification(msg)
end)

RegisterNetEvent('sqz_duty:ToggleDuty', function(duty, job) -- duty is boolean of duty, job is the name of current job
    -- THis event is called every time player goes on/off duty
    if duty then
        print('Spieler im Dienst')
    else
        print('Spieler Ausserdienst')
    end
end)

function DrawMarkerE(Location)

    if string.find(ESX.PlayerData.job.name, "off") then
        BeginTextCommandDisplayHelp('reportin')
    else
        BeginTextCommandDisplayHelp('offduty')
    end
    EndTextCommandDisplayHelp(1, 0, 0, 0)
    SetFloatingHelpTextWorldPosition(0, Location)

end

if Config.UseTarget then
    RegisterNetEvent('sqz_duty:offonduty', function()
        TriggerServerEvent('sqz_duty:ChangeJob')
    end)
    
    for k, v in pairs(Config.Points) do
        if Config.UseTarget then
            for _, zone in pairs(v.BoxZones) do
                exports.qtarget:AddBoxZone(zone[4].name, zone[1], zone[2], zone[3], zone[4], {
                    options = {
                        {
                            event = "sqz_duty:offonduty",
                            icon = "fas fa-sign-in-alt",
                            label = "Sign In/Off",
                            job = v.Jobs,
                        }
                    },
                    distance = 3.5
                })
            end
        end
    end
end
