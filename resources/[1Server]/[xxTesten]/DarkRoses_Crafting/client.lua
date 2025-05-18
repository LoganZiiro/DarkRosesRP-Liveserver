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
    if Config.Debug then
        print("ESX geladen, Rezepte angefordert")
    end
end)

-- Client-Variablen
local PlayerData = {}
local learnedRecipes = {}
local craftedRecipes = {}  -- Neue Variable für gecraftete Rezepte
local nearbyStation = nil
local stationProps = {}
local displayingCrafting = false
local isCrafting = false

-- ESX Spieler geladen
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    TriggerServerEvent('crafting:server:RequestRecipes')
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
    craftedRecipes = crafted or {}  -- Fallback, falls die Variable nicht gesendet wird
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
            if not nearbyStation then
                for stationType, station in pairs(Config.CraftingStations) do
                    local modelHash = station.model
                    if DoesObjectOfTypeExistAtCoords(playerCoords, 10.0, modelHash, true) then
                        local closestEntity = GetClosestObjectOfType(playerCoords, 10.0, modelHash, false, false, false)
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
            end
            
            -- Crafting-UI anzeigen oder verstecken
            if nearbyStation and not displayingCrafting and not isCrafting then
                DisplayCraftingPrompt(nearbyStation)
            elseif (not nearbyStation or isCrafting) and displayingCrafting then
                HideCraftingPrompt()
            end
            
            Citizen.Wait(1000) -- Prüfungsintervall (1 Sekunde)
        end
    end)
end

-- Crafting-Prompt anzeigen
function DisplayCraftingPrompt(stationType)
    displayingCrafting = true
    
    Citizen.CreateThread(function()
        while displayingCrafting do
            local station = Config.CraftingStations[stationType]
            
            -- UI-Prompt anzeigen
            DrawTextOnScreen("Drücke ~g~E~w~ zum Craften", 0.5, 0.9, 0.4, 4)
            
            -- Taste abfragen
            if IsControlJustReleased(0, 38) then -- E Taste
                OpenCraftingMenu(stationType)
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

-- Crafting-Menü mit NativeUI öffnen
function OpenCraftingMenu(stationType)
    local station = Config.CraftingStations[stationType]
    
    -- Zusätzliche Debug-Meldung
    print("^2[DEBUG] OpenCraftingMenu für Station: " .. stationType .. "^7")
    
    -- Initialize menu pool if not already done
    if _menuPool == nil then
        _menuPool = NativeUI.CreatePool()
    else
        -- Menüpool zurücksetzen, um mögliche Konflikte zu vermeiden
        _menuPool:CloseAllMenus()
        _menuPool = NativeUI.CreatePool()
        print("^2[DEBUG] Menüpool wurde zurückgesetzt^7")
    end
    
    -- Create a new menu
    craftingMenu = NativeUI.CreateMenu(station.label, "Wähle ein Rezept zum Craften")
    _menuPool:Add(craftingMenu)
    print("^2[DEBUG] Neues Craftingmenü erstellt^7")
    
    -- Add menu items for available recipes
    local hasRecipesAvailable = false
    
    -- Verfügbare Rezepte filtern
    for recipeName, recipe in pairs(Config.Recipes) do
        -- Debug-Ausgabe für alle möglichen Rezepte
        print("^3[CRAFTING DEBUG] Prüfe Rezept: " .. recipeName .. "^7")
        
        -- Nur Rezepte anzeigen, die an dieser Station erlaubt sind
        if HasValueInTable(station.allowedRecipes, recipeName) then
            print("^2[CRAFTING DEBUG] Rezept " .. recipeName .. " ist an dieser Station erlaubt^7")
            
            -- Überprüfen ob der Spieler die benötigten Materialien hat
            local hasIngredients = HasAllIngredients(recipe.ingredients)
            
            -- Debug: Zutaten-Status
            if hasIngredients then
                print("^2[CRAFTING DEBUG] Alle Zutaten für " .. recipeName .. " vorhanden^7")
            else
                print("^1[CRAFTING DEBUG] Fehlende Zutaten für " .. recipeName .. "^7")
            end
            
            -- Überprüfen, ob das Rezept angezeigt werden soll
            local showRecipe = false
            
            -- Fall 1: showAlways = true - Immer anzeigen, unabhängig von Materialien
            if recipe.showAlways == true then
                showRecipe = true
                print("^2[CRAFTING DEBUG] " .. recipeName .. " wird immer angezeigt (showAlways)^7")
            -- Fall 2: Rezept ohne showAlways - Nur anzeigen wenn Spieler die Materialien hat UND
            -- entweder kein Rezept benötigt wird ODER das Rezept bereits erlernt wurde
            elseif hasIngredients then
                if not recipe.requiresRecipe then
                    showRecipe = true
                    print("^2[CRAFTING DEBUG] " .. recipeName .. " benötigt kein Rezept und wird angezeigt^7")
                elseif HasValueInTable(learnedRecipes, recipeName) then
                    showRecipe = true
                    print("^2[CRAFTING DEBUG] " .. recipeName .. " ist erlernt und wird angezeigt^7")
                else
                    print("^1[CRAFTING DEBUG] " .. recipeName .. " benötigt ein Rezept, aber ist nicht erlernt^7")
                end
            else
                print("^1[CRAFTING DEBUG] " .. recipeName .. " wird nicht angezeigt (fehlende Zutaten)^7")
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
                
                -- Debug-Info für Menüeintrag
                print("^2[DEBUG] Menüeintrag hinzugefügt für: " .. recipeName .. "^7")
                
                -- Variable für globale Referenz auf dieses Rezept
                local recipeRef = recipeName
                
                -- Add item selection event for this specific item
                newItem.Activated = function(menu, index)
                    print("^2[DEBUG] Menüeintrag aktiviert für: " .. recipeRef .. "^7")
                    
                    -- Extra check to ensure player is still near the station
                    if nearbyStation == stationType then
                        if hasIngredients then
                            if not isCrafting then  -- Make sure we're not already crafting
                                print("^2[DEBUG] Starte Crafting für: " .. recipeRef .. "^7")
                                TriggerEvent('crafting:client:CraftItem', {
                                    recipe = recipeRef,
                                    station = stationType
                                })
                                craftingMenu:Visible(false)
                            else
                                print("^1[DEBUG] Crafting läuft bereits^7")
                                ShowNotification("Du stellst bereits etwas her!", "error")
                            end
                        else
                            print("^1[DEBUG] Fehlende Materialien für: " .. recipeRef .. "^7")
                            ShowNotification("Du hast nicht genügend Materialien!", "error")
                        end
                    else
                        print("^1[DEBUG] Nicht mehr in der Nähe der Station^7")
                        ShowNotification("Du bist zu weit von der Craftingstation entfernt!", "error")
                        craftingMenu:Visible(false)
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
    _menuPool:ControlDisablingEnabled(true) -- Changed from false to true
    craftingMenu:Visible(true)
    
    print("^2[DEBUG] Menü wird angezeigt^7")
    
    -- Process menu in a new thread
    Citizen.CreateThread(function()
        while craftingMenu ~= nil and craftingMenu:Visible() do
            Citizen.Wait(0)
            _menuPool:ProcessMenus()
            
            -- Debug-Info: Zeigt aktuelle Auswahl an
            if craftingMenu:CurrentSelection() ~= nil then
                local currentIndex = craftingMenu:CurrentSelection()
                -- Holte den Text auf die richtige Weise
                local currentItem = craftingMenu:GetItemAt(currentIndex)
                
                -- Nur anzeigen wenn sich die Auswahl ändert (um Spam zu vermeiden)
                if not lastSelection or lastSelection ~= currentIndex then
                    print("^3[DEBUG] Aktuelle Auswahl: Index " .. currentIndex .. "^7")
                    lastSelection = currentIndex
                end
            end
            
            -- Zusätzliche Debug-Info für Tasteneingaben
            if IsControlJustPressed(0, 201) then -- Enter-Taste
                print("^2[DEBUG] Enter-Taste wurde gedrückt^7")
                
                -- Manuell die Aktivierung auslösen
                if craftingMenu:CurrentSelection() ~= nil then
                    local currentIndex = craftingMenu:CurrentSelection()
                    local selectedItem = craftingMenu:GetItemAt(currentIndex)
                    print("^2[DEBUG] Versuche Menüeintrag manuell zu aktivieren (Index: " .. currentIndex .. ")^7")
                    
                    -- Hier Aktivierungsfunktion aufrufen
                    if selectedItem.Activated then
                        selectedItem.Activated(craftingMenu, currentIndex)
                    else
                        print("^1[DEBUG] Keine Aktivierungsfunktion für dieses Item gefunden!^7")
                    end
                end
            end
            
            -- Disable other controls while menu is open
            DisableControlAction(0, 18, true) -- Enter
            DisableControlAction(0, 176, true) -- Enter for phone
            DisableControlAction(0, 191, true) -- Enter for interaction menu
            DisableControlAction(0, 201, true) -- Enter for pause menu
            
            -- Add an additional way to select menu items using space bar
            if IsControlJustReleased(0, 22) then -- Space key
                print("^2[DEBUG] Leertaste wurde gedrückt^7")
                
                if craftingMenu:CurrentSelection() then
                    local currentIndex = craftingMenu:CurrentSelection()
                    local selectedItem = craftingMenu:GetItemAt(currentIndex)
                    print("^2[DEBUG] Aktiviere Menüeintrag mit Leertaste (Index: " .. currentIndex .. ")^7")
                    
                    -- Direkt die Aktivierungsfunktion aufrufen
                    if selectedItem.Activated then
                        selectedItem.Activated(craftingMenu, currentIndex)
                    else
                        print("^1[DEBUG] Keine Aktivierungsfunktion für dieses Item gefunden!^7")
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
                itemTitle = itemTitle .. " ❓"  -- Nur Fragezeichen für unbekannte Rezepte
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
    _menuPool:ControlDisablingEnabled(true) -- Changed from false to true
    recipesMenu:Visible(true)
    
    -- Process menu in a new thread
    Citizen.CreateThread(function()
        while recipesMenu ~= nil and recipesMenu:Visible() do
            Citizen.Wait(0)
            _menuPool:ProcessMenus()
            
            -- Disable other controls while menu is open
            DisableControlAction(0, 18, true) -- Enter
            DisableControlAction(0, 176, true) -- Enter for phone
            DisableControlAction(0, 191, true) -- Enter for interaction menu
            DisableControlAction(0, 201, true) -- Enter for pause menu
            
            -- Add an additional way to select menu items using space bar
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

-- Anzahl eines Items im Inventar ermitteln
function GetItemCount(inventory, itemName)
    for _, item in pairs(inventory) do
        if item.name == itemName then
            return item.count
        end
    end
    return 0
end

-- Spielerinventar abrufen
function GetPlayerInventory()
    return ESX.GetPlayerData().inventory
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
    local recipe = Config.Recipes[recipeName]
    
    print("^3[CRAFTING DEBUG] craftingEvent ausgelöst für: " .. recipeName .. "^7")
    
    -- Nochmal prüfen, ob das Crafting gültig ist
    if not nearbyStation or nearbyStation ~= stationType then
        print("^1[CRAFTING DEBUG] Fehler: Nicht mehr an der richtigen Station^7")
        return
    end
    if not recipe then
        print("^1[CRAFTING DEBUG] Fehler: Rezept nicht gefunden: " .. recipeName .. "^7")
        return
    end
    if recipe.requiresRecipe and not HasValueInTable(learnedRecipes, recipeName) then
        print("^1[CRAFTING DEBUG] Fehler: Rezept nicht erlernt: " .. recipeName .. "^7")
        return
    end
    if not HasAllIngredients(recipe.ingredients) then
        print("^1[CRAFTING DEBUG] Fehler: Fehlende Zutaten für: " .. recipeName .. "^7")
        return
    end
    
    print("^2[CRAFTING DEBUG] Starte Crafting-Prozess für: " .. recipeName .. "^7")
    
    -- Crafting-Animation starten
    StartCraftingProcess(recipe, recipeName)
end)

-- Crafting-Prozess starten
function StartCraftingProcess(recipe, recipeName)
    -- Verhindere mehrfaches Crafting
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
            -- Fallback auf Standard-Animation
            TaskStartScenarioInPlace(PlayerPedId(), "PROP_HUMAN_BUM_BIN", 0, true)
        end
    else
        -- Fallback auf Standard-Animation
        TaskStartScenarioInPlace(PlayerPedId(), "PROP_HUMAN_BUM_BIN", 0, true)
    end
    
    -- Fortschrittsbalken anzeigen (DarkRoses_Progressbar verwenden)
    exports['DarkRoses_Progressbar']:startUI(recipe.time * 1000, "Stelle " .. recipe.label .. " her...")
    
    Citizen.CreateThread(function()
        Citizen.Wait(recipe.time * 1000)
        ClearPedTasks(PlayerPedId())
        TriggerServerEvent('crafting:server:FinishCrafting', recipeName)
        isCrafting = false
    end)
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
    -- Stellen Sie sicher, dass isCrafting zurückgesetzt wird, wenn das Crafting fehlschlägt
    isCrafting = false
end)

-- Ein Rezeptbuch verwenden (z.B. durch Item-Nutzung)
RegisterNetEvent('crafting:client:UseRecipeBook')
AddEventHandler('crafting:client:UseRecipeBook', function(recipe)
    TriggerServerEvent('crafting:server:LearnRecipe', recipe)
end)

-- Rezeptbuch-Menü anzeigen (für ein Item, das mehrere Rezepte enthält)
function ShowRecipeBookMenu(recipes)
    -- Initialize menu pool if not already done
    if _menuPool == nil then
        _menuPool = NativeUI.CreatePool()
    end
    
    -- Create a new menu
    local recipeBookMenu = NativeUI.CreateMenu("Rezeptbuch", "Wähle ein Rezept zum Lernen")
    _menuPool:Add(recipeBookMenu)
    
    -- Add menu items for recipes
    for _, recipe in ipairs(recipes) do
        local recipeConfig = Config.Recipes[recipe]
        if recipeConfig then
            -- Create a new menu item
            local newItem = NativeUI.CreateItem(recipeConfig.label, "Dieses Rezept lernen")
            
            -- Add the item to the menu
            recipeBookMenu:AddItem(newItem)
            
            -- Add item selection event
            recipeBookMenu.OnItemSelect = function(sender, item, index)
                if item == newItem then
                    TriggerEvent('crafting:client:UseRecipeBook', recipe)
                    recipeBookMenu:Visible(false)
                end
            end
        end
    end
    
    -- Set menu controls and show the menu
    _menuPool:RefreshIndex()
    _menuPool:MouseControlsEnabled(false)
    _menuPool:MouseEdgeEnabled(false)
    _menuPool:ControlDisablingEnabled(true) -- Changed from false to true
    recipeBookMenu:Visible(true)
    
    -- Process menu in a new thread
    Citizen.CreateThread(function()
        while recipeBookMenu ~= nil and recipeBookMenu:Visible() do
            Citizen.Wait(0)
            _menuPool:ProcessMenus()
            
            -- Disable other controls while menu is open
            DisableControlAction(0, 18, true) -- Enter
            DisableControlAction(0, 176, true) -- Enter for phone
            DisableControlAction(0, 191, true) -- Enter for interaction menu
            DisableControlAction(0, 201, true) -- Enter for pause menu
            
            -- Add an additional way to select menu items using space bar
            if IsControlJustReleased(0, 22) then -- Space key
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
        isCrafting = true -- Nutze die vorhandene Variable, um andere Aktionen zu blockieren
        
        -- Warte 30 Sekunden
        Citizen.Wait(30000)
        
        -- Animations und Props aufräumen
        ClearPedTasks(playerPed)
        DeleteEntity(propObj)
        
        -- Rezept lernen
        TriggerServerEvent('crafting:server:LearnRecipe', recipeName)
        TriggerServerEvent('removeRecipeItem', recipeName)
        
        -- Crafting-Status zurücksetzen
        isCrafting = false
        
        -- Callback aufrufen, wenn vorhanden
        if callback then callback(true) end
    end)
end

-- Zufälliges noch nicht erlerntes Rezept finden
function GetRandomUnlearnedRecipe()
    local unlearnedRecipes = {}
    
    -- Alle Rezepte durchgehen, die requiresRecipe = true haben
    for recipeName, recipe in pairs(Config.Recipes) do
        if recipe.requiresRecipe and not HasValueInTable(learnedRecipes, recipeName) then
            table.insert(unlearnedRecipes, recipeName)
        end
    end
    
    -- Prüfen, ob es unbekannte Rezepte gibt
    if #unlearnedRecipes > 0 then
        -- Zufälliges Rezept auswählen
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
    
    -- Kurze Verzögerung, um sicherzustellen, dass das Framework geladen ist
    Citizen.Wait(2000)
    
    -- ESX erneut abrufen, falls noch nicht geladen
    if ESX == nil then
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
    end
    
    TriggerServerEvent('crafting:server:RequestRecipes')
    CreateStationBlips()
    StartPropDetection()
    
    if Config.Debug then
        print("Resource gestartet, Initalisierung abgeschlossen")
    end
end)

-- Spieler respawnt
AddEventHandler('playerSpawned', function()
    Citizen.Wait(2000) -- Kurze Verzögerung
    TriggerServerEvent('crafting:server:RequestRecipes')
end)

-- Hilfsfunktion um den Status des Craftingsystems zurückzusetzen, falls es hängen bleibt
RegisterCommand('reset_crafting', function()
    isCrafting = false
    ClearPedTasks(PlayerPedId())
    ShowNotification("Craftingsystem wurde zurückgesetzt", "info")
end, false)