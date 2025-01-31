RegisterNetEvent("tempomat:check")
AddEventHandler("tempomat:check", function()
    local src = source
    local player = GetPlayerIdentifier(src, 0)
    -- Hier Datenbank abfragen (Mockup):
    local hatTempomat = true -- Annahme: Fahrzeug hat Tempomat

    TriggerClientEvent("tempomat:status", src, hatTempomat)
end)


RegisterNetEvent("tempomat:check")
AddEventHandler("tempomat:check", function()
    local src = source
    local playerVeh = GetVehiclePedIsIn(GetPlayerPed(src), false)
    local plate = GetVehicleNumberPlateText(playerVeh)

    MySQL.Async.fetchScalar("SELECT hat_tempomat FROM owned_vehicles WHERE plate = @plate", {
        ["@plate"] = plate
    }, function(hatTempomat)
        TriggerClientEvent("tempomat:status", src, hatTempomat == 1)
    end)
end)
