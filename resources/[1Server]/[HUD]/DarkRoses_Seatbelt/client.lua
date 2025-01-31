local isUiOpen = false
local speedBuffer = {0.0, 0.0}
local velBuffer = {{x = 0.0, y = 0.0, z = 0.0}, {x = 0.0, y = 0.0, z = 0.0}}
local seatbeltOn = false
local inVehicle = false

-- Funktion für Benachrichtigungen
function Notify(string)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(string)
    DrawNotification(false, true)
end

-- Funktion, um Fahrzeugsound abzuspielen
AddEventHandler('seatbelt:sounds', function(soundFile, soundVolume)
    SendNUIMessage({
        transactionType = 'playSound',
        transactionFile = soundFile,
        transactionVolume = soundVolume
    })
end)

-- Prüfen, ob das Fahrzeug ein Auto ist
function IsCar(vehicle)
    local vehicleClass = GetVehicleClass(vehicle)
    return (vehicleClass >= 0 and vehicleClass <= 7) or (vehicleClass >= 9 and vehicleClass <= 12) or (vehicleClass >= 17 and vehicleClass <= 20)
end

-- Funktion, um Spieler aus dem Fahrzeug zu werfen
function EjectPlayer(ped, vehicle)
  local velocity = GetEntityVelocity(vehicle) -- Geschwindigkeit des Fahrzeugs
  local coords = GetEntityCoords(vehicle) -- Position des Fahrzeugs
  local forwardVector = GetEntityForwardVector(vehicle) -- Vorwärtsrichtung des Fahrzeugs

  -- Spielerposition etwas vor das Fahrzeug setzen
  local ejectPosition = vector3(
      coords.x + forwardVector.x * 2.0,
      coords.y + forwardVector.y * 2.0,
      coords.z + 1.0
  )

  -- Spieler in Bewegung versetzen, basierend auf der Fahrzeuggeschwindigkeit
  local ejectVelocity = vector3(
      velocity.x * 1.5,
      velocity.y * 1.5,
      velocity.z + 1.0
  )

  -- Spieler aus dem Fahrzeug schleudern
  TaskLeaveVehicle(ped, vehicle, 4160) -- Spieler verlässt das Fahrzeug
  Citizen.Wait(0) -- Warte kurz
  SetEntityCoords(ped, ejectPosition.x, ejectPosition.y, ejectPosition.z, true, true, true) -- Spielerposition anpassen
  SetEntityVelocity(ped, ejectVelocity.x, ejectVelocity.y, ejectVelocity.z) -- Bewegung hinzufügen

  -- Versetze den Spieler in den Ragdoll-Modus
  SetPedToRagdoll(ped, 5000, 5000, 0, 0, 0, 0) -- Spieler in den Ragdoll-Modus versetzen

  -- Warte eine kurze Zeit, damit der Spieler Zeit hat, zu Boden zu fallen
  Citizen.Wait(1500) -- Warte für 1,5 Sekunden

  -- Spieler wieder aus dem Ragdoll-Modus befreien, um zu verhindern, dass er in die Luft geht
  ClearPedTasksImmediately(ped)  -- Entfernt alle Aufgaben des Spielers, einschließlich Ragdoll

  -- Stelle sicher, dass der Spieler auf dem Boden bleibt
  SetEntityInvincible(ped, true) -- Spieler unverwundbar machen, um sicherzustellen, dass er nicht von anderen Kräften beeinflusst wird
  Citizen.Wait(500) -- Warte kurz, um zu vermeiden, dass der Spieler sofort wieder beeinflusst wird
  SetEntityInvincible(ped, false) -- Entferne die Unverwundbarkeit des Spielers
end

-- Haupt-Thread zur Überwachung des Sicherheitsgurts und des Fahrzeugstatus
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)

        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

        if vehicle ~= 0 and (inVehicle or IsCar(vehicle)) then
            inVehicle = true

            -- Öffne UI, wenn nötig
            if not isUiOpen and not IsPlayerDead(PlayerId()) then
                SendNUIMessage({displayWindow = 'true'})
                isUiOpen = true
            end

            -- Sicherheitsgurt deaktiviert Ausstieg
            if seatbeltOn then
                DisableControlAction(0, 75, true)
                DisableControlAction(27, 75, true)
            end

            -- Geschwindigkeitspuffer aktualisieren
            speedBuffer[2] = speedBuffer[1]
            speedBuffer[1] = GetEntitySpeed(vehicle)

            -- Spieler aus dem Fahrzeug schleudern, wenn Sicherheitsgurt nicht angelegt ist
            if not seatbeltOn and speedBuffer[2] and GetEntitySpeedVector(vehicle, true).y > 1.0 and
                speedBuffer[1] > 50.0 / 3.6 and (speedBuffer[2] - speedBuffer[1]) > (speedBuffer[1] * 0.2) then
                print("Eject condition met")
                EjectPlayer(ped, vehicle) -- Spieler aus dem Fahrzeug werfen
            end

            -- Aktualisiere Geschwindigkeitsvektoren
            velBuffer[2] = velBuffer[1]
            velBuffer[1] = GetEntityVelocity(vehicle)

            -- Sicherheitsgurt umschalten
            if IsControlJustReleased(0, Config.Control) and GetLastInputMethod(0) then
                seatbeltOn = not seatbeltOn
                if seatbeltOn then
                    TriggerEvent("seatbelt:sounds", "buckle", Config.Volume)
                    Notify('Du hast dich angeschnallt')
                    SendNUIMessage({displayWindow = 'false'})
                else
                    TriggerEvent("seatbelt:sounds", "unbuckle", Config.Volume)
                    Notify('Du hast dich abgeschnallt')
                    SendNUIMessage({displayWindow = 'true'})
                end
            end
        elseif inVehicle then
            -- Rücksetzen, wenn Spieler das Fahrzeug verlässt
            inVehicle = false
            seatbeltOn = false
            speedBuffer = {0.0, 0.0}
            velBuffer = {{x = 0.0, y = 0.0, z = 0.0}, {x = 0.0, y = 0.0, z = 0.0}}
            if isUiOpen then
                SendNUIMessage({displayWindow = 'false'})
                isUiOpen = false
            end
        end
    end
end)

-- Warnung für nicht angeschnallten Sicherheitsgurt
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(3500)
        if not seatbeltOn and inVehicle and Config.LoopSound then
            TriggerEvent("seatbelt:sounds", "seatbelt", Config.Volume)
        end
    end
end)
