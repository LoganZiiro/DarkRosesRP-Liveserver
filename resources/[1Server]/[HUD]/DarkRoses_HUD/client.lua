ESX = nil
ESX = exports['es_extended']:getSharedObject()

local hud = true
local rangepercent = 0
local hunger = 0
local thirst = 0
local drunk = 0
local seatbeltOn = false
local ejectEnabled = true  -- Variable um die Auswurf-Funktion zu steuern
local localMuted = false   -- Variable für den lokalen Muted-Status
local isTalking = false    -- Neue Variable für den Sprechstatus
local lastVehSpeed = 0     -- Speichert die letzte Fahrzeuggeschwindigkeit für die Verzögerungsberechnung
local vehicleClasses = {   -- Fahrzeugklassen
    [8] = "Motorrad",
    [13] = "Fahrrad"
}

-- Variable für die Blutgruppe des Spielers
local playerBloodType = 1  -- Standardwert A+
local bloodTypeName = Config.BloodTypes[1].name
local bloodTypeColor = Config.BloodTypes[1].textColor

if Config.usecommand then 
    RegisterCommand("togglehud", function(source, args)
        TriggerEvent('Lux_hudv2:ToggelHud')
    end, false)
end

-- Funktion, um zu prüfen, ob in diesem Fahrzeugtyp ein Gurt verwendet werden kann
function CanUseSeatbelt(vehicle)
    if vehicle == nil then return false end
    
    local vehicleClass = GetVehicleClass(vehicle)
    
    -- Ausschluss von Motorrädern (8) und Fahrrädern (13)
    if vehicleClass == 8 or vehicleClass == 13 then
        return false
    end
    
    return true
end

-- Register key mapping for seatbelt
RegisterKeyMapping('toggleseatbelt', 'Anschnallgurt', 'keyboard', Config.SeatbeltKey)

-- Verbesserte Funktion zum Laden der Blutgruppe vom Server
function LoadPlayerBloodType(callback)
    ESX.TriggerServerCallback('Lux_hudv2:GetBloodType', function(bloodType)
        if bloodType then
            playerBloodType = bloodType
            bloodTypeName = Config.BloodTypes[bloodType].name
            bloodTypeColor = Config.BloodTypes[bloodType].textColor
            
            -- Trigger an immediate UI update with the new blood type
            SendNUIMessage({
                updateBloodType = true,
                bloodTypeName = bloodTypeName,
                bloodTypeColor = bloodTypeColor
            })
            
            if callback then
                callback(bloodType)
            end
        end
    end)
end

-- Event-Handler für Blutgruppen-Updates
RegisterNetEvent('Lux_hudv2:UpdateBloodType')
AddEventHandler('Lux_hudv2:UpdateBloodType', function(bloodType)
    if bloodType and Config.BloodTypes[bloodType] then
        playerBloodType = bloodType
        bloodTypeName = Config.BloodTypes[bloodType].name
        bloodTypeColor = Config.BloodTypes[bloodType].textColor
        
        -- Aktualisiere UI sofort
        SendNUIMessage({
            updateBloodType = true,
            bloodTypeName = bloodTypeName,
            bloodTypeColor = bloodTypeColor
        })
    end
end)

-- Lade den aktuellen Seatbelt-Status bei Spielstart
Citizen.CreateThread(function()
    -- Warte, bis das Spiel vollständig geladen ist
    Citizen.Wait(5000)
    
    -- Erhalte den aktuellen Seatbelt-Status vom Server
    ESX.TriggerServerCallback('Lux_hudv2:GetSeatbeltStatus', function(status)
        -- Setze den lokalen Status
        seatbeltOn = (status == 1)
    end)
    
    -- Warte noch etwas und aktualisiere dann die Blutgruppe
    Citizen.Wait(500)
    LoadPlayerBloodType()
end)

-- Mehrere Ladeversuche für die Blutgruppe beim Spielstart
Citizen.CreateThread(function()
    -- Warte, bis das Spiel vollständig geladen ist
    Citizen.Wait(5000)
    
    -- Erster Versuch die Blutgruppe zu laden
    LoadPlayerBloodType()
    
    -- Erhalte den aktuellen Seatbelt-Status vom Server
    ESX.TriggerServerCallback('Lux_hudv2:GetSeatbeltStatus', function(status)
        seatbeltOn = (status == 1)
    end)
    
    -- Zweiter Versuch nach kurzem Timeout
    Citizen.Wait(10000)
    LoadPlayerBloodType()
    
    -- Zusätzlicher Versuch nach längerem Timeout
    Citizen.Wait(20000)
    LoadPlayerBloodType()
end)

-- Register command for seatbelt
RegisterCommand('toggleseatbelt', function()
    local playerPed = PlayerPedId()
    
    -- Prüfe zunächst, ob der Spieler in einem Fahrzeug sitzt
    if IsPedInAnyVehicle(playerPed, false) then
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        
        -- Prüfe, ob es sich um ein Fahrzeug handelt, in dem Anschnallen möglich ist
        if CanUseSeatbelt(vehicle) then
            -- Status vom Server abfragen
            ESX.TriggerServerCallback('Lux_hudv2:GetSeatbeltStatus', function(currentStatus)
                -- Toggle status (0 -> 1 oder 1 -> 0)
                local newStatus = currentStatus == 1 and 0 or 1
                
                -- Update server status
                TriggerServerEvent('Lux_hudv2:SetSeatbeltStatus', newStatus)
                
                -- Show notification if enabled
                if Config.SeatbeltNotification then
                    if newStatus == 1 then
                        -- Angeschnallt
                        exports['Notifier']:ShowNotification("Anschnallsystem", Translation[Config.Locale]['SeatbeltOn'], "info", 5000) 
                        --TriggerEvent('InteractSound_CL:PlayOnOne', 'buckle', 0.5)
                        exports["high_3dsounds"]:Play3DEntity(
                            NetworkGetNetworkIdFromEntity(PlayerPedId()),
                            5.0,
                            "buckle.ogg",
                            0.5,
                            false
                        )
                    else
                        -- Abgeschnallt
                        exports['Notifier']:ShowNotification("Anschnallsystem", Translation[Config.Locale]['SeatbeltOff'], "info", 5000)
                        --TriggerEvent('InteractSound_CL:PlayOnOne', 'unbuckle', 0.5)
                        exports["high_3dsounds"]:Play3DEntity(
                            NetworkGetNetworkIdFromEntity(PlayerPedId()),
                            5.0,
                            "unbuckle.ogg",
                            0.5,
                            false
                        )
                    end
                end
            end)
        else
            --exports['Notifier']:ShowNotification("Anschnallsystem", Translation[Config.Locale]['NoSeatbeltAvailable'], "warning", 5000)
        end
    end
end, false)

-- Event, um Seatbelt-Status zwischen Clients zu synchronisieren
RegisterNetEvent('Lux_hudv2:SyncSeatbelt')
AddEventHandler('Lux_hudv2:SyncSeatbelt', function(playerId, status)
    -- Nur aktualisieren, wenn es um den eigenen Spieler geht
    if playerId == GetPlayerServerId(PlayerId()) then
        seatbeltOn = (status == 1)
    end
end)

-- Thread für den Mikrofon-Status bei Yaca-Voice
RegisterNetEvent("yaca:external:microphoneMuteStateChanged")
AddEventHandler("yaca:external:microphoneMuteStateChanged", function(isMuted)
    localMuted = isMuted
end)

-- Neues Event zum Erkennen ob der Spieler spricht
RegisterNetEvent("yaca:external:isTalking")
AddEventHandler("yaca:external:isTalking", function(talking)
    isTalking = talking
end)

-- Verbesserte Seatbelt-Lösung mit nativer FlyThroughWindscreen-Funktion
Citizen.CreateThread(function()
    -- Standardwerte für alle Spieler setzen (kann durch den Fahrzeug und angeschnallten Spieler überschrieben werden)
    SetFlyThroughWindscreenParams(Config.EjectVelocity, Config.EjectDeceleration, Config.EjectChance, Config.EjectChance * 0.3)
    
    while true do
        Citizen.Wait(100) -- Niedrigere Frequenz, da die native Funktion effizienter ist
        
        local playerPed = PlayerPedId()
        
        if IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            -- Überprüfen, ob es ein Fahrzeug mit möglichem Gurt ist
            if CanUseSeatbelt(vehicle) then
                -- Logik für Angeschnallt/Nicht angeschnallt
                if seatbeltOn then
                    -- ANGESCHNALLT: Spieler vor Auswurf schützen durch Deaktivieren der Windschutzscheiben-Durchflug-Funktion
                    SetPedConfigFlag(playerPed, 32, false) -- Kann nicht durch Windschutzscheibe fliegen
                    
                    -- Native Funktion mit unmöglichen Werten konfigurieren (verhindert Auswurf)
                    SetFlyThroughWindscreenParams(10000.0, 10000.0, 0.0, 0.0)
                    
                    -- Deaktiviere Herausfliegen durch die Windschutzscheibe
                    SetPedCanBeKnockedOffVehicle(playerPed, 1)
                    
                    -- Spieler vor Kollisionsschaden schützen
                    SetEntityProofs(playerPed, false, false, false, true, false, false, false, false)
                else
                    -- NICHT ANGESCHNALLT: Spieler kann durch die Windschutzscheibe fliegen
                    SetPedConfigFlag(playerPed, 32, true) -- Kann durch Windschutzscheibe fliegen
                    
                    -- Native Funktion mit Konfigurationswerten aktivieren
                    SetFlyThroughWindscreenParams(
                        Config.EjectVelocity,             -- Mindestgeschwindigkeit für Auswurf
                        Config.EjectDeceleration,         -- Verzögerungsschwelle
                        Config.EjectChance,               -- Wahrscheinlichkeit
                        Config.EjectChance * 0.3          -- Wahrscheinlichkeit bei geringerer Geschwindigkeit
                    )
                    
                    -- Normale Physik erlauben
                    SetPedCanRagdoll(playerPed, true)
                    
                    -- Spieler kann aus Fahrzeug fallen
                    SetPedCanBeKnockedOffVehicle(playerPed, 0)
                    
                    -- Entferne Schutz vor Kollisionsschaden
                    SetEntityProofs(playerPed, false, false, false, false, false, false, false, false)
                end
            else
                -- Bei Motorrädern/Fahrrädern normale Physik anwenden, aber kein Durchfliegen der Windschutzscheibe
                SetPedConfigFlag(playerPed, 32, false)
                
                -- Native Funktion deaktivieren für Motorräder/Fahrräder
                SetFlyThroughWindscreenParams(10000.0, 10000.0, 0.0, 0.0)
                
                -- Normale Physik erlauben
                SetPedCanRagdoll(playerPed, true)
                SetPedCanBeKnockedOffVehicle(playerPed, 0) -- Kann vom Motorrad/Fahrrad fallen
                SetEntityProofs(playerPed, false, false, false, false, false, false, false, false)
            end
        else
            -- Außerhalb von Fahrzeugen normale Physik
            SetPedCanRagdoll(playerPed, true)
            SetPedConfigFlag(playerPed, 32, true)
            SetEntityProofs(playerPed, false, false, false, false, false, false, false, false)
        end
    end
end)

-- Ereignishandler für Auswurf durch die Windschutzscheibe
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(100)
        
        local playerPed = PlayerPedId()
        
        -- Überprüfe, ob der Spieler gerade durch die Windschutzscheibe fliegt
        if IsPedInAnyVehicle(playerPed, false) == false and HasPlayerBeenEjectedFromVehicle(playerPed) then
            -- Zusätzliche Effekte bei Auswurf (optional)
            -- Vollständigen Ragdoll aktivieren
            SetPedToRagdoll(playerPed, 5000, 8000, 0, false, false, false)
            
            -- Schaden hinzufügen, wenn der Spieler ausgeworfen wurde
            local damage = math.random(30, 60) -- Zufälliger Schaden zwischen 30-60
            ApplyDamageToPed(playerPed, damage, false)
            
            -- Benachrichtigung
            exports['Notifier']:ShowNotification("Anschnallsystem", Translation[Config.Locale]['EjectedFromVehicle'], "warning", 5000)
            
            -- Warte etwas, um zu verhindern, dass dieser Code mehrmals ausgeführt wird
            Citizen.Wait(8000)
        end
    end
end)

-- Die Funktion HasPlayerBeenEjectedFromVehicle ist nicht nativ vorhanden, also implementieren wir sie
local wasInVehicle = false
local ejectionDetected = false
local ejectionTimer = 0
function HasPlayerBeenEjectedFromVehicle(ped)
    -- Wenn der Spieler in einem Fahrzeug ist, markiere es
    if IsPedInAnyVehicle(ped, false) then
        wasInVehicle = true
        ejectionDetected = false
        return false
    end
    
    -- Wenn der Spieler vorher in einem Fahrzeug war und jetzt nicht mehr
    -- UND er in Ragdoll ist, dann wurde er wahrscheinlich ausgeworfen
    if wasInVehicle and IsPedRagdoll(ped) and not ejectionDetected then
        wasInVehicle = false
        ejectionDetected = true
        ejectionTimer = GetGameTimer() + 1000 -- 1 Sekunde Rücksetzzeit
        return true
    end
    
    -- Wenn die Ejection bereits erkannt wurde, aber der Timer noch nicht abgelaufen ist
    if ejectionDetected and GetGameTimer() < ejectionTimer then
        return false
    else
        ejectionDetected = false
    end
    
    -- Wenn keine der obigen Bedingungen erfüllt ist, wurde der Spieler nicht ausgeworfen
    return false
end

-- Verbesserte Ausstiegsverhinderung für angeschnallte Spieler
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        local playerPed = PlayerPedId()
        
        -- Nur, wenn der Spieler in einem Fahrzeug ist
        if IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            -- Nur für Fahrzeuge mit Sicherheitsgurt
            if CanUseSeatbelt(vehicle) and seatbeltOn then
                -- Standard-Fahrzeugtasten blockieren
                DisableControlAction(0, 75, true)  -- F (EXIT_VEHICLE)
                DisableControlAction(0, 23, true)  -- ENTER (Vehicle Enter/Exit)
                DisableControlAction(0, 49, true)  -- F5
                DisableControlAction(0, 56, true)  -- F9
                DisableControlAction(0, 311, true) -- K
                
                -- Verhindern, dass das Spiel von alleine aussteigt (z.B. bei Kollision)
                SetPedCanBeKnockedOffVehicle(playerPed, 1) 
                
                -- Zeige Meldung an, wenn versucht wird auszusteigen
                if IsDisabledControlJustPressed(0, 75) or IsDisabledControlJustPressed(0, 23) or
                   IsDisabledControlJustPressed(0, 49) or IsDisabledControlJustPressed(0, 56) or
                   IsDisabledControlJustPressed(0, 311) then
                    exports['Notifier']:ShowNotification("Anschnallsystem", Translation[Config.Locale]['SeatbeltBlocking'], "warning", 5000)
                end
            end
        else
            -- Außerhalb eines Fahrzeugs können wir länger warten
            Citizen.Wait(500)
        end
    end
end)

if Config.VoicePlugin == 'SaltyChat' then
    Citizen.CreateThread(function ()
        while true do 
            range = exports.saltychat:GetVoiceRange(true)
            if range == Config.Saltyvoicerange1 then 
                rangepercent = 25
            elseif range == Config.Saltyvoicerange2 then 
                rangepercent = 50
            elseif range == Config.Saltyvoicerange3 then
                rangepercent = 75
            elseif range == Config.Saltyvoicerange4 then 
                rangepercent = 100
            end
            Citizen.Wait(250)
        end
    end)
elseif Config.VoicePlugin == 'PMA' then
    Citizen.CreateThread(function()
        while true do 
            local plyState = LocalPlayer.state
            local proximity = plyState.proximity
            range = proximity.distance
            
            if range == Config.PMAvoicerange1 then 
                rangepercent = 33
            elseif range == Config.PMAvoicerange2 then
                rangepercent = 66
            elseif range == Config.PMAvoicerange3 then
                rangepercent = 100
            end
            Citizen.Wait(250)
        end
    end)	
elseif Config.VoicePlugin == 'Yaca' then
    Citizen.CreateThread(function()
        while true do 
            range = exports["yaca-voice"]:getVoiceRange(true)
            if range == Config.YacaRange1 then 
                rangepercent = 6
            elseif range == Config.YacaRange2 then 
                rangepercent = 13
            elseif range == Config.YacaRange3 then 
                rangepercent = 19
            elseif range == Config.YacaRange4 then 
                rangepercent = 26
            elseif range == Config.YacaRange5 then 
                rangepercent = 32
            elseif range == Config.YacaRange6 then 
                rangepercent = 39
            elseif range == Config.YacaRange7 then 
                rangepercent = 45
            elseif range == Config.YacaRange8 then 
                rangepercent = 52
            elseif range == Config.YacaRange9 then 
                rangepercent = 58
            elseif range == Config.YacaRange10 then 
                rangepercent = 65
            elseif range == Config.YacaRange11 then 
                rangepercent = 71
            elseif range == Config.YacaRange12 then 
                rangepercent = 78
            elseif range == Config.YacaRange13 then 
                rangepercent = 84
            elseif range == Config.YacaRange14 then 
                rangepercent = 91
            elseif range == Config.YacaRange15 then 
                rangepercent = 100
            end
            Citizen.Wait(250)
        end
    end)
end

-- Korrigierter Event-Name und Handler (beides auf ToggelHud)
RegisterNetEvent('Lux_hudv2:ToggelHud')
AddEventHandler('Lux_hudv2:ToggelHud', function()
    if hud == true then 
        hud = false
        exports['Notifier']:ShowNotification("System", Translation[Config.Locale]['Togglehudoff'], "info", 5000)
    else
        hud = true
        exports['Notifier']:ShowNotification("System", Translation[Config.Locale]['Togglehudon'], "info", 5000)
    end
end)

RegisterNetEvent('Lux_hudv2:updateStatus')
AddEventHandler('Lux_hudv2:updateStatus', function(status)
	for i=1, #status, 1 do
		if status[i].name == 'hunger' then 
			hunger = status[i].percent
		elseif status[i].name == 'thirst' then
			thirst = status[i].percent 
		elseif status[i].name == 'drunk' then
			drunk = status[i].percent 
		end
	end
end)

-- Verbesserte Event-Handler für ReloadState
RegisterNetEvent('Lux_hudv2:ReloadState')
AddEventHandler('Lux_hudv2:ReloadState', function()
    -- Lade Seatbelt-Status neu
    ESX.TriggerServerCallback('Lux_hudv2:GetSeatbeltStatus', function(status)
        seatbeltOn = (status == 1)
    end)
    
    -- Lade Blutgruppe neu mit Callback
    LoadPlayerBloodType(function(bloodType)
        --ShowNotification("Status neu geladen: Blutgruppe " .. bloodTypeName, "success")
    end)
end)

-- Optional: Befehl, um Status manuell neu zu laden
RegisterCommand('reloadseatbelt', function()
    TriggerEvent('Lux_hudv2:ReloadState')
end, false)

-- Registriere einen Befehl, um die Blutgruppe manuell neu zu laden
RegisterCommand('reloadblood', function()
    LoadPlayerBloodType(function(bloodType)
        --ShowNotification("Blutgruppe neu geladen: " .. bloodTypeName, "success")
    end)
end, false)

-- Aktualisierung der HUD-Anzeige mit dem korrekten Seatbelt-Status und Blutgruppen-Text
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500) -- Wait-Zeit in die Schleife verschoben
        
        if hud then 
            local map = IsPauseMenuActive()
            if map ~= 1 then
                ESX.TriggerServerCallback('Lux_hudv2:Getmoney', function(money)
                    -- Abfrage des Seatbelt-Status direkt vom Server
                    ESX.TriggerServerCallback('Lux_hudv2:GetSeatbeltStatus', function(seatbeltStatus)
                        local heart = GetEntityHealth(GetPlayerPed(-1)) - 100
                        if heart == -100 then 
                            heart = 0
                        end
                        
                        -- Prüfe, ob der Spieler in einem Fahrzeug sitzt (als Fahrer ODER Passagier)
                        if IsPedInAnyVehicle(GetPlayerPed(-1), false) then
                            local vehicle = GetVehiclePedIsIn(GetPlayerPed(-1), false)
                            local plate = GetVehicleNumberPlateText(vehicle)
                            
                            -- Prüfe, ob es sich um ein Fahrzeug mit möglichem Anschnallen handelt
                            local canUseSeatbelt = CanUseSeatbelt(vehicle)
                            local vehicleClass = GetVehicleClass(vehicle)
                            
                            -- Zeige nur bei Autos etc. den Seatbelt-Status an, nicht bei Motorrädern
                            local displaySeatbelt = canUseSeatbelt
                            
                            -- Benutze DarkRoses_Gasstation Export für Tankstand
                            local fuel = exports['DarkRoses_Gasstation']:GetFuel(vehicle)
                            local fuelpercent = fuel -- Annahme: Der Export gibt bereits einen Prozentwert zurück
                            local speed = ESX.Math.Round((GetEntitySpeed(vehicle) * 3.6), 0)
                            
                            -- Konvertiere Seatbelt-Status von 0/1 zu false/true für die UI
                            local isSeatbeltOn = (seatbeltStatus == 1)
                            
                            -- Hole die Fahrzeugdaten, unabhängig davon, ob der Spieler Fahrer oder Passagier ist
                            if Config.useMilage then
                                ESX.TriggerServerCallback('Lux_hudv2:GetKM', function(milage)
                                    -- Anzeige für ALLE Insassen, nicht nur für den Fahrer
                                    SendNUIMessage({
                                        show = true,
                                        range = rangepercent,
                                        isMuted = localMuted, -- Verwende die lokale Variable für den Muted-Status
                                        isTalking = isTalking, -- Füge den Sprechstatus hinzu
                                        money = ESX.Math.GroupDigits(money),
                                        hunger = hunger,
                                        thirst = thirst,
                                        drunk = drunk,
                                        useheartbar = Config.useheartbar,
                                        heart = heart,
                                        bloodTypeName = bloodTypeName,     -- Name der Blutgruppe
                                        bloodTypeColor = bloodTypeColor,   -- Textfarbe
                                        car = true,
                                        fuel = fuelpercent,
                                        speed = speed,
                                        usemilage = true,
                                        milage = ESX.Math.Round(milage, 2),
                                        seatbeltOn = isSeatbeltOn,
                                        seatbeltAvailable = canUseSeatbelt  -- Neue Flag für die UI
                                    })
                                end, plate)
                            else
                                -- Anzeige für ALLE Insassen, nicht nur für den Fahrer
                                SendNUIMessage({
                                    show = true,
                                    range = rangepercent,
                                    isMuted = localMuted, -- Verwende die lokale Variable für den Muted-Status
                                    isTalking = isTalking, -- Füge den Sprechstatus hinzu
                                    money = ESX.Math.GroupDigits(money),
                                    hunger = hunger,
                                    thirst = thirst,
                                    drunk = drunk,
                                    useheartbar = Config.useheartbar,
                                    heart = heart,
                                    bloodTypeName = bloodTypeName,     -- Name der Blutgruppe
                                    bloodTypeColor = bloodTypeColor,   -- Textfarbe
                                    car = true,
                                    fuel = fuelpercent,
                                    speed = speed,
                                    usemilage = false,
                                    milage = ESX.Math.Round(milage, 2),
                                    seatbeltOn = isSeatbeltOn,
                                    seatbeltAvailable = canUseSeatbelt  -- Neue Flag für die UI
                                })
                            end
                        else
                            SendNUIMessage({
                                show = true,
                                range = rangepercent,
                                isMuted = localMuted, -- Verwende die lokale Variable für den Muted-Status
                                isTalking = isTalking, -- Füge den Sprechstatus hinzu
                                money = ESX.Math.GroupDigits(money),
                                hunger = hunger,
                                thirst = thirst,
                                drunk = drunk,
                                useheartbar = Config.useheartbar,
                                heart = heart,
                                bloodTypeName = bloodTypeName,     -- Name der Blutgruppe
                                bloodTypeColor = bloodTypeColor,   -- Textfarbe
                                car = false,
                            })
                        end
                    end)
                end)
            else
                SendNUIMessage({
                    show = false
                })
            end
        else
            SendNUIMessage({
                show = false
            })
        end
    end
end)