local ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
    -- Fordern Sie Rezepte sofort nach dem Laden des ESX an
    TriggerServerEvent('crafting:server:RequestRecipes')
    if Config.Debug then
        print("ESX geladen, Rezepte angefordert")
    end
end)

-- Client-Variablen
local PlayerData = {}
local learnedRecipes = {}
local craftedRecipes = {}  -- Variable für gecraftete Rezepte
local nearbyStation = nil
local stationProps = {}
local displayingCrafting = false
local isCrafting = false
local oxTargetZones = {}  -- Speichert die ox_target Zonen
local placedWorkbenches = {}  -- Cache für platzierte Werkbänke: [cacheKey] = workbenchData

-- ESX Spieler geladen
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    TriggerServerEvent('crafting:server:RequestRecipes')
    CreateStationBlips()
    if Config.Interaction.useOxTarget then
        SetupOxTargetZones()
    else
        StartPropDetection()
    end
    
    -- Fordere platzierte Werkbänke an
    TriggerServerEvent('crafting:server:RequestPlacedWorkbenches')
    
    if Config.Debug then
        print("Spieler geladen, Rezepte angefordert")
    end
end)

-- Event: Platzierte Werkbänke synchronisieren
RegisterNetEvent('crafting:client:SyncPlacedWorkbenches')
AddEventHandler('crafting:client:SyncPlacedWorkbenches', function(workbenches)
    placedWorkbenches = workbenches or {}
    
    if Config.Debug then
        local count = 0
        for _ in pairs(placedWorkbenches) do count = count + 1 end
        print("^2[CRAFTING CLIENT] " .. count .. " platzierte Werkbänke synchronisiert^7")
    end
end)

-- Event: Neue Werkbank wurde platziert
RegisterNetEvent('crafting:client:WorkbenchPlaced')
AddEventHandler('crafting:client:WorkbenchPlaced', function(cacheKey, workbenchData)
    placedWorkbenches[cacheKey] = workbenchData
    
    if Config.Debug then
        print("^2[CRAFTING CLIENT] Neue Werkbank platziert - CacheKey: " .. tostring(cacheKey) .. "^7")
    end
end)

-- Event: Rezepte vom Server empfangen
RegisterNetEvent('crafting:client:SetRecipes')
AddEventHandler('crafting:client:SetRecipes', function(recipes, crafted)
    learnedRecipes = recipes
    craftedRecipes = crafted or {}
    if Config.Debug then
        print("Erhaltene Rezepte: " .. json.encode(learnedRecipes))
        print("Gecraftete Rezepte: " .. json.encode(craftedRecipes))
    end
end)

-- Event: Neues Rezept gelernt
RegisterNetEvent('crafting:client:RecipeLearned')
AddEventHandler('crafting:client:RecipeLearned', function(recipe)
    table.insert(learnedRecipes, recipe)
    ShowNotification("Neues Rezept gelernt: " .. Config.Recipes[recipe].label, "success")
end)

-- Event: Rezept wurde gecraftet
RegisterNetEvent('crafting:client:RecipeCrafted')
AddEventHandler('crafting:client:RecipeCrafted', function(recipe)
    if not HasValueInTable(craftedRecipes, recipe) then
        table.insert(craftedRecipes, recipe)
    end
end)

-- Event: Workbench ist kaputt gegangen
RegisterNetEvent('crafting:client:WorkbenchBroken')
AddEventHandler('crafting:client:WorkbenchBroken', function(entityNetId)
    local entity = NetworkGetEntityFromNetworkId(entityNetId)
    if DoesEntityExist(entity) then
        -- Visual feedback - Rauch/Partikel Effekt
        CreateBrokenWorkbenchEffect(entity)
        
        ShowNotification("Die Werkbank ist kaputt gegangen und kann nicht mehr verwendet werden!", "error")
    end
end)

-- Funktion: Blips für Crafting-Stationen erstellen
function CreateStationBlips()
    for k, station in pairs(Config.CraftingStations) do
        for _, coords in ipairs(station.coords) do
            local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
            SetBlipSprite(blip, 566)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.7)
            SetBlipAsShortRange(blip, true)
            SetBlipColour(blip, 2)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentSubstringPlayerName(station.label)
            EndTextCommandSetBlipName(blip)
        end
    end
end

-- ox_target Zonen für alle Stationen einrichten
function SetupOxTargetZones()
    if Config.Debug then
        print("^3[CRAFTING DEBUG] Richte ox_target Zonen ein...^7")
    end
    
    -- Für jede Crafting-Station
    for stationType, station in pairs(Config.CraftingStations) do
        -- Für jede Koordinate in dieser Station
        for index, coords in ipairs(station.coords) do
            local zoneName = "crafting_station_" .. stationType .. "_" .. index
            
            -- BoxZone für die Station erstellen
            exports.ox_target:addBoxZone({
                coords = coords,
                size = vec3(station.radius * 2, station.radius * 2, 2.0),
                rotation = 0,
                debug = Config.Debug,
                options = {
                    {
                        name = zoneName,
                        icon = Config.Interaction.targetIcon,
                        label = station.label,
                        onSelect = function()
                            OpenCraftingMenu(stationType, nil)
                        end,
                        canInteract = function()
                            return not isCrafting
                        end
                    }
                }
            })
            
            -- Zone-Name speichern für späteres Cleanup
            table.insert(oxTargetZones, zoneName)
            
            if Config.Debug then
                print("^2[CRAFTING DEBUG] Zone erstellt: " .. zoneName .. " bei " .. tostring(coords) .. "^7")
            end
        end
        
        -- ox_target für dynamisch platzierte Props (Model-basiert)
        if station.model then
            local targetOptions = {
                {
                    name = "crafting_dynamic_" .. stationType,
                    icon = Config.Interaction.targetIcon,
                    label = station.label,
                    onSelect = function(data)
                        OpenCraftingMenu(stationType, data.entity)
                    end,
                    canInteract = function()
                        return not isCrafting
                    end,
                    distance = station.radius
                }
            }
            
            -- Werkbank-Management Option hinzufügen
            if Config.WorkbenchManagement.useOxTarget and station.supportsDurability then
                table.insert(targetOptions, {
                    name = "workbench_management_" .. stationType,
                    icon = Config.WorkbenchManagement.targetIcon,
                    label = Config.WorkbenchManagement.targetLabel,
                    onSelect = function(data)
                        OpenWorkbenchManagementMenu(data.entity, stationType)
                    end,
                    canInteract = function()
                        return not isCrafting
                    end,
                    distance = Config.WorkbenchManagement.interactionDistance
                })
            end
            
            exports.ox_target:addModel(station.model, targetOptions)
            
            if Config.Debug then
                print("^2[CRAFTING DEBUG] Model-Target erstellt für: " .. stationType .. " (Model: " .. station.model .. ")^7")
            end
        end
    end
end

-- ox_target Zonen entfernen
function RemoveOxTargetZones()
    for _, zoneName in ipairs(oxTargetZones) do
        exports.ox_target:removeZone(zoneName)
    end
    oxTargetZones = {}
    
    -- Model-basierte Targets entfernen
    for stationType, station in pairs(Config.CraftingStations) do
        if station.model then
            exports.ox_target:removeModel(station.model, "crafting_dynamic_" .. stationType)
        end
    end
end

-- Props für Stationen registrieren
function RegisterStationProps()
    for stationType, station in pairs(Config.CraftingStations) do
        if not stationProps[stationType] then stationProps[stationType] = {} end
        -- Statische Props aus der Konfiguration
        for _, coords in ipairs(station.coords) do
            table.insert(stationProps[stationType], {
                coords = coords,
                type = stationType,
                static = true
            })
        end
    end
end

-- Prop-Erkennung starten
function StartPropDetection()
    RegisterStationProps()
    
    -- Thread für Prop-Erkennung
    Citizen.CreateThread(function()
        while true do
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            nearbyStation = nil
            
            -- Statische Props prüfen
            for stationType, props in pairs(stationProps) do
                for _, propData in ipairs(props) do
                    local dist = #(playerCoords - propData.coords)
                    if dist < Config.CraftingStations[stationType].radius then
                        nearbyStation = stationType
                        break
                    end
                end
                if nearbyStation then break end
            end
            
            -- Dynamische Props in der Umgebung prüfen
            for stationType, station in pairs(Config.CraftingStations) do
                local modelHash = station.model
                if DoesObjectOfTypeExistAtCoords(playerCoords, 15.0, modelHash, true) then
                    local closestEntity = GetClosestObjectOfType(playerCoords, 15.0, modelHash, false, false, false)
                    if closestEntity ~= 0 then
                        local entityCoords = GetEntityCoords(closestEntity)
                        local dist = #(playerCoords - entityCoords)
                        
                        if dist < station.radius then
                            nearbyStation = stationType
                            -- Dynamisches Prop zur Liste hinzufügen, falls noch nicht vorhanden
                            local found = false
                            for _, prop in ipairs(stationProps[stationType]) do
                                if #(prop.coords - entityCoords) < 0.5 then
                                    found = true
                                    break
                                end
                            end
                            if not found then
                                table.insert(stationProps[stationType], {
                                    coords = entityCoords,
                                    type = stationType,
                                    static = false,
                                    entity = closestEntity
                                })
                            end
                            break
                        end
                    end
                end
            end
            
            -- Crafting-UI anzeigen oder verstecken
            if nearbyStation and not displayingCrafting and not isCrafting then
                DisplayCraftingPrompt()
            elseif not nearbyStation and displayingCrafting then
                HideCraftingPrompt()
            end
            
            Citizen.Wait(1000)
        end
    end)
end

-- Crafting-Prompt anzeigen
function DisplayCraftingPrompt()
    displayingCrafting = true
    
    Citizen.CreateThread(function()
        while displayingCrafting do
            local promptText = ""
            local canCraft = false
            
            if nearbyStation then
                local station = Config.CraftingStations[nearbyStation]
                promptText = "Drücke ~g~E~w~ zum Craften (" .. station.label .. ")"
                canCraft = true
            end
            
            -- UI-Prompt anzeigen
            DrawTextOnScreen(promptText, 0.5, 0.9, 0.4, 4)
            
            -- Taste abfragen
            if IsControlJustReleased(0, 38) and canCraft then -- E Taste
                if nearbyStation then
                    OpenCraftingMenu(nearbyStation, nil)
                end
            end
            
            Citizen.Wait(0)
        end
    end)
end

-- Crafting-Prompt verstecken
function HideCraftingPrompt()
    displayingCrafting = false
end

-- Text auf dem Bildschirm zeichnen
function DrawTextOnScreen(text, x, y, scale, font)
    SetTextFont(font)
    SetTextScale(scale, scale)
    SetTextColour(255, 255, 255, 255)
    SetTextOutline()
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y)
end

-- Crafting-Menü mit ox_lib öffnen (ASYNCHRON für tgiann-inventory)
function OpenCraftingMenu(stationType, workbenchEntity)
    local station = Config.CraftingStations[stationType]
    
    -- Registriere Entity-Network-ID beim Server, falls noch nicht geschehen
    if workbenchEntity and DoesEntityExist(workbenchEntity) then
        local entityNetId = NetworkGetNetworkIdFromEntity(workbenchEntity)
        if entityNetId and entityNetId ~= 0 then
            -- Versuche ObjectId vom MapBuilder zu holen (falls vorhanden)
            local objectId = nil
            if GetResourceState('DarkRoses_MapBuilder') == 'started' then
                -- Prüfe, ob das Objekt vom MapBuilder stammt
                objectId = exports['DarkRoses_MapBuilder']:getObjectIdFromEntity(workbenchEntity)
            end
            
            -- Registriere Entity beim Server
            TriggerServerEvent('crafting:server:RegisterWorkbenchEntity', entityNetId, objectId)
            
            if Config.Debug then
                print("^3[CRAFTING DEBUG] Registriere Entity beim Server - NetID: " .. entityNetId .. ", ObjectID: " .. tostring(objectId) .. "^7")
            end
        end
    end
    
    if Config.Debug then
        print("^3[CRAFTING DEBUG] Baue Menü für Station: " .. stationType .. "^7")
    end
    
    -- Baue Liste der zu prüfenden Rezepte
    local recipesToCheck = {}
    for recipeName, recipe in pairs(Config.Recipes) do
        if HasValueInTable(station.allowedRecipes, recipeName) then
            table.insert(recipesToCheck, {
                name = recipeName,
                recipe = recipe
            })
        end
    end
    
    -- Prüfe alle Rezepte asynchron mit Server
    local checkCount = 0
    local menuData = {}
    
    if #recipesToCheck == 0 then
        -- Keine Rezepte für diese Station
        lib.registerContext({
            id = 'crafting_menu',
            title = station.label,
            options = {{
                title = "Keine Rezepte verfügbar",
                description = "An dieser Station können keine Items hergestellt werden",
                icon = 'circle-info',
                disabled = true
            }}
        })
        lib.showContext('crafting_menu')
        return
    end
    
    -- Prüfe jedes Rezept einzeln
    for _, recipeData in ipairs(recipesToCheck) do
        local recipeName = recipeData.name
        local recipe = recipeData.recipe
        
        -- Server-Callback für Materialprüfung
        HasAllIngredients(recipe.ingredients, function(hasIngredients)
            checkCount = checkCount + 1
            
            -- Überprüfen, ob das Rezept angezeigt werden soll
            local showRecipe = false
            
            if recipe.showAlways == true then
                showRecipe = true
            elseif hasIngredients then
                if not recipe.requiresRecipe then
                    showRecipe = true
                elseif HasValueInTable(learnedRecipes, recipeName) then
                    showRecipe = true
                end
            end
            
            if showRecipe then
                -- Icon und Farbe basierend auf Materialverfügbarkeit
                local icon = hasIngredients and 'check' or 'xmark'
                local iconColor = hasIngredients and '#2ecc71' or '#e74c3c'
                
                -- Beschreibung generieren
                local description = GenerateIngredientText(recipe, recipeName)
                
                table.insert(menuData, {
                    title = recipe.label,
                    description = description,
                    icon = icon,
                    iconColor = iconColor,
                    disabled = not hasIngredients,
                    recipeName = recipeName, -- Für Sortierung
                    onSelect = function()
                        if not isCrafting then
                            -- Nochmal prüfen beim Klick
                            HasAllIngredients(recipe.ingredients, function(hasAll)
                                if hasAll then
                                    TriggerEvent('crafting:client:CraftItem', {
                                        recipe = recipeName,
                                        station = stationType,
                                        workbenchEntity = workbenchEntity
                                    })
                                else
                                    ShowNotification("Du hast nicht genügend Materialien!", "error")
                                end
                            end)
                        else
                            ShowNotification("Du stellst bereits etwas her!", "error")
                        end
                    end
                })
            end
            
            -- Wenn alle Rezepte geprüft wurden, zeige Menü
            if checkCount >= #recipesToCheck then
                Citizen.SetTimeout(100, function() -- Kurze Verzögerung für alle Callbacks
                    if #menuData == 0 then
                        table.insert(menuData, {
                            title = "Keine Rezepte verfügbar",
                            description = "Du hast keine Rezepte für diese Station erlernt oder besitzt nicht die nötigen Materialien",
                            icon = 'circle-info',
                            disabled = true
                        })
                    end
                    
                    if Config.Debug then
                        print("^2[CRAFTING DEBUG] Zeige Menü mit " .. #menuData .. " Rezepten^7")
                    end
                    
                    -- ox_lib Context Menu registrieren und anzeigen
                    lib.registerContext({
                        id = 'crafting_menu',
                        title = station.label,
                        options = menuData
                    })
                    
                    lib.showContext('crafting_menu')
                end)
            end
        end)
    end
end

-- Werkbank-Management Menü öffnen
function OpenWorkbenchManagementMenu(workbenchEntity, stationType)
    if not workbenchEntity or not DoesEntityExist(workbenchEntity) then
        ShowNotification("Werkbank nicht gefunden!", "error")
        return
    end
    
    -- Hole workbench_id: Zuerst versuche über Entity State, dann über Koordinaten
    local workbenchId = Entity(workbenchEntity).state.objectId
    
    -- Fallback: Finde Werkbank über Koordinaten
    if not workbenchId then
        local entityCoords = GetEntityCoords(workbenchEntity)
        local closestDist = 2.0  -- Max. 2 Meter Entfernung
        local closestKey = nil
        
        for cacheKey, workbench in pairs(placedWorkbenches) do
            if workbench.coords then
                local dist = #(vector3(entityCoords.x, entityCoords.y, entityCoords.z) - vector3(workbench.coords.x, workbench.coords.y, workbench.coords.z))
                if dist < closestDist then
                    closestDist = dist
                    closestKey = cacheKey
                end
            end
        end
        
        if closestKey then
            workbenchId = closestKey
    if Config.Debug then
                print("^3[CRAFTING DEBUG] Werkbank über Koordinaten gefunden: " .. tostring(workbenchId) .. "^7")
            end
        end
    end
    
    if not workbenchId then
        if Config.Debug then
            print("^1[CRAFTING ERROR] Keine workbench_id für Entity gefunden!^7")
        end
        ShowNotification("Werkbank-ID konnte nicht ermittelt werden!", "error")
        return
    end
    
    if Config.Debug then
        print("^3[CRAFTING DEBUG] Öffne Werkbank-Management für WorkbenchId: " .. tostring(workbenchId) .. "^7")
    end
    
    -- Hole Werkbank-Status vom Server
    ESX.TriggerServerCallback('crafting:server:getWorkbenchStatus', function(status)
        local level = status.level or 1
        local uses = status.uses or 0
        local broken = status.broken or false
        local maxFreeCrafts = status.maxFreeCrafts or Config.WorkbenchDurability.maxFreeCrafts
        
        -- Berechne Haltbarkeit in Prozent
        local durabilityPercent = 100
        if uses > maxFreeCrafts then
            durabilityPercent = math.max(0, 100 - ((uses - maxFreeCrafts) * 5))
        end
        
        -- Farbcodierung basierend auf Zustand
        local statusColor = broken and '#e74c3c' or (durabilityPercent < 30 and '#e67e22' or '#2ecc71')
        local statusText = broken and "🔴 KAPUTT" or (durabilityPercent < 30 and "🟠 Kritisch" or "🟢 Gut")
        
        -- Level-Info
        local levelBenefit = Config.UpgradeSystem.levelBenefits[level]
        local levelLabel = levelBenefit and levelBenefit.label or "Unbekannt"
        
        -- Menü-Optionen aufbauen
        local menuOptions = {}
        
        -- Status-Information (nicht klickbar)
        table.insert(menuOptions, {
            title = "📊 Werkbank-Status",
            description = string.format(
                "Level: %s\nZustand: %s\nHaltbarkeit: %d%%\nNutzungen: %d / %d", 
                levelLabel, 
                statusText, 
                durabilityPercent, 
                uses, 
                maxFreeCrafts
            ),
            icon = 'circle-info',
            iconColor = statusColor,
            disabled = true
        })
        
        -- Reparatur-Option
        if Config.RepairSystem.enabled and Config.WorkbenchManagement.showRepairOption then
            if broken or uses > 0 then
                table.insert(menuOptions, {
                    title = "🔧 Werkbank reparieren",
                    description = "Stelle die Werkbank wieder her",
                    icon = 'wrench',
                    iconColor = '#3498db',
                    onSelect = function()
                        OpenRepairMenu(workbenchId, workbenchEntity)
                    end
                })
            else
                table.insert(menuOptions, {
                    title = "🔧 Werkbank reparieren",
                    description = "Werkbank ist in perfektem Zustand",
                    icon = 'wrench',
                    iconColor = '#95a5a6',
                    disabled = true
                })
            end
        end
        
        -- Upgrade-Option
        if Config.UpgradeSystem.enabled and Config.WorkbenchManagement.showUpgradeOption then
            if level < Config.UpgradeSystem.maxLevel then
                local nextLevel = level + 1
                local nextLevelBenefit = Config.UpgradeSystem.levelBenefits[nextLevel]
                
                if nextLevelBenefit then
                    table.insert(menuOptions, {
                        title = "⬆️ Werkbank verbessern",
                        description = string.format(
                            "Upgrade auf %s\nVorteile: %d kostenlose Crafts, -%d%% Verschleiß", 
                            nextLevelBenefit.label,
                            nextLevelBenefit.maxFreeCrafts,
                            math.floor((1 - nextLevelBenefit.breakChanceModifier) * 100)
                        ),
                        icon = 'arrow-up',
                        iconColor = '#9b59b6',
                        onSelect = function()
                            OpenUpgradeMenu(workbenchId, workbenchEntity, level, nextLevel)
                        end
                    })
                end
            else
                table.insert(menuOptions, {
                    title = "⬆️ Werkbank verbessern",
                    description = "Maximales Level erreicht!",
                    icon = 'crown',
                    iconColor = '#f1c40f',
                    disabled = true
                })
            end
        end
        
        -- Schließen-Option
        table.insert(menuOptions, {
            title = "❌ Schließen",
            description = "Menü schließen",
            icon = 'xmark',
            iconColor = '#95a5a6'
        })
        
        -- ox_lib Context Menu registrieren und anzeigen
        lib.registerContext({
            id = 'workbench_management',
            title = '🛠️ Werkbank-Verwaltung',
            options = menuOptions
        })
        
        lib.showContext('workbench_management')
    end, workbenchId)
end

-- Reparatur-Menü öffnen
function OpenRepairMenu(workbenchId, workbenchEntity)
    local menuOptions = {}
    
    -- Durchlaufe verfügbare Reparatur-Items
    for itemName, repairData in pairs(Config.RepairSystem.repairItems) do
        -- Prüfe ob Spieler das Item hat
        ESX.TriggerServerCallback('crafting:server:hasItem', function(hasItem, itemCount)
            table.insert(menuOptions, {
                title = string.format("🔧 Mit %s reparieren", itemName),
                description = string.format(
                    "Stellt %d Nutzungen wieder her\nDauer: %d Sekunden\n%s",
                    repairData.repairAmount,
                    repairData.repairTime,
                    hasItem and ("Verfügbar: " .. itemCount) or "❌ Nicht verfügbar"
                ),
                icon = 'wrench',
                iconColor = hasItem and '#2ecc71' or '#e74c3c',
                disabled = not hasItem,
                onSelect = function()
                    StartWorkbenchRepair(workbenchId, workbenchEntity, itemName, repairData)
                end
            })
            
            -- Wenn alle Items geprüft wurden, zeige Menü
            local itemCount = 0
            for _ in pairs(Config.RepairSystem.repairItems) do itemCount = itemCount + 1 end
            
            if #menuOptions >= itemCount then
                table.insert(menuOptions, {
                    title = "⬅️ Zurück",
                    description = "Zurück zum Hauptmenü",
                    icon = 'arrow-left',
                    iconColor = '#95a5a6',
                    onSelect = function()
                        OpenWorkbenchManagementMenu(workbenchEntity, nil)
                    end
                })
                
                lib.registerContext({
                    id = 'workbench_repair',
                    title = '🔧 Werkbank reparieren',
                    options = menuOptions
                })
                
                lib.showContext('workbench_repair')
            end
        end, itemName)
    end
end

-- Upgrade-Menü öffnen
function OpenUpgradeMenu(workbenchId, workbenchEntity, currentLevel, nextLevel)
    local upgradeReq = Config.UpgradeSystem.upgradeRequirements[nextLevel]
    
    if not upgradeReq then
        ShowNotification("Upgrade-Anforderungen nicht gefunden!", "error")
        return
    end
    
    -- Prüfe alle benötigten Items
    local hasAllItems = true
    local itemsText = ""
    
    for _, item in ipairs(upgradeReq.items) do
        ESX.TriggerServerCallback('crafting:server:hasItem', function(hasItem, itemCount)
            local statusIcon = (itemCount >= item.amount) and "✅" or "❌"
            itemsText = itemsText .. string.format("%s %dx %s (%d vorhanden)\n", statusIcon, item.amount, item.item, itemCount)
            
            if itemCount < item.amount then
                hasAllItems = false
            end
        end, item.item)
    end
    
    -- Warte kurz bis alle Callbacks fertig sind
    Citizen.Wait(200)
    
    -- Prüfe Geld
    local playerMoney = ESX.GetPlayerData().money
    local hasMoney = (upgradeReq.cost == 0) or (playerMoney >= upgradeReq.cost)
    local moneyText = ""
    
    if upgradeReq.cost > 0 then
        local moneyIcon = hasMoney and "✅" or "❌"
        moneyText = string.format("%s $%d (%s verfügbar)\n", moneyIcon, upgradeReq.cost, ESX.Math.GroupDigits(playerMoney))
    end
    
    local nextLevelBenefit = Config.UpgradeSystem.levelBenefits[nextLevel]
    
    local menuOptions = {
        {
            title = "📋 Upgrade-Anforderungen",
            description = string.format(
                "Upgrade auf Level %d: %s\n\nBenötigte Materialien:\n%s%sDauer: %d Sekunden",
                nextLevel,
                nextLevelBenefit.label,
                itemsText,
                moneyText,
                upgradeReq.time
            ),
            icon = 'clipboard-list',
            iconColor = '#3498db',
            disabled = true
        },
        {
            title = "✅ Upgrade durchführen",
            description = hasAllItems and hasMoney and "Starte das Upgrade" or "Nicht alle Anforderungen erfüllt",
            icon = 'check',
            iconColor = hasAllItems and hasMoney and '#2ecc71' or '#e74c3c',
            disabled = not (hasAllItems and hasMoney),
            onSelect = function()
                StartWorkbenchUpgrade(workbenchId, workbenchEntity, nextLevel)
            end
        },
        {
            title = "⬅️ Zurück",
            description = "Zurück zum Hauptmenü",
            icon = 'arrow-left',
            iconColor = '#95a5a6',
            onSelect = function()
                OpenWorkbenchManagementMenu(workbenchEntity, nil)
            end
        }
    }
    
    lib.registerContext({
        id = 'workbench_upgrade',
        title = '⬆️ Werkbank verbessern',
        options = menuOptions
    })
    
    lib.showContext('workbench_upgrade')
end

-- Werkbank-Reparatur starten
function StartWorkbenchRepair(workbenchId, workbenchEntity, itemName, repairData)
    if isCrafting then
        ShowNotification("Du bist bereits beschäftigt!", "error")
        return
    end
    
    isCrafting = true
    
    -- Animation starten
    local playerPed = PlayerPedId()
    local animDict = Config.RepairSystem.repairAnimation and Config.RepairSystem.repairAnimation.dict or "mini@repair"
    local animName = Config.RepairSystem.repairAnimation and Config.RepairSystem.repairAnimation.anim or "fixing_a_ped"
    
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(10)
    end
    TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)
    
    -- Fortschrittsbalken
    exports['DarkRoses_Progressbar']:startUI(repairData.repairTime * 1000, "Repariere Werkbank...")
    
    Citizen.CreateThread(function()
        Citizen.Wait(repairData.repairTime * 1000)
        ClearPedTasks(playerPed)
        
        -- Server-Event für Reparatur
        TriggerServerEvent('crafting:server:RepairWorkbench', workbenchId, itemName)
        
        isCrafting = false
    end)
end

-- Werkbank-Upgrade starten
function StartWorkbenchUpgrade(workbenchId, workbenchEntity, targetLevel)
    if isCrafting then
        ShowNotification("Du bist bereits beschäftigt!", "error")
        return
    end
    
    local upgradeReq = Config.UpgradeSystem.upgradeRequirements[targetLevel]
    if not upgradeReq then return end
    
    isCrafting = true
    
    -- Animation starten
    local playerPed = PlayerPedId()
    local animDict = Config.UpgradeSystem.upgradeAnimation.dict
    local animName = Config.UpgradeSystem.upgradeAnimation.anim
    
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(10)
    end
    TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)
    
    -- Fortschrittsbalken
    exports['DarkRoses_Progressbar']:startUI(upgradeReq.time * 1000, "Verbessere Werkbank...")
    
    Citizen.CreateThread(function()
        Citizen.Wait(upgradeReq.time * 1000)
        ClearPedTasks(playerPed)
        
        -- Server-Event für Upgrade
        TriggerServerEvent('crafting:server:UpgradeWorkbench', workbenchId, targetLevel)
        
        isCrafting = false
    end)
end

-- Show all learned recipes with ox_lib
function ShowLearnedRecipes()
    local menuOptions = {}
    local hasLearnedRecipes = false
    
    for _, recipeName in ipairs(learnedRecipes) do
        local recipe = Config.Recipes[recipeName]
        if recipe then
            hasLearnedRecipes = true
            
            -- Rezept bereits gecraftet?
            local isCrafted = HasValueInTable(craftedRecipes, recipeName)
            
            -- Icon basierend auf Crafting-Status
            local icon = isCrafted and 'check-circle' or 'question-circle'
            local iconColor = isCrafted and '#2ecc71' or '#f39c12'
            
            -- Beschreibung generieren
            local description = GenerateIngredientText(recipe, recipeName)
            
            table.insert(menuOptions, {
                title = recipe.label,
                description = description,
                icon = icon,
                iconColor = iconColor
            })
        end
    end
    
    -- Add a message if no recipes are learned
    if not hasLearnedRecipes then
        table.insert(menuOptions, {
            title = "Keine Rezepte",
            description = "Du hast noch keine Rezepte erlernt",
            icon = 'circle-info',
            disabled = true
        })
    end
    
    -- ox_lib Context Menu registrieren und anzeigen
    lib.registerContext({
        id = 'learned_recipes_menu',
        title = 'Erlernte Rezepte',
        options = menuOptions
    })
    
    lib.showContext('learned_recipes_menu')
end

-- Zutatenliste-Text generieren
function GenerateIngredientText(recipe, recipeName)
    local text = ""
    local isCrafted = HasValueInTable(craftedRecipes, recipeName)
    
    -- Zutaten anzeigen wenn:
    -- 1. showAlways = true ODER
    -- 2. Rezept wurde bereits einmal gecraftet
    if recipe.showAlways or isCrafted then
        text = "Benötigt: "
        for i, ingredient in ipairs(recipe.ingredients) do
            text = text .. ingredient.amount .. "x " .. ingredient.item
            if i < #recipe.ingredients then
                text = text .. ", "
            end
        end
        text = text .. "\n"
    end
    
    -- Ergebnis und Dauer immer anzeigen
    text = text .. "Ergebnis: " .. recipe.output.amount .. "x " .. recipe.output.item
    text = text .. "\nDauer: " .. recipe.time .. " Sekunden"
    
    -- Hinweis für noch nicht gecraftete Rezepte
    if recipe.requiresRecipe and not isCrafted then
        text = text .. "\n❓ Noch nicht gecraftet"
    end
    
    -- Hinweis wenn bereits gecraftet (optional)
    if isCrafted and not recipe.showAlways then
        text = text .. "\n✅ Rezept gemeistert"
    end
    
    return text
end

-- Prüfen ob alle Zutaten vorhanden sind (tgiann-inventory kompatibel)
function HasAllIngredients(ingredients, callback)
    if Config.Debug then
        print("^3[CRAFTING DEBUG] Prüfe Zutaten für Rezept...^7")
    end
    
    -- Verwende Server Callback für präzise Inventarprüfung
    ESX.TriggerServerCallback('crafting:server:checkIngredients', function(hasAll, missingItems)
        if Config.Debug then
            if hasAll then
                print("^2[CRAFTING DEBUG] Alle Zutaten vorhanden!^7")
            else
                print("^1[CRAFTING DEBUG] Fehlende Zutaten: " .. json.encode(missingItems) .. "^7")
            end
        end
        
        if callback then
            callback(hasAll)
        end
    end, ingredients)
end

-- ENTFERNT - Wird nicht mehr benötigt, da wir asynchrones Menü verwenden

-- Helferfunktion: Prüft, ob ein Wert in einer Tabelle vorhanden ist
function HasValueInTable(tab, val)
    if type(tab) ~= "table" then return false end
    for _, value in ipairs(tab) do
        if value == val then
            return true
        end
    end
    return false
end

-- Event: Item craften
RegisterNetEvent('crafting:client:CraftItem')
AddEventHandler('crafting:client:CraftItem', function(data)
    local recipeName = data.recipe
    local stationType = data.station
    local workbenchEntity = data.workbenchEntity
    local recipe = Config.Recipes[recipeName]
    
    -- Validierung
    -- Wenn ox_target verwendet wird, wird stationType übergeben statt nearbyStation
    if not Config.Interaction.useOxTarget then
        if not nearbyStation and not nearbyWorkbench then
            return
        end
    end
    
    if not recipe then
        return
    end
    if recipe.requiresRecipe and not HasValueInTable(learnedRecipes, recipeName) then
        return
    end
    
    -- Server-seitige Prüfung vor dem Crafting
    if Config.Debug then
        print("^3[CRAFTING DEBUG] Starte Crafting für: " .. recipeName .. "^7")
    end
    
    -- Crafting-Animation starten (Server prüft nochmal beim Finalisieren)
    StartCraftingProcess(recipe, recipeName, workbenchEntity)
end)

-- Crafting-Prozess starten
function StartCraftingProcess(recipe, recipeName, workbenchEntity)
    if isCrafting then 
        return 
    end
    
    isCrafting = true
    
    -- Animation starten
    if recipe.animation then
        if recipe.animation.scenario then
            TaskStartScenarioInPlace(PlayerPedId(), recipe.animation.scenario, 0, true)
        elseif recipe.animation.dict and recipe.animation.anim then
            RequestAnimDict(recipe.animation.dict)
            while not HasAnimDictLoaded(recipe.animation.dict) do
                Citizen.Wait(10)
            end
            TaskPlayAnim(PlayerPedId(), recipe.animation.dict, recipe.animation.anim, 8.0, -8.0, -1, recipe.animation.flag or 1, 0, false, false, false)
        else
            TaskStartScenarioInPlace(PlayerPedId(), "PROP_HUMAN_BUM_BIN", 0, true)
        end
    else
        TaskStartScenarioInPlace(PlayerPedId(), "PROP_HUMAN_BUM_BIN", 0, true)
    end
    
    -- Fortschrittsbalken anzeigen
    exports['DarkRoses_Progressbar']:startUI(recipe.time * 1000, "Stelle " .. recipe.label .. " her...")
    
    Citizen.CreateThread(function()
        Citizen.Wait(recipe.time * 1000)
        ClearPedTasks(PlayerPedId())
        
        -- Workbench-ID an Server übermitteln, falls vorhanden
        if workbenchEntity and DoesEntityExist(workbenchEntity) then
            -- Versuche zuerst über Entity State
            local workbenchId = Entity(workbenchEntity).state.objectId
            
            -- Fallback: Suche über Koordinaten
            if not workbenchId then
                local entityCoords = GetEntityCoords(workbenchEntity)
                local closestDist = 2.0
                local closestKey = nil
                
                for cacheKey, workbench in pairs(placedWorkbenches) do
                    if workbench.coords then
                        local dist = #(vector3(entityCoords.x, entityCoords.y, entityCoords.z) - vector3(workbench.coords.x, workbench.coords.y, workbench.coords.z))
                        if dist < closestDist then
                            closestDist = dist
                            closestKey = cacheKey
                        end
                    end
                end
                
                workbenchId = closestKey
            end
            
            if workbenchId then
                TriggerServerEvent('crafting:server:FinishCrafting', recipeName, workbenchId)
            else
                TriggerServerEvent('crafting:server:FinishCrafting', recipeName)
            end
        else
            TriggerServerEvent('crafting:server:FinishCrafting', recipeName)
        end
        
        isCrafting = false
    end)
end

-- Visuelle Effekte für kaputte Workbench
function CreateBrokenWorkbenchEffect(entity)
    if not DoesEntityExist(entity) then return end
    
    local coords = GetEntityCoords(entity)
    
    -- Partikel-Effekt für Rauch
    Citizen.CreateThread(function()
        RequestNamedPtfxAsset("core")
        while not HasNamedPtfxAssetLoaded("core") do
            Citizen.Wait(1)
        end
        
        -- Rauch-Effekt
        local smoke = StartParticleFxLoopedAtCoord("exp_grd_bzgas_smoke", coords.x, coords.y, coords.z + 0.5, 0.0, 0.0, 0.0, 1.0, false, false, false)
        
        -- Rauch nach 10 Sekunden stoppen
        Citizen.Wait(10000)
        StopParticleFxLooped(smoke, 0)
        RemoveNamedPtfxAsset("core")
    end)
    
    -- Sound-Effekt
    PlaySoundFromCoord(-1, "CHECKPOINT_MISSED", coords.x, coords.y, coords.z, "HUD_MINI_GAME_SOUNDSET", 0, 0, 0)
end

-- Benachrichtigung anzeigen
function ShowNotification(message, type)
    if not type then type = "info" end
    
    -- DarkRoses_Notify verwenden, wenn verfügbar
    if GetResourceState('DarkRoses_Notify') == 'started' then
        exports['DarkRoses_Notify']:Notify("Crafting", message, type, 5000)
    else
        -- ox_lib Notification verwenden
        lib.notify({
            title = 'Crafting',
            description = message,
            type = type,
            duration = 5000
        })
    end
end

-- Event: Crafting erfolgreich abgeschlossen
RegisterNetEvent('crafting:client:CraftingSuccess')
AddEventHandler('crafting:client:CraftingSuccess', function(recipeName)
    local recipe = Config.Recipes[recipeName]
    if recipe then
        ShowNotification(recipe.label .. " erfolgreich hergestellt!", "success")
    end
end)

-- Event: Crafting fehlgeschlagen
RegisterNetEvent('crafting:client:CraftingFailed')
AddEventHandler('crafting:client:CraftingFailed', function(reason)
    ShowNotification("Herstellung fehlgeschlagen: " .. reason, "error")
    isCrafting = false
end)

-- Ein Rezeptbuch verwenden
RegisterNetEvent('crafting:client:UseRecipeBook')
AddEventHandler('crafting:client:UseRecipeBook', function(recipe)
    TriggerServerEvent('crafting:server:LearnRecipe', recipe)
end)

-- Rezeptbuch-Menü anzeigen
function ShowRecipeBookMenu(recipes)
    local menuOptions = {}
    
    for _, recipe in ipairs(recipes) do
        local recipeConfig = Config.Recipes[recipe]
        if recipeConfig then
            table.insert(menuOptions, {
                title = recipeConfig.label,
                description = "Dieses Rezept lernen",
                icon = 'book',
                iconColor = '#3498db',
                onSelect = function()
                    TriggerEvent('crafting:client:UseRecipeBook', recipe)
                end
            })
        end
    end
    
    -- ox_lib Context Menu registrieren und anzeigen
    lib.registerContext({
        id = 'recipe_book_menu',
        title = 'Rezeptbuch',
        options = menuOptions
    })
    
    lib.showContext('recipe_book_menu')
end

-- Rezept mit Animation lernen
function LearnRecipeWithAnimation(recipeName, callback)
    local playerPed = PlayerPedId()
    local animDict = "missheistdockssetup1clipboard@base"
    local animName = "base"
    local prop = "prop_novel_01"
    local propBone = 18905
    local propPlacement = {0.12, 0.05, 0.0, -80.0, 0.0, 0.0}
    local propObj = nil
    
    -- Prüfen, ob das Rezept existiert und der Spieler es noch nicht kennt
    if not Config.Recipes[recipeName] then
        ShowNotification("Dieses Rezept existiert nicht", "error")
        if callback then callback(false) end
        return
    end
    
    if HasValueInTable(learnedRecipes, recipeName) then
        ShowNotification("Du kennst dieses Rezept bereits", "error")
        if callback then callback(false) end
        return
    end
    
    -- Animation laden
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(10)
    end
    
    -- Prop erstellen
    local x, y, z = table.unpack(GetEntityCoords(playerPed))
    propObj = CreateObject(GetHashKey(prop), x, y, z + 0.2, true, true, true)
    local boneIndex = GetPedBoneIndex(playerPed, propBone)
    
    -- Prop an Hand anhängen
    AttachEntityToEntity(propObj, playerPed, boneIndex, 
        propPlacement[1], propPlacement[2], propPlacement[3], 
        propPlacement[4], propPlacement[5], propPlacement[6], 
        true, true, false, true, 1, true)
    
    -- Animation starten
    TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 51, 0, false, false, false)
    
    -- Fortschrittsbalken anzeigen
    exports['DarkRoses_Progressbar']:startUI(30000, "Lerne neues Rezept: " .. Config.Recipes[recipeName].label)
    
    -- Timer für die Dauer der Animation
    Citizen.CreateThread(function()
        isCrafting = true
        
        -- Warte 30 Sekunden
        Citizen.Wait(30000)
        
        -- Animations und Props aufräumen
        ClearPedTasks(playerPed)
        DeleteEntity(propObj)
        
        -- Rezept lernen
        TriggerServerEvent('crafting:server:LearnRecipe', recipeName)
        TriggerServerEvent('removeRecipeItem', recipeName)
        
        isCrafting = false
        
        if callback then callback(true) end
    end)
end

-- Zufälliges noch nicht erlerntes Rezept finden
function GetRandomUnlearnedRecipe()
    local unlearnedRecipes = {}
    
    for recipeName, recipe in pairs(Config.Recipes) do
        if recipe.requiresRecipe and not HasValueInTable(learnedRecipes, recipeName) then
            table.insert(unlearnedRecipes, recipeName)
        end
    end
    
    if #unlearnedRecipes > 0 then
        local randomIndex = math.random(1, #unlearnedRecipes)
        return unlearnedRecipes[randomIndex]
    else
        return nil
    end
end

-- Export: Bestimmtes Rezept mit Animation lernen
exports('LearnRecipeWithAnimation', function(recipeName)
    LearnRecipeWithAnimation(recipeName)
    return true
end)

-- Export: Zufälliges unbekanntes Rezept mit Animation lernen
exports('LearnRandomRecipe', function()
    local randomRecipe = GetRandomUnlearnedRecipe()
    
    if randomRecipe then
        LearnRecipeWithAnimation(randomRecipe)
        Wait(30000)
        TriggerServerEvent('removeRandomRecipeItem')
        return true
    else
        ShowNotification("Es gibt keine weiteren Rezepte zu lernen", "error")
        return false
    end
end)

-- Command: Zeige erlernte Rezepte
RegisterCommand('rezepte', function()
    ShowLearnedRecipes()
end, false)

-- Debug Command: Zeige aktuelles Inventar
RegisterCommand('debuginventar', function()
    if not Config.Debug then return end
    
    local playerInventory = ESX.GetPlayerData().inventory
    
    if not playerInventory then
        print("^1[DEBUG] Kein Inventar gefunden!^7")
        return
    end
    
    print("^3========== INVENTAR DEBUG ==========^7")
    print("^3Inventar-Größe: " .. #playerInventory .. "^7")
    
    for i, item in ipairs(playerInventory) do
        if item and item.name then
            local count = item.amount or item.count or 0
            print("^2[" .. i .. "] Name: " .. item.name .. ", Amount: " .. count .. "^7")
        end
    end
    
    print("^3====================================^7")
end, false)

-- Debug Command: Teste Zutaten für test_3
RegisterCommand('testcrafting', function()
    if not Config.Debug then return end
    
    print("^3[DEBUG] Teste Crafting für test_3...^7")
    
    local ingredients = {
        {item = "test_1", amount = 1},
        {item = "test_2", amount = 1}
    }
    
    HasAllIngredients(ingredients, function(hasAll)
        if hasAll then
            print("^2[DEBUG] ✓ Alle Zutaten für test_3 vorhanden!^7")
        else
            print("^1[DEBUG] ✗ Zutaten fehlen für test_3!^7")
        end
    end)
end, false)

-- Ressource neu starten / spieler spawnt
AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    
    Citizen.Wait(2000)
    
    if ESX == nil then
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
    end
    
    TriggerServerEvent('crafting:server:RequestRecipes')
    TriggerServerEvent('crafting:server:RequestPlacedWorkbenches')
    CreateStationBlips()
    
    if Config.Interaction.useOxTarget then
        SetupOxTargetZones()
    else
        StartPropDetection()
    end
    
    if Config.Debug then
        print("Resource gestartet, Initalisierung abgeschlossen")
    end
end)

-- Spieler respawnt
AddEventHandler('playerSpawned', function()
    Citizen.Wait(2000)
    TriggerServerEvent('crafting:server:RequestRecipes')
end)

-- Hilfsfunktion um den Status des Craftingsystems zurückzusetzen
RegisterCommand('reset_crafting', function()
    isCrafting = false
    ClearPedTasks(PlayerPedId())
    ShowNotification("Craftingsystem wurde zurückgesetzt", "info")
end, false)

-- Aufräumen beim Resource Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- ox_target Zonen aufräumen
    if Config.Interaction.useOxTarget then
        RemoveOxTargetZones()
    end
end)

-- ====================================================
-- ============= MapBuilder Integration ===============
-- ====================================================

-- Event: Werkbank ist kaputt gegangen und muss gelöscht werden
RegisterNetEvent('crafting:client:deleteWorkbench')
AddEventHandler('crafting:client:deleteWorkbench', function(objectId)
    if not objectId then
        if Config.Debug then
            print("^1[CRAFTING] Keine ObjectId zum Löschen vorhanden!^7")
        end
        return
    end
    
    -- Prüfe ob DarkRoses_MapBuilder Resource läuft
    if GetResourceState('DarkRoses_MapBuilder') ~= 'started' then
        if Config.Debug then
            print("^1[CRAFTING] MapBuilder nicht gestartet, kann Werkbank nicht löschen!^7")
        end
        return
    end
    
    -- Lösche Objekt über MapBuilder Export
    local success = exports['DarkRoses_MapBuilder']:deleteObject(objectId)
    
    if success then
        if Config.Debug then
            print("^2[CRAFTING] Werkbank mit ObjectId " .. objectId .. " erfolgreich gelöscht!^7")
        end
        ShowNotification("Die kaputte Werkbank wurde entfernt!", "info")
    else
        if Config.Debug then
            print("^1[CRAFTING] Fehler beim Löschen der Werkbank mit ObjectId " .. objectId .. "^7")
        end
    end
end)

-- Event: Spieler benutzt ein platzierbares Prop-Item
RegisterNetEvent('crafting:client:usePlaceableProp')
AddEventHandler('crafting:client:usePlaceableProp', function(itemName, propData, slot)
    if Config.Debug then
        print("^3[CRAFTING] Verwende platzierbares Item: " .. itemName .. "^7")
        print("^3[CRAFTING] Model: " .. propData.model .. "^7")
        print("^3[CRAFTING] Slot: " .. tostring(slot) .. "^7")
    end
    
    -- Prüfe ob DarkRoses_MapBuilder Resource läuft
    if GetResourceState('DarkRoses_MapBuilder') ~= 'started' then
        ShowNotification("MapBuilder Resource ist nicht gestartet!", "error")
        return
    end
    
    -- Benachrichtigung anzeigen
    ShowNotification("Platziere " .. propData.label .. "...", "info")
    
    -- Rufe den MapBuilder Export auf mit save = true für persistente Speicherung
    local result = exports['DarkRoses_MapBuilder']:startBuildMode(propData.model, {
        save = true  -- Objekt wird in der Datenbank gespeichert und bleibt persistent
    })
    
    if result then
        -- Erfolgreiche Platzierung
        if Config.Debug then
            print("^2[CRAFTING] Prop erfolgreich platziert!^7")
            print("^2Position: " .. tostring(result.position) .. "^7")
            print("^2Rotation: " .. tostring(result.rotation) .. "^7")
            if result.objectId then
                print("^2ObjectId: " .. result.objectId .. "^7")
            else
                print("^1[CRAFTING] WARNUNG: Keine ObjectId vom MapBuilder erhalten!^7")
            end
        end
        
        -- Erstelle Platzierungs-Daten OHNE Metadaten (jede Werkbank startet als Level 1)
        local placeData = {
            position = result.position,
            rotation = result.rotation,
            model = result.model,
            objectId = result.objectId  -- ObjectId vom MapBuilder für späteres Löschen
        }
        
        if Config.Debug then
            print("^3[CRAFTING] Sende placeData an Server:^7")
            print("^3" .. json.encode(placeData, {indent = true}) .. "^7")
        end
        
        -- Server benachrichtigen, um Item zu entfernen und Werkbank zu speichern
        TriggerServerEvent('crafting:server:propPlaced', itemName, slot, placeData)
    else
        -- Abbruch oder Fehler
        if Config.Debug then
            print("^1[CRAFTING] Platzierung wurde abgebrochen^7")
        end
        
        ShowNotification("Platzierung abgebrochen", "info")
    end
end)