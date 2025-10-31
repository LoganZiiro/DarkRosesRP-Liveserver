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
local workbenchUsage = {} -- [netId] = { uses = 0, broken = false }

-- SQL-Initialisierung (führe dies beim Server-Start aus)
local function InitDatabase()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS player_recipes (
            id INT AUTO_INCREMENT PRIMARY KEY,
            identifier VARCHAR(50) NOT NULL,
            recipe VARCHAR(50) NOT NULL,
            learned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            has_crafted TINYINT(1) NOT NULL DEFAULT 0,
            UNIQUE(identifier, recipe)
        )
    ]], {}, function(rowsChanged)
        if Config.Debug then
            print("^2Rezept-Datenbank initialisiert^7")
        end
    end)
    
    -- Workbench-Tabelle für persistente Haltbarkeit
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS workbench_durability (
            id INT AUTO_INCREMENT PRIMARY KEY,
            entity_net_id INT NOT NULL,
            uses_count INT DEFAULT 0,
            is_broken TINYINT(1) DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            UNIQUE(entity_net_id)
        )
    ]], {}, function(rowsChanged)
        if Config.Debug then
            print("^2Workbench-Haltbarkeitsdatenbank initialisiert^7")
        end
    end)
end

-- Server initialisieren
AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    InitDatabase()
    
    -- Workbench-Daten aus Datenbank laden
    MySQL.Async.fetchAll('SELECT entity_net_id, uses_count, is_broken FROM workbench_durability', {}, function(results)
        for _, row in ipairs(results) do
            workbenchUsage[row.entity_net_id] = {
                uses = row.uses_count,
                broken = row.is_broken == 1
            }
        end
        if Config.Debug then
            print("^2" .. #results .. " Workbench-Datensätze aus Datenbank geladen^7")
        end
    end)
    
    print("^2" .. resourceName .. " Craftingsystem mit Haltbarkeitssystem gestartet^7")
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

-- Event: Prüfe Workbench-Status
RegisterNetEvent('crafting:server:CheckWorkbenchStatus')
AddEventHandler('crafting:server:CheckWorkbenchStatus', function(entityNetId, callback)
    local src = source
    
    -- Workbench-Status aus Cache oder Datenbank abrufen
    if workbenchUsage[entityNetId] then
        local status = workbenchUsage[entityNetId]
        if callback then
            callback(not status.broken, status.uses)
        end
    else
        -- Von Datenbank laden, falls nicht im Cache
        MySQL.Async.fetchScalar('SELECT is_broken FROM workbench_durability WHERE entity_net_id = @netId', {
            ['@netId'] = entityNetId
        }, function(isBroken)
            local isWorking = (isBroken == nil or isBroken == 0)
            if callback then
                callback(isWorking, 0)
            end
        end)
    end
end)

-- Workbench-Haltbarkeit initialisieren
function InitializeWorkbench(entityNetId)
    if not workbenchUsage[entityNetId] then
        workbenchUsage[entityNetId] = {
            uses = 0,
            broken = false
        }
        
        -- In Datenbank eintragen
        MySQL.Async.execute('INSERT INTO workbench_durability (entity_net_id, uses_count, is_broken) VALUES (@netId, 0, 0) ON DUPLICATE KEY UPDATE updated_at = CURRENT_TIMESTAMP', {
            ['@netId'] = entityNetId
        })
        
        if Config.Debug then
            print("^2Workbench " .. entityNetId .. " initialisiert^7")
        end
    end
end

-- Workbench-Nutzung erhöhen und Haltbarkeit prüfen
function UseWorkbench(entityNetId)
    InitializeWorkbench(entityNetId)
    
    local workbench = workbenchUsage[entityNetId]
    if workbench.broken then
        return false -- Workbench ist bereits kaputt
    end
    
    workbench.uses = workbench.uses + 1
    
    if Config.Debug then
        print("^3Workbench " .. entityNetId .. " wurde " .. workbench.uses .. " mal verwendet^7")
    end
    
    -- Haltbarkeitslogik
    local breakChance = 0
    if workbench.uses > Config.WorkbenchDurability.maxFreeCrafts then
        -- Nach 20 Nutzungen: 1% pro zusätzliche Nutzung
        breakChance = (workbench.uses - Config.WorkbenchDurability.maxFreeCrafts)
        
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
                print("^1Workbench " .. entityNetId .. " ist kaputt gegangen! (Würfel: " .. roll .. " <= " .. breakChance .. ")^7")
            end
            
            -- In Datenbank aktualisieren
            MySQL.Async.execute('UPDATE workbench_durability SET uses_count = @uses, is_broken = 1 WHERE entity_net_id = @netId', {
                ['@uses'] = workbench.uses,
                ['@netId'] = entityNetId
            })
            
            return false -- Workbench ist jetzt kaputt
        end
    end
    
    -- In Datenbank aktualisieren (nicht kaputt)
    MySQL.Async.execute('UPDATE workbench_durability SET uses_count = @uses WHERE entity_net_id = @netId', {
        ['@uses'] = workbench.uses,
        ['@netId'] = entityNetId
    })
    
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
AddEventHandler('crafting:server:FinishCrafting', function(recipeName, workbenchNetId)
    local src = source
    local recipe = Config.Recipes[recipeName]
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not recipe then 
        SendNotification(src, "Dieses Rezept existiert nicht.", "error")
        return 
    end
    
    -- Prüfe Workbench-Haltbarkeit, falls eine Workbench verwendet wird
    if workbenchNetId then
        local workbenchStillWorking = UseWorkbench(workbenchNetId)
        
        if not workbenchStillWorking then
            -- Workbench ist kaputt gegangen - informiere alle Clients in der Nähe
            TriggerClientEvent('crafting:client:WorkbenchBroken', -1, workbenchNetId)
            
            -- Crafting trotzdem erfolgreich, aber Workbench ist kaputt
            SendNotification(src, "Die Werkbank ist während der Herstellung kaputt gegangen!", "warning")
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
    local entityNetId = tonumber(args[1])
    
    -- Nur für Admins
    if source > 0 then  -- Spieler-Befehl
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer.getGroup() == 'admin' then return end
    end
    
    if not entityNetId then
        if source > 0 then
            SendNotification(source, "Verwendung: /repairworkbench [entityNetId]", "error")
        else
            print("Verwendung: repairworkbench [entityNetId]")
        end
        return
    end
    
    -- Workbench reparieren
    if workbenchUsage[entityNetId] then
        workbenchUsage[entityNetId].broken = false
        workbenchUsage[entityNetId].uses = 0
        
        -- In Datenbank aktualisieren
        MySQL.Async.execute('UPDATE workbench_durability SET uses_count = 0, is_broken = 0 WHERE entity_net_id = @netId', {
            ['@netId'] = entityNetId
        })
        
        if source > 0 then
            SendNotification(source, "Workbench " .. entityNetId .. " wurde repariert.", "success")
        else
            print("Workbench " .. entityNetId .. " wurde repariert.")
        end
    else
        if source > 0 then
            SendNotification(source, "Workbench nicht gefunden.", "error")
        else
            print("Workbench nicht gefunden.")
        end
    end
end, true)

-- Admin-Befehl: Workbench-Status anzeigen
RegisterCommand('workbenchstatus', function(source, args, rawCommand)
    local entityNetId = tonumber(args[1])
    
    -- Nur für Admins
    if source > 0 then  -- Spieler-Befehl
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer.getGroup() == 'admin' then return end
    end
    
    if not entityNetId then
        if source > 0 then
            SendNotification(source, "Verwendung: /workbenchstatus [entityNetId]", "error")
        else
            print("Verwendung: workbenchstatus [entityNetId]")
        end
        return
    end
    
    -- Workbench-Status anzeigen
    if workbenchUsage[entityNetId] then
        local status = workbenchUsage[entityNetId]
        local statusText = "Workbench " .. entityNetId .. ": " .. status.uses .. " Nutzungen, " .. (status.broken and "KAPUTT" or "FUNKTIONSFÄHIG")
        
        if source > 0 then
            SendNotification(source, statusText, "info")
        else
            print(statusText)
        end
    else
        if source > 0 then
            SendNotification(source, "Workbench nicht gefunden.", "error")
        else
            print("Workbench nicht gefunden.")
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
exports('RepairWorkbench', function(entityNetId)
    if workbenchUsage[entityNetId] then
        workbenchUsage[entityNetId].broken = false
        workbenchUsage[entityNetId].uses = 0
        
        -- In Datenbank aktualisieren
        MySQL.Async.execute('UPDATE workbench_durability SET uses_count = 0, is_broken = 0 WHERE entity_net_id = @netId', {
            ['@netId'] = entityNetId
        })
        
        return true
    end
    return false
end)

-- Export: Workbench-Status abrufen
exports('GetWorkbenchStatus', function(entityNetId)
    if workbenchUsage[entityNetId] then
        return {
            uses = workbenchUsage[entityNetId].uses,
            broken = workbenchUsage[entityNetId].broken,
            maxFreeCrafts = Config.WorkbenchDurability.maxFreeCrafts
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
ESX.RegisterServerCallback('crafting:server:getWorkbenchStatus', function(source, cb, entityNetId)
    if workbenchUsage[entityNetId] then
        cb(workbenchUsage[entityNetId])
    else
        -- Von Datenbank laden, falls nicht im Cache
        MySQL.Async.fetchAll('SELECT uses_count, is_broken FROM workbench_durability WHERE entity_net_id = @netId', {
            ['@netId'] = entityNetId
        }, function(results)
            if results and #results > 0 then
                local result = results[1]
                workbenchUsage[entityNetId] = {
                    uses = result.uses_count,
                    broken = result.is_broken == 1
                }
                cb(workbenchUsage[entityNetId])
            else
                cb({ uses = 0, broken = false })
            end
        end)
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
            print("Verwendung: giverecipe [spielerId] [rezeptName]")
        end
        return
    end
    
    -- Überprüfen, ob das Rezept existiert
    if not Config.Recipes[recipeName] then
        if source > 0 then -- Spieler-Befehl
            SendNotification(source, "Dieses Rezept existiert nicht.", "error")
        else -- Server-Konsole
            print("Dieses Rezept existiert nicht.")
        end
        return
    end
    
    -- Rezept dem Spieler beibringen
    exports['DarkRoses_Crafting']:LearnRecipe(targetId, recipeName)
    
    -- Benachrichtigung
    if source > 0 then -- Spieler-Befehl
        SendNotification(source, "Rezept " .. recipeName .. " wurde Spieler " .. targetId .. " beigebracht.", "success")
    else -- Server-Konsole
        print("Rezept " .. recipeName .. " wurde Spieler " .. targetId .. " beigebracht.")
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
            print("Verwendung: removerecipe [spielerId] [rezeptName]")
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
            print("Spieler nicht gefunden.")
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
                print("Rezept " .. recipeName .. " wurde von Spieler " .. targetId .. " entfernt.")
            end
            
            -- Rezepte des Spielers aktualisieren
            TriggerEvent('crafting:server:RequestRecipes', targetId)
        else
            -- Spieler hat das Rezept nicht
            if source > 0 then -- Spieler-Befehl
                SendNotification(source, "Spieler " .. targetId .. " kennt dieses Rezept nicht.", "error")
            else -- Server-Konsole
                print("Spieler " .. targetId .. " kennt dieses Rezept nicht.")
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