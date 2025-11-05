-- Config.OwnInventorySolution in `config.lua` must be set to `true`
function getInventoryContent(playerId, identifier)
    -- Wenn der Spieler online ist, verwende tgiann-inventory Exports
    if playerId and playerId > 0 then
        local inventoryItems = {}
        local itemCounts = {}
        
        -- Versuche zuerst GetPlayerItems zu verwenden
        local success, items = pcall(function()
            return exports["tgiann-inventory"]:GetPlayerItems(playerId)
        end)
        
        if success and items then
            -- Wenn GetPlayerItems ein Array/Table zurückgibt
            if type(items) == "table" then
                for _, item in pairs(items) do
                    if item and item.name then
                        local itemName = item.name
                        local itemAmount = item.count or item.amount or 1
                        
                        if not itemCounts[itemName] then
                            itemCounts[itemName] = 0
                        end
                        itemCounts[itemName] = itemCounts[itemName] + itemAmount
                    end
                end
            end
        end
        
        -- Alternative: Verwende GetItemList() und GetItemCount() für jedes Item
        if next(itemCounts) == nil then
            local success2, allItems = pcall(function()
                return exports["tgiann-inventory"]:GetItemList()
            end)
            
            if success2 and allItems then
                for itemName, _ in pairs(allItems) do
                    local success3, count = pcall(function()
                        return exports["tgiann-inventory"]:GetItemCount(playerId, itemName)
                    end)
                    
                    if success3 and count and count > 0 then
                        itemCounts[itemName] = count
                    end
                end
            end
        end
        
        -- Erstelle das finale Array mit Labels
        for itemName, count in pairs(itemCounts) do
            local success4, itemLabel = pcall(function()
                return exports["tgiann-inventory"]:GetItemLabel(itemName)
            end)
            
            table.insert(inventoryItems, {
                label = (success4 and itemLabel) or itemName,
                name = itemName,
                value = count
            })
        end
        
        return inventoryItems
    end
    
    -- Falls der Spieler offline ist oder playerId ungültig ist
    return {}
end