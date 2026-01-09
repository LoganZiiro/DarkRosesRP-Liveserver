local ESX = nil
local uiOpen = false
local testInProgress = false
local currentTest = nil
local currentVehicle = nil
local examinerNpc = nil
local followVehicle = nil
local followNpc = nil
local currentRoute = {}
local routeBlips = {}
local practiceErrors = 0

-- Hilfsfunktion für Notifications
function ShowNotification(title, message, notificationType, duration)
    notificationType = notificationType or 'info'
    duration = duration or 5000
    exports['Notifier']:ShowNotification(title, message, notificationType, duration)
end

-- NEU: Erweiterte Test-Variablen
local currentWaypoint = 1
local currentSpeedLimit = 50
local speedCheckTimer = 0
local lastVehicleHealth = 1000
local testStartTime = 0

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

    -- ox_target für den Ped hinzufügen
    if Config.UseOxTarget then
        exports.ox_target:addLocalEntity(dmvPed, {
            {
                name = 'dmv_instructor',
                icon = 'fas fa-car',
                label = 'Mit Fahrlehrer sprechen',
                onSelect = function()
                    if not testInProgress and not uiOpen then
                        print("^2[DMV]^7 ox_target ausgewählt, öffne Interface")
                        OpenDMVInterface()
                    end
                end,
                canInteract = function()
                    return not testInProgress and not uiOpen
                end
            }
        })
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

-- Interaktion mit DMV Ped (nur wenn ox_target nicht aktiviert ist)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        -- Nur ausführen wenn ox_target NICHT verwendet wird
        if not Config.UseOxTarget then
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
        else
            -- Wenn ox_target verwendet wird, können wir den Thread pausieren
            Citizen.Wait(1000)
        end
    end
end)

-- DMV Interface öffnen
function OpenDMVInterface()
    if uiOpen then 
        print("^3[DMV]^7 UI bereits offen")
        return 
    end
    
    print("^2[DMV]^7 Öffne DMV Interface...")
    uiOpen = true
    SetNuiFocus(true, true)
    
    -- ERST Config senden mit allen Fragen
    local questionsData = {}
    for licenseType, questions in pairs(Config.Questions) do
        questionsData[licenseType] = questions
        print("^2[DMV]^7 Lade Fragen für " .. licenseType .. ": " .. #questions .. " Fragen")
    end
    
    -- Config zuerst senden
    local configData = {
        type = 'SET_CONFIG',
        config = {
            Lang = Config.Translations,
            Language = 'de',
            Questions = questionsData,
            TimePerQuestion = Config.TheoryTest.timePerQuestion or 30,
            PuntiMinimi = 8,
            MaxErrors = 3
        }
    }
    
    SendNUIMessage(configData)
    print("^2[DMV]^7 Config gesendet mit " .. (Config.TheoryTest.timePerQuestion or 30) .. " Sekunden pro Frage")
    
    -- Warten bis Config verarbeitet wurde
    Citizen.Wait(500)
    
    -- Server-Callbacks verwenden
    ESX.TriggerServerCallback('dmv:getUserLicenses', function(licenses)
        print("^2[DMV]^7 Lizenzen erhalten:", json.encode(licenses))
        
        ESX.TriggerServerCallback('dmv:getPlayerMoney', function(money)
            print("^2[DMV]^7 Geld erhalten:", json.encode(money))
            
            -- Lizenz-Daten korrekt formatieren mit A-B-C Reihenfolge
            local licenseData = {}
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
            
            print("^2[DMV]^7 Lizenz-Daten erstellt: " .. json.encode(licenseData))
            
            -- UI öffnen mit korrekten Daten
            local openData = {
                type = 'OPEN',
                licenses = licenses or {},
                license = licenseData
            }
            
            SendNUIMessage(openData)
            print("^2[DMV]^7 UI OPEN gesendet")
            
            Citizen.Wait(200)
            
            -- Geld-Info senden
            local moneyData = {
                type = 'SET_MONEY',
                contanti = money.money or 0,
                banca = money.bank or 0
            }
            
            SendNUIMessage(moneyData)
            print("^2[DMV]^7 Alle Daten gesendet - UI sollte jetzt funktionieren")
        end)
    end)
end

-- Interface schließen
function CloseDMVInterface()
    if not uiOpen then return end
    
    print("^2[DMV]^7 Schließe DMV Interface")
    uiOpen = false
    SetNuiFocus(false, false)
end

-- NEU: Spawn-Platz prüfen
function IsSpawnLocationClear(coords, radius)
    radius = radius or 5.0
    local vehicles = GetGamePool('CVehicle')
    local blockedCount = 0
    
    for _, vehicle in ipairs(vehicles) do
        if DoesEntityExist(vehicle) then
            local vehicleCoords = GetEntityCoords(vehicle)
            local distance = #(vector3(coords.x, coords.y, coords.z) - vehicleCoords)
            if distance < radius then
                blockedCount = blockedCount + 1
                print("^3[DMV]^7 Fahrzeug im Spawn-Bereich gefunden - Distance:", distance)
            end
        end
    end
    
    local isClear = blockedCount == 0
    print("^2[DMV]^7 Spawn-Platz Check - Blockierte Fahrzeuge:", blockedCount, "Frei:", isClear)
    return isClear
end

-- NEU: Praktischen Test starten mit erweiterten Features
function StartPracticalTest(licenseType)
    print("^2[DMV]^7 === STARTE PRAKTISCHEN TEST ===")
    print("^2[DMV]^7 Lizenz-Typ:", licenseType)
    print("^2[DMV]^7 Test bereits aktiv:", testInProgress)
    
    if testInProgress then
        print("^3[DMV]^7 Test bereits aktiv - beende aktuellen Test erst")
        EndPracticalTest(currentTest or licenseType, false, 'restart')
        Citizen.Wait(1000)
    end
    
    -- Spawn-Plätze prüfen
    local spawnCoords = nil
    local spawnRotation = nil
    
    print("^2[DMV]^7 Prüfe Primary Spawn:", Config.PracticalTest.spawnLocations.primary)
    if IsSpawnLocationClear(Config.PracticalTest.spawnLocations.primary) then
        spawnCoords = Config.PracticalTest.spawnLocations.primary
        spawnRotation = Config.PracticalTest.spawnLocations.primary.w
        print("^2[DMV]^7 Primärer Spawn-Platz ist frei")
    else
        print("^3[DMV]^7 Primärer Spawn-Platz belegt, prüfe Backup")
        if IsSpawnLocationClear(Config.PracticalTest.spawnLocations.backup) then
            spawnCoords = Config.PracticalTest.spawnLocations.backup
            spawnRotation = Config.PracticalTest.spawnLocations.backup.w
            ShowNotification('Fahrschule', Config.Translations['spawn_blocked_primary'], 'warning', 5000)
            ShowNotification('Fahrschule', Config.Translations['vehicle_spawned_backup'], 'info', 5000)
            print("^2[DMV]^7 Backup Spawn-Platz wird verwendet")
        else
            ShowNotification('Fahrschule', Config.Translations['spawn_blocked_both'], 'error', 5000)
            print("^1[DMV]^7 Beide Spawn-Plätze sind blockiert")
            return
        end
    end
    
    print("^2[DMV]^7 Spawn-Koordinaten:", spawnCoords)
    
    -- Test-Variablen initialisieren
    testInProgress = true
    currentTest = licenseType
    practiceErrors = 0
    currentWaypoint = 1
    testStartTime = GetGameTimer()
    speedCheckTimer = GetGameTimer()
    
    print("^2[DMV]^7 Test-Variablen initialisiert")
    
    -- Fahrzeug spawnen
    local vehicleModel = Config.LicenseTypes[licenseType] and Config.LicenseTypes[licenseType].vehicle or 'blista'
    print("^2[DMV]^7 Lade Fahrzeug-Model:", vehicleModel)
    
    RequestModel(GetHashKey(vehicleModel))
    local modelLoadAttempts = 0
    while not HasModelLoaded(GetHashKey(vehicleModel)) and modelLoadAttempts < 100 do
        Wait(50)
        modelLoadAttempts = modelLoadAttempts + 1
        if modelLoadAttempts % 20 == 0 then
            print("^3[DMV]^7 Warte auf Model... Versuch", modelLoadAttempts)
        end
    end
    
    if not HasModelLoaded(GetHashKey(vehicleModel)) then
        print("^1[DMV]^7 FEHLER: Model konnte nicht geladen werden:", vehicleModel)
        ShowNotification('Fahrschule', "Fehler beim Laden des Fahrzeug-Models!", 'error', 5000)
        testInProgress = false
        return
    end
    
    print("^2[DMV]^7 Model geladen, erstelle Fahrzeug...")
    
    currentVehicle = CreateVehicle(GetHashKey(vehicleModel), spawnCoords.x, spawnCoords.y, spawnCoords.z, spawnRotation, true, false)
    
    if not currentVehicle or currentVehicle == 0 then
        print("^1[DMV]^7 FEHLER: Fahrzeug konnte nicht erstellt werden!")
        ShowNotification('Fahrschule', "Fehler beim Erstellen des Fahrzeugs!", 'error', 5000)
        testInProgress = false
        return
    end
    
    print("^2[DMV]^7 Fahrzeug erstellt - Entity ID:", currentVehicle)
    
    SetEntityAsMissionEntity(currentVehicle, true, true)
    SetVehicleOnGroundProperly(currentVehicle)
    SetVehicleEngineOn(currentVehicle, true, true, false)
    SetVehicleDoorsLocked(currentVehicle, 1) -- Entsperrt
    
    -- Fahrzeug-Gesundheit merken
    lastVehicleHealth = GetVehicleBodyHealth(currentVehicle)
    print("^2[DMV]^7 Fahrzeug-Gesundheit:", lastVehicleHealth)
    
    -- NPC Prüfer erstellen (für Auto und LKW)
    if licenseType == 'auto' or licenseType == 'lkw' then
        print("^2[DMV]^7 Erstelle NPC Prüfer für:", licenseType)
        CreateExaminerNPC(licenseType)
    end
    
    -- Folge-Fahrzeug für Motorrad erstellen
    if licenseType == 'motorrad' then
        print("^2[DMV]^7 Erstelle Folge-Fahrzeug für Motorrad")
        CreateFollowVehicle()
    end
    
    -- Spieler ins Fahrzeug setzen
    print("^2[DMV]^7 Setze Spieler ins Fahrzeug...")
    local playerPed = PlayerPedId()
    TaskWarpPedIntoVehicle(playerPed, currentVehicle, -1)
    
    -- Warten bis Spieler im Fahrzeug ist
    local attempts = 0
    while GetVehiclePedIsIn(playerPed, false) ~= currentVehicle and attempts < 50 do
        Citizen.Wait(100)
        TaskWarpPedIntoVehicle(playerPed, currentVehicle, -1)
        attempts = attempts + 1
    end
    
    if GetVehiclePedIsIn(playerPed, false) ~= currentVehicle then
        print("^1[DMV]^7 FEHLER: Spieler konnte nicht ins Fahrzeug gesetzt werden!")
        ShowNotification('Fahrschule', "Fehler: Konnte nicht ins Fahrzeug einsteigen!", 'error', 5000)
        EndPracticalTest(licenseType, false, 'spawn_error')
        return
    end
    
    print("^2[DMV]^7 Spieler erfolgreich ins Fahrzeug gesetzt")
    
    -- Route erstellen
    print("^2[DMV]^7 Erstelle Route...")
    CreateRoute()
    
    -- Erste Geschwindigkeitsbegrenzung setzen
    if #Config.PracticalTest.route > 0 then
        currentSpeedLimit = Config.PracticalTest.route[1].speedLimit
        ShowNotification('Fahrschule', string.format(Config.Translations['current_speed_limit'], currentSpeedLimit), 'info', 5000)
        print("^2[DMV]^7 Erste Geschwindigkeitsbegrenzung:", currentSpeedLimit)
    end
    
    ShowNotification('Fahrschule', Config.Translations['follow_route'], 'info', 5000)
    ShowNotification('Fahrschule', Config.Translations['examiner_intro'], 'info', 5000)
    
    print("^2[DMV]^7 === PRAKTISCHER TEST GESTARTET ===")
    
    -- Praktischen Test überwachen
    MonitorPracticalTest(licenseType)
end

-- NEU: NPC Prüfer erstellen
function CreateExaminerNPC(licenseType)
    print("^2[DMV]^7 === ERSTELLE NPC PRÜFER ===")
    local examinerModel = Config.PracticalTest.examinerNpc.model
    print("^2[DMV]^7 NPC Model:", examinerModel)
    
    RequestModel(GetHashKey(examinerModel))
    local attempts = 0
    while not HasModelLoaded(GetHashKey(examinerModel)) and attempts < 100 do
        Wait(50)
        attempts = attempts + 1
        if attempts % 20 == 0 then
            print("^3[DMV]^7 Warte auf NPC Model... Versuch", attempts)
        end
    end
    
    if not HasModelLoaded(GetHashKey(examinerModel)) then
        print("^1[DMV]^7 FEHLER: NPC Model konnte nicht geladen werden")
        return
    end
    
    print("^2[DMV]^7 NPC Model geladen, erstelle Ped...")
    
    examinerNpc = CreatePed(4, GetHashKey(examinerModel), 0, 0, 0, 0, false, true)
    
    if not examinerNpc or examinerNpc == 0 then
        print("^1[DMV]^7 FEHLER: NPC konnte nicht erstellt werden")
        return
    end
    
    print("^2[DMV]^7 NPC erstellt - Entity ID:", examinerNpc)
    
    local seatIndex = Config.PracticalTest.vehicleSettings[licenseType].examinerSeat
    print("^2[DMV]^7 Setze NPC in Sitz:", seatIndex)
    
    SetPedIntoVehicle(examinerNpc, currentVehicle, seatIndex)
    SetPedKeepTask(examinerNpc, true)
    SetBlockingOfNonTemporaryEvents(examinerNpc, true)
    SetEntityInvincible(examinerNpc, true)
    
    -- Warten bis NPC im Fahrzeug ist
    local npcAttempts = 0
    while GetVehiclePedIsIn(examinerNpc, false) ~= currentVehicle and npcAttempts < 50 do
        Citizen.Wait(100)
        SetPedIntoVehicle(examinerNpc, currentVehicle, seatIndex)
        npcAttempts = npcAttempts + 1
    end
    
    if GetVehiclePedIsIn(examinerNpc, false) == currentVehicle then
        print("^2[DMV]^7 NPC Prüfer erfolgreich im Fahrzeug platziert")
    else
        print("^1[DMV]^7 WARNUNG: NPC konnte nicht ins Fahrzeug gesetzt werden")
    end
end

-- NEU: Folge-Fahrzeug für Motorrad erstellen
function CreateFollowVehicle()
    print("^2[DMV]^7 === ERSTELLE FOLGE-FAHRZEUG ===")
    local followSettings = Config.PracticalTest.vehicleSettings['motorrad'].followVehicle
    local followModel = followSettings.model
    print("^2[DMV]^7 Folge-Fahrzeug Model:", followModel)
    
    RequestModel(GetHashKey(followModel))
    local attempts = 0
    while not HasModelLoaded(GetHashKey(followModel)) and attempts < 100 do
        Wait(50)
        attempts = attempts + 1
        if attempts % 20 == 0 then
            print("^3[DMV]^7 Warte auf Folge-Fahrzeug Model... Versuch", attempts)
        end
    end
    
    if not HasModelLoaded(GetHashKey(followModel)) then
        print("^1[DMV]^7 FEHLER: Folge-Fahrzeug Model konnte nicht geladen werden")
        return
    end
    
    -- Folge-Fahrzeug hinter dem Motorrad spawnen
    local playerCoords = GetEntityCoords(currentVehicle)
    local playerHeading = GetEntityHeading(currentVehicle)
    local behindCoords = GetOffsetFromEntityInWorldCoords(currentVehicle, 0.0, -15.0, 0.0)
    
    print("^2[DMV]^7 Erstelle Folge-Fahrzeug bei:", behindCoords)
    
    followVehicle = CreateVehicle(GetHashKey(followModel), behindCoords.x, behindCoords.y, behindCoords.z, playerHeading, true, false)
    
    if not followVehicle or followVehicle == 0 then
        print("^1[DMV]^7 FEHLER: Folge-Fahrzeug konnte nicht erstellt werden")
        return
    end
    
    print("^2[DMV]^7 Folge-Fahrzeug erstellt - Entity ID:", followVehicle)
    
    SetEntityAsMissionEntity(followVehicle, true, true)
    SetVehicleOnGroundProperly(followVehicle)
    SetVehicleEngineOn(followVehicle, true, true, false)
    
    -- NPC Fahrer für Folge-Fahrzeug
    RequestModel(GetHashKey(Config.PracticalTest.examinerNpc.model))
    while not HasModelLoaded(GetHashKey(Config.PracticalTest.examinerNpc.model)) do
        Wait(50)
    end
    
    followNpc = CreatePed(4, GetHashKey(Config.PracticalTest.examinerNpc.model), 0, 0, 0, 0, false, true)
    
    if followNpc and followNpc ~= 0 then
        SetPedIntoVehicle(followNpc, followVehicle, -1)
        SetBlockingOfNonTemporaryEvents(followNpc, true)
        SetEntityInvincible(followNpc, true)
        print("^2[DMV]^7 Folge-Fahrzeug NPC erfolgreich erstellt")
    else
        print("^1[DMV]^7 WARNUNG: Folge-Fahrzeug NPC konnte nicht erstellt werden")
    end
end

-- Route für praktischen Test erstellen
function CreateRoute()
    print("^2[DMV]^7 === ERSTELLE ROUTE ===")
    currentRoute = Config.PracticalTest.route
    routeBlips = {}
    
    if not currentRoute or #currentRoute == 0 then
        print("^1[DMV]^7 FEHLER: Keine Route in Config gefunden!")
        return
    end
    
    print("^2[DMV]^7 Route mit", #currentRoute, "Wegpunkten")
    
    for i, point in ipairs(currentRoute) do
        local blip = AddBlipForCoord(point.coords.x, point.coords.y, point.coords.z)
        if i == 1 then
            SetBlipSprite(blip, 1) -- Aktueller Wegpunkt
            SetBlipColour(blip, 5) -- Gelb
            SetBlipScale(blip, 1.0)
            SetBlipRoute(blip, true)
        else
            SetBlipSprite(blip, 1)
            SetBlipColour(blip, 0) -- Weiß
            SetBlipScale(blip, 0.6)
        end
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(point.description or "Wegpunkt " .. i)
        EndTextCommandSetBlipName(blip)
        table.insert(routeBlips, blip)
        print("^2[DMV]^7 Blip", i, "erstellt:", point.description)
    end
    
    print("^2[DMV]^7 Route erfolgreich erstellt")
end

-- NEU: Erweiterte praktische Test Überwachung
function MonitorPracticalTest(licenseType)
    print("^2[DMV]^7 === STARTE TEST ÜBERWACHUNG ===")
    
    Citizen.CreateThread(function()
        while testInProgress do
            Citizen.Wait(100)
            
            local playerPed = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            -- Prüfen ob Spieler noch im richtigen Fahrzeug ist
            if vehicle ~= currentVehicle then
                print("^3[DMV]^7 Spieler nicht mehr im Test-Fahrzeug")
                EndPracticalTest(licenseType, false, 'vehicle_exit')
                break
            end
            
            -- Prüfen ob Spieler der Fahrer ist
            if GetPedInVehicleSeat(vehicle, -1) ~= playerPed then
                print("^3[DMV]^7 Spieler ist nicht der Fahrer")
                ShowNotification('Fahrschule', Config.Translations['not_driver'], 'error', 5000)
                EndPracticalTest(licenseType, false, 'not_driver')
                break
            end
            
            -- Geschwindigkeitsprüfung alle 3 Sekunden
            if GetGameTimer() - speedCheckTimer >= Config.PracticalTest.speedCheckInterval then
                CheckSpeed(vehicle, licenseType)
                speedCheckTimer = GetGameTimer()
            end
            
            -- Fahrzeugschaden prüfen
            CheckVehicleDamage(vehicle, licenseType)
            
            -- Zeit prüfen
            if GetGameTimer() - testStartTime > Config.PracticalTest.timeLimit * 1000 then
                print("^3[DMV]^7 Test-Zeit abgelaufen")
                EndPracticalTest(licenseType, false, 'time')
                break
            end
            
            -- Wegpunkt prüfen
            CheckWaypoints(playerPed, licenseType)
            
            -- Folge-Fahrzeug für Motorrad steuern
            if licenseType == 'motorrad' and followVehicle and DoesEntityExist(followVehicle) then
                ControlFollowVehicle()
            end
            
            -- Maximale Fehler prüfen
            if practiceErrors >= Config.PracticalTest.maxErrors then
                print("^3[DMV]^7 Maximale Fehler erreicht:", practiceErrors)
                EndPracticalTest(licenseType, false, 'max_errors')
                break
            end
        end
    end)
end

-- NEU: Geschwindigkeitsprüfung
function CheckSpeed(vehicle, licenseType)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    
    local speed = GetEntitySpeed(vehicle) * 3.6 -- m/s zu km/h
    local speedLimit = currentSpeedLimit
    local tolerance = 5 -- 5 km/h Toleranz
    
    if speed > speedLimit + tolerance then
        practiceErrors = practiceErrors + 1
        local speedMessage = string.format(Config.Translations['speed_limit_exceeded'], math.floor(speed), speedLimit)
        ShowNotification('Fahrschule', speedMessage, 'warning', 5000)
        
        -- NPC Prüfer Kommentar
        if examinerNpc and DoesEntityExist(examinerNpc) then
            PlayNPCComment('speed_warning')
        end
        
        print("^3[DMV]^7 Geschwindigkeitsüberschreitung:", math.floor(speed), "km/h (Limit:", speedLimit, "km/h) - Fehler:", practiceErrors)
    end
end

-- NEU: Fahrzeugschaden prüfen
function CheckVehicleDamage(vehicle, licenseType)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    
    local currentHealth = GetVehicleBodyHealth(vehicle)
    local healthDifference = lastVehicleHealth - currentHealth
    
    if healthDifference > 50 then -- Erheblicher Schaden
        practiceErrors = practiceErrors + 1
        ShowNotification('Fahrschule', Config.Translations['vehicle_damaged'], 'warning', 5000)
        lastVehicleHealth = currentHealth
        
        -- NPC Prüfer Kommentar
        if examinerNpc and DoesEntityExist(examinerNpc) then
            PlayNPCComment('damage_warning')
        end
        
        print("^3[DMV]^7 Fahrzeugschaden erkannt:", healthDifference, "- Fehler:", practiceErrors)
    end
end

-- NEU: Wegpunkte prüfen
function CheckWaypoints(playerPed, licenseType)
    if currentWaypoint <= #currentRoute then
        local playerCoords = GetEntityCoords(playerPed)
        local waypointCoords = currentRoute[currentWaypoint].coords
        local distance = #(playerCoords - waypointCoords)
        
        if distance < 20.0 then
            -- Wegpunkt erreicht
            local waypointMessage = string.format(Config.Translations['waypoint_reached'], currentRoute[currentWaypoint].description or "Wegpunkt " .. currentWaypoint)
            ShowNotification('Fahrschule', waypointMessage, 'info', 5000)
            
            -- Blip aktualisieren
            if routeBlips[currentWaypoint] then
                SetBlipColour(routeBlips[currentWaypoint], 2) -- Grün (erreicht)
                SetBlipRoute(routeBlips[currentWaypoint], false)
            end
            
            currentWaypoint = currentWaypoint + 1
            
            if currentWaypoint <= #currentRoute then
                -- Nächster Wegpunkt
                currentSpeedLimit = currentRoute[currentWaypoint].speedLimit
                local speedMessage = string.format(Config.Translations['current_speed_limit'], currentSpeedLimit)
                ShowNotification('Fahrschule', speedMessage, 'info', 5000)
                
                -- Nächsten Blip aktivieren
                if routeBlips[currentWaypoint] then
                    SetBlipColour(routeBlips[currentWaypoint], 5) -- Gelb (aktiv)
                    SetBlipRoute(routeBlips[currentWaypoint], true)
                    SetBlipScale(routeBlips[currentWaypoint], 1.0)
                end
                
                -- NPC Prüfer positive Rückmeldung
                if examinerNpc and DoesEntityExist(examinerNpc) and practiceErrors == 0 then
                    PlayNPCComment('good_driving')
                end
            else
                -- Alle Wegpunkte erreicht - Test bestanden
                print("^2[DMV]^7 Alle Wegpunkte erreicht - Test bestanden!")
                EndPracticalTest(licenseType, true, 'completed')
            end
            
            print("^2[DMV]^7 Wegpunkt erreicht:", currentWaypoint - 1, "/", #currentRoute)
        end
    end
end

-- NEU: Folge-Fahrzeug für Motorrad steuern
function ControlFollowVehicle()
    if not followVehicle or not DoesEntityExist(followVehicle) or not followNpc or not DoesEntityExist(followNpc) then return end
    
    local playerCoords = GetEntityCoords(currentVehicle)
    local followCoords = GetEntityCoords(followVehicle)
    local distance = #(playerCoords - followCoords)
    local followSettings = Config.PracticalTest.vehicleSettings['motorrad'].followVehicle
    
    if distance > followSettings.distance + 5 then
        -- Zu weit entfernt - aufholen
        TaskVehicleDriveToCoord(followNpc, followVehicle, playerCoords.x, playerCoords.y, playerCoords.z, 
                               GetEntitySpeed(currentVehicle) * followSettings.speed + 5, 0, GetHashKey(GetEntityModel(followVehicle)), 
                               786603, 15.0, -1)
    elseif distance < followSettings.distance - 5 then
        -- Zu nah - verlangsamen
        TaskVehicleTempAction(followNpc, followVehicle, 27, 2000) -- Bremsen
    end
end

-- NEU: NPC Kommentare abspielen
function PlayNPCComment(commentType)
    if not examinerNpc or not DoesEntityExist(examinerNpc) then return end
    
    local comments = {
        ['speed_warning'] = Config.Translations['examiner_speed_warning'] or 'Bitte halten Sie die Geschwindigkeitsbegrenzung ein!',
        ['damage_warning'] = 'Vorsicht! Achten Sie auf andere Verkehrsteilnehmer.',
        ['good_driving'] = Config.Translations['examiner_good_driving'] or 'Sehr gut! Weiter so.'
    }
    
    if comments[commentType] then
        -- Chat-Nachricht vom NPC
        TriggerEvent('chat:addMessage', {
            template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(0, 100, 0, 0.6); border-radius: 3px;"><b>Fahrprüfer:</b> {0}</div>',
            args = { comments[commentType] }
        })
        
        print("^2[DMV]^7 NPC Kommentar:", commentType, "-", comments[commentType])
    end
end

-- GEÄNDERT: Praktischen Test beenden mit erweiterten Features
function EndPracticalTest(licenseType, passed, reason)
    print("^2[DMV]^7 === BEENDE PRAKTISCHEN TEST ===")
    print("^2[DMV]^7 Bestanden:", passed, "Grund:", reason, "Fehler:", practiceErrors)
    
    testInProgress = false
    
    -- Blips entfernen
    for i, blip in ipairs(routeBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    routeBlips = {}
    print("^2[DMV]^7 Blips entfernt")
    
    -- NPC Prüfer entfernen
    if examinerNpc and DoesEntityExist(examinerNpc) then
        DeletePed(examinerNpc)
        examinerNpc = nil
        print("^2[DMV]^7 NPC Prüfer entfernt")
    end
    
    -- Folge-Fahrzeug und NPC entfernen (Motorrad)
    if followNpc and DoesEntityExist(followNpc) then
        DeletePed(followNpc)
        followNpc = nil
        print("^2[DMV]^7 Folge-NPC entfernt")
    end
    
    if followVehicle and DoesEntityExist(followVehicle) then
        DeleteVehicle(followVehicle)
        followVehicle = nil
        print("^2[DMV]^7 Folge-Fahrzeug entfernt")
    end
    
    -- Test-Fahrzeug entfernen
    if currentVehicle and DoesEntityExist(currentVehicle) then
        DeleteVehicle(currentVehicle)
        currentVehicle = nil
        print("^2[DMV]^7 Test-Fahrzeug entfernt")
    end
    
    -- Spieler zurück zum DMV teleportieren
    local playerPed = PlayerPedId()
    SetEntityCoords(playerPed, Config.DMVPed.coords.x, Config.DMVPed.coords.y, Config.DMVPed.coords.z)
    print("^2[DMV]^7 Spieler zurück zum DMV teleportiert")
    
    -- UI wieder öffnen und Ergebnis anzeigen
    Citizen.Wait(1000) -- Kurz warten
    uiOpen = true
    SetNuiFocus(true, true)
    
    SendNUIMessage({
        type = 'DISPLAY_RISULTATO',
        errori = practiceErrors
    })
    
    if passed then
        ShowNotification('Fahrschule', Config.Translations['practical_passed'], 'success', 5000)
        -- NPC finale positive Rückmeldung
        TriggerEvent('chat:addMessage', {
            template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(0, 150, 0, 0.8); border-radius: 3px;"><b>Fahrprüfer:</b> {0}</div>',
            args = { Config.Translations['examiner_final_comment_pass'] or 'Ausgezeichnete Fahrt! Sie haben bestanden.' }
        })
    else
        -- Server über fehlgeschlagene praktische Prüfung informieren (für 24h Cooldown)
        TriggerServerEvent('dmv:practiceFailed', licenseType, practiceErrors, reason)
        
        local failureMessages = {
            ['speed'] = Config.Translations['test_failed_speed'],
            ['collision'] = Config.Translations['test_failed_collision'],
            ['time'] = Config.Translations['test_failed_time'],
            ['vehicle_exit'] = 'Test abgebrochen: Fahrzeug verlassen.',
            ['not_driver'] = Config.Translations['test_failed_not_driver'],
            ['max_errors'] = Config.Translations['test_failed_max_errors'],
            ['spawn_error'] = 'Test abgebrochen: Spawn-Fehler.'
        }
        
        ShowNotification('Fahrschule', failureMessages[reason] or Config.Translations['practical_failed'], 'error', 5000)
        
        -- NPC finale negative Rückmeldung
        TriggerEvent('chat:addMessage', {
            template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(150, 0, 0, 0.8); border-radius: 3px;"><b>Fahrprüfer:</b> {0}</div>',
            args = { Config.Translations['examiner_final_comment_fail'] or 'Leider haben Sie zu viele Fehler gemacht.' }
        })
    end
    
    print("^2[DMV]^7 === PRAKTISCHER TEST BEENDET ===")
end

-- 3D Text anzeigen (nur wenn ox_target nicht verwendet wird)
function DrawText3D(x, y, z, text)
    if Config.UseOxTarget then return end -- Nicht anzeigen wenn ox_target aktiv ist
    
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
    print("^2[DMV]^7 CLIENT EVENT: startPracticalTest für Lizenz:", licenseType)
    
    -- Sicherstellen dass UI geschlossen ist
    if uiOpen then
        CloseDMVInterface()
        Citizen.Wait(500)
    end
    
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

-- NEU: Event für UI wieder öffnen
RegisterNetEvent('dmv:reopenUI')
AddEventHandler('dmv:reopenUI', function()
    print("^2[DMV]^7 CLIENT EVENT: reopenUI")
    Citizen.Wait(1000) -- Kurz warten
    OpenDMVInterface()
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

-- Debug-Befehle für praktische Prüfung (nur wenn Debug aktiviert)
if Config.Debug then
    RegisterCommand('dmv:testroute', function()
        if not testInProgress then
            print("^2[DMV]^7 Debug: Starte Test-Route")
            StartPracticalTest('auto')
        else
            print("^3[DMV]^7 Debug: Test bereits aktiv")
        end
    end, false)
    
    RegisterCommand('dmv:stoptest', function()
        if testInProgress then
            print("^2[DMV]^7 Debug: Stoppe Test")
            EndPracticalTest(currentTest or 'auto', false, 'debug')
        else
            print("^3[DMV]^7 Debug: Kein Test aktiv")
        end
    end, false)
    
    RegisterCommand('dmv:adderror', function()
        if testInProgress then
            practiceErrors = practiceErrors + 1
            print("^2[DMV]^7 Debug: Fehler hinzugefügt. Total:", practiceErrors)
            ShowNotification('Fahrschule', "Debug: Fehler hinzugefügt (" .. practiceErrors .. "/" .. Config.PracticalTest.maxErrors .. ")", 'info', 5000)
        end
    end, false)
end

-- Test-Befehle für Debugging
RegisterCommand('dmvopen', function()
    print("^2[DMV]^7 Test: Öffne DMV Interface")
    OpenDMVInterface()
end, false)

RegisterCommand('dmvpractice', function(source, args)
    local licenseType = args[1] or 'auto'
    print("^2[DMV]^7 Test: Starte praktische Prüfung direkt - Typ:", licenseType)
    
    -- UI schließen falls offen
    if uiOpen then
        CloseDMVInterface()
        Citizen.Wait(500)
    end
    
    StartPracticalTest(licenseType)
end, false)

RegisterCommand('dmvtest', function()
    print("^2[DMV]^7 Test: Teste Server Events")
    
    -- Test getUserLicenses
    ESX.TriggerServerCallback('dmv:getUserLicenses', function(licenses)
        print("^2[DMV]^7 getUserLicenses Callback erfolgreich:", json.encode(licenses))
    end)
    
    -- Test getPlayerMoney
    ESX.TriggerServerCallback('dmv:getPlayerMoney', function(money)
        print("^2[DMV]^7 getPlayerMoney Callback erfolgreich:", json.encode(money))
    end)
    
    TriggerEvent('chatMessage', 'DMV Test', {0, 255, 0}, 'Server-Tests ausgeführt! Prüfe Konsole für Details.')
end, false)

RegisterCommand('dmvstatus', function()
    local status = {
        uiOpen = uiOpen,
        testInProgress = testInProgress,
        currentTest = currentTest,
        currentVehicle = currentVehicle,
        examinerNpc = examinerNpc,
        followVehicle = followVehicle,
        practiceErrors = practiceErrors,
        currentWaypoint = currentWaypoint,
        routeBlips = #routeBlips
    }
    
    print("^2[DMV]^7 === DMV STATUS ===")
    for k, v in pairs(status) do
        print("^2[DMV]^7", k, ":", v)
    end
    
    TriggerEvent('chatMessage', 'DMV Status', {255, 255, 0}, 'Status in Konsole ausgegeben!')
end, false)

-- Console Logs für Debugging
AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
        return
    end
    print('^2[DMV]^7 Resource gestartet: ' .. resourceName)
    if Config.UseOxTarget then
        print('^2[DMV]^7 ox_target Integration aktiviert')
    else
        print('^2[DMV]^7 Interface wird über E-Taste geöffnet')
    end
    print('^2[DMV]^7 Erweiterte praktische Prüfung: AKTIVIERT')
    print('^2[DMV]^7 - Geschwindigkeitsprüfung alle ' .. (Config.PracticalTest.speedCheckInterval/1000) .. ' Sekunden')
    print('^2[DMV]^7 - ' .. #Config.PracticalTest.route .. ' Wegpunkte in der Route')
    print('^2[DMV]^7 - NPC Prüfer für Auto/LKW, Folge-Fahrzeug für Motorrad')
    print('^2[DMV]^7 - Spawn-Platz Prüfung und Backup-Location')
    print('^2[DMV]^7 24h Praktische Prüfung Cooldown: AKTIVIERT')
end)