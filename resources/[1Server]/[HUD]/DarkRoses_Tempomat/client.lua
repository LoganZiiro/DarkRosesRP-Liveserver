local tempomatAktiv = false
local aktuelleGeschwindigkeit = 0
local tempomatFahrzeug = nil
local MAX_TEMPO = 110 -- Maximale Geschwindigkeit in km/h

-- Funktion: Rundet auf das nächste Vielfache von 5
local function rundeAuf5(geschwindigkeit)
    return math.ceil(geschwindigkeit / 5) * 5
end

-- Tempomat aktivieren/deaktivieren mit der rechten Pfeiltaste
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if IsControlJustPressed(1, 190) then -- Rechte Pfeiltaste (Key-Code: 190)
            local playerVeh = GetVehiclePedIsIn(PlayerPedId(), false)
            if playerVeh and GetPedInVehicleSeat(playerVeh, -1) == PlayerPedId() then
                if tempomatAktiv then
                    -- Tempomat deaktivieren
                    tempomatAktiv = false
                    tempomatFahrzeug = nil
                    TriggerEvent("tempomat:updateUI", false, 0)
                    TriggerEvent("chat:addMessage", { args = { "[Tempomat]", "Tempomat deaktiviert." } })
                else
                    -- Tempomat aktivieren
                    lokaleFahrzeuggeschwindigkeit = GetEntitySpeed(playerVeh) * 3.6 -- Geschwindigkeit in km/h
                    if lokaleFahrzeuggeschwindigkeit > MAX_TEMPO then
                        -- Geschwindigkeit über dem erlaubten Maximum
                        TriggerEvent("chat:addMessage", { args = { "[Tempomat]", "Tempomat kann nicht aktiviert werden über " .. MAX_TEMPO .. " km/h!" } })
                    else
                        aktuelleGeschwindigkeit = rundeAuf5(math.min(lokaleFahrzeuggeschwindigkeit, MAX_TEMPO)) -- Auf 5 runden und max. 110 km/h
                        tempomatAktiv = true
                        tempomatFahrzeug = playerVeh
                        TriggerEvent("tempomat:updateUI", true, aktuelleGeschwindigkeit)
                        TriggerEvent("chat:addMessage", { args = { "[Tempomat]", "Tempomat aktiviert bei " .. aktuelleGeschwindigkeit .. " km/h." } })
                    end
                end
            else
                TriggerEvent("chat:addMessage", { args = { "[Tempomat]", "Du bist nicht der Fahrer eines Fahrzeugs!" } })
            end
        end

        -- Geschwindigkeit erhöhen mit Pfeiltaste nach oben (Key-Code: 188)
        if tempomatAktiv and IsControlJustPressed(1, 188) then
            lokaleFahrzeuggeschwindigkeit = math.min(aktuelleGeschwindigkeit + 5, MAX_TEMPO)
            aktuelleGeschwindigkeit = rundeAuf5(lokaleFahrzeuggeschwindigkeit)
            TriggerEvent("tempomat:updateUI", true, aktuelleGeschwindigkeit)
            TriggerEvent("chat:addMessage", { args = { "[Tempomat]", "Geschwindigkeit auf " .. aktuelleGeschwindigkeit .. " km/h erhöht." } })
        end

        -- Geschwindigkeit verringern mit Pfeiltaste nach unten (Key-Code: 187)
        if tempomatAktiv and IsControlJustPressed(1, 187) then
            lokaleFahrzeuggeschwindigkeit = math.max(aktuelleGeschwindigkeit - 5, 0)
            aktuelleGeschwindigkeit = rundeAuf5(lokaleFahrzeuggeschwindigkeit)
            TriggerEvent("tempomat:updateUI", true, aktuelleGeschwindigkeit)
            TriggerEvent("chat:addMessage", { args = { "[Tempomat]", "Geschwindigkeit auf " .. aktuelleGeschwindigkeit .. " km/h verringert." } })
        end
    end
end)

-- Überprüfung auf Kollisionen und deaktivieren des Tempomats bei Kollision
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if tempomatAktiv then
            local playerVeh = GetVehiclePedIsIn(PlayerPedId(), false)
            if playerVeh == tempomatFahrzeug then
                -- Überprüfung auf Kollision
                if IsVehicleOnAllWheels(playerVeh) == false then
                    -- Tempomat deaktivieren bei Kollision
                    tempomatAktiv = false
                    tempomatFahrzeug = nil
                    TriggerEvent("tempomat:updateUI", false, 0)
                    TriggerEvent("chat:addMessage", { args = { "[Tempomat]", "Tempomat deaktiviert aufgrund einer Kollision." } })
                end
            else
                -- Tempomat deaktivieren, wenn Fahrzeug verlassen wird
                tempomatAktiv = false
                tempomatFahrzeug = nil
                TriggerEvent("tempomat:updateUI", false, 0)
            end
        end
    end
end)

-- Geschwindigkeit halten durch simuliertes Gasgeben
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if tempomatAktiv then
            local playerVeh = GetVehiclePedIsIn(PlayerPedId(), false)
            if playerVeh == tempomatFahrzeug then
                local aktuelleFahrzeuggeschwindigkeit = GetEntitySpeed(playerVeh) * 3.6 -- in km/h

                if aktuelleFahrzeuggeschwindigkeit < aktuelleGeschwindigkeit - 1 then
                    -- Simuliertes Gasgeben
                    SetControlNormal(0, 71, 0.5) -- 71 = Gaspedal, Wert zwischen 0.0 und 1.0 (hier: 50% Gas)
                elseif aktuelleFahrzeuggeschwindigkeit > aktuelleGeschwindigkeit + 1 then
                    -- Kein Gas geben, rollen lassen
                    SetControlNormal(0, 71, 0.0) -- Kein Gas
                end

                -- Deaktivieren, wenn gebremst wird (Key-Code: 72 = Bremse)
                if IsControlPressed(1, 72) then
                    tempomatAktiv = false
                    tempomatFahrzeug = nil
                    TriggerEvent("tempomat:updateUI", false, 0)
                    TriggerEvent("chat:addMessage", { args = { "[Tempomat]", "Tempomat deaktiviert durch Bremsen." } })
                end
            else
                -- Tempomat deaktivieren, wenn Fahrzeug verlassen wird
                tempomatAktiv = false
                tempomatFahrzeug = nil
                TriggerEvent("tempomat:updateUI", false, 0)
            end
        end
    end
end)

-- UI-Event
RegisterNetEvent("tempomat:updateUI")
AddEventHandler("tempomat:updateUI", function(active, speed)
    SendNUIMessage({
        type = "tempomat",
        active = active,
        speed = speed
    })
end)
