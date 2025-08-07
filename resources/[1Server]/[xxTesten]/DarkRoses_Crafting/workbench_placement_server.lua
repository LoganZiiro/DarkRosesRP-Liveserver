-- ====================================================
-- ======= Workbench Platzierungssystem - Server =======
-- ====================================================

local ESX = exports["es_extended"]:getSharedObject()

-- Event: Workbench platzieren (mit Debug-Output)
RegisterNetEvent('workbench:server:placeWorkbench')
AddEventHandler('workbench:server:placeWorkbench', function(placementData)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    print("^2[WORKBENCH SERVER DEBUG] Platzierungsanfrage von Spieler: " .. src .. "^7")
    print("^2[WORKBENCH SERVER DEBUG] Placement Data: " .. json.encode(placementData) .. "^7")
    
    if not xPlayer then 
        print("^1[WORKBENCH SERVER ERROR] Kein xPlayer für ID: " .. src .. "^7")
        return 
    end
    
    local workbenchType = placementData.type
    local workbenchConfig = Config.PlaceableWorkbenches[workbenchType]
    
    print("^2[WORKBENCH SERVER DEBUG] Workbench Type: " .. tostring(workbenchType) .. "^7")
    
    if not workbenchConfig then
        print("^1[WORKBENCH SERVER ERROR] Workbench-Config nicht gefunden für: " .. tostring(workbenchType) .. "^7")
        SendNotification(src, "Unbekannter Werkbank-Typ!", "error")
        return
    end
    
    print("^2[WORKBENCH SERVER DEBUG] Workbench Config: " .. json.encode(workbenchConfig) .. "^7")
    
    -- Prüfen ob Spieler das Item hat
    local itemName = workbenchConfig.itemName
    local item = xPlayer.getInventoryItem(itemName)
    
    print("^2[WORKBENCH SERVER DEBUG] Prüfe Item: " .. itemName .. "^7")
    print("^2[WORKBENCH SERVER DEBUG] Item im Inventar: " .. json.encode(item) .. "^7")
    
    if not item or item.count < 1 then
        print("^1[WORKBENCH SERVER ERROR] Spieler hat kein " .. itemName .. " im Inventar^7")
        SendNotification(src, "Du hast keine " .. workbenchConfig.label .. " im Inventar!", "error")
        return
    end
    
    -- Item-Metadaten für Haltbarkeit abrufen
    local itemData = placementData.itemData
    local durabilityData = {
        uses = 0,
        broken = false,
        maxUses = Config.WorkbenchDurability.maxFreeCrafts,
        totalUses = 0
    }
    
    -- Wenn Item bereits Haltbarkeitsdaten hat, diese verwenden
    if itemData and itemData.durability then
        durabilityData = itemData.durability
        print("^2[WORKBENCH SERVER DEBUG] Verwende existierende Haltbarkeitsdaten: " .. json.encode(durabilityData) .. "^7")
    else
        print("^2[WORKBENCH SERVER DEBUG] Verwende Standard-Haltbarkeitsdaten^7")
    end
    
    -- Unique ID für diese Workbench generieren
    local uniqueId = GenerateUniqueWorkbenchId()
    print("^2[WORKBENCH SERVER DEBUG] Generierte Unique ID: " .. uniqueId .. "^7")
    
    -- Item aus Inventar entfernen
    xPlayer.removeInventoryItem(itemName, 1)
    print("^2[WORKBENCH SERVER DEBUG] Item aus Inventar entfernt^7")
    
    -- Workbench-Daten für alle Clients
    local workbenchData = {
        type = workbenchType,
        coords = placementData.coords,
        heading = placementData.heading,
        durability = durabilityData,
        uniqueId = uniqueId,
        placedBy = xPlayer.identifier
    }
    
    print("^2[WORKBENCH SERVER DEBUG] Sende Workbench-Daten an alle Clients: " .. json.encode(workbenchData) .. "^7")
    
    -- Alle Clients in der Nähe benachrichtigen
    TriggerClientEvent('workbench:client:workbenchPlaced', -1, workbenchData)
    
    -- In globaler Workbench-Liste speichern
    if not GlobalWorkbenches then
        GlobalWorkbenches = {}
        print("^2[WORKBENCH SERVER DEBUG] GlobalWorkbenches initialisiert^7")
    end
    GlobalWorkbenches[uniqueId] = workbenchData
    
    -- In Datenbank speichern
    SaveWorkbenchToDatabase(workbenchData)
    
    print("^2[WORKBENCH SERVER DEBUG] Workbench " .. uniqueId .. " wurde von Spieler " .. src .. " erfolgreich platziert^7")
    SendNotification(src, workbenchConfig.label .. " wurde erfolgreich platziert!", "success")
end)

-- Event: Workbench einpacken
RegisterNetEvent('workbench:server:pickupWorkbench')
AddEventHandler('workbench:server:pickupWorkbench', function(pickupData)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local workbenchType = pickupData.type
    local workbenchConfig = Config.PlaceableWorkbenches[workbenchType]
    local uniqueId = pickupData.uniqueId
    
    if not workbenchConfig then
        SendNotification(src, "Unbekannter Werkbank-Typ!", "error")
        return
    end
    
    -- Workbench aus globaler Liste entfernen
    if GlobalWorkbenches and GlobalWorkbenches[uniqueId] then
        GlobalWorkbenches[uniqueId] = nil
    end
    
    -- Aus Datenbank entfernen
    RemoveWorkbenchFromDatabase(uniqueId)
    
    -- Item mit aktuellen Haltbarkeitsdaten zurück ins Inventar
    local itemName = workbenchConfig.itemName
    local durabilityData = pickupData.durability or { uses = 0, broken = false }
    
    -- Item-Metadaten für verschiedene Inventar-Systeme
    local itemMetadata = {
        durability = durabilityData,
        label = workbenchConfig.label,
        description = GenerateWorkbenchDescription(durabilityData)
    }
    
    -- Item mit Metadaten hinzufügen - verschiedene Methoden versuchen
    local success = false
    
    if GetResourceState('tgiann-inventory') == 'started' then
        -- Methode 1: AddItem mit Metadaten
        success = pcall(function()
            exports['tgiann-inventory']:AddItem(src, itemName, 1, itemMetadata)
        end)
        
        if not success then
            -- Methode 2: addItem
            success = pcall(function()
                exports['tgiann-inventory']:addItem(src, itemName, 1, itemMetadata)
            end)
        end
        
        if not success then
            -- Methode 3: SetItem
            success = pcall(function()
                exports['tgiann-inventory']:SetItem(src, itemName, 1, itemMetadata)
            end)
        end
        
        if not success then
            -- Methode 4: ESX Fallback mit Metadaten über ESX Bridge
            local inventoryItem = xPlayer.getInventoryItem(itemName)
            if inventoryItem then
                xPlayer.addInventoryItem(itemName, 1)
                -- Versuche Metadaten zu setzen wenn möglich
                pcall(function()
                    inventoryItem.metadata = itemMetadata
                end)
                success = true
            end
        end
        
        if Config.Debug then
            if success then
                print("^2[WORKBENCH] Item mit Metadaten erfolgreich hinzugefügt^7")
            else
                print("^3[WORKBENCH WARNING] Fallback auf Standard ESX addInventoryItem^7")
            end
        end
    end
    
    -- Fallback für andere Inventar-Systeme
    if not success then
        xPlayer.addInventoryItem(itemName, 1)
    end
    
    SendNotification(src, workbenchConfig.label .. " wurde eingepackt!", "success")
    
    if Config.Debug then
        print("^3[WORKBENCH] Workbench " .. uniqueId .. " wurde von Spieler " .. src .. " eingepackt^7")
    end
end)

-- Event: Workbench verwenden (Haltbarkeit aktualisieren)
RegisterNetEvent('workbench:server:useWorkbench')
AddEventHandler('workbench:server:useWorkbench', function(uniqueId, recipeName)
    local src = source
    
    if not GlobalWorkbenches or not GlobalWorkbenches[uniqueId] then
        SendNotification(src, "Workbench nicht gefunden!", "error")
        return
    end
    
    local workbench = GlobalWorkbenches[uniqueId]
    local recipe = Config.Recipes[recipeName]
    
    if workbench.durability.broken then
        SendNotification(src, "Diese Werkbank ist kaputt!", "error")
        return
    end
    
    -- Haltbarkeit aktualisieren
    local durabilityImpact = recipe and recipe.durabilityImpact or 1
    workbench.durability.uses = workbench.durability.uses + durabilityImpact
    workbench.durability.totalUses = workbench.durability.totalUses + durabilityImpact
    
    -- Bruch-Wahrscheinlichkeit berechnen
    local breakChance = 0
    if workbench.durability.uses > Config.WorkbenchDurability.maxFreeCrafts then
        breakChance = (workbench.durability.uses - Config.WorkbenchDurability.maxFreeCrafts) * Config.WorkbenchDurability.breakChancePerUse
    end
    
    -- Würfeln ob die Workbench kaputt geht
    local isBroken = false
    if breakChance > 0 then
        local roll = math.random(1, 100)
        if roll <= breakChance then
            workbench.durability.broken = true
            isBroken = true
            
            if Config.Debug then
                print("^1[WORKBENCH] Workbench " .. uniqueId .. " ist kaputt gegangen! (Würfel: " .. roll .. " <= " .. breakChance .. ")^7")
            end
        end
    end
    
    -- Clients über Änderung informieren
    TriggerClientEvent('workbench:client:updateWorkbenchData', -1, uniqueId, workbench.durability)
    
    if isBroken then
        TriggerClientEvent('workbench:client:workbenchBrokenPlaceable', -1, uniqueId)
    end
    
    -- Warnungen senden
    if Config.Notifications.workbenchWarnings.enabled and not isBroken then
        local usesLeft = Config.WorkbenchDurability.maxFreeCrafts - workbench.durability.uses
        
        if workbench.durability.uses == Config.Notifications.workbenchWarnings.warningAt then
            SendNotification(src, "Achtung: Die Werkbank wird bald verschleißen! (" .. usesLeft .. " Nutzungen verbleibend)", "warning")
        elseif workbench.durability.uses == Config.Notifications.workbenchWarnings.criticalAt then
            SendNotification(src, "WARNUNG: Die Werkbank ist stark abgenutzt! (" .. usesLeft .. " Nutzungen verbleibend)", "error")
        end
    end
    
    return not isBroken -- Gibt zurück ob die Workbench noch funktioniert
end)

-- FIX: Event für neue Spieler, um alle platzierten Workbenches zu erhalten
RegisterNetEvent('workbench:server:requestPlacedWorkbenches')
AddEventHandler('workbench:server:requestPlacedWorkbenches', function()
    local src = source
    
    if Config.Debug then
        print("^2[WORKBENCH DEBUG] Spieler " .. src .. " fordert platzierte Workbenches an^7")
    end
    
    -- Alle aktuell platzierten Workbenches an den neuen Spieler senden
    if GlobalWorkbenches then
        for uniqueId, workbenchData in pairs(GlobalWorkbenches) do
            TriggerClientEvent('workbench:client:workbenchPlaced', src, workbenchData)
            
            if Config.Debug then
                print("^2[WORKBENCH DEBUG] Sende Workbench " .. uniqueId .. " an Spieler " .. src .. "^7")
            end
        end
    end
end)

-- Unique ID für Workbench generieren
function GenerateUniqueWorkbenchId()
    return "wb_" .. os.time() .. "_" .. math.random(1000, 9999)
end

-- Beschreibung für Workbench basierend auf Haltbarkeit generieren
function GenerateWorkbenchDescription(durabilityData)
    local description = "Eine tragbare Werkbank zum Herstellen von Gegenständen."
    
    if durabilityData.broken then
        description = description .. "\n~r~KAPUTT - Muss repariert werden!~w~"
    else
        local usesLeft = math.max(0, Config.WorkbenchDurability.maxFreeCrafts - durabilityData.uses)
        if usesLeft <= 5 then
            description = description .. "\n~o~Stark abgenutzt (" .. usesLeft .. " Nutzungen verbleibend)~w~"
        elseif usesLeft <= 10 then
            description = description .. "\n~y~Leicht abgenutzt (" .. usesLeft .. " Nutzungen verbleibend)~w~"
        else
            description = description .. "\n~g~Guter Zustand (" .. usesLeft .. " Nutzungen verbleibend)~w~"
        end
    end
    
    description = description .. "\nGesamte Nutzungen: " .. (durabilityData.totalUses or 0)
    
    return description
end

-- Item-Verwendung für Workbench-Platzierung registrieren
function RegisterWorkbenchItems()
    -- Prüfen ob Config.PlaceableWorkbenches existiert
    if not Config.PlaceableWorkbenches then
        print("^1[WORKBENCH ERROR] Config.PlaceableWorkbenches ist nicht definiert! Stelle sicher, dass workbench_placement_config.lua geladen wird.^7")
        return
    end
    
    local registeredCount = 0
    for workbenchType, config in pairs(Config.PlaceableWorkbenches) do
        if config and config.itemName then
            ESX.RegisterUsableItem(config.itemName, function(source, item)
                local src = source
                local xPlayer = ESX.GetPlayerFromId(src)
                
                if not xPlayer then return end
                
                -- Item-Metadaten abrufen (verschiedene Methoden für Tgiann_Inventory)
                local itemData = nil
                
                if GetResourceState('tgiann-inventory') == 'started' then
                    -- Verschiedene Export-Namen versuchen
                    local success = false
                    
                    -- Methode 1: GetItemMetadata
                    if not success then
                        success, itemData = pcall(function()
                            return exports['tgiann-inventory']:GetItemMetadata(src, config.itemName)
                        end)
                        if success and itemData then
                            if Config.Debug then
                                print("^2[WORKBENCH] Item-Metadaten mit GetItemMetadata erhalten^7")
                            end
                        else
                            success = false
                        end
                    end
                    
                    -- Methode 2: getItemMetadata
                    if not success then
                        success, itemData = pcall(function()
                            return exports['tgiann-inventory']:getItemMetadata(src, config.itemName)
                        end)
                        if success and itemData then
                            if Config.Debug then
                                print("^2[WORKBENCH] Item-Metadaten mit getItemMetadata erhalten^7")
                            end
                        else
                            success = false
                        end
                    end
                    
                    -- Methode 3: GetItem
                    if not success then
                        success, itemData = pcall(function()
                            local inventoryItem = exports['tgiann-inventory']:GetItem(src, config.itemName)
                            return inventoryItem and inventoryItem.metadata or nil
                        end)
                        if success and itemData then
                            if Config.Debug then
                                print("^2[WORKBENCH] Item-Metadaten mit GetItem erhalten^7")
                            end
                        else
                            success = false
                        end
                    end
                    
                    -- Methode 4: getItem  
                    if not success then
                        success, itemData = pcall(function()
                            local inventoryItem = exports['tgiann-inventory']:getItem(src, config.itemName)
                            return inventoryItem and inventoryItem.metadata or nil
                        end)
                        if success and itemData then
                            if Config.Debug then
                                print("^2[WORKBENCH] Item-Metadaten mit getItem erhalten^7")
                            end
                        else
                            success = false
                        end
                    end
                    
                    -- Methode 5: ESX Bridge verwenden
                    if not success then
                        local inventoryItem = xPlayer.getInventoryItem(config.itemName)
                        if inventoryItem and inventoryItem.metadata then
                            itemData = inventoryItem.metadata
                            success = true
                            if Config.Debug then
                                print("^2[WORKBENCH] Item-Metadaten über ESX Bridge erhalten^7")
                            end
                        end
                    end
                    
                    if not success then
                        print("^3[WORKBENCH WARNING] Konnte keine Item-Metadaten für " .. config.itemName .. " abrufen. Verwende Standard-Werte.^7")
                        itemData = nil
                    end
                end
                
                -- Platzierung starten
                TriggerClientEvent('workbench:client:startPlacement', src, workbenchType, itemData)
            end)
            
            registeredCount = registeredCount + 1
            if Config.Debug then
                print("^2[WORKBENCH] Item '" .. config.itemName .. "' für Workbench-Typ '" .. workbenchType .. "' registriert^7")
            end
        else
            print("^3[WORKBENCH WARNING] Workbench-Typ '" .. workbenchType .. "' hat keine gültige Konfiguration^7")
        end
    end
    
    print("^2[WORKBENCH] " .. registeredCount .. " Workbench-Items erfolgreich registriert^7")
end

-- Workbench reparieren
function RepairWorkbench(uniqueId, repairAmount)
    if not GlobalWorkbenches or not GlobalWorkbenches[uniqueId] then
        return false
    end
    
    local workbench = GlobalWorkbenches[uniqueId]
    
    if repairAmount == -1 then
        -- Vollständige Reparatur
        workbench.durability.uses = 0
        workbench.durability.broken = false
    else
        -- Teilweise Reparatur
        workbench.durability.uses = math.max(0, workbench.durability.uses - repairAmount)
        if workbench.durability.uses <= Config.WorkbenchDurability.maxFreeCrafts then
            workbench.durability.broken = false
        end
    end
    
    -- Clients informieren
    TriggerClientEvent('workbench:client:updateWorkbenchData', -1, uniqueId, workbench.durability)
    
    if Config.Debug then
        print("^2[WORKBENCH] Workbench " .. uniqueId .. " wurde repariert^7")
    end
    
    return true
end

-- Event: Workbench mit Item reparieren
RegisterNetEvent('workbench:server:repairWithItem')
AddEventHandler('workbench:server:repairWithItem', function(uniqueId, repairItemName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local repairConfig = Config.RepairSystem.repairItems[repairItemName]
    if not repairConfig then
        SendNotification(src, "Dieses Item kann nicht zur Reparatur verwendet werden!", "error")
        return
    end
    
    -- Prüfen ob Spieler das Reparatur-Item hat
    local item = xPlayer.getInventoryItem(repairItemName)
    if not item or item.count < 1 then
        SendNotification(src, "Du hast kein " .. repairItemName .. " im Inventar!", "error")
        return
    end
    
    -- Skill-Check falls erforderlich
    if repairConfig.requiresSkill then
        -- Hier könnte ein Skill-Check implementiert werden
        -- Beispiel mit einem einfachen Zufallscheck:
        local success = math.random(1, 100) <= 75 -- 75% Erfolgsrate
        if not success then
            SendNotification(src, "Die Reparatur ist fehlgeschlagen!", "error")
            return
        end
    end
    
    -- Reparatur-Animation
    TriggerClientEvent('workbench:client:startRepairAnimation', src, repairConfig.repairTime)
    
    -- Warten auf Animation
    Citizen.Wait(repairConfig.repairTime * 1000)
    
    -- Item verbrauchen falls konfiguriert
    if repairConfig.consumeItem then
        xPlayer.removeInventoryItem(repairItemName, 1)
    end
    
    -- Workbench reparieren
    local success = RepairWorkbench(uniqueId, repairConfig.repairAmount)
    
    if success then
        SendNotification(src, "Workbench wurde erfolgreich repariert!", "success")
    else
        SendNotification(src, "Workbench konnte nicht repariert werden!", "error")
    end
end)

-- Globale Workbenches beim Server-Start initialisieren
GlobalWorkbenches = {}

-- Server-Start Events (erweitert für Persistenz)
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Warten damit alle Configs und ESX vollständig geladen sind
    Citizen.CreateThread(function()
        Citizen.Wait(5000) -- 5 Sekunden warten
        
        -- Prüfen ob ESX verfügbar ist
        if not ESX then
            print("^1[WORKBENCH ERROR] ESX ist nicht verfügbar!^7")
            return
        end
        
        -- Workbench Items registrieren
        RegisterWorkbenchItems()
        
        -- Platzierte Workbenches aus Datenbank laden
        LoadPlacedWorkbenches()
        
        if Config.Debug then
            print("^2[WORKBENCH] Platzierungssystem gestartet^7")
        end
    end)
end)

-- FIX: Spieler joined dem Server - sende alle Workbenches
AddEventHandler('esx:playerLoaded', function(source)
    -- Kurz warten, damit der Spieler vollständig geladen ist
    Citizen.Wait(2000)
    
    if Config.Debug then
        print("^2[WORKBENCH DEBUG] Spieler " .. source .. " ist dem Server beigetreten - sende Workbenches^7")
    end
    
    -- Alle aktuell platzierten Workbenches an den neuen Spieler senden
    if GlobalWorkbenches then
        for uniqueId, workbenchData in pairs(GlobalWorkbenches) do
            TriggerClientEvent('workbench:client:workbenchPlaced', source, workbenchData)
            
            if Config.Debug then
                print("^2[WORKBENCH DEBUG] Sende Workbench " .. uniqueId .. " an neuen Spieler " .. source .. "^7")
            end
        end
    end
end)

-- Platzierte Workbenches aus Datenbank laden
function LoadPlacedWorkbenches()
    MySQL.Async.fetchAll('SELECT * FROM placed_workbenches WHERE is_active = 1', {}, function(results)
        if results then
            GlobalWorkbenches = {}
            for _, row in ipairs(results) do
                local workbenchData = {
                    type = row.workbench_type,
                    coords = json.decode(row.coords),
                    heading = row.heading,
                    durability = json.decode(row.durability_data),
                    uniqueId = row.unique_id,
                    placedBy = row.owner_identifier
                }
                
                GlobalWorkbenches[row.unique_id] = workbenchData
                
                if Config.Debug then
                    print("^2[WORKBENCH DEBUG] Workbench aus DB geladen: " .. row.unique_id .. "^7")
                end
            end
            
            print("^2[WORKBENCH] " .. #results .. " Workbenches aus Datenbank geladen^7")
        end
    end)
end

-- Workbench in Datenbank speichern
function SaveWorkbenchToDatabase(workbenchData)
    MySQL.Async.execute([[
        INSERT INTO placed_workbenches 
        (unique_id, workbench_type, owner_identifier, coords, heading, durability_data, is_active, created_at)
        VALUES (@uniqueId, @type, @owner, @coords, @heading, @durability, 1, NOW())
        ON DUPLICATE KEY UPDATE
        durability_data = @durability, updated_at = NOW()
    ]], {
        ['@uniqueId'] = workbenchData.uniqueId,
        ['@type'] = workbenchData.type,
        ['@owner'] = workbenchData.placedBy,
        ['@coords'] = json.encode(workbenchData.coords),
        ['@heading'] = workbenchData.heading,
        ['@durability'] = json.encode(workbenchData.durability)
    })
    
    if Config.Debug then
        print("^2[WORKBENCH] Workbench " .. workbenchData.uniqueId .. " in Datenbank gespeichert^7")
    end
end

-- Workbench aus Datenbank entfernen
function RemoveWorkbenchFromDatabase(uniqueId)
    MySQL.Async.execute('UPDATE placed_workbenches SET is_active = 0, removed_at = NOW() WHERE unique_id = @uniqueId', {
        ['@uniqueId'] = uniqueId
    })
    
    if Config.Debug then
        print("^2[WORKBENCH] Workbench " .. uniqueId .. " aus Datenbank entfernt^7")
    end
end

-- Export-Funktionen
exports('RepairWorkbench', RepairWorkbench)

exports('GetWorkbenchData', function(uniqueId)
    if GlobalWorkbenches and GlobalWorkbenches[uniqueId] then
        return GlobalWorkbenches[uniqueId]
    end
    return nil
end)

exports('GetAllWorkbenches', function()
    return GlobalWorkbenches or {}
end)

-- Admin-Befehl: Alle Workbenches anzeigen
RegisterCommand('listworkbenches', function(source, args, rawCommand)
    if source > 0 then
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer or xPlayer.getGroup() ~= 'admin' then return end
    end
    
    local count = 0
    for uniqueId, workbench in pairs(GlobalWorkbenches or {}) do
        count = count + 1
        local status = workbench.durability.broken and "KAPUTT" or ("" .. workbench.durability.uses .. "/" .. Config.WorkbenchDurability.maxFreeCrafts .. " Nutzungen")
        local message = "Workbench " .. uniqueId .. " (" .. workbench.type .. "): " .. status
        
        if source > 0 then
            SendNotification(source, message, "info")
        else
            print(message)
        end
    end
    
    local totalMessage = "Gesamt: " .. count .. " Workbenches aktiv"
    if source > 0 then
        SendNotification(source, totalMessage, "info")
    else
        print(totalMessage)
    end
end, true)

-- Admin-Befehl: Workbench reparieren (erweitert für platzierbare)
RegisterCommand('repairworkbench', function(source, args, rawCommand)
    local uniqueId = args[1]
    
    -- Nur für Admins
    if source > 0 then
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer or xPlayer.getGroup() ~= 'admin' then return end
    end
    
    if not uniqueId then
        if source > 0 then
            SendNotification(source, "Verwendung: /repairworkbench [uniqueId]", "error")
        else
            print("Verwendung: repairworkbench [uniqueId]")
        end
        return
    end
    
    local success = RepairWorkbench(uniqueId, -1) -- -1 = Vollständige Reparatur
    
    if success then
        local message = "Workbench " .. uniqueId .. " wurde repariert."
        if source > 0 then
            SendNotification(source, message, "success")
        else
            print(message)
        end
    else
        local message = "Workbench " .. uniqueId .. " nicht gefunden."
        if source > 0 then
            SendNotification(source, message, "error")
        else
            print(message)
        end
    end
end, true)

-- Admin-Befehl: Workbench löschen
RegisterCommand('removeworkbench', function(source, args, rawCommand)
    local uniqueId = args[1]
    
    -- Nur für Admins
    if source > 0 then
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer or xPlayer.getGroup() ~= 'admin' then return end
    end
    
    if not uniqueId then
        if source > 0 then
            SendNotification(source, "Verwendung: /removeworkbench [uniqueId]", "error")
        else
            print("Verwendung: removeworkbench [uniqueId]")
        end
        return
    end
    
    if GlobalWorkbenches and GlobalWorkbenches[uniqueId] then
        -- Aus Datenbank entfernen
        RemoveWorkbenchFromDatabase(uniqueId)
        
        -- Aus globaler Liste entfernen
        GlobalWorkbenches[uniqueId] = nil
        
        -- Clients informieren, die Workbench zu entfernen
        TriggerClientEvent('workbench:client:removeWorkbench', -1, uniqueId)
        
        local message = "Workbench " .. uniqueId .. " wurde entfernt."
        if source > 0 then
            SendNotification(source, message, "success")
        else
            print(message)
        end
    else
        local message = "Workbench " .. uniqueId .. " nicht gefunden."
        if source > 0 then
            SendNotification(source, message, "error")
        else
            print(message)
        end
    end
end, true)

-- Benachrichtigung senden
function SendNotification(source, message, type)
    if not type then type = "info" end
    
    -- DarkRoses_Notify verwenden, wenn verfügbar
    if GetResourceState('DarkRoses_Notify') == 'started' then
        TriggerClientEvent('DarkRoses_Notify:Notify', source, "Workbench", message, type, 5000)
    else
        -- Fallback auf ESX Notification
        TriggerClientEvent('esx:showNotification', source, message)
    end
end

-- Integration mit dem Hauptcrafting-System
-- Diese Funktion wird vom Hauptsystem aufgerufen wenn ein Craft abgeschlossen wird
function OnCraftingFinished(source, recipeName, workbenchEntity)
    if not workbenchEntity then return true end -- Statische Workbench
    
    -- Finde die entsprechende platzierbare Workbench
    local workbenchNetId = NetworkGetNetworkIdFromEntity(workbenchEntity)
    local uniqueId = nil
    
    for id, workbench in pairs(GlobalWorkbenches or {}) do
        if workbench.netId == workbenchNetId then
            uniqueId = id
            break
        end
    end
    
    if uniqueId then
        return exports[GetCurrentResourceName()]:UseWorkbench(uniqueId, recipeName)
    end
    
    return true -- Fallback
end

-- Export für Integration
exports('OnCraftingFinished', OnCraftingFinished)
exports('UseWorkbench', function(uniqueId, recipeName)
    -- Diese Funktion simuliert die Verwendung einer Workbench
    if not GlobalWorkbenches or not GlobalWorkbenches[uniqueId] then
        return false
    end
    
    local workbench = GlobalWorkbenches[uniqueId]
    local recipe = Config.Recipes[recipeName]
    
    if workbench.durability.broken then
        return false
    end
    
    -- Haltbarkeit aktualisieren
    local durabilityImpact = recipe and recipe.durabilityImpact or 1
    workbench.durability.uses = workbench.durability.uses + durabilityImpact
    workbench.durability.totalUses = workbench.durability.totalUses + durabilityImpact
    
    -- Bruch-Wahrscheinlichkeit berechnen
    local breakChance = 0
    if workbench.durability.uses > Config.WorkbenchDurability.maxFreeCrafts then
        breakChance = (workbench.durability.uses - Config.WorkbenchDurability.maxFreeCrafts) * Config.WorkbenchDurability.breakChancePerUse
    end
    
    -- Würfeln ob die Workbench kaputt geht
    local isBroken = false
    if breakChance > 0 then
        local roll = math.random(1, 100)
        if roll <= breakChance then
            workbench.durability.broken = true
            isBroken = true
        end
    end
    
    -- Clients über Änderung informieren
    TriggerClientEvent('workbench:client:updateWorkbenchData', -1, uniqueId, workbench.durability)
    
    if isBroken then
        TriggerClientEvent('workbench:client:workbenchBrokenPlaceable', -1, uniqueId)
    end
    
    return not isBroken
end)