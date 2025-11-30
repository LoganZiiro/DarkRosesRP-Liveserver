if MSK.Bridge.Inventory ~= 'custom' then return end

FunctionOverride = function(Player)
    if GetResourceState('tgiann-inventory') ~= 'started' then return Player end
    local playerId = MSK.GetServerId(Player)

    Player.inventory = exports['tgiann-inventory']:GetPlayerItems(playerId)
    Player.loadout = Player.inventory

    Player.GetInventory = function()
        return Player.inventory
    end

    Player.AddItem = function(item, count, metadata, slot)
        return exports['tgiann-inventory']:AddItem(playerId, item, count or 1, metadata, slot)
    end

    Player.RemoveItem = function(item, count, metadata, slot)
        return exports['tgiann-inventory']:RemoveItem(playerId, item, count or 1, metadata, slot)
    end

    Player.HasItem = function(item, metadata)
        -- tgiann-inventory HasItem Export: HasItem(src, items, amount)
        local hasItem = exports['tgiann-inventory']:HasItem(playerId, item, 1)
        if hasItem then
            -- Gib Item-Objekt zurück für Kompatibilität mit anderen Scripts
            local itemData = exports['tgiann-inventory']:GetItemByName(playerId, item, metadata)
            if itemData then
                -- Stelle sicher, dass count vorhanden ist
                if not itemData.count then
                    -- Falls count fehlt, verwende Search um die Anzahl zu bekommen
                    local itemCount = exports['tgiann-inventory']:Search(playerId, 'count', item, metadata)
                    if itemCount and itemCount > 0 then
                        itemData.count = itemCount
                    else
                        itemData.count = 1
                    end
                end
                return itemData
            end
            -- Falls GetItemByName nil zurückgibt, aber HasItem true ist, hole count mit Search
            local itemCount = exports['tgiann-inventory']:Search(playerId, 'count', item, metadata)
            if itemCount and itemCount > 0 then
                return {name = item, count = itemCount}
            end
        end
        return false
    end

    Player.AddWeapon = function(weapon, count, metadata, slot)
        local weaponMetadata = metadata or {}
        if count then
            weaponMetadata.ammo = count
        end
        return exports['tgiann-inventory']:AddItem(playerId, weapon, 1, weaponMetadata, slot)
    end

    Player.RemoveWeapon = function(weapon, count, metadata, slot)
        return exports['tgiann-inventory']:RemoveItem(playerId, weapon, count or 1, metadata, slot)
    end

    Player.HasWeapon = function(weapon, metadata)
        local weaponData = exports['tgiann-inventory']:GetItemByName(playerId, weapon, metadata)
        if weaponData and weaponData.count and weaponData.count > 0 then
            return weaponData
        end
        return false
    end

    Player.CanSwapItem = function(firstItem, firstItemCount, secondItem, secondItemCount)
        -- tgiann-inventory hat keine direkte CanSwapItem Funktion
        -- Prüfe ob beide Items getragen werden können
        local canCarryFirst = exports['tgiann-inventory']:CanCarryItem(playerId, firstItem, firstItemCount or 1)
        local canCarrySecond = exports['tgiann-inventory']:CanCarryItem(playerId, secondItem, secondItemCount or 1)
        return canCarryFirst and canCarrySecond
    end

    Player.CanCarryItem = function(name, count, metadata)
        return exports['tgiann-inventory']:CanCarryItem(playerId, name, count or 1, metadata)
    end

    Player.SetMaxWeight = function(maxWeight)
        return exports['tgiann-inventory']:SetMaxWeight(playerId, maxWeight)
    end

    return Player
end