local ESX = nil
local currentTest = nil
local currentVehicle = nil
local testInProgress = false
local currentRoute = {}
local routeBlips = {}
local uiOpen = false

-- Framework initialisieren (moderne ESX Methode)
Citizen.CreateThread(function()
    while ESX == nil do
        ESX = exports["es_extended"]:getSharedObject()
        Citizen.Wait(0)
    end
    
    print("^2[DMV]^7 ESX erfolgreich geladen")
end)

-- DMV Ped erstellen
Citizen.CreateThread(function()
    -- Warten bis ESX ready ist
    while ESX == nil do
        Citizen.Wait(100)
    end

    -- Ped Model laden
    RequestModel(GetHashKey(Config.DMVPed.model))
    while not HasModelLoaded(GetHashKey(Config.DMVPed.model)) do
        Wait(1)
    end

    -- Ped erstellen
    local dmvPed = CreatePed(4, GetHashKey(Config.DMVPed.model), Config.DMVPed.coords.x, Config.DMVPed.coords.y, Config.DMVPed.coords.z - 1.0, Config.DMVPed.coords.w, false, true)
    SetPedFleeAttributes(dmvPed, 0, 0)
    SetPedDiesWhenInjured(dmvPed, false)
    SetPedKeepTask(dmvPed, true)
    SetBlockingOfNonTemporaryEvents(dmvPed, true)
    SetEntityInvincible(dmvPed, true)
    FreezeEntityPosition(dmvPed, true)
    
    if Config.DMVPed.scenario then
        TaskStartScenarioInPlace(dmvPed, Config.DMVPed.scenario, 0, true)
    end

    -- Blip erstellen
    if Config.Blip.enabled then
        local blip = AddBlipForCoord(Config.DMVPed.coords.x, Config.DMVPed.coords.y, Config.DMVPed.coords.z)
        SetBlipSprite(blip, Config.Blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.Blip.scale)
        SetBlipColour(blip, Config.Blip.color)
        SetBlipAsShortRange(blip, Config.Blip.shortRange)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.Translations['dmv_blip'])
        EndTextCommandSetBlipName(blip)
    end
end)

-- Interaktion mit DMV Ped
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local distance = #(playerCoords - vector3(Config.DMVPed.coords.x, Config.DMVPed.coords.y, Config.DMVPed.coords.z))

        if distance < 3.0 and not testInProgress and not uiOpen then
            DrawText3D(Config.DMVPed.coords.x, Config.DMVPed.coords.y, Config.DMVPed.coords.z + 1.0, Config.Translations['press_e'])
            
            if IsControlJustPressed(0, 38) then -- E key
                OpenDMVInterface()
            end
        end
    end
end)

-- DMV Interface öffnen (verwendet jetzt NUI)
function OpenDMVInterface()
    if uiOpen then return end
    
    uiOpen = true
    SetNuiFocus(true, true)
    
    SendNUIMessage({
        action = 'openDMV',
        licenseTypes = Config.LicenseTypes,
        translations = Config.Translations
    })
end

-- Interface schließen
function CloseDMVInterface()
    if not uiOpen then return end
    
    uiOpen = false
    SetNuiFocus(false, false)
    
    SendNUIMessage({
        action = 'closeDMV'
    })
end

-- Theorietest starten
function StartTheoryTest(licenseType)
    testInProgress = true
    currentTest = licenseType
    
    -- Geld prüfen und abziehen
    ESX.TriggerServerCallback('dmv:canAfford', function(canAfford)
        if not canAfford then
            ShowNotification('Fahrschule', Config.Translations['not_enough_money'], 'error', 5000, 'error.ogg')
            testInProgress = false
            return
        end

        -- Lizenz prüfen
        ESX.TriggerServerCallback('dmv:hasLicense', function(hasLicense)
            if hasLicense then
                ShowNotification('Fahrschule', Config.Translations['already_have_license'], 'warning', 5000, 'warning.ogg')
                testInProgress = false
                return
            end

            -- Geld abziehen
            TriggerServerEvent('dmv:payForTest', Config.TheoryTest.price)
            
            -- Fragen an UI senden
            SendNUIMessage({
                action = 'startTheoryTest',
                licenseType = licenseType,
                questions = Config.Questions[licenseType]
            })
            
        end, Config.LicenseTypes[licenseType].license)
    end, Config.TheoryTest.price)
end

-- Praktischen Test starten
function StartPracticalTest(licenseType)
    -- Theorietest prüfen
    ESX.TriggerServerCallback('dmv:hasTheoryPassed', function(passed)
        if not passed then
            ShowNotification('Fahrschule', 'Sie müssen zuerst den Theorietest bestehen!', 'error', 5000, 'error.ogg')
            return
        end

        -- Geld prüfen
        ESX.TriggerServerCallback('dmv:canAfford', function(canAfford)
            if not canAfford then
                ShowNotification('Fahrschule', Config.Translations['not_enough_money'], 'error', 5000, 'error.ogg')
                return
            end

            -- Interface schließen
            CloseDMVInterface()
            
            testInProgress = true
            currentTest = licenseType
            
            -- Geld abziehen
            TriggerServerEvent('dmv:payForTest', Config.PracticalTest.price)
            
            -- Fahrzeug spawnen
            local vehicleModel = Config.LicenseTypes[licenseType].vehicle
            RequestModel(GetHashKey(vehicleModel))
            while not HasModelLoaded(GetHashKey(vehicleModel)) do
                Wait(1)
            end
            
            currentVehicle = CreateVehicle(GetHashKey(vehicleModel), Config.PracticalTest.spawnLocation.x, Config.PracticalTest.spawnLocation.y, Config.PracticalTest.spawnLocation.z, Config.PracticalTest.spawnLocation.w, true, false)
            SetEntityAsMissionEntity(currentVehicle, true, true)
            SetVehicleOnGroundProperly(currentVehicle)
            
            -- Spieler ins Fahrzeug setzen
            TaskWarpPedIntoVehicle(PlayerPedId(), currentVehicle, -1)
            
            -- Route erstellen
            CreateRoute()
            
            ShowNotification('Fahrschule', Config.Translations['follow_route'], 'primary', 5000, 'click.ogg')
            
            -- Praktischen Test überwachen
            MonitorPracticalTest(licenseType)
            
        end, Config.PracticalTest.price)
    end, licenseType)
end

-- Route für praktischen Test erstellen
function CreateRoute()
    currentRoute = Config.PracticalTest.route
    routeBlips = {}
    
    for i, point in ipairs(currentRoute) do
        local blip = AddBlipForCoord(point.x, point.y, point.z)
        SetBlipSprite(blip, 1)
        SetBlipColour(blip, 5) -- Gelb
        SetBlipScale(blip, 0.8)
        SetBlipRoute(blip, true)
        table.insert(routeBlips, blip)
    end
end

-- Praktischen Test überwachen
function MonitorPracticalTest(licenseType)
    Citizen.CreateThread(function()
        local currentWaypoint = 1
        local speedViolations = 0
        local maxSpeedViolations = 3
        local testStartTime = GetGameTimer()
        
        while testInProgress do
            Citizen.Wait(100)
            
            local playerPed = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            if vehicle ~= currentVehicle then
                EndPracticalTest(licenseType, false, 'vehicle_exit')
                break
            end
            
            -- Geschwindigkeit prüfen
            local speed = GetEntitySpeed(vehicle) * 3.6 -- m/s zu km/h
            if speed > Config.PracticalTest.speedLimit then
                speedViolations = speedViolations + 1
                ShowNotification('Fahrschule', Config.Translations['speed_limit_exceeded'], 'warning', 3000, 'warning.ogg')
                
                if speedViolations >= maxSpeedViolations then
                    EndPracticalTest(licenseType, false, 'speed')
                    break
                end
            end
            
            -- Unfall prüfen
            if HasEntityCollidedWithAnything(vehicle) then
                local damage = GetVehicleBodyHealth(vehicle) + GetVehicleEngineHealth(vehicle)
                if damage < 1800 then -- Erheblicher Schaden
                    EndPracticalTest(licenseType, false, 'collision')
                    break
                end
            end
            
            -- Zeit prüfen
            if GetGameTimer() - testStartTime > Config.PracticalTest.timeLimit * 1000 then
                EndPracticalTest(licenseType, false, 'time')
                break
            end
            
            -- Wegpunkt prüfen
            if currentWaypoint <= #currentRoute then
                local playerCoords = GetEntityCoords(playerPed)
                local waypointCoords = currentRoute[currentWaypoint]
                local distance = #(playerCoords - waypointCoords)
                
                if distance < 15.0 then
                    RemoveBlip(routeBlips[currentWaypoint])
                    currentWaypoint = currentWaypoint + 1
                    
                    if currentWaypoint > #currentRoute then
                        EndPracticalTest(licenseType, true, 'completed')
                        break
                    end
                end
            end
        end
    end)
end

-- Praktischen Test beenden
function EndPracticalTest(licenseType, passed, reason)
    testInProgress = false
    
    -- Blips entfernen
    for _, blip in ipairs(routeBlips) do
        RemoveBlip(blip)
    end
    routeBlips = {}
    
    -- Fahrzeug entfernen
    if currentVehicle then
        DeleteVehicle(currentVehicle)
        currentVehicle = nil
    end
    
    -- Spieler zurück zum DMV teleportieren
    SetEntityCoords(PlayerPedId(), Config.DMVPed.coords.x, Config.DMVPed.coords.y, Config.DMVPed.coords.z)
    
    if passed then
        ShowNotification('Fahrschule', Config.Translations['practical_passed'], 'success', 5000, 'chime.ogg')
        TriggerServerEvent('dmv:grantLicense', licenseType)
    else
        local failureMessages = {
            ['speed'] = Config.Translations['test_failed_speed'],
            ['collision'] = Config.Translations['test_failed_collision'],
            ['time'] = Config.Translations['test_failed_time'],
            ['vehicle_exit'] = 'Test abgebrochen: Fahrzeug verlassen.'
        }
        ShowNotification('Fahrschule', failureMessages[reason] or Config.Translations['practical_failed'], 'error', 5000, 'error.ogg')
    end
end

-- 3D Text anzeigen
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local scale = 0.35
    
    if onScreen then
        SetTextScale(scale, scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
        local factor = (string.len(text)) / 370
        DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 41, 11, 41, 68)
    end
end

-- Benachrichtigung anzeigen (DarkRoses_Notify)
function ShowNotification(title, text, type, length, sound)
    title = title or 'Fahrschule'
    type = type or 'primary'
    length = length or 3000
    sound = sound or 'click.ogg'
    
    exports['DarkRoses_Notify']:Notify(title, text, type, length, '', sound)
end

-- NUI Callbacks
RegisterNUICallback('closeDMV', function(data, cb)
    CloseDMVInterface()
    cb('ok')
end)

RegisterNUICallback('startTheoryTest', function(data, cb)
    StartTheoryTest(data.licenseType)
    cb('ok')
end)

RegisterNUICallback('startPracticalTest', function(data, cb)
    StartPracticalTest(data.licenseType)
    cb('ok')
end)

RegisterNUICallback('finishTheoryTest', function(data, cb)
    testInProgress = false
    
    -- Ergebnis an Server senden
    TriggerServerEvent('dmv:saveTheoryResult', data.licenseType, data.passed, data.score)
    
    if data.passed then
        ShowNotification('Fahrschule', Config.Translations['theory_passed'], 'success', 5000, 'chime.ogg')
    else
        ShowNotification('Fahrschule', Config.Translations['theory_failed'] .. ' (' .. data.score .. '%)', 'error', 5000, 'error.ogg')
    end
    
    cb('ok')
end)

-- ESC-Taste um Interface zu schließen
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if uiOpen then
            if IsControlJustPressed(0, 322) then -- ESC
                CloseDMVInterface()
            end
        end
    end
end)

-- Event Handlers
RegisterNetEvent('dmv:showNotification')
AddEventHandler('dmv:showNotification', function(title, text, type, length, sound)
    ShowNotification(title, text, type, length, sound)
end)