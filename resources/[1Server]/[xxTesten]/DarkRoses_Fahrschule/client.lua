local ESX = nil
local uiOpen = false
local testInProgress = false
local currentTest = nil
local currentVehicle = nil
local currentRoute = {}
local routeBlips = {}
local practiceErrors = 0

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
    
    print("^2[DMV]^7 Ped und Blip erstellt")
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
                print("^2[DMV]^7 E gedrückt, öffne Interface")
                OpenDMVInterface()
            end
        end
    end
end)

-- DMV Interface öffnen - KORRIGIERT für A-B-C Reihenfolge
function OpenDMVInterface()
    if uiOpen then 
        print("^3[DMV]^7 UI bereits offen")
        return 
    end
    
    print("^2[DMV]^7 Öffne DMV Interface...")
    uiOpen = true
    SetNuiFocus(true, true)
    
    -- Spieler-Daten abrufen
    ESX.TriggerServerCallback('dmv:getUserLicenses', function(licenses)
        print("^2[DMV]^7 Lizenzen erhalten:", json.encode(licenses))
        
        ESX.TriggerServerCallback('dmv:getPlayerMoney', function(money)
            print("^2[DMV]^7 Geld erhalten:", json.encode(money))
            
            -- KORRIGIERT: Alle Fragen nach Führerschein-Typ organisieren
            local questionsData = {}
            for licenseType, questions in pairs(Config.Questions) do
                questionsData[licenseType] = questions
            end
            
            -- Config zuerst senden - KORRIGIERT mit Timer und allen Fragen
            local configData = {
                type = 'SET_CONFIG',
                config = {
                    Lang = Config.Translations,
                    Language = 'de',
                    Questions = questionsData, -- GEÄNDERT: Alle Fragen nach Typ
                    TimePerQuestion = Config.TheoryTest.timePerQuestion or 30, -- TIMER HINZUGEFÜGT
                    PuntiMinimi = 8, -- Wird dynamisch berechnet
                    MaxErrors = 3 -- Maximale Fehler bei praktischer Prüfung
                }
            }
            
            SendNUIMessage(configData)
            print("^2[DMV]^7 Config gesendet mit Timer:", Config.TheoryTest.timePerQuestion or 30, "Sekunden")
            
            Citizen.Wait(200)
            
            -- Lizenz-Daten korrekt formatieren mit A-B-C Reihenfolge
            local licenseData = {}
            -- Spezifische Reihenfolge: A, B, C (Motorrad, Auto, LKW)
            local order = {'motorrad', 'auto', 'lkw'}
            
            for _, key in ipairs(order) do
                local data = Config.LicenseTypes[key]
                if data then
                    table.insert(licenseData, {
                        id = key,
                        label = data.label,
                        img = key .. '.png',
                        pricing = {
                            theory = Config.TheoryTest.price,
                            practice = Config.PracticalTest.price
                        }
                    })
                end
            end
            
            -- UI öffnen mit korrekten Daten
            local openData = {
                type = 'OPEN',
                licenses = licenses,
                license = licenseData
            }
            
            SendNUIMessage(openData)
            print("^2[DMV]^7 UI OPEN gesendet mit Lizenz-Daten:", json.encode(licenseData))
            
            Citizen.Wait(200)
            
            -- Geld-Info senden
            local moneyData = {
                type = 'SET_MONEY',
                contanti = money.money,
                banca = money.bank
            }
            
            SendNUIMessage(moneyData)
            print("^2[DMV]^7 Geld-Info gesendet")
            
        end)
    end)
end

-- Fallback-Funktion für wenn Server-Callbacks nicht funktionieren - KORRIGIERT für A-B-C Reihenfolge
function OpenDMVInterfaceFallback()
    uiOpen = true
    SetNuiFocus(true, true)
    
    -- Config senden mit Timer und allen Fragen
    SendNUIMessage({
        type = 'SET_CONFIG',
        config = {
            Lang = Config.Translations,
            Language = 'de',
            Questions = Config.Questions, -- GEÄNDERT: Alle Fragen
            TimePerQuestion = Config.TheoryTest.timePerQuestion or 30, -- TIMER HINZUGEFÜGT
            PuntiMinimi = 8,
            MaxErrors = 3
        }
    })
    
    Citizen.Wait(200)
    
    -- UI öffnen mit Fallback-Daten in A-B-C Reihenfolge
    SendNUIMessage({
        type = 'OPEN',
        licenses = {
            {id = "motorrad", theory = false, practice = false},
            {id = "auto", theory = false, practice = false},
            {id = "lkw", theory = false, practice = false}
        },
        license = {
            {
                id = "motorrad", 
                label = "Motorrad Führerschein (Klasse A)",
                img = "motorrad.png",
                pricing = {theory = 500, practice = 1000}
            },
            {
                id = "auto",
                label = "PKW Führerschein (Klasse B)",
                img = "auto.png",
                pricing = {theory = 500, practice = 1000}
            },
            {
                id = "lkw",
                label = "LKW Führerschein (Klasse C)", 
                img = "lkw.png",
                pricing = {theory = 500, practice = 1000}
            }
        }
    })
    
    Citizen.Wait(200)
    
    -- Geld senden
    SendNUIMessage({
        type = 'SET_MONEY',
        contanti = 10000,
        banca = 50000
    })
end

-- Interface schließen
function CloseDMVInterface()
    if not uiOpen then return end
    
    print("^2[DMV]^7 Schließe DMV Interface")
    uiOpen = false
    SetNuiFocus(false, false)
end

-- Praktischen Test starten
function StartPracticalTest(licenseType)
    print("^2[DMV]^7 Starte praktischen Test für:", licenseType)
    testInProgress = true
    currentTest = licenseType
    practiceErrors = 0
    
    -- Fahrzeug spawnen
    local vehicleModel = Config.LicenseTypes[licenseType] and Config.LicenseTypes[licenseType].vehicle or 'blista'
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
    
    ESX.ShowNotification(Config.Translations['follow_route'])
    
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
                practiceErrors = practiceErrors + 1
                ESX.ShowNotification(Config.Translations['speed_limit_exceeded'])
                
                if practiceErrors >= 3 then
                    EndPracticalTest(licenseType, false, 'speed')
                    break
                end
            end
            
            -- Unfall prüfen
            if HasEntityCollidedWithAnything(vehicle) then
                local damage = GetVehicleBodyHealth(vehicle) + GetVehicleEngineHealth(vehicle)
                if damage < 1800 then -- Erheblicher Schaden
                    practiceErrors = practiceErrors + 1
                    if practiceErrors >= 3 then
                        EndPracticalTest(licenseType, false, 'collision')
                        break
                    end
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
    
    -- UI wieder öffnen und Ergebnis anzeigen
    uiOpen = true
    SetNuiFocus(true, true)
    
    SendNUIMessage({
        type = 'DISPLAY_RISULTATO',
        errori = practiceErrors
    })
    
    if passed then
        ESX.ShowNotification(Config.Translations['practical_passed'])
    else
        local failureMessages = {
            ['speed'] = Config.Translations['test_failed_speed'],
            ['collision'] = Config.Translations['test_failed_collision'],
            ['time'] = Config.Translations['test_failed_time'],
            ['vehicle_exit'] = 'Test abgebrochen: Fahrzeug verlassen.'
        }
        ESX.ShowNotification(failureMessages[reason] or Config.Translations['practical_failed'])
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

-- NUI Callbacks
RegisterNUICallback('close', function(data, cb)
    print("^2[DMV]^7 NUI Callback: close")
    CloseDMVInterface()
    cb('ok')
end)

RegisterNUICallback('removeMoney', function(data, cb)
    print("^2[DMV]^7 NUI Callback: removeMoney", json.encode(data))
    TriggerServerEvent('dmv:removeMoney', data.account, data.amount)
    cb('ok')
end)

RegisterNUICallback('theoryOk', function(data, cb)
    print("^2[DMV]^7 NUI Callback: theoryOk", json.encode(data))
    TriggerServerEvent('dmv:theoryOk', data.license)
    cb('ok')
end)

RegisterNUICallback('startPractice', function(data, cb)
    print("^2[DMV]^7 NUI Callback: startPractice", json.encode(data))
    TriggerServerEvent('dmv:startPractice', data.license)
    cb('ok')
end)

RegisterNUICallback('practiceOk', function(data, cb)
    print("^2[DMV]^7 NUI Callback: practiceOk", json.encode(data))
    TriggerServerEvent('dmv:practiceOk', data.license)
    cb('ok')
end)

-- Server Events
RegisterNetEvent('dmv:startPracticalTest')
AddEventHandler('dmv:startPracticalTest', function(licenseType)
    StartPracticalTest(licenseType)
end)

RegisterNetEvent('dmv:updateLicenses')
AddEventHandler('dmv:updateLicenses', function(licenses)
    if uiOpen then
        SendNUIMessage({
            type = 'UPDATE_LICENSE',
            licenses = licenses
        })
    end
end)

-- ESC-Taste um Interface zu schließen
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if uiOpen and not testInProgress then
            if IsControlJustPressed(0, 322) then -- ESC
                print("^2[DMV]^7 ESC gedrückt")
                CloseDMVInterface()
            end
        end
    end
end)

-- Console Logs für Debugging
AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
        return
    end
    print('^2[DMV]^7 Resource gestartet: ' .. resourceName)
end)