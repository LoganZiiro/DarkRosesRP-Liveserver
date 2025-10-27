local ESX = exports['es_extended']:getSharedObject()

local function HasAdminPermission(source)
    -- Prüfe Discord-ID (falls discord_perms installiert ist)
    local discordId = nil
    if GetResourceState('discord_perms') == 'started' then
        pcall(function()
            discordId = exports.discord_perms:GetDiscordId(source)
        end)
    end
    
    if discordId then
        -- Prüfe ob Discord-ID in erlaubten Admins ist
        for _, allowedId in ipairs(Config.AllowedAdmins) do
            if tostring(discordId) == tostring(allowedId) then
                return true
            end
        end
    end
    
    -- Prüfe ESX-Adminrechte
    if GetResourceState('es_extended') == 'started' then
        local player = ESX.GetPlayerFromId(source)
        if player then
            return player.getGroup() == 'admin' or player.getGroup() == 'superadmin' or player.getGroup() == 'mod'
        end
    end
    
    return false
end

-- Items laden
local function LoadItems()
    -- Lade die items.lua Datei aus dem Tgiann-Inventory Resource
    local content = LoadResourceFile('tgiann-inventory', 'items/items.lua')
    
    if not content then
        print("^1[ItemCreator] ERROR: Konnte items.lua nicht laden!^0")
        return ""
    end
    
    return content
end

-- Items speichern
local function SaveItems(itemsContent)
    print("^3[ItemCreator] Speichere Items...^0")
    
    if not itemsContent or itemsContent == "" then
        print("^1[ItemCreator] ERROR: Kein Content zum Speichern!^0")
        return false
    end
    
    -- Hole den Pfad zur tgiann-inventory Resource
    local resourcePath = GetResourcePath('tgiann-inventory')
    if not resourcePath then
        print("^1[ItemCreator] ERROR: Konnte tgiann-inventory Pfad nicht finden!^0")
        return false
    end
    
    print("^3[ItemCreator] Resource Pfad: " .. resourcePath .. "^0")
    
    -- Backup erstellen vom Original mit File I/O
    local originalContent = LoadResourceFile('tgiann-inventory', 'items/items.lua')
    if originalContent then
        local backupTime = os.date("%Y%m%d_%H%M%S")
        local backupPath = resourcePath .. "/items/items_backup_" .. backupTime .. ".lua"
        
        local backupFile = io.open(backupPath, 'w')
        if backupFile then
            backupFile:write(originalContent)
            backupFile:flush()
            backupFile:close()
            print("^2[ItemCreator] Backup erstellt: items_backup_" .. backupTime .. ".lua^0")
        end
    end
    
    -- Speichere immer als neue Datei (items_NEU.lua)
    -- Bereinige den Pfad (entferne doppelte Slashes)
    local cleanPath = resourcePath:gsub("//", "/")
    local newFilePath = cleanPath .. "/items/items_NEU.lua"
    
    print("^3[ItemCreator] Versuche zu speichern nach: " .. newFilePath .. "^0")
    
    local newFile = io.open(newFilePath, 'w')
    
    if newFile then
        newFile:write(itemsContent)
        newFile:flush()
        newFile:close()
        
        print("^2[ItemCreator] =================================^0")
        print("^2[ItemCreator] NEUE DATEI ERSTELLT!^0")
        print("^2[ItemCreator] Datei: " .. newFilePath .. "^0")
        print("^2[ItemCreator] =================================^0")
        print("^3[ItemCreator] BITTE MANUELL AUSTAUSCHEN:^0")
        print("^3[ItemCreator] 1. Gehe zu: tgiann-inventory/items/^0")
        print("^3[ItemCreator] 2. Benenne items.lua zu items_ALT.lua um^0")
        print("^3[ItemCreator] 3. Benenne items_NEU.lua zu items.lua um^0")
        print("^3[ItemCreator] 4. Starte den Server neu oder: restart tgiann-inventory^0")
        print("^2[ItemCreator] =================================^0")
        
        return true
    else
        print("^1[ItemCreator] FEHLER: Konnte neue Datei nicht erstellen: " .. newFilePath .. "^0")
        print("^1[ItemCreator] Prüfe ob der Ordner existiert und Schreibrechte vorhanden sind!^0")
        
        -- Versuche alternativ in den Server-Ordner zu schreiben
        local altPath = GetResourcePath(GetCurrentResourceName()) .. "/items_NEU.lua"
        print("^3[ItemCreator] Versuche alternativen Pfad: " .. altPath .. "^0")
        
        local altFile = io.open(altPath, 'w')
        if altFile then
            altFile:write(itemsContent)
            altFile:flush()
            altFile:close()
            print("^2[ItemCreator] Alternative Datei erstellt! Pfad: " .. altPath .. "^0")
            return true
        end
        
        return false
    end
end

-- Hole Bilderliste
local function GetAvailableImages()
    local images = {}
    local imagesPath = GetResourcePath(Config.ImagesPath)
    
    if not imagesPath then
        return images
    end
    
    -- Lese Dateien aus dem Images-Ordner
    local file = io.open(imagesPath .. "/images.json", "r")
    if file then
        local content = file:read("*all")
        file:close()
        return json.decode(content) or {}
    end
    
    -- Fallback: Suche nach .png Dateien
    -- In FiveM ist direkter Dateizugriff eingeschränkt, daher verwenden wir einen anderen Ansatz
    
    return images
end

-- Events
RegisterNetEvent('itemcreator:server:getItems', function()
    local src = source
    
    if not HasAdminPermission(src) then
        TriggerClientEvent('itemcreator:client:notify', src, 'Du hast keine Berechtigung!', 'error')
        return
    end
    
    local items = LoadItems()
    TriggerClientEvent('itemcreator:client:receiveItems', src, items)
end)

RegisterNetEvent('itemcreator:server:saveItems', function(itemsContent)
    local src = source
    
    print("^3[ItemCreator] Save-Event empfangen von Source: " .. src .. "^0")
    
    if not HasAdminPermission(src) then
        print("^1[ItemCreator] Keine Berechtigung!^0")
        TriggerClientEvent('itemcreator:client:notify', src, 'Du hast keine Berechtigung!', 'error')
        return
    end
    
    print("^3[ItemCreator] Content Länge: " .. tostring(itemsContent and itemsContent:len() or 0) .. "^0")
    
    if SaveItems(itemsContent) then
        TriggerClientEvent('itemcreator:client:notify', src, 'Items erfolgreich gespeichert!', 'success')
        TriggerClientEvent('itemcreator:client:saveSuccess', src)
    else
        TriggerClientEvent('itemcreator:client:notify', src, 'Fehler beim Speichern!', 'error')
    end
end)

RegisterNetEvent('itemcreator:server:getImages', function()
    local src = source
    
    if not HasAdminPermission(src) then
        return
    end
    
    local images = GetAvailableImages()
    TriggerClientEvent('itemcreator:client:receiveImages', src, images)
end)

-- Commands
for _, cmd in ipairs(Config.Commands) do
    RegisterCommand(cmd, function(source, args, rawCommand)
        if HasAdminPermission(source) then
            TriggerClientEvent('itemcreator:client:openMenu', source)
        else
            TriggerClientEvent('itemcreator:client:notify', source, 'Du hast keine Berechtigung!', 'error')
        end
    end, false)
end

print("^2[ItemCreator] Item Creator System geladen^0")

