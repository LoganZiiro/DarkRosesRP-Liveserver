local ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
    -- Fordern Sie Rezepte sofort nach dem Laden des ESX an
    TriggerServerEvent('crafting:server:RequestRecipes')
    -- FIX: Platzierte Workbenches anfordern
    TriggerServerEvent('workbench:server:requestPlacedWorkbenches')
    if Config.Debug then
        print("ESX geladen, Rezepte angefordert")
    end
end)

-- Client-Variablen
local PlayerData = {}
local learnedRecipes = {}
local craftedRecipes = {}  -- Variable für gecraftete Rezepte
local nearbyStation = nil
local nearbyWorkbench = nil  -- Für platzierbare Workbenches
local stationProps = {}
local placedWorkbenches = {} -- [entity] = { type, durability, uniqueId }
local displayingCrafting = false
local isCrafting = false

-- ESX Spieler geladen
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    TriggerServerEvent('crafting:server:RequestRecipes')
    -- FIX: Platzierte Workbenches anfordern
    TriggerServerEvent('workbench:server:requestPlacedWorkbenches')
    CreateStationBlips()
    StartPropDetection()
    if Config.Debug then
        print("Spieler geladen, Rezepte angefordert")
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

-- Event: Workbench wurde platziert
RegisterNetEvent('workbench:client:workbenchPlaced')
AddEventHandler('workbench:client:workbenchPlaced', function(workbenchData)
    if Config.Debug then
        print("^2[WORKBENCH DEBUG] Workbench-Placed Event empfangen für: " .. workbenchData.uniqueId .. "^7")
    end
    
    local coords = workbenchData.coords
    local workbenchConfig = Config.PlaceableWorkbenches[workbenchData.type]
    
    if not workbenchConfig then
        print("^1[WORKBENCH ERROR] Workbench-Config nicht gefunden: " .. tostring(workbenchData.type) .. "^7")
        return
    end
    
    -- FIX: Prüfen ob diese Workbench bereits existiert
    local alreadyExists = false
    for entity, data in pairs(placedWorkbenches) do
        if data.uniqueId == workbenchData.uniqueId then
            if Config.Debug then
                print("^3[WORKBENCH DEBUG] Workbench " .. workbenchData.uniqueId .. " existiert bereits, überspringe^7")
            end
            alreadyExists = true
            break
        end
    end
    
    if alreadyExists then
        return
    end
    
    local modelHash = workbenchConfig.model
    if type(modelHash) == "string" then
        modelHash = GetHashKey(modelHash)
    end
    
    -- Model anfordern
    RequestModel(modelHash)
    local attempts = 0
    while not HasModelLoaded(modelHash) and attempts < 50 do
        Citizen.Wait(100)
        attempts = attempts + 1
    end
    
    if not HasModelLoaded(modelHash) then
        print("^1[WORKBENCH ERROR] Model konnte nicht geladen werden!^7")
        return
    end
    
    -- Entity erstellen
    local entity = CreateObject(modelHash, coords.x, coords.y, coords.z, false, false, true)
    
    -- Warten bis Entity existiert
    local waitCount = 0
    while not DoesEntityExist(entity) and waitCount < 50 do
        Citizen.Wait(100)
        waitCount = waitCount + 1
    end
    
    if not DoesEntityExist(entity) then
        print("^1[WORKBENCH ERROR] Entity wurde nicht erstellt!^7")
        return
    end
    
    -- Entity-Eigenschaften setzen
    SetEntityHeading(entity, workbenchData.heading)
    SetEntityVisible(entity, true, false)
    SetEntityCollision(entity, true, true)
    FreezeEntityPosition(entity, true)
    SetEntityCanBeDamaged(entity, false)
    
    -- In lokaler Liste speichern
    placedWorkbenches[entity] = {
        type = workbenchData.type,
        durability = workbenchData.durability,
        uniqueId = workbenchData.uniqueId,
        coords = coords
    }
    
    if Config.Debug then
        print("^2[WORKBENCH DEBUG] Workbench erfolgreich platziert: " .. entity .. " (UniqueId: " .. workbenchData.uniqueId .. ")^7")
    end
end)

-- Event: Workbench entfernen
RegisterNetEvent('workbench:client:removeWorkbench')
AddEventHandler('workbench:client:removeWorkbench', function(uniqueId)
    if Config.Debug then
        print("^3[WORKBENCH DEBUG] Entferne Workbench: " .. uniqueId .. "^7")
    end
    
    for entity, data in pairs(placedWorkbenches) do
        if data.uniqueId == uniqueId then
            if DoesEntityExist(entity) then
                DeleteEntity(entity)
                if Config.Debug then
                    print("^3[WORKBENCH DEBUG] Entity " .. entity .. " gelöscht^7")
                end
            end
            placedWorkbenches[entity] = nil
            break
        end
    end
end)

-- Event: Workbench-Daten aktualisieren
RegisterNetEvent('workbench:client:updateWorkbenchData')
AddEventHandler('workbench:client:updateWorkbenchData', function(uniqueId, newDurability)
    for entity, data in pairs(placedWorkbenches) do
        if data.uniqueId == uniqueId then
            data.durability = newDurability
            if Config.Debug then
                print("^3[WORKBENCH DEBUG] Haltbarkeit aktualisiert für: " .. uniqueId .. "^7")
            end
            break
        end
    end
end)

-- Event: Workbench ist kaputt gegangen (platzierbare)
RegisterNetEvent('workbench:client:workbenchBrokenPlaceable')
AddEventHandler('workbench:client:workbenchBrokenPlaceable', function(uniqueId)
    for entity, data in pairs(placedWorkbenches) do
        if data.uniqueId == uniqueId then
            data.durability.broken = true
            CreateBrokenWorkbenchEffect(entity)
            ShowNotification("Die Werkbank ist kaputt gegangen!", "error")
            break
        end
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
            nearbyWorkbench = nil
            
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
            
            -- Platzierte Workbenches prüfen
            for entity, workbenchData in pairs(placedWorkbenches) do
                if DoesEntityExist(entity) then
                    local entityCoords = GetEntityCoords(entity)
                    local dist = #(playerCoords - entityCoords)
                    local workbenchConfig = Config.PlaceableWorkbenches[workbenchData.type]
                    local stationType = workbenchConfig.craftingStation
                    local station = Config.CraftingStations[stationType]
                    
                    if dist < (station.radius or 2.0) then
                        nearbyWorkbench = {
                            entity = entity,
                            data = workbenchData,
                            stationType = stationType
                        }
                        break
                    end
                end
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
            if (nearbyStation or nearbyWorkbench) and not displayingCrafting and not isCrafting then
                DisplayCraftingPrompt()
            elseif (not nearbyStation and not nearbyWorkbench) and displayingCrafting then
                HideCraftingPrompt()
            end
            
            Citizen.Wait(1000)
        end
    end)
end

-- Crafting-Prompt anzeigen (erweitert für Workbenches)
function DisplayCraftingPrompt()
    displayingCrafting = true
    
    Citizen.CreateThread(function()
        while displayingCrafting do
            local promptText = ""
            local canCraft = false
            local canPickup = false
            
            if nearbyStation then
                local station = Config.CraftingStations[nearbyStation]
                promptText = "Drücke ~g~E~w~ zum Craften (" .. station.label .. ")"
                canCraft = true
            end
            
            if nearbyWorkbench then
                local workbenchConfig = Config.PlaceableWorkbenches[nearbyWorkbench.data.type]
                local station = Config.CraftingStations[nearbyWorkbench.stationType]
                
                if nearbyWorkbench.data.durability.broken then
                    promptText = "~r~Werkbank ist kaputt~w~\nDrücke ~g~G~w~ zum Einpacken (" .. workbenchConfig.label .. ")"
                    canPickup = true
                else
                    promptText = "Drücke ~g~E~w~ zum Craften (" .. workbenchConfig.label .. ")\nDrücke ~g~G~w~ zum Einpacken"
                    canCraft = true
                    canPickup = true
                end
            end
            
            -- UI-Prompt anzeigen
            DrawTextOnScreen(promptText, 0.5, 0.9, 0.4, 4)
            
            -- Taste abfragen
            if IsControlJustReleased(0, 38) and canCraft then -- E Taste
                if nearbyStation then
                    OpenCraftingMenu(nearbyStation, nil)
                elseif nearbyWorkbench then
                    OpenCraftingMenu(nearbyWorkbench.stationType, nearbyWorkbench.entity)
                end
            end
            
            if IsControlJustReleased(0, 47) and canPickup then -- G Taste
                if nearbyWorkbench then
                    PickupWorkbench(nearbyWorkbench.entity, nearbyWorkbench.data)
                end
            end
            
            Citizen.Wait(0)
        end
    end)
end

-- Workbench einpacken
function PickupWorkbench(entity, workbenchData)
    if not DoesEntityExist(entity) then return end
    
    local playerPed = PlayerPedId()
    local workbenchConfig = Config.PlaceableWorkbenches[workbenchData.type]
    
    -- Animation spielen
    RequestAnimDict("anim@heists@box_carry@")
    while not HasAnimDictLoaded("anim@heists@box_carry@") do
        Citizen.Wait(1)
    end
    
    TaskPlayAnim(playerPed, "anim@heists@box_carry@", "idle", 8.0, -8.0, 5000, 50, 0, false, false, false)
    
    -- Fortschrittsbalken
    exports['DarkRoses_Progressbar']:startUI(5000, "Packe " .. workbenchConfig.label .. " ein...")
    
    Citizen.Wait(5000)
    ClearPedTasks(playerPed)
    
    -- Aus lokaler Liste entfernen
    placedWorkbenches[entity] = nil
    
    -- Entity löschen
    DeleteEntity(entity)
    
    -- Server benachrichtigen
    TriggerServerEvent('workbench:server:pickupWorkbench', {
        uniqueId = workbenchData.uniqueId,
        type = workbenchData.type,
        durability = workbenchData.durability
    })
    
    ShowNotification(workbenchConfig.label .. " wurde eingepackt!", "success")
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
    if not nearbyStation and not nearbyWorkbench then
        return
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
        
        -- Workbench-Entity an Server übermitteln, falls vorhanden
        if workbenchEntity then
            local netId = NetworkGetNetworkIdFromEntity(workbenchEntity)
            TriggerServerEvent('crafting:server:FinishCrafting', recipeName, netId)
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
    -- FIX: Platzierte Workbenches anfordern
    TriggerServerEvent('workbench:server:requestPlacedWorkbenches')
    CreateStationBlips()
    StartPropDetection()
    
    if Config.Debug then
        print("Resource gestartet, Initalisierung abgeschlossen")
    end
end)

-- Spieler respawnt
AddEventHandler('playerSpawned', function()
    Citizen.Wait(2000)
    TriggerServerEvent('crafting:server:RequestRecipes')
    -- FIX: Platzierte Workbenches anfordern
    TriggerServerEvent('workbench:server:requestPlacedWorkbenches')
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
    
    -- Alle platzierten Workbenches aufräumen
    for entity, _ in pairs(placedWorkbenches) do
        if DoesEntityExist(entity) then
            DeleteEntity(entity)
        end
    end
end)