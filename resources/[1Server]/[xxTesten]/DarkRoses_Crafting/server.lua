-- ====================================================
-- ============= FiveM Craftingsystem - Server ==========
-- ====================================================
-- Ein fortschrittliches Craftingsystem mit:
-- - Stationsspezifische Crafting-Möglichkeiten
-- - Rezeptsystem mit Datenbankanbindung
-- - Dynamische Anzeige basierend auf erlernten Rezepten
-- - Workbench-Haltbarkeitssystem
-- - Vollständig konfigurierbar

-- Framework initialisieren
local ESX = exports["es_extended"]:getSharedObject()

-- Workbench-Tracking für Haltbarkeitssystem
local workbenchUsage = {} -- [workbench_id] = { uses = 0, broken = false, level = 1 }
local placedWorkbenches = {} -- [objectId] = { unique_id, ... }

-- SQL-Initialisierung wird jetzt von database.lua übernommen
-- Diese Funktion ruft nur noch Database.Initialize() auf
local function InitDatabase()
    if Config.Debug then
        print("^3[CRAFTING] Initialisiere Datenbank...^7")
    end
    
    -- Rufe die neue Database.Initialize() Funktion auf
    Database.Initialize()
    
    -- Zeige Statistiken (optional, nur im Debug-Modus)
    if Config.Debug then
        Citizen.Wait(2000) -- Warte bis alle Tabellen erstellt sind
        Database.ShowStatistics()
    end
end

-- Platzierbare Props als usable Items registrieren
Citizen.CreateThread(function()
    Citizen.Wait(1000) -- Warte bis ESX vollständig geladen ist
    
    for itemName, propData in pairs(Config.PlaceableProps) do
        ESX.RegisterUsableItem(itemName, function(source, slot, metadata)
            local xPlayer = ESX.GetPlayerFromId(source)
            if xPlayer then
                if Config.Debug then
                    print("^3[CRAFTING SERVER] Item verwendet: " .. itemName .. "^7")
                    print("^3[CRAFTING SERVER] Slot: " .. tostring(slot) .. "^7")
                end
                
                -- Sende Item-Daten an Client (OHNE Metadaten)
                TriggerClientEvent('crafting:client:usePlaceableProp', source, itemName, propData, slot)
            end
        end)
        
        if Config.Debug then
            print("^2[CRAFTING] Usable Item registriert: " .. itemName .. "^7")
        end
    end
end)

-- Server initialisieren
AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    InitDatabase()
    
    -- Platzierte Werkbänke aus Datenbank laden (inkl. Haltbarkeitsdaten)
    LoadPlacedWorkbenches()
    
    if Config.Debug then
        print("^2" .. resourceName .. " Craftingsystem mit Haltbarkeitssystem gestartet^7")
    end
end)

-- Event: Spieler fordert seine Rezepte an
RegisterNetEvent('crafting:server:RequestRecipes')
AddEventHandler('crafting:server:RequestRecipes', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        if Config.Debug then
            print("^1Keine xPlayer-Instanz für ID " .. src .. "^7")
        end
        return
    end
    
    local identifier = xPlayer.identifier
    
    if not identifier then
        if Config.Debug then
            print("^1Kein Identifier für Spieler " .. src .. "^7")
        end
        return
    end
    
    -- Rezepte aus der Datenbank abrufen
    MySQL.Async.fetchAll('SELECT recipe, has_crafted FROM player_recipes WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(results)
        local recipes = {}
        local craftedRecipes = {}
        
        if results then
            for i=1, #results do
                table.insert(recipes, results[i].recipe)
                if results[i].has_crafted == 1 then
                    table.insert(craftedRecipes, results[i].recipe)
                end
            end
        end
        
        -- Debug-Ausgabe
        if Config.Debug then
            print("^3Sende " .. #recipes .. " Rezepte an Spieler " .. src .. "^7")
            for _, recipe in ipairs(recipes) do
                print("- " .. recipe)
            end
        end
        
        -- Rezepte an den Client senden
        TriggerClientEvent('crafting:client:SetRecipes', src, recipes, craftedRecipes)
    end)
end)

-- Event: Spieler fordert platzierte Werkbänke an
RegisterNetEvent('crafting:server:RequestPlacedWorkbenches')
AddEventHandler('crafting:server:RequestPlacedWorkbenches', function()
    local src = source
    
    -- Sende aktuelle platzierte Werkbänke an den anfragenden Client
    TriggerClientEvent('crafting:client:SyncPlacedWorkbenches', src, placedWorkbenches)
    
    if Config.Debug then
        local count = 0
        for _ in pairs(placedWorkbenches) do count = count + 1 end
        print("^3[CRAFTING] Sende " .. count .. " platzierte Werkbänke an Spieler " .. src .. "^7")
    end
end)

-- Event: Prüfe Workbench-Status
RegisterNetEvent('crafting:server:CheckWorkbenchStatus')
AddEventHandler('crafting:server:CheckWorkbenchStatus', function(workbenchId, callback)
    local src = source
    
    -- Workbench-Status aus Cache oder Datenbank abrufen
    if workbenchUsage[workbenchId] then
        local status = workbenchUsage[workbenchId]
        if callback then
            callback(not status.broken, status.uses)
        end
    else
        -- Von Datenbank laden, falls nicht im Cache
        MySQL.Async.fetchScalar('SELECT is_broken FROM placed_workbenches WHERE (object_id = @workbenchId OR unique_id = @workbenchId) AND is_active = 1', {
            ['@workbenchId'] = workbenchId
        }, function(isBroken)
            local isWorking = (isBroken == nil or isBroken == 0)
            if callback then
                callback(isWorking, 0)
            end
        end)
    end
end)

-- Platzierte Werkbänke aus Datenbank laden (inkl. Haltbarkeitsdaten)
function LoadPlacedWorkbenches()
    MySQL.Async.fetchAll('SELECT * FROM placed_workbenches WHERE is_active = 1', {}, function(results)
        if results then
            for _, workbench in ipairs(results) do
                -- Verwende object_id als Key wenn vorhanden, sonst unique_id
                local cacheKey = workbench.object_id or workbench.unique_id
                
                placedWorkbenches[cacheKey] = {
                    unique_id = workbench.unique_id,
                    workbench_type = workbench.workbench_type,
                    owner = workbench.owner_identifier,
                    coords = json.decode(workbench.coords),
                    heading = workbench.heading,
                    object_id = workbench.object_id,
                    cache_key = cacheKey
                }
                
                -- Lade Haltbarkeitsdaten direkt in workbenchUsage Cache
                local workbenchId = cacheKey
                workbenchUsage[workbenchId] = {
                    uses = workbench.uses_count or 0,
                    broken = workbench.is_broken == 1,
                    level = workbench.level or 1
                }
            end
            
            if Config.Debug then
                print("^2[CRAFTING] " .. #results .. " platzierte Werkbänke aus Datenbank geladen^7")
            end
            
            -- Benachrichtige alle Clients über platzierte Werkbänke
            TriggerClientEvent('crafting:client:SyncPlacedWorkbenches', -1, placedWorkbenches)
        end
    end)
end

-- Hilfsfunktion: Update Werkbank in placed_workbenches
function UpdateWorkbenchInDB(workbenchId, updates)
    -- Baue UPDATE Query dynamisch
    local setClause = {}
    local params = {['@workbenchId'] = workbenchId}
    
    if updates.uses_count then
        table.insert(setClause, "uses_count = @uses")
        params['@uses'] = updates.uses_count
    end
    if updates.is_broken ~= nil then
        table.insert(setClause, "is_broken = @broken")
        params['@broken'] = updates.is_broken and 1 or 0
    end
    if updates.level then
        table.insert(setClause, "level = @level")
        params['@level'] = updates.level
    end
    
    if #setClause > 0 then
        local query = "UPDATE placed_workbenches SET " .. table.concat(setClause, ", ") .. " WHERE (object_id = @workbenchId OR unique_id = @workbenchId)"
        MySQL.Async.execute(query, params)
    end
end

-- Workbench-Haltbarkeit initialisieren oder laden
function InitializeWorkbench(workbenchId)
    if not workbenchId then
        if Config.Debug then
            print("^1[CRAFTING ERROR] InitializeWorkbench ohne workbenchId aufgerufen!^7")
        end
        return
    end
    
    -- Prüfe ob bereits im Cache vorhanden
    if workbenchUsage[workbenchId] then
        return  -- Bereits im Cache, nichts zu tun
    end
    
    -- Versuche aus placed_workbenches zu laden
    MySQL.Async.fetchAll('SELECT * FROM placed_workbenches WHERE (object_id = @workbenchId OR unique_id = @workbenchId) AND is_active = 1', {
        ['@workbenchId'] = workbenchId
    }, function(results)
        if results and #results > 0 then
            -- Eintrag existiert bereits in Datenbank - lade ihn
            local row = results[1]
            workbenchUsage[workbenchId] = {
                uses = row.uses_count or 0,
                broken = row.is_broken == 1,
                level = row.level or 1
            }
            
            if Config.Debug then
                print("^2[CRAFTING] Workbench " .. workbenchId .. " aus Datenbank geladen (Level: " .. workbenchUsage[workbenchId].level .. ", Uses: " .. workbenchUsage[workbenchId].uses .. ")^7")
            end
        else
            -- Sollte nicht passieren, da Werkbank beim Platzieren erstellt wird
            if Config.Debug then
                print("^1[CRAFTING ERROR] Workbench " .. workbenchId .. " nicht in placed_workbenches gefunden!^7")
            end
        end
    end)
end

-- GetWorkbenchIdFromNetId wurde entfernt - verwenden Sie direkt object_id

-- Workbench-Nutzung erhöhen und Haltbarkeit prüfen
function UseWorkbench(workbenchId)
    if not workbenchId then
        if Config.Debug then
            print("^1[CRAFTING ERROR] UseWorkbench ohne workbenchId aufgerufen!^7")
        end
        return false
    end
    
    local workbench = workbenchUsage[workbenchId]
    if not workbench then
        if Config.Debug then
            print("^1[CRAFTING ERROR] Workbench " .. workbenchId .. " nicht in workbenchUsage gefunden!^7")
        end
        return false
    end
    
    if workbench.broken then
        return false -- Workbench ist bereits kaputt
    end
    
    workbench.uses = workbench.uses + 1
    
    -- Level-Benefits berücksichtigen
    local level = workbench.level or 1
    local levelBenefit = Config.UpgradeSystem.levelBenefits[level]
    local maxFreeCrafts = levelBenefit and levelBenefit.maxFreeCrafts or Config.WorkbenchDurability.maxFreeCrafts
    local breakChanceModifier = levelBenefit and levelBenefit.breakChanceModifier or 1.0
    
    if Config.Debug then
        print("^3Workbench " .. workbenchId .. " (Level " .. level .. ") wurde " .. workbench.uses .. " mal verwendet^7")
    end
    
    -- Haltbarkeitslogik
    local breakChance = 0
    if workbench.uses > maxFreeCrafts then
        -- Nach X Nutzungen: 1% pro zusätzliche Nutzung (modifiziert durch Level)
        breakChance = (workbench.uses - maxFreeCrafts) * breakChanceModifier
        
        if Config.Debug then
            print("^3Wahrscheinlichkeit für Kaputtgehen: " .. breakChance .. "%^7")
        end
    end
    
    -- Würfeln ob die Workbench kaputt geht
    if breakChance > 0 then
        local roll = math.random(1, 100)
        if roll <= breakChance then
            workbench.broken = true
            
            if Config.Debug then
                print("^1Workbench " .. workbenchId .. " ist kaputt gegangen! (Würfel: " .. roll .. " <= " .. breakChance .. ")^7")
            end
            
            -- In Datenbank aktualisieren
            UpdateWorkbenchInDB(workbenchId, {
                uses_count = workbench.uses,
                is_broken = true
            })
            
            return false -- Workbench ist jetzt kaputt
        end
    end
    
    -- In Datenbank aktualisieren (nicht kaputt)
    UpdateWorkbenchInDB(workbenchId, {uses_count = workbench.uses})
    
    return true -- Workbench funktioniert noch
end

-- Event: Spieler lernt ein Rezept
RegisterNetEvent('crafting:server:LearnRecipe')
AddEventHandler('crafting:server:LearnRecipe', function(recipeName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    local identifier = xPlayer.identifier
    
    if not identifier then
        return
    end
    
    -- Überprüfen, ob das Rezept existiert
    if not Config.Recipes[recipeName] then 
        SendNotification(src, "Dieses Rezept existiert nicht.", "error")
        return 
    end
    
    -- Rezept in der Datenbank speichern
    MySQL.Async.execute('INSERT IGNORE INTO player_recipes (identifier, recipe, has_crafted) VALUES (@identifier, @recipe, 0)', {
        ['@identifier'] = identifier,
        ['@recipe'] = recipeName
    }, function(rowsChanged)
        if rowsChanged > 0 then
            -- Dem Spieler mitteilen, dass er ein neues Rezept gelernt hat
            TriggerClientEvent('crafting:client:RecipeLearned', src, recipeName)
            if Config.Debug then
                print("^3Spieler " .. src .. " hat das Rezept '" .. recipeName .. "' erlernt^7")
            end
        else
            -- Spieler hat das Rezept bereits
            SendNotification(src, "Du kennst dieses Rezept bereits.", "error")
        end
    end)
end)

-- Event: Crafting abschließen (erweitert für Workbench-Haltbarkeit)
RegisterNetEvent('crafting:server:FinishCrafting')
AddEventHandler('crafting:server:FinishCrafting', function(recipeName, entityNetIdOrWorkbenchId)
    local src = source
    local recipe = Config.Recipes[recipeName]
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not recipe then 
        SendNotification(src, "Dieses Rezept existiert nicht.", "error")
        return 
    end
    
    -- Prüfe Workbench-Haltbarkeit, falls eine Workbench-ID übergeben wurde
    if entityNetIdOrWorkbenchId then
        local workbenchId = entityNetIdOrWorkbenchId
        
        -- Nur Haltbarkeitssystem verwenden, wenn eine gültige workbenchId gefunden wurde
        if workbenchUsage[workbenchId] then
            local workbenchStillWorking = UseWorkbench(workbenchId)
            
            if not workbenchStillWorking then
                -- Crafting trotzdem erfolgreich, aber Workbench ist kaputt
                SendNotification(src, "Die Werkbank ist während der Herstellung kaputt gegangen!", "warning")
            end
        elseif Config.Debug then
            print("^3[CRAFTING] Werkbank " .. tostring(workbenchId) .. " nicht im Cache - Crafting ohne Haltbarkeitssystem^7")
        end
    end
    
    -- Zutaten entfernen
    local hasAllItems = true
    for _, ingredient in ipairs(recipe.ingredients) do
        if not RemovePlayerItem(src, ingredient.item, ingredient.amount) then
            hasAllItems = false
            break
        end
    end
    
    -- Wenn alle Zutaten entfernt wurden, das Ergebnis hinzufügen
    if hasAllItems then
        AddPlayerItem(src, recipe.output.item, recipe.output.amount)
        
        -- Markiere das Rezept als gecraftet
        MySQL.Async.execute('UPDATE player_recipes SET has_crafted = 1 WHERE identifier = @identifier AND recipe = @recipe', {
            ['@identifier'] = xPlayer.identifier,
            ['@recipe'] = recipeName
        }, function()
            if Config.Debug then
                print("^3Spieler " .. src .. " hat das Rezept '" .. recipeName .. "' zum ersten Mal gecraftet^7")
            end
            -- Aktualisiere auch die Client-seitigen gecrafteten Rezepte
            TriggerClientEvent('crafting:client:RecipeCrafted', src, recipeName)
        end)
        
        -- Benachrichtigung senden
        TriggerClientEvent('crafting:client:CraftingSuccess', src, recipeName)
        
        if Config.Debug then
            print("^3Spieler " .. src .. " hat " .. recipe.output.amount .. "x " .. recipe.output.item .. " hergestellt^7")
        end
    else
        -- Wenn etwas schief gelaufen ist, Fehlermeldung senden
        TriggerClientEvent('crafting:client:CraftingFailed', src, "Nicht genügend Materialien")
    end
end)

-- Event: Rezept als gecraftet markieren (vom Client-Menu aus)
RegisterNetEvent('crafting:server:MarkRecipeAsCrafted')
AddEventHandler('crafting:server:MarkRecipeAsCrafted', function(recipeName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    local identifier = xPlayer.identifier
    
    if not identifier then return end
    
    -- Überprüfen, ob das Rezept existiert
    if not Config.Recipes[recipeName] then 
        SendNotification(src, "Dieses Rezept existiert nicht.", "error")
        return 
    end
    
    -- Rezept als gecraftet markieren
    MySQL.Async.execute('UPDATE player_recipes SET has_crafted = 1 WHERE identifier = @identifier AND recipe = @recipe', {
        ['@identifier'] = identifier,
        ['@recipe'] = recipeName
    }, function(rowsChanged)
        if rowsChanged > 0 then
            -- Dem Spieler mitteilen, dass er ein Rezept als gecraftet markiert hat
            TriggerClientEvent('crafting:client:RecipeCrafted', src, recipeName)
            if Config.Debug then
                print("^3Spieler " .. src .. " hat das Rezept '" .. recipeName .. "' als gecraftet markiert^7")
            end
            
            -- Fordert die aktualisierten Rezepte an
            TriggerEvent('crafting:server:RequestRecipes', src)
        end
    end)
end)

-- Event: Rezeptbuch anwenden (für Items, die Rezepte lehren)
RegisterNetEvent('crafting:server:UseRecipeBook')
AddEventHandler('crafting:server:UseRecipeBook', function(itemName)
    local src = source
    local recipeToLearn = nil
    
    -- Rezept basierend auf dem Item-Namen zuordnen (kann in der Konfiguration definiert werden)
    -- Hier ein einfaches Beispiel: Item "rezeptbuch_handy" lehrt das Rezept "handy"
    if string.find(itemName, "rezeptbuch_") then
        recipeToLearn = string.sub(itemName, 12) -- Entferne "rezeptbuch_"
        
        -- Prüfen, ob das Rezept existiert
        if Config.Recipes[recipeToLearn] then
            -- Item entfernen
            if RemovePlayerItem(src, itemName, 1) then
                -- Rezept lernen
                TriggerEvent('crafting:server:LearnRecipe', src, recipeToLearn)
            end
        else
            SendNotification(src, "Unbekanntes Rezept im Buch.", "error")
        end
    end
end)

-- Admin-Befehl: Workbench reparieren
RegisterCommand('repairworkbench', function(source, args, rawCommand)
    local workbenchId = args[1]
    
    -- Nur für Admins
    if source > 0 then  -- Spieler-Befehl
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer.getGroup() == 'admin' then return end
    end
    
    if not workbenchId then
        if source > 0 then
            SendNotification(source, "Verwendung: /repairworkbench [workbenchId]", "error")
        else
            if Config.Debug then
                print("Verwendung: repairworkbench [workbenchId]")
            end
        end
        return
    end
    
    -- Workbench reparieren
    if workbenchUsage[workbenchId] then
        workbenchUsage[workbenchId].broken = false
        workbenchUsage[workbenchId].uses = 0
        
        -- In Datenbank aktualisieren
        UpdateWorkbenchInDB(workbenchId, {uses_count = 0, is_broken = false})
        
        if source > 0 then
            SendNotification(source, "Workbench " .. workbenchId .. " wurde repariert.", "success")
        else
            if Config.Debug then
                print("Workbench " .. workbenchId .. " wurde repariert.")
            end
        end
    else
        if source > 0 then
            SendNotification(source, "Workbench nicht gefunden.", "error")
        else
            if Config.Debug then
                print("Workbench nicht gefunden.")
            end
        end
    end
end, true)

-- Admin-Befehl: Workbench-Status anzeigen
RegisterCommand('workbenchstatus', function(source, args, rawCommand)
    local workbenchId = args[1]
    
    -- Nur für Admins
    if source > 0 then  -- Spieler-Befehl
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer.getGroup() == 'admin' then return end
    end
    
    if not workbenchId then
        if source > 0 then
            SendNotification(source, "Verwendung: /workbenchstatus [workbenchId]", "error")
        else
            if Config.Debug then
                print("Verwendung: workbenchstatus [workbenchId]")
            end
        end
        return
    end
    
    -- Workbench-Status anzeigen
    if workbenchUsage[workbenchId] then
        local status = workbenchUsage[workbenchId]
        local statusText = "Workbench " .. workbenchId .. ": " .. status.uses .. " Nutzungen, Level " .. status.level .. ", " .. (status.broken and "KAPUTT" or "FUNKTIONSFÄHIG")
        
        if source > 0 then
            SendNotification(source, statusText, "info")
        else
            if Config.Debug then
                print(statusText)
            end
        end
    else
        if source > 0 then
            SendNotification(source, "Workbench nicht gefunden.", "error")
        else
            if Config.Debug then
                print("Workbench nicht gefunden.")
            end
        end
    end
end, true)

-- Item zum Spielerinventar hinzufügen
function AddPlayerItem(source, item, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        xPlayer.addInventoryItem(item, amount)
        return true
    end
    return false
end

-- Item aus dem Spielerinventar entfernen
function RemovePlayerItem(source, item, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local inventoryItem = xPlayer.getInventoryItem(item)
        -- tgiann-inventory verwendet 'amount'
        local itemCount = inventoryItem.amount
        if itemCount >= amount then
            xPlayer.removeInventoryItem(item, amount)
            return true
        end
    end
    return false
end

-- Spieler-Identifier abrufen
function GetPlayerIdentifier(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        return xPlayer.identifier
    end
    return nil
end

-- Benachrichtigung an Spieler senden
function SendNotification(source, message, type)
    if not type then type = "info" end
    
    -- DarkRoses_Notify verwenden, wenn verfügbar
    if GetResourceState('DarkRoses_Notify') == 'started' then
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Crafting", message, type, 5000)
    else
        -- Fallback auf ESX Notification
        TriggerClientEvent('esx:showNotification', source, message)
    end
end

-- Export-Funktionen für andere Ressourcen
exports('LearnRecipe', function(source, recipeName)
    if source and recipeName then
        local identifier = GetPlayerIdentifier(source)
        if identifier then
            -- Überprüfen, ob das Rezept existiert
            if not Config.Recipes[recipeName] then 
                SendNotification(source, "Dieses Rezept existiert nicht.", "error")
                return false
            end
            
            -- Rezept in der Datenbank speichern
            MySQL.Async.execute('INSERT IGNORE INTO player_recipes (identifier, recipe, has_crafted) VALUES (@identifier, @recipe, 0)', {
                ['@identifier'] = identifier,
                ['@recipe'] = recipeName
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    -- Dem Spieler mitteilen, dass er ein neues Rezept gelernt hat
                    TriggerClientEvent('crafting:client:RecipeLearned', source, recipeName)
                    if Config.Debug then
                        print("^3Spieler " .. source .. " hat das Rezept '" .. recipeName .. "' durch Export erlernt^7")
                    end
                    return true
                else
                    -- Spieler hat das Rezept bereits
                    if Config.Debug then
                        print("^3Spieler " .. source .. " kennt das Rezept '" .. recipeName .. "' bereits^7")
                    end
                    return false
                end
            end)
        end
    end
    return false
end)

exports('GetPlayerRecipes', function(source)
    local identifier = GetPlayerIdentifier(source)
    local recipes = {}
    
    if identifier then
        -- Synchron abrufen für Export-Funktion
        local result = MySQL.Sync.fetchAll('SELECT recipe, has_crafted FROM player_recipes WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        })
        
        local recipes = {
            learned = {},
            crafted = {}
        }
        
        for i=1, #result do
            table.insert(recipes.learned, result[i].recipe)
            if result[i].has_crafted == 1 then
                table.insert(recipes.crafted, result[i].recipe)
            end
        end
        
        return recipes
    end
    
    return { learned = {}, crafted = {} }
end)

-- Export: Workbench reparieren
exports('RepairWorkbench', function(workbenchId)
    if workbenchUsage[workbenchId] then
        workbenchUsage[workbenchId].broken = false
        workbenchUsage[workbenchId].uses = 0
        
        -- In Datenbank aktualisieren
        UpdateWorkbenchInDB(workbenchId, {uses_count = 0, is_broken = false})
        
        return true
    end
    return false
end)

-- Export: Workbench-Status abrufen
exports('GetWorkbenchStatus', function(workbenchId)
    if workbenchUsage[workbenchId] then
        local status = workbenchUsage[workbenchId]
        local level = status.level or 1
        local levelBenefit = Config.UpgradeSystem.levelBenefits[level]
        local maxFreeCrafts = levelBenefit and levelBenefit.maxFreeCrafts or Config.WorkbenchDurability.maxFreeCrafts
        
        return {
            uses = status.uses,
            broken = status.broken,
            level = level,
            maxFreeCrafts = maxFreeCrafts,
            entityNetId = status.entityNetId
        }
    end
    return nil
end)

-- Export: Item zum Inventar hinzufügen
exports('AddItem', function(source, item, amount)
    return AddPlayerItem(source, item, amount)
end)

-- Export: Item aus dem Inventar entfernen
exports('RemoveItem', function(source, item, amount)
    return RemovePlayerItem(source, item, amount)
end)

-- Export: Materialien prüfen ohne sie zu entfernen
exports('HasMaterials', function(source, ingredients)
    if not source or not ingredients then return false end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    
    for _, ingredient in pairs(ingredients) do
        local item = xPlayer.getInventoryItem(ingredient.item)
        -- tgiann-inventory verwendet 'amount'
        local itemCount = item and item.amount or 0
        if itemCount < ingredient.amount then
            return false
        end
    end
    return true
end)

-- ESX Callback: Inventar abrufen
ESX.RegisterServerCallback('crafting:server:getPlayerInventory', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    cb(xPlayer.inventory)
end)

-- ESX Callback: Zutaten prüfen (tgiann-inventory kompatibel)
ESX.RegisterServerCallback('crafting:server:checkIngredients', function(source, cb, ingredients)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        if Config.Debug then
            print("^1[CRAFTING SERVER] Kein xPlayer gefunden für Source: " .. source .. "^7")
        end
        cb(false, {})
        return
    end
    
    local hasAll = true
    local missingItems = {}
    
    if Config.Debug then
        print("^3[CRAFTING SERVER] Prüfe Zutaten für Spieler " .. source .. "^7")
    end
    
    for _, ingredient in ipairs(ingredients) do
        local item = xPlayer.getInventoryItem(ingredient.item)
        
        if not item then
            if Config.Debug then
                print("^1[CRAFTING SERVER] Item nicht gefunden: " .. ingredient.item .. "^7")
            end
            hasAll = false
            table.insert(missingItems, {item = ingredient.item, need = ingredient.amount, have = 0})
        else
            -- tgiann-inventory verwendet 'amount'
            local itemCount = item.amount or 0
            
            if Config.Debug then
                print("^3[CRAFTING SERVER] Item: " .. ingredient.item .. ", Required: " .. ingredient.amount .. ", Have: " .. itemCount .. "^7")
            end
            
            if itemCount < ingredient.amount then
                hasAll = false
                table.insert(missingItems, {item = ingredient.item, need = ingredient.amount, have = itemCount})
                if Config.Debug then
                    print("^1[CRAFTING SERVER] Nicht genug: " .. ingredient.item .. " (brauche " .. ingredient.amount .. ", habe " .. itemCount .. ")^7")
                end
            end
        end
    end
    
    if Config.Debug then
        if hasAll then
            print("^2[CRAFTING SERVER] Alle Zutaten vorhanden!^7")
        else
            print("^1[CRAFTING SERVER] Fehlende Items: " .. json.encode(missingItems) .. "^7")
        end
    end
    
    cb(hasAll, missingItems)
end)

-- Callback um zu prüfen, ob ein Spieler ein Rezept kennt
ESX.RegisterServerCallback('crafting:server:hasRecipe', function(source, cb, recipe)
    local identifier = GetPlayerIdentifier(source)
    
    MySQL.Async.fetchScalar('SELECT COUNT(*) FROM player_recipes WHERE identifier = @identifier AND recipe = @recipe', {
        ['@identifier'] = identifier,
        ['@recipe'] = recipe
    }, function(count)
        cb(count > 0)
    end)
end)

-- Callback um zu prüfen, ob ein Spieler ein Rezept bereits gecraftet hat
ESX.RegisterServerCallback('crafting:server:hasCraftedRecipe', function(source, cb, recipe)
    local identifier = GetPlayerIdentifier(source)
    
    MySQL.Async.fetchScalar('SELECT has_crafted FROM player_recipes WHERE identifier = @identifier AND recipe = @recipe', {
        ['@identifier'] = identifier,
        ['@recipe'] = recipe
    }, function(has_crafted)
        cb(has_crafted == 1)
    end)
end)

-- Callback um alle erlernten Rezepte eines Spielers zu bekommen
ESX.RegisterServerCallback('crafting:server:getPlayerRecipes', function(source, cb)
    local identifier = GetPlayerIdentifier(source)
    
    MySQL.Async.fetchAll('SELECT recipe, has_crafted FROM player_recipes WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(results)
        local recipes = {
            learned = {},
            crafted = {}
        }
        
        for i=1, #results do
            table.insert(recipes.learned, results[i].recipe)
            if results[i].has_crafted == 1 then
                table.insert(recipes.crafted, results[i].recipe)
            end
        end
        
        cb(recipes)
    end)
end)

-- Callback für Workbench-Status
ESX.RegisterServerCallback('crafting:server:getWorkbenchStatus', function(source, cb, workbenchId)
    if not workbenchId then
        if Config.Debug then
            print("^1[CRAFTING] getWorkbenchStatus: Keine workbench_id übergeben^7")
        end
        cb({ uses = 0, broken = false, level = 1, maxFreeCrafts = Config.WorkbenchDurability.maxFreeCrafts })
        return
    end
    
    if workbenchUsage[workbenchId] then
        local status = workbenchUsage[workbenchId]
        local level = status.level or 1
        local levelBenefit = Config.UpgradeSystem.levelBenefits[level]
        local maxFreeCrafts = levelBenefit and levelBenefit.maxFreeCrafts or Config.WorkbenchDurability.maxFreeCrafts
        
        cb({
            uses = status.uses,
            broken = status.broken,
            level = level,
            maxFreeCrafts = maxFreeCrafts
        })
    else
        -- Von Datenbank laden, falls nicht im Cache
        MySQL.Async.fetchAll('SELECT uses_count, is_broken, level FROM placed_workbenches WHERE (object_id = @workbenchId OR unique_id = @workbenchId) AND is_active = 1', {
            ['@workbenchId'] = workbenchId
        }, function(results)
            if results and #results > 0 then
                local result = results[1]
                local level = result.level or 1
                workbenchUsage[workbenchId] = {
                    uses = result.uses_count,
                    broken = result.is_broken == 1,
                    level = level
                }
                
                local levelBenefit = Config.UpgradeSystem.levelBenefits[level]
                local maxFreeCrafts = levelBenefit and levelBenefit.maxFreeCrafts or Config.WorkbenchDurability.maxFreeCrafts
                
                cb({
                    uses = result.uses_count,
                    broken = result.is_broken == 1,
                    level = level,
                    maxFreeCrafts = maxFreeCrafts
                })
            else
                if Config.Debug then
                    print("^1[CRAFTING] getWorkbenchStatus: Werkbank " .. tostring(workbenchId) .. " nicht in Datenbank gefunden^7")
                end
                cb({ uses = 0, broken = false, level = 1, maxFreeCrafts = Config.WorkbenchDurability.maxFreeCrafts })
            end
        end)
    end
end)

-- Callback: Prüfen ob Spieler ein Item hat
ESX.RegisterServerCallback('crafting:server:hasItem', function(source, cb, itemName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false, 0)
        return
    end
    
    local item = xPlayer.getInventoryItem(itemName)
    if item then
        local itemCount = item.amount or 0
        cb(itemCount > 0, itemCount)
    else
        cb(false, 0)
    end
end)

-- Admin-Befehle (falls Admins Rezepte für Spieler freischalten möchten) 
RegisterCommand('giverecipe', function(source, args, rawCommand)
    local targetId = tonumber(args[1])
    local recipeName = args[2]
    
    -- Nur für Admins
    if source > 0 then  -- Spieler-Befehl
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer.getGroup() == 'admin' then return end
    end
    
    if not targetId or not recipeName then
        if source > 0 then -- Spieler-Befehl
            SendNotification(source, "Verwendung: /giverecipe [spielerId] [rezeptName]", "error")
        else -- Server-Konsole
            if Config.Debug then
                print("Verwendung: giverecipe [spielerId] [rezeptName]")
            end
        end
        return
    end
    
    -- Überprüfen, ob das Rezept existiert
    if not Config.Recipes[recipeName] then
        if source > 0 then -- Spieler-Befehl
            SendNotification(source, "Dieses Rezept existiert nicht.", "error")
        else -- Server-Konsole
            if Config.Debug then
                print("Dieses Rezept existiert nicht.")
            end
        end
        return
    end
    
    -- Rezept dem Spieler beibringen
    exports['DarkRoses_Crafting']:LearnRecipe(targetId, recipeName)
    
    -- Benachrichtigung
    if source > 0 then -- Spieler-Befehl
        SendNotification(source, "Rezept " .. recipeName .. " wurde Spieler " .. targetId .. " beigebracht.", "success")
    else -- Server-Konsole
        if Config.Debug then
            print("Rezept " .. recipeName .. " wurde Spieler " .. targetId .. " beigebracht.")
        end
    end
end, true)  -- Restricted command

-- Befehl zum Entfernen eines Rezepts
RegisterCommand('removerecipe', function(source, args, rawCommand)
    local targetId = tonumber(args[1])
    local recipeName = args[2]
    
    -- Nur für Admins
    if source > 0 then  -- Spieler-Befehl
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer.getGroup() == 'admin' then return end
    end
    
    if not targetId or not recipeName then
        if source > 0 then -- Spieler-Befehl
            SendNotification(source, "Verwendung: /removerecipe [spielerId] [rezeptName]", "error")
        else -- Server-Konsole
            if Config.Debug then
                print("Verwendung: removerecipe [spielerId] [rezeptName]")
            end
        end
        return
    end
    
    -- Identifier des Zielspielers bekommen
    local identifier = nil
    local xPlayer = ESX.GetPlayerFromId(targetId)
    if xPlayer then
        identifier = xPlayer.identifier
    end
    
    if not identifier then
        if source > 0 then -- Spieler-Befehl
            SendNotification(source, "Spieler nicht gefunden.", "error")
        else -- Server-Konsole
            if Config.Debug then
                print("Spieler nicht gefunden.")
            end
        end
        return
    end
    
    -- Rezept aus der Datenbank entfernen
    MySQL.Async.execute('DELETE FROM player_recipes WHERE identifier = @identifier AND recipe = @recipe', {
        ['@identifier'] = identifier,
        ['@recipe'] = recipeName
    }, function(rowsChanged)
        if rowsChanged > 0 then
            -- Benachrichtigung
            if source > 0 then -- Spieler-Befehl
                SendNotification(source, "Rezept " .. recipeName .. " wurde von Spieler " .. targetId .. " entfernt.", "success")
            else -- Server-Konsole
                if Config.Debug then
                    print("Rezept " .. recipeName .. " wurde von Spieler " .. targetId .. " entfernt.")
                end
            end
            
            -- Rezepte des Spielers aktualisieren
            TriggerEvent('crafting:server:RequestRecipes', targetId)
        else
            -- Spieler hat das Rezept nicht
            if source > 0 then -- Spieler-Befehl
                SendNotification(source, "Spieler " .. targetId .. " kennt dieses Rezept nicht.", "error")
            else -- Server-Konsole
                if Config.Debug then
                    print("Spieler " .. targetId .. " kennt dieses Rezept nicht.")
                end
            end
        end
    end)
end, true)  -- Restricted command

RegisterServerEvent('removeRecipeItem')
AddEventHandler('removeRecipeItem', function(recipeName)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    local inventoryItem = xPlayer.getInventoryItem(recipeName)
    -- tgiann-inventory verwendet 'amount'
    local itemCount = inventoryItem and inventoryItem.amount or 0
    
    -- Überprüfe, ob der Spieler das Item hat (optional)
    if itemCount > 0 then
        -- Entferne ein Stück des Items
        xPlayer.removeInventoryItem(recipeName, 1)
    end
end)

RegisterServerEvent('removeRandomRecipeItem')
AddEventHandler('removeRandomRecipeItem', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    
    local inventoryItem = xPlayer.getInventoryItem('random_rezepte_erlernen')
    -- tgiann-inventory verwendet 'amount'
    local itemCount = inventoryItem and inventoryItem.amount or 0
    
    -- Überprüfe, ob der Spieler das Item hat (optional)
    if itemCount > 0 then
        -- Entferne ein Stück des Items
        xPlayer.removeInventoryItem('random_rezepte_erlernen', 1)
    end
end)

-- Event: Prop wurde erfolgreich platziert, entferne Item aus Inventar
RegisterNetEvent('crafting:server:propPlaced')
AddEventHandler('crafting:server:propPlaced', function(itemName, slot, placeData)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    -- Prüfe ob Item in Config existiert
    if not Config.PlaceableProps[itemName] then
        if Config.Debug then
            print("^1[CRAFTING ERROR] Ungültiges Item: " .. itemName .. "^7")
        end
        return
    end
    
    -- Prüfe ob Spieler das Item hat
    local inventoryItem = xPlayer.getInventoryItem(itemName)
    local itemCount = inventoryItem and inventoryItem.amount or 0
    
    if itemCount > 0 then
        -- Entferne das Item
        xPlayer.removeInventoryItem(itemName, 1)
        
        if Config.Debug then
            print("^2[CRAFTING] Item entfernt: " .. itemName .. " von Spieler " .. src .. "^7")
            if placeData and placeData.objectId then
                print("^3[CRAFTING] ObjectId: " .. placeData.objectId .. "^7")
            else
                print("^1[CRAFTING] WARNUNG: Keine ObjectId vom MapBuilder!^7")
            end
        end
        
        SendNotification(src, Config.PlaceableProps[itemName].label .. " wurde platziert!", "success")
        
        -- Speichere platzierte Werkbank in Datenbank ohne Metadaten
        if placeData then
            local uniqueId = 'workbench_' .. os.time() .. '_' .. src
            local objectId = placeData.objectId  -- Kann NULL sein, das ist OK für INT-Spalten
            
            -- Cache-Key: Verwende uniqueId wenn keine objectId vorhanden
            local cacheKey = objectId or uniqueId
            
            -- Speichere placed_workbenches MIT Haltbarkeitsdaten
            MySQL.Async.execute('INSERT INTO placed_workbenches (unique_id, workbench_type, owner_identifier, coords, heading, object_id, uses_count, is_broken, level) VALUES (@uniqueId, @type, @owner, @coords, @heading, @objectId, @uses, @broken, @level)', {
                ['@uniqueId'] = uniqueId,
                ['@type'] = itemName,
                ['@owner'] = xPlayer.identifier,
                ['@coords'] = json.encode(placeData.position),
                ['@heading'] = placeData.rotation and placeData.rotation.z or 0.0,
                ['@objectId'] = objectId,  -- NULL ist erlaubt für INT-Spalten
                ['@uses'] = 0,  -- Startet bei 0 Uses
                ['@broken'] = 0,  -- Nicht kaputt
                ['@level'] = 1  -- Level 1
            }, function(rowsChanged)
                if Config.Debug then
                    print("^2[CRAFTING] Werkbank in placed_workbenches gespeichert (ID: " .. uniqueId .. ", ObjectId: " .. tostring(objectId or "NULL") .. ", Level: 1)^7")
                end
                
                -- Speichere platzierte Werkbank im Cache
                placedWorkbenches[cacheKey] = {
                    unique_id = uniqueId,
                    workbench_type = itemName,
                    owner = xPlayer.identifier,
                    coords = placeData.position,
                    heading = placeData.rotation and placeData.rotation.z or 0.0,
                    object_id = objectId,
                    cache_key = cacheKey
                }
                
                -- Speichere in workbenchUsage Cache
                local workbenchId = cacheKey
                workbenchUsage[workbenchId] = {
                    uses = 0,
                    broken = false,
                    level = 1
                }
                
                -- Benachrichtige alle Clients über neue platzierte Werkbank
                TriggerClientEvent('crafting:client:WorkbenchPlaced', -1, cacheKey, placedWorkbenches[cacheKey])
            end)
        else
            if Config.Debug then
                print("^1[CRAFTING ERROR] Keine placeData vom Client empfangen!^7")
            end
        end
    else
        SendNotification(src, "Du hast dieses Item nicht mehr!", "error")
    end
end)

-- RegisterWorkbenchEntity Event wurde entfernt - nicht mehr benötigt, da wir nur object_id verwenden

-- Funktion: Werkbank als kaputt markieren und aus Welt löschen
function BreakWorkbench(uniqueId, reason)
    if not uniqueId then return false end
    
    -- Hole ObjectId aus Datenbank
    MySQL.Async.fetchScalar('SELECT object_id FROM placed_workbenches WHERE unique_id = @uniqueId', {
        ['@uniqueId'] = uniqueId
    }, function(objectId)
        -- Markiere als inaktiv in Datenbank
        MySQL.Async.execute('UPDATE placed_workbenches SET is_active = 0, removed_at = NOW() WHERE unique_id = @uniqueId', {
            ['@uniqueId'] = uniqueId
        })
        
        -- Wenn ObjectId vorhanden, lösche über MapBuilder
        if objectId then
            -- Sende an alle Clients (oder nur in Reichweite)
            TriggerClientEvent('crafting:client:deleteWorkbench', -1, objectId)
            
            if Config.Debug then
                print("^1[CRAFTING] Werkbank " .. uniqueId .. " ist kaputt gegangen! ObjectId " .. objectId .. " wird gelöscht.^7")
                if reason then
                    print("^1Grund: " .. reason .. "^7")
                end
            end
        else
            -- Keine ObjectId vorhanden - manuelles Löschen erforderlich
            if Config.Debug then
                print("^1[CRAFTING] Werkbank " .. uniqueId .. " ist kaputt gegangen! Keine ObjectId - kann nicht automatisch gelöscht werden.^7")
                if reason then
                    print("^1Grund: " .. reason .. "^7")
                end
            end
        end
        
        -- Entferne aus Cache (unabhängig von ObjectId)
        local cacheKey = objectId or uniqueId
        if placedWorkbenches[cacheKey] then
            placedWorkbenches[cacheKey] = nil
        end
        
        return true
    end)
end

-- Export: Werkbank kaputt machen
exports('BreakWorkbench', BreakWorkbench)

-- Event: Werkbank reparieren
RegisterNetEvent('crafting:server:RepairWorkbench')
AddEventHandler('crafting:server:RepairWorkbench', function(workbenchId, itemName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    if not Config.RepairSystem.enabled then
        SendNotification(src, "Reparatur-System ist deaktiviert", "error")
        return
    end
    
    local repairData = Config.RepairSystem.repairItems[itemName]
    if not repairData then
        SendNotification(src, "Ungültiges Reparatur-Item", "error")
        return
    end
    
    -- Prüfe ob Spieler das Item hat
    local item = xPlayer.getInventoryItem(itemName)
    local itemCount = item and item.amount or 0
    
    if itemCount < 1 then
        SendNotification(src, "Du hast kein " .. itemName, "error")
        return
    end
    
    -- Prüfe ob Workbench existiert
    if not workbenchUsage[workbenchId] then
        SendNotification(src, "Werkbank nicht gefunden", "error")
        return
    end
    
    local workbench = workbenchUsage[workbenchId]
    
    -- Item verbrauchen
    if repairData.consumeItem then
        xPlayer.removeInventoryItem(itemName, 1)
    end
    
    -- Repariere Werkbank
    workbench.broken = false
    workbench.uses = math.max(0, workbench.uses - repairData.repairAmount)
    
    -- In Datenbank aktualisieren
    UpdateWorkbenchInDB(workbenchId, {uses_count = workbench.uses, is_broken = false})
    
    SendNotification(src, "Werkbank erfolgreich repariert!", "success")
    
    if Config.Debug then
        print("^2[CRAFTING] Werkbank " .. workbenchId .. " wurde von Spieler " .. src .. " repariert^7")
    end
end)

-- Event: Werkbank upgraden
RegisterNetEvent('crafting:server:UpgradeWorkbench')
AddEventHandler('crafting:server:UpgradeWorkbench', function(workbenchId, targetLevel)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    if not Config.UpgradeSystem.enabled then
        SendNotification(src, "Upgrade-System ist deaktiviert", "error")
        return
    end
    
    local upgradeReq = Config.UpgradeSystem.upgradeRequirements[targetLevel]
    if not upgradeReq then
        SendNotification(src, "Ungültiges Upgrade-Level", "error")
        return
    end
    
    -- Prüfe ob Workbench existiert
    if not workbenchUsage[workbenchId] then
        SendNotification(src, "Werkbank nicht gefunden", "error")
        return
    end
    
    local workbench = workbenchUsage[workbenchId]
    local currentLevel = workbench.level or 1
    
    -- Prüfe ob Upgrade möglich ist
    if currentLevel >= targetLevel then
        SendNotification(src, "Werkbank ist bereits auf diesem Level oder höher", "error")
        return
    end
    
    if targetLevel ~= currentLevel + 1 then
        SendNotification(src, "Du kannst nur ein Level auf einmal upgraden", "error")
        return
    end
    
    -- Prüfe alle benötigten Items
    local hasAllItems = true
    for _, itemReq in ipairs(upgradeReq.items) do
        local item = xPlayer.getInventoryItem(itemReq.item)
        local itemCount = item and item.amount or 0
        
        if itemCount < itemReq.amount then
            hasAllItems = false
            SendNotification(src, "Nicht genug " .. itemReq.item, "error")
            break
        end
    end
    
    if not hasAllItems then
        return
    end
    
    -- Prüfe Geld
    if upgradeReq.cost > 0 then
        if xPlayer.getMoney() < upgradeReq.cost then
            SendNotification(src, "Nicht genug Geld! Benötigt: $" .. upgradeReq.cost, "error")
            return
        end
    end
    
    -- Entferne Items
    for _, itemReq in ipairs(upgradeReq.items) do
        xPlayer.removeInventoryItem(itemReq.item, itemReq.amount)
    end
    
    -- Entferne Geld
    if upgradeReq.cost > 0 then
        xPlayer.removeMoney(upgradeReq.cost)
    end
    
    -- Upgrade durchführen
    workbench.level = targetLevel
    workbench.uses = 0  -- Nutzungen zurücksetzen bei Upgrade
    workbench.broken = false  -- Repariere auch gleichzeitig
    
    -- In Datenbank aktualisieren
    UpdateWorkbenchInDB(workbenchId, {level = targetLevel, uses_count = 0, is_broken = false})
    
    local levelBenefit = Config.UpgradeSystem.levelBenefits[targetLevel]
    SendNotification(src, "Werkbank erfolgreich auf " .. levelBenefit.label .. " verbessert!", "success")
    
    if Config.Debug then
        print("^2[CRAFTING] Werkbank " .. workbenchId .. " wurde von Spieler " .. src .. " auf Level " .. targetLevel .. " verbessert^7")
    end
end)