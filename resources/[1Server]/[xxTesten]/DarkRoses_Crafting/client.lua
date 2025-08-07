local ESX = nil

-- NativeUI menu variables
local _menuPool = nil
local craftingMenu = nil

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

-- Crafting-Menü mit NativeUI öffnen (erweitert für Workbench-Entity)
function OpenCraftingMenu(stationType, workbenchEntity)
    local station = Config.CraftingStations[stationType]
    
    -- Initialize menu pool if not already done
    if _menuPool == nil then
        _menuPool = NativeUI.CreatePool()
    else
        -- Menüpool zurücksetzen
        _menuPool:CloseAllMenus()
        _menuPool = NativeUI.CreatePool()
    end
    
    -- Create a new menu
    craftingMenu = NativeUI.CreateMenu(station.label, "Wähle ein Rezept zum Craften")
    _menuPool:Add(craftingMenu)
    
    -- Add menu items for available recipes
    local hasRecipesAvailable = false
    
    -- Verfügbare Rezepte filtern
    for recipeName, recipe in pairs(Config.Recipes) do
        -- Nur Rezepte anzeigen, die an dieser Station erlaubt sind
        if HasValueInTable(station.allowedRecipes, recipeName) then
            -- Überprüfen ob der Spieler die benötigten Materialien hat
            local hasIngredients = HasAllIngredients(recipe.ingredients)
            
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
                hasRecipesAvailable = true
                
                -- Color the item description based on if they have the ingredients
                local itemTitle = recipe.label
                if not hasIngredients then
                    itemTitle = "~r~" .. itemTitle .. " [Fehlende Materialien]"
                else
                    itemTitle = "~g~" .. itemTitle
                end
                
                -- Create a new menu item
                local newItem = NativeUI.CreateItem(itemTitle, GenerateIngredientText(recipe, recipeName))
                
                -- Add the item to the menu
                craftingMenu:AddItem(newItem)
                
                -- Variable für globale Referenz auf dieses Rezept
                local recipeRef = recipeName
                
                -- Add item selection event for this specific item
                newItem.Activated = function(menu, index)
                    if hasIngredients then
                        if not isCrafting then
                            TriggerEvent('crafting:client:CraftItem', {
                                recipe = recipeRef,
                                station = stationType,
                                workbenchEntity = workbenchEntity
                            })
                            craftingMenu:Visible(false)
                        else
                            ShowNotification("Du stellst bereits etwas her!", "error")
                        end
                    else
                        ShowNotification("Du hast nicht genügend Materialien!", "error")
                    end
                end
            end
        end
    end
    
    -- Add a message if no recipes are available
    if not hasRecipesAvailable then
        local noRecipesItem = NativeUI.CreateItem("Keine Rezepte verfügbar", "Du hast keine Rezepte für diese Station erlernt oder besitzt nicht die nötigen Materialien")
        craftingMenu:AddItem(noRecipesItem)
    end
    
    -- Set menu controls and show the menu
    _menuPool:RefreshIndex()
    _menuPool:MouseControlsEnabled(false)
    _menuPool:MouseEdgeEnabled(false)
    _menuPool:ControlDisablingEnabled(true)
    craftingMenu:Visible(true)
    
    -- Process menu in a new thread
    Citizen.CreateThread(function()
        while craftingMenu ~= nil and craftingMenu:Visible() do
            Citizen.Wait(0)
            _menuPool:ProcessMenus()
            
            -- Disable other controls while menu is open
            DisableControlAction(0, 18, true) -- Enter
            DisableControlAction(0, 176, true) -- Enter for phone
            DisableControlAction(0, 191, true) -- Enter for interaction menu
            DisableControlAction(0, 201, true) -- Enter for pause menu
            
            -- Add an additional way to select menu items using space bar
            if IsControlJustReleased(0, 22) then -- Space key
                if craftingMenu:CurrentSelection() then
                    local currentIndex = craftingMenu:CurrentSelection()
                    local selectedItem = craftingMenu:GetItemAt(currentIndex)
                    
                    if selectedItem.Activated then
                        selectedItem.Activated(craftingMenu, currentIndex)
                    end
                end
            end
        end
    end)
end

-- Show all learned recipes with NativeUI
function ShowLearnedRecipes()
    -- Initialize menu pool if not already done
    if _menuPool == nil then
        _menuPool = NativeUI.CreatePool()
    end
    
    -- Create a new menu
    local recipesMenu = NativeUI.CreateMenu("Erlernte Rezepte", "Deine erlernten Rezepte")
    _menuPool:Add(recipesMenu)
    
    -- Add menu items for learned recipes
    local hasLearnedRecipes = false
    
    for _, recipeName in ipairs(learnedRecipes) do
        local recipe = Config.Recipes[recipeName]
        if recipe then
            hasLearnedRecipes = true
            
            -- Rezept bereits gecraftet?
            local isCrafted = HasValueInTable(craftedRecipes, recipeName)
            
            -- Nur bei nicht gecrafteten Rezepten ein Fragezeichen anzeigen
            local itemTitle = recipe.label
            if not isCrafted then
                itemTitle = itemTitle .. " ❓"
            end
            
            -- Create a new menu item
            local newItem = NativeUI.CreateItem(itemTitle, GenerateIngredientText(recipe, recipeName))
            
            -- Add the item to the menu
            recipesMenu:AddItem(newItem)
        end
    end
    
    -- Add a message if no recipes are learned
    if not hasLearnedRecipes then
        local noRecipesItem = NativeUI.CreateItem("Keine Rezepte", "Du hast noch keine Rezepte erlernt")
        recipesMenu:AddItem(noRecipesItem)
    end
    
    -- Set menu controls and show the menu
    _menuPool:RefreshIndex()
    _menuPool:MouseControlsEnabled(false)
    _menuPool:MouseEdgeEnabled(false)
    _menuPool:ControlDisablingEnabled(true)
    recipesMenu:Visible(true)
    
    -- Process menu in a new thread
    Citizen.CreateThread(function()
        while recipesMenu ~= nil and recipesMenu:Visible() do
            Citizen.Wait(0)
            _menuPool:ProcessMenus()
            
            -- Disable other controls while menu is open
            DisableControlAction(0, 18, true)
            DisableControlAction(0, 176, true)
            DisableControlAction(0, 191, true)
            DisableControlAction(0, 201, true)
            
            if IsControlJustReleased(0, 22) then -- Space key
                if recipesMenu:CurrentSelection() then
                    local selectedItem = recipesMenu:GetItemAt(recipesMenu:CurrentSelection())
                    if selectedItem then
                        recipesMenu.OnItemSelect(recipesMenu, selectedItem, recipesMenu:CurrentSelection())
                    end
                end
            end
        end
    end)
end

-- Zutatenliste-Text generieren
function GenerateIngredientText(recipe, recipeName)
    local text = ""
    local isCrafted = HasValueInTable(craftedRecipes, recipeName)
    
    -- Check if we're in the crafting menu or recipe menu
    local isInCraftingMenu = craftingMenu ~= nil and craftingMenu:Visible()
    
    if isInCraftingMenu then
        -- In Crafting Menu
        if recipe.showAlways then
            -- Always show ingredients for recipes with showAlways=true
            text = "Benötigt: "
            for i, ingredient in ipairs(recipe.ingredients) do
                text = text .. ingredient.amount .. "x " .. ingredient.item
                if i < #recipe.ingredients then
                    text = text .. ", "
                end
            end
            text = text .. "\nErgebnis: " .. recipe.output.amount .. "x " .. recipe.output.item
            text = text .. "\nDauer: " .. recipe.time .. " Sekunden"
        else
            -- For other recipes, just show duration
            text = "Dauer: " .. recipe.time .. " Sekunden"
            text = text .. "\nErgebnis: " .. recipe.output.amount .. "x " .. recipe.output.item
        end
    else
        -- In Recipe Menu
        if recipe.requiresRecipe and not isCrafted then
            -- Recipe not crafted yet
            text = "Dieses Rezept wurde noch nicht gecraftet.\n"
            text = text .. "Ergebnis: " .. recipe.output.amount .. "x " .. recipe.output.item
        else
            -- Recipe crafted or doesn't require crafting to see ingredients
            text = text .. "Dauer: " .. recipe.time .. " Sekunden"
            text = text .. "\nErgebnis: " .. recipe.output.amount .. "x " .. recipe.output.item
        end
    end
    
    return text
end

-- Prüfen ob alle Zutaten vorhanden sind
function HasAllIngredients(ingredients)
    local hasAll = true
    local playerInventory = ESX.GetPlayerData().inventory
    
    for _, ingredient in ipairs(ingredients) do
        local count = 0
        
        -- Durchsuche das Inventar nach dem Item
        for _, item in ipairs(playerInventory) do
            if item.name == ingredient.item then
                count = item.count
                if Config.Debug then
                    print("Item: " .. ingredient.item .. ", Required: " .. ingredient.amount .. ", Have: " .. count)
                end
                break
            end
        end
        
        -- Wenn zu wenig Items, setze hasAll auf false
        if count < ingredient.amount then
            hasAll = false
            if Config.Debug then
                print("Missing ingredient: " .. ingredient.item)
            end
            break
        end
    end
    
    return hasAll
end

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
    if not HasAllIngredients(recipe.ingredients) then
        return
    end
    
    -- Crafting-Animation starten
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
        -- Fallback auf ESX Notification
        ESX.ShowNotification(message)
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
    if _menuPool == nil then
        _menuPool = NativeUI.CreatePool()
    end
    
    local recipeBookMenu = NativeUI.CreateMenu("Rezeptbuch", "Wähle ein Rezept zum Lernen")
    _menuPool:Add(recipeBookMenu)
    
    for _, recipe in ipairs(recipes) do
        local recipeConfig = Config.Recipes[recipe]
        if recipeConfig then
            local newItem = NativeUI.CreateItem(recipeConfig.label, "Dieses Rezept lernen")
            recipeBookMenu:AddItem(newItem)
            
            recipeBookMenu.OnItemSelect = function(sender, item, index)
                if item == newItem then
                    TriggerEvent('crafting:client:UseRecipeBook', recipe)
                    recipeBookMenu:Visible(false)
                end
            end
        end
    end
    
    _menuPool:RefreshIndex()
    _menuPool:MouseControlsEnabled(false)
    _menuPool:MouseEdgeEnabled(false)
    _menuPool:ControlDisablingEnabled(true)
    recipeBookMenu:Visible(true)
    
    Citizen.CreateThread(function()
        while recipeBookMenu ~= nil and recipeBookMenu:Visible() do
            Citizen.Wait(0)
            _menuPool:ProcessMenus()
            
            DisableControlAction(0, 18, true)
            DisableControlAction(0, 176, true)
            DisableControlAction(0, 191, true)
            DisableControlAction(0, 201, true)
            
            if IsControlJustReleased(0, 22) then
                if recipeBookMenu:CurrentSelection() then
                    local selectedItem = recipeBookMenu:GetItemAt(recipeBookMenu:CurrentSelection())
                    if selectedItem then
                        recipeBookMenu.OnItemSelect(recipeBookMenu, selectedItem, recipeBookMenu:CurrentSelection())
                    end
                end
            end
        end
    end)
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