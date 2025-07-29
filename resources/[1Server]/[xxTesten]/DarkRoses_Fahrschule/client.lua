local ESX = nil
local currentTest = nil
local currentVehicle = nil
local testInProgress = false
local currentRoute = {}
local routeBlips = {}
local currentQuestion = 1
local correctAnswers = 0
local testStartTime = 0

-- Framework initialisieren
if Config.Framework == 'esx' then
    Citizen.CreateThread(function()
        while ESX == nil do
            TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
            Citizen.Wait(0)
        end
    end)
end

-- DMV Ped erstellen
Citizen.CreateThread(function()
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

        if distance < 3.0 and not testInProgress then
            DrawText3D(Config.DMVPed.coords.x, Config.DMVPed.coords.y, Config.DMVPed.coords.z + 1.0, Config.Translations['press_e'])
            
            if IsControlJustPressed(0, 38) then -- E key
                OpenDMVMenu()
            end
        end
    end
end)

-- DMV Menu öffnen
function OpenDMVMenu()
    local elements = {}
    
    for licenseType, data in pairs(Config.LicenseTypes) do
        table.insert(elements, {
            label = data.label .. ' - $' .. data.price,
            value = licenseType,
            price = data.price
        })
    end

    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'dmv_menu', {
        title = Config.Translations['welcome'],
        align = 'top-left',
        elements = elements
    }, function(data, menu)
        local selectedLicense = data.current.value
        menu.close()
        StartLicenseProcess(selectedLicense)
    end, function(data, menu)
        menu.close()
    end)
end

-- Führerschein-Prozess starten
function StartLicenseProcess(licenseType)
    -- Prüfen ob Spieler bereits Lizenz hat
    ESX.TriggerServerCallback('dmv:hasLicense', function(hasLicense)
        if hasLicense then
            ShowNotification(Config.Translations['already_have_license'])
            return
        end

        -- Geld prüfen
        ESX.TriggerServerCallback('dmv:canAfford', function(canAfford)
            if not canAfford then
                ShowNotification(Config.Translations['not_enough_money'])
                return
            end

            -- Theorietest Menu
            ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'license_menu', {
                title = Config.LicenseTypes[licenseType].label,
                align = 'top-left',
                elements = {
                    {label = Config.Translations['theory_test'] .. ' - $' .. Config.TheoryTest.price, value = 'theory'},
                    {label = Config.Translations['practical_test'] .. ' - $' .. Config.PracticalTest.price, value = 'practical'}
                }
            }, function(data, menu)
                if data.current.value == 'theory' then
                    menu.close()
                    StartTheoryTest(licenseType)
                elseif data.current.value == 'practical' then
                    -- Prüfen ob Theorietest bestanden
                    ESX.TriggerServerCallback('dmv:hasTheoryPassed', function(passed)
                        if passed then
                            menu.close()
                            StartPracticalTest(licenseType)
                        else
                            ShowNotification('Sie müssen zuerst den Theorietest bestehen!')
                        end
                    end, licenseType)
                end
            end, function(data, menu)
                menu.close()
            end)
            
        end, Config.LicenseTypes[licenseType].price)
    end, Config.LicenseTypes[licenseType].license)
end

-- Theorietest starten
function StartTheoryTest(licenseType)
    testInProgress = true
    currentTest = licenseType
    currentQuestion = 1
    correctAnswers = 0
    testStartTime = GetGameTimer()
    
    -- Geld abziehen
    TriggerServerEvent('dmv:payForTest', Config.TheoryTest.price)
    
    ShowTheoryQuestion(licenseType)
end

-- Theoriefrage anzeigen
function ShowTheoryQuestion(licenseType)
    local questions = Config.Questions[licenseType]
    local question = questions[currentQuestion]
    
    if not question then
        EndTheoryTest(licenseType)
        return
    end

    local elements = {}
    for i, answer in ipairs(question.answers) do
        table.insert(elements, {
            label = answer,
            value = i
        })
    end

    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'theory_question', {
        title = Config.Translations['question'] .. ' ' .. currentQuestion .. ' ' .. Config.Translations['of'] .. ' ' .. #questions,
        align = 'top-left',
        elements = elements
    }, function(data, menu)
        local selectedAnswer = data.current.value
        
        if selectedAnswer == question.correct then
            correctAnswers = correctAnswers + 1
        end
        
        currentQuestion = currentQuestion + 1
        menu.close()
        
        Citizen.Wait(500) -- Kurze Pause zwischen Fragen
        ShowTheoryQuestion(licenseType)
    end, function(data, menu)
        menu.close()
        testInProgress = false
    end)
end

-- Theorietest beenden
function EndTheoryTest(licenseType)
    testInProgress = false
    local totalQuestions = #Config.Questions[licenseType]
    local score = (correctAnswers / totalQuestions) * 100
    
    if score >= Config.TheoryTest.passingScore then
        ShowNotification(Config.Translations['theory_passed'])
        TriggerServerEvent('dmv:saveTheoryResult', licenseType, true)
    else
        ShowNotification(Config.Translations['theory_failed'] .. ' (' .. math.floor(score) .. '%)')
        TriggerServerEvent('dmv:saveTheoryResult', licenseType, false)
    end
end

-- Praktischen Test starten
function StartPracticalTest(licenseType)
    testInProgress = true
    currentTest = licenseType
    testStartTime = GetGameTimer()
    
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
    
    ShowNotification(Config.Translations['follow_route'])
    
    -- Praktischen Test überwachen
    MonitorPracticalTest(licenseType)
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
                ShowNotification(Config.Translations['speed_limit_exceeded'])
                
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
        ShowNotification(Config.Translations['practical_passed'])
        TriggerServerEvent('dmv:grantLicense', licenseType)
    else
        local failureMessages = {
            ['speed'] = Config.Translations['test_failed_speed'],
            ['collision'] = Config.Translations['test_failed_collision'],
            ['time'] = Config.Translations['test_failed_time'],
            ['vehicle_exit'] = 'Test abgebrochen: Fahrzeug verlassen.'
        }
        ShowNotification(failureMessages[reason] or Config.Translations['practical_failed'])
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

-- Benachrichtigung anzeigen
function ShowNotification(text)
    if Config.UseMythicNotify then
        exports['mythic_notify']:SendAlert('inform', text)
    else
        SetNotificationTextEntry('STRING')
        AddTextComponentString(text)
        DrawNotification(false