local function buildCardImageUrl(cardName)
    if not cardName or cardName == '' then
        return 'nui://inventory_images/images/none.webp'
    end
    return ('nui://inventory_images/images/%s.webp'):format(cardName)
end

local function debugPrint(...)
    if Config.Debug then
        print('[t3_tradingcards][server]', ...)
    end
end

Citizen.CreateThread(function()
    while Framework == nil do 
        Wait(5)
    end
    if Framework == 'ESX' then
        local file, str = nil, nil
        if Inventory == 'ox' and Config.DumpItemsList then
            file = io.open("./OX_tradingcard_items.txt", "w+")
            str = "return {"
        elseif not Config.OldInv and Inventory == 'qs' and Config.DumpItemsList then
            file = io.open("./QS_tradingcard_items.txt", "w+")
            str = "QSShared.Items = {"
        elseif Inventory == 'mf' and Config.DumpItemsList then
            file = io.open("./MF_tradingcard_items.sql", "w+")
            str = "/* SQL Items */"
        end
        if not Config.OldInv then
            if Config.DumpItemsList then
                if Inventory == 'ox' then
                    str = str.."\n    ['boosterpack'] = {\n		label  = 'Booster Pack',\n		weight = 2,\n		consume = 1,\n		metadata = {},\n		client = {export = 't3_tradingcards.boosterpack'},\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                    str = str.."\n    ['album'] = {\n		label  = 'Album',\n		weight = 2,\n		consume = 0,\n		metadata = {},\n		client = {export = 't3_tradingcards.album'},\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                    str = str.."\n    ['tradingcard'] = {\n		label  = 'Trading Card',\n		weight = 2,\n		consume = 0,\n		metadata = {},\n		client = {export = 't3_tradingcards.useCard'},\n		buttons = {{label='Add to album',action=function(slot) TriggerServerEvent('t3_tradingcards:passCard',slot) end}},\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                elseif Inventory == 'qs' then
                    str = str..'\n    ["boosterpack"] = {\n		["name"]  = "boosterpack",\n       ["label"] = "Booster Pack",\n        ["weight"] = 2,\n      ["type"] = "item",\n        ["image"] = "boosterpack.png",\n        ["unique"] = true,\n        ["useable"] = true,\n        ["shouldClose"] = true,\n       ["combinable"] = nil,\n     ["description"] = ""\n  },\n'
                    str = str..'\n    ["album"] = {\n		["name"]  = "album",\n       ["label"] = "Album",\n        ["weight"] = 2,\n      ["type"] = "item",\n        ["image"] = "album.png",\n        ["unique"] = true,\n        ["useable"] = true,\n        ["shouldClose"] = true,\n       ["combinable"] = nil,\n     ["description"] = ""\n  },\n'
                    str = str..'\n    ["tradingcard"] = {\n		["name"]  = "tradingcard",\n       ["label"] = "Trading Card",\n        ["weight"] = 2,\n      ["type"] = "item",\n        ["image"] = "tradingcard.png",\n        ["unique"] = true,\n        ["useable"] = true,\n        ["shouldClose"] = true,\n       ["combinable"] = nil,\n     ["description"] = ""\n  },\n'
                elseif Inventory == 'mf' then
                    str = str.."\nINSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `degrademodifier`, `unique`) VALUES ('boosterpack', 'Booster Pack', 2, 0, 1, 1.0, 1);"
                    str = str.."\nINSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `degrademodifier`, `unique`) VALUES ('album', 'Album', 2, 0, 1, 1.0, 1);"
                    str = str.."\nINSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `degrademodifier`, `unique`) VALUES ('tradingcard', 'Trading Card', 2, 0, 1, 1.0, 1);"
                end
            end
            if Inventory == 'qs' then
                t3.registerUsableItem({item = "boosterpack", func = function(source, item)
                    TriggerClientEvent('t3_tradingcards:openPack', source, item.info.pack)
                    t3.removeItem({target = source, item = "boosterpack", qty = 1, slot = item.slot})
                end})
                t3.registerUsableItem({item = "album", func = function(source, item)
                    TriggerClientEvent('t3_tradingcards:openAlbum', source, item.info.pack, item)
                end})
                t3.registerUsableItem({item = "tradingcard", func = function(source, item)
                    TriggerClientEvent('t3_tradingcards:openCard', source, item.info.pack, item.info.card, item.info.shiny, item)
                end})
            elseif Inventory == 'mf' then
                t3.registerUsableItem({item = 'boosterpack', func = function(source,itemName,removeCb,item)
                    TriggerClientEvent('t3_tradingcards:openPack', source, item.metadata.pack)
                    local Inventory = exports["mf-inventory"]
                    local xPlayer = FW.GetPlayerFromId(source)
                    Inventory:removeItemAtSlot(xPlayer.identifier, item.slot, itemName, source)
                end})
                t3.registerUsableItem({item = 'album', func = function(source,itemName,removeCb,item)
                    TriggerClientEvent('t3_tradingcards:openAlbum', source, item.metadata.pack, item)
                end})
                t3.registerUsableItem({item = 'tradingcard', func = function(source,itemName,removeCb,item)
                    TriggerClientEvent('t3_tradingcards:openCard', source, item.metadata.pack, item.metadata.card, item.metadata.shiny, item)
                end})
            end
        else
            for k,v in pairs(Config.Packs) do
                if Inventory == 'ox' and Config.DumpItemsList then
                    str = str.."\n    ['"..k.."boosterpack'] = {\n		label  = '"..k.."boosterpack',\n		weight = 2,\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                    str = str.."\n    ['"..k.."album'] = {\n		label  = '"..k.."album',\n		weight = 2,\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                end
                t3.registerUsableItem({item = k.."boosterpack", func = function(source)
                    TriggerClientEvent('t3_tradingcards:openPack', source, k)
                    t3.removeItem({target = source, item = k.."boosterpack", qty = 1})
                end})
                t3.registerUsableItem({item = k.."album", func = function(source)
                    TriggerClientEvent('t3_tradingcards:openAlbum', source, k)
                end})
                for k2, v2 in pairs(v.main) do
                    if Inventory == 'ox' and Config.DumpESXItemsList then
                        str = str.."\n    ['"..v2.name.."'] = {\n		label  = '"..v2.name.."',\n		weight = 2,\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                    end
                    t3.registerUsableItem({item = v2.name, func = function(source)
                        TriggerClientEvent('t3_tradingcards:openCard', source, k, v2.name, v2.shiny)
                    end})
                end
                if #v.fill > 0 then
                    for k3, v3 in pairs(v.fill) do
                        if Inventory == 'ox' and Config.DumpItemsList then
                            str = str.."\n    ['"..v3.name.."'] = {\n		label  = '"..v3.name.."',\n		weight = 2,\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                        end
                        t3.registerUsableItem({item = v3.name, func = function(source)
                            TriggerClientEvent('t3_tradingcards:openCard', source, k, v3.name, v3.shiny)
                        end})
                    end
                end
            end
        end
        if Config.DumpItemsList then
            if Inventory ~= 'mf' then
                str = str.."\n}"
            end
            file:write(str)
            io.close(file)
        end
    elseif Framework == 'QB' then
        local file, str = nil, nil
        if Inventory == 'ox' and Config.DumpItemsList then
            file = io.open("./OX_tradingcard_items.txt", "w+")
            str = "return {"
        elseif Config.DumpItemsList then
            file = io.open("./QB_tradingcard_items.txt", "w+")
            str = "QBShared.Items = {"
        end
        if not Config.OldInv then
            if Inventory == 'ox' then
                if Config.DumpItemsList then
                    str = str.."\n    ['boosterpack'] = {\n		label  = 'Booster Pack',\n		weight = 2,\n		consume = 1,\n		metadata = {},\n		client = {export = 't3_tradingcards.boosterpack'},\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                    str = str.."\n    ['album'] = {\n		label  = 'Album',\n		weight = 2,\n		consume = 0,\n		metadata = {},\n		client = {export = 't3_tradingcards.album'},\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                    str = str.."\n    ['tradingcard'] = {\n		label  = 'Trading Card',\n		weight = 2,\n		consume = 0,\n		metadata = {},\n		client = {export = 't3_tradingcards.useCard'},\n		buttons = {{label='Add to album',action=function(slot) TriggerServerEvent('t3_tradingcards:passCard',slot) end}},\n		stack = true,\n		close = true,\n		description = ''\n	},\n"
                end
            elseif Inventory == 'qb' or Inventory == 'qs' or Inventory == 'tgiann' then
                if Config.DumpItemsList then
                    str = str.."\n    ['boosterpack'] = { ['name'] = 'boosterpack', ['label'] = 'boosterpack', ['weight'] = 2, ['type'] = 'item', ['image'] = 'boosterpack.png', ['unique'] = true, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'boosterpack'},"
                    str = str.."\n    ['album'] = { ['name'] = 'album', ['label'] = 'album', ['weight'] = 2, ['type'] = 'item', ['image'] = 'album.png', ['unique'] = true, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'album'},"
                    str = str.."\n    ['tradingcard'] = { ['name'] = 'tradingcard', ['label'] = 'tradingcard', ['weight'] = 2, ['type'] = 'item', ['image'] = 'tradingcard.png', ['unique'] = true, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'tradingcard'},"
                end
                t3.registerUsableItem({item = "boosterpack", func = function(source, item)
                    local src = source
                    TriggerClientEvent('t3_tradingcards:openPack', src, item.info.pack)
                    t3.removeItem({target = src, item = "boosterpack", qty =  1, slot = item.slot})
                end})
                t3.registerUsableItem({item = "album", func = function(source, item)
                    local src = source
                    TriggerClientEvent('t3_tradingcards:openAlbum', src, item.info.pack, item)
                end})
                t3.registerUsableItem({item = "tradingcard", func = function(source, item)
                    local src = source
                    TriggerClientEvent('t3_tradingcards:openCard', src, item.info.pack, item.info.card, item.info.shiny, item)
                end})
            elseif Inventory == 'avp-grid' then
                if Config.DumpItemsList then
                    str = "-- Copy and paste these into your server_development.lua"
                    str = str..'\nServer.ItemManager:registerItem({\n    height = 1,\n    width = 1,\n    item = "boosterpack",\n    weight = 0.1,\n    formatName = "Booster Pack",\n    isStackable = false,\n    description = "Booster Pack",\n    isUsable = true,\n})'
                    str = str..'\nServer.ItemManager:registerItem({\n    height = 1,\n    width = 1,\n    item = "album",\n    weight = 0.1,\n    formatName = "Album",\n    isStackable = false,\n    description = "Album",\n    isUsable = true,\n})'
                    str = str..'\nServer.ItemManager:registerItem({\n    height = 1,\n    width = 1,\n    item = "tradingcard",\n    weight = 0.1,\n    formatName = "Trading Card",\n    isStackable = false,\n    description = "Trading Card",\n    isUsable = true,\n})'
                end
                local src = source
                FW.Functions.CreateUseableItem('boosterpack',function(source,item)
                    TriggerClientEvent('t3_tradingcards:openPack', source, item.meta.pack)
                    exports["custom-inventory"]:RemoveItemBy(source, 1, {itemHash = item.itemHash})
                end)
                FW.Functions.CreateUseableItem('album',function(source,item)
                    TriggerClientEvent('t3_tradingcards:openAlbum', source, item.meta.pack, item)
                end)
                FW.Functions.CreateUseableItem('tradingcard',function(source,item)
                    TriggerClientEvent('t3_tradingcards:openCard', source, item.meta.pack, item.meta.card, item.meta.shiny, item)
                end)
            end
        else
            for k,v in pairs(Config.Packs) do
                if Config.DumpItemsList then
                    str = str.."\n    ['"..k.."boosterpack'] = { ['name'] = '"..k.."boosterpack', ['label'] = '"..k.." booster pack', ['weight'] = 2, ['type'] = 'item', ['image'] = '"..k.."boosterpack.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = '"..k.." booster pack'},"
                    str = str.."\n    ['"..k.."album'] = { ['name'] = '"..k.."album', ['label'] = '"..k.." album', ['weight'] = 2, ['type'] = 'item', ['image'] = '"..k.."album.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = '"..k.." album'},"
                end
                t3.registerUsableItem({item = k.."boosterpack", func = function(source, item)
                    local src = source
                    TriggerClientEvent('t3_tradingcards:openPack', src, k)
                    t3.removeItem({target = src, item = k.."boosterpack", qty =  1})
                end})
                t3.registerUsableItem({item = k.."album", func = function(source, item)
                    local src = source
                    TriggerClientEvent('t3_tradingcards:openAlbum', src, k, item)
                end})
                for k2, v2 in pairs(v.main) do
                    if Config.DumpItemsList then
                        str = str.."\n    ['"..v2.name.."'] = { ['name'] = '"..v2.name.."', ['label'] = '"..v2.name.."', ['weight'] = 2, ['type'] = 'item', ['image'] = '"..v2.name..".png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = '"..v2.name.."'},"
                    end
                    t3.registerUsableItem({item = v2.name, func = function(source, item)
                        local src = source
                        TriggerClientEvent('t3_tradingcards:openCard', src, k, v2.name, v2.shiny)
                    end})
                end
                if #v.fill > 0 then
                    for k3, v3 in pairs(v.fill) do
                        if Config.DumpItemsList then
                            str = str.."\n    ['"..v3.name.."'] = { ['name'] = '"..v3.name.."', ['label'] = '"..v3.name.."', ['weight'] = 2, ['type'] = 'item', ['image'] = '"..v3.name..".png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = '"..v3.name.."'},"
                        end
                        t3.registerUsableItem({item = v3.name, func = function(source, item)
                            local src = source
                            TriggerClientEvent('t3_tradingcards:openCard', src, k, v3.name, v3.shiny)
                        end})
                    end
                end
            end
        end
        if Config.DumpItemsList then
            str = str.."\n}"
            file:write(str)
            io.close(file)
        end
    end

    function dump(o)
        if type(o) == 'table' then
        local s = '{ '
        for k,v in pairs(o) do
            if type(k) ~= 'number' then k = '"'..k..'"' end
            s = s .. '['..k..'] = ' .. dump(v) .. ','
        end
        return s .. '} '
        else
        return tostring(o)
        end
    end
    function tablelength(T)
        local count = 0
        for _ in pairs(T) do count = count + 1 end
        return count
    end

    t3.createCallback({cb = 't3_tradingcards:getStored', func = function(source, cb, pack, slot)
        debugPrint(('getStored src=%s pack=%s slotProvided=%s'):format(source or 'nil', pack or 'nil', slot and 'true' or 'false'))
        if Config.Debug and Inventory == 'tgiann' then
            local invExport = exports[Config.InventoryResource]
            if invExport and invExport.GetPlayerItems then
                local ok, items = pcall(function()
                    return invExport:GetPlayerItems(source)
                end)
                if ok then
                    debugPrint(('raw tgiann items=%s'):format(json.encode(items)))
                else
                    debugPrint(('raw tgiann fetch failed: %s'):format(items))
                end
            else
                debugPrint('inventory export missing GetPlayerItems')
            end
        end
        if not Config.OldInv then
            if Inventory == 'avp-grid' then
                local x = nil
                if item then
                    x = exports["custom-inventory"]:GetItemBy(src, {itemHash = item.itemHash})
                else
                    local i = exports["custom-inventory"]:GetItemsBy(src, {name = "album"})
                    for k,v in pairs(i) do
                        if v.meta and v.meta.pack == pack then
                            x = v
                            break
                        end
                    end
                end
                if x == nil then
                    cb('failed')
                    return
                end
                if x.meta and x.meta.stored then
                    cb(x.meta.stored)
                    return
                else
                    cb({})
                    return
                end
            end
            local x = {}
            if slot then
                x = slot
                if not x.metadata then
                    if x.info then
                        x.metadata = x.info
                    end
                end
                if x.metadata and x.metadata.stored then
                    cb(x.metadata.stored)
                else
                    cb({})
                end
            else
                x = t3.getItemsByName({target = source, item = 'album'})
                debugPrint(('albums found=%s data=%s'):format((x and #x or 0), json.encode(x)))
                local found = false
                for k,v in pairs(x) do
                    if not v.metadata then
                        if v.info then
                            v.metadata = v.info
                        end
                    end
                    if v.metadata and v.metadata.pack then
                        if v.metadata.pack == pack then
                            found = true
                            x = x[k]
                            break
                        end
                    end
                end
                if not found then
                    debugPrint('no album metadata matched pack')
                    x = {}
                end
                if tablelength(x) == 0 then
                    debugPrint('getStored -> failed (no album in inventory)')
                    cb('failed')
                    return
                end
                if x.metadata and x.metadata.stored then
                    debugPrint(('getStored success storedCount=%s'):format(#x.metadata.stored or 0))
                    cb(x.metadata.stored)
                else
                    debugPrint('getStored found album without stored data')
                    cb({})
                end
            end
        else
            local license = t3.getIdentifier({target = source})
            MySQL.Async.fetchAll("SELECT * FROM `tradingcards` WHERE `identifier` = @identifier", {
                ["@identifier"] = license,
            }, function(result)
                if result and #result ~= 0 then
                    local stored = json.decode(result[1].stored)
                    if stored[pack] ~= nil then
                        cb(stored[pack])
                    else
                        cb({})
                    end
                else
                    cb({})
                end
            end)
        end
    end})

    t3.createCallback({cb = 't3_tradingcards:getItemBySlot', func = function(source, cb, slot)
        if not slot then
            cb(nil)
            return
        end
        local item = t3.getItemBySlot({target = source, slot = slot})
        cb(item)
    end})

    RegisterServerEvent('t3_tradingcards:saveStored')
    AddEventHandler('t3_tradingcards:saveStored', function(pack, data, remove, slot, auto)
        local _source = source
        debugPrint(('saveStored src=%s pack=%s remove=%s slot=%s auto=%s'):format(_source or 'nil', pack or 'nil', tostring(remove), tostring(slot), tostring(auto)))
        if not Config.OldInv then
            if Inventory == 'avp-grid' then
                local x = nil
                if remove then
                    if Config.Debug then
                        print("1")
                        print(slot)
                    end
                    x = exports["custom-inventory"]:GetItemBy(src, {itemHash = slot})
                    if Config.Debug then
                        print("2")
                    end
                else
                    local i = exports["custom-inventory"]:GetItemsBy(src, {name = "album"})
                    for k,v in pairs(i) do
                        if v.meta and v.meta.pack == pack then
                            x = v
                            break
                        end
                    end
                end
                if Config.Debug then
                    print("3")
                    print(x.name)
                end
                local stored = {}
                if x.meta and x.meta.stored then
                    if Config.Debug then
                        print("4")
                    end
                    if remove then
                        if Config.Debug then
                            print("5")
                        end
                        for k,v in ipairs(x.meta.stored) do
                            if v.name == data.name then
                                table.remove(x.meta.stored, k)
                                if Config.Debug then
                                    print("6")
                                end
                            end
                        end
                    else
                        x.meta.stored[#x.meta.stored + 1] = data
                    end
                elseif x.meta then
                    if not remove then
                        x.meta.stored = {data}
                    end
                else
                    print("ERROR:NO ITEM INFO")
                end
                if Config.Debug then
                    print("7")
                end
                exports["custom-inventory"]:SetMetaData(src, {itemHash = x.itemHash}, x.meta)
                if Config.Debug then
                    print("8")
                end
                if not remove then
                    exports["custom-inventory"]:RemoveItemBy(src, 1, {itemHash = slot})
                end
                return
            end
            local x = nil
            if remove then
                x = t3.getItemBySlot({target = _source, slot = slot})
                debugPrint(('saveStored remove slot data=%s'):format(json.encode(x)))
            else
                local i = t3.getItemsByName({target = _source, item = 'album'})
                debugPrint(('saveStored albums=%s data=%s'):format((i and #i or 0), json.encode(i)))
                for k,v in pairs(i) do
                    if not v.metadata then
                        if v.info then
                            v.metadata = v.info
                        end
                    end
                    if v.metadata and v.metadata.pack == pack then
                        x = v
                        break
                    end
                end
                if not x then
                    debugPrint('saveStored no matching album found')
                end
            end
            local stored = {}
            if not x.metadata then
                if x.info then
                    x.metadata = x.info
                end
            end
            if x.metadata.stored then
                if remove then
                    for k,v in ipairs(x.metadata.stored) do
                        if v.card.card == data.card.card then
                            table.remove(x.metadata.stored, k)
                        end
                    end
                else
                    x.metadata.stored[#x.metadata.stored + 1] = data
                end
            else
                x.metadata.stored = {data}
            end
            if not remove and not auto then
                t3.removeItem({target = _source, item = 'tradingcard', qty = 1, slot = slot})
            end
            t3.setMetadata({target = _source, item = x.name or x.item or 'album', slot = x.slot, metadata = x.metadata})
            debugPrint('saveStored metadata updated')
        else
            local license = t3.getIdentifier({target = source})
            MySQL.Async.fetchAll("SELECT * FROM `tradingcards` WHERE `identifier` = @identifier", {
                ["@identifier"] = license,
            }, function(result)
                if result and #result ~= 0 then
                    local stored = json.decode(result[1].stored)
                    if stored[pack] ~= nil then
                        if remove then
                            for k,v in ipairs(stored[pack]) do
                                if v.name == data.name then
                                    table.remove(stored[pack], k)
                                end
                            end
                        else
                            stored[pack][#stored[pack] + 1] = data
                        end
                    else
                        if not remove then
                            stored[pack] = {data}
                        end
                    end
                    MySQL.Async.execute("UPDATE `tradingcards` SET `stored` = @stored WHERE `identifier` = @identifier", {
                        ["@stored"] = json.encode(stored),
                        ["@identifier"] = license,
                    })
                else
                    MySQL.Async.execute("INSERT INTO `tradingcards` (identifier, stored) VALUES (@identifier, @stored)", {
                        ["@identifier"] = license,
                        ["@stored"] = json.encode({[pack] = {data}}),
                    })
                end
            end)
            if not remove then
                t3.removeItem({target = _source, item = data.name, qty = 1})
            end
        end
    end)

    RegisterServerEvent('t3_tradingcards:giveCard')
    AddEventHandler('t3_tradingcards:giveCard', function(item,pack,shiny,card)
        if not Config.OldInv then
            if Inventory == 'avp-grid' then
                local src = source
                local Player = FW.Functions.GetPlayer(src)
                local imageUrl = buildCardImageUrl(item)
                Player.Functions.AddItem("tradingcard", 1, nil, {pack=pack,card=item,shiny=shiny,imageurl=imageUrl,image=imageUrl,customName=item,oldGrade=oldGrade})
                return
            end
            if card and card.card then
                local meta = card.card
                local imageUrl = meta.imageurl or meta.image or buildCardImageUrl(meta.card or item)
                meta.imageurl = imageUrl
                meta.image = imageUrl
                t3.addItem({target = source, item = "tradingcard", qty = 1, metadata = meta})
            else
                local imageUrl = buildCardImageUrl(item)
                t3.addItem({target = source, item = "tradingcard", qty = 1, metadata = {pack=pack,card=item,shiny=shiny,imageurl=imageUrl,image=imageUrl,label=item}})
            end
            return
        end
        t3.addItem({target = source, item = item, qty = 1})
    end)

    RegisterServerEvent('t3_tradingcards:passCard')
    AddEventHandler('t3_tradingcards:passCard', function(slot)
        local item = t3.getItemBySlot({target = source, slot = slot})
        TriggerClientEvent('t3_tradingcards:storeCard', source, item)
    end)

    RegisterServerEvent('t3_tradingcards:showTarget')
    AddEventHandler('t3_tradingcards:showTarget', function(target, data)
        TriggerClientEvent('t3_tradingcards:getShown', target, data, source)
    end)

    RegisterServerEvent('t3_tradingcards:closeSource')
    AddEventHandler('t3_tradingcards:closeSource', function(target, data)
        TriggerClientEvent('t3_tradingcards:closeFromTarget', target, data)
    end)

    RegisterServerEvent('t3_tradingcards:closeTarget')
    AddEventHandler('t3_tradingcards:closeTarget', function(target, data)
        TriggerClientEvent('t3_tradingcards:closeFromSource', target, data)
    end)

    RegisterServerEvent('t3_tradingcards:trySellAlbums')
    AddEventHandler('t3_tradingcards:trySellAlbums', function()
        local _source = source
        if not Config.OldInv then
            local full = {}
            if Inventory == 'avp-grid' then
                for k,v in pairs(Config.Packs) do
                    local x = exports["custom-inventory"]:GetItemsBy(_source, {name = "album"})
                    for k2,v2 in pairs(x) do
                        if v2.meta.pack == k and v2.meta.stored and #v2.meta.stored == (#Config.Packs[k].main + #Config.Packs[k].fill) then
                            if Config.Packs[k].sellable.enabled then
                                table.insert(full, {pack = k,slot = v2.itemHash,meta = v2.meta})
                            end
                        end
                    end
                end
                return
            else
                local x = t3.getItemsByName({target = _source, item = 'album'})
                for k,v in pairs(Config.Packs) do
                    for k2,v2 in pairs(x) do
                        if not v2.metadata then
                            if v2.info then
                                v2.metadata = v2.info
                            end
                        end
                        if v2.metadata.stored and #v2.metadata.stored == (#Config.Packs[k].main + #Config.Packs[k].fill) then
                            if Config.Packs[k].sellable.enabled then
                                table.insert(full, {pack = k,slot = v2.slot,meta = v2.metadata})
                            end
                        end
                    end
                end
            end
            if full ~= {} then
                TriggerClientEvent('t3_tradingcards:openSellMenu', _source, full)
            else
                t3.notify({target = _source, title = "Trading Cards", msg = Lang['NoAlbums'], type = "error"})
            end
        else
            local identifier = t3.getIdentifier({target = _source})
            MySQL.Async.fetchAll("SELECT * FROM `tradingcards` WHERE `identifier` = @identifier", {
                ["@identifier"] = identifier,
            }, function(result)
                if result and #result ~= 0 then
                    local full = {}
                    local stored = json.decode(result[1].stored)
                    for k,v in pairs(stored) do
                        if Config.Packs[k] and #v == (#Config.Packs[k].main + #Config.Packs[k].fill) then
                            if Config.Packs[k].sellable.enabled then
                                table.insert(full, {pack = k})
                            end
                        end
                    end
                    TriggerClientEvent('t3_tradingcards:openSellMenu', _source, full)
                else
                    t3.notify({target = _source, title = "Trading Cards", msg = Lang['NoAlbums'], type = "error"})
                end
            end)
        end
    end)

    RegisterServerEvent('t3_tradingcards:sellAlbum')
    AddEventHandler('t3_tradingcards:sellAlbum', function(data)
        local _source = source
        local pack = data.pack
        if not Config.OldInv then
            local slot = data.slot
            if Inventory == 'avp-grid' then
                local Player = FW.Functions.GetPlayer(_source)
                exports["custom-inventory"]:RemoveItemBy(_source, 1, {itemHash = slot})
                if Config.Packs[pack].sellable.item == 'money' then
                    Player.Functions.AddMoney('cash',Config.Packs[pack].sellable.amount)
                else
                    Player.Functions.AddItem(Config.Packs[pack].sellable.item, Config.Packs[pack].sellable.amount)
                end
                t3.notify({target = _source, title = "Trading Cards", msg = Lang['Sold'],type = "success"})
                return
            end
            t3.removeItem({target = _source, item = 'album', qty = 1, slot = slot})
            if Config.Packs[pack].sellable.item == 'money' then
                t3.addMoney({target = _source, money = Config.Packs[pack].sellable.amount})
            else
                t3.addItem({target = _source, item = Config.Packs[pack].sellable.item, qty = Config.Packs[pack].sellable.amount})
            end
            t3.notify({target = _source, title = "Trading Cards", msg = Lang['Sold'],type = "success"})
        else
            local identifier = t3.getIdentifier({target = _source})
            MySQL.Async.fetchAll("SELECT * FROM `tradingcards` WHERE `identifier` = @identifier", {
                ["@identifier"] = identifier,
            }, function(result)
                if result and #result ~= 0 then
                    local stored = json.decode(result[1].stored)
                    stored[pack] = {}
                    MySQL.Async.execute("UPDATE `tradingcards` SET `stored` = @stored WHERE `identifier` = @identifier", {
                        ["@stored"] = json.encode(stored),
                        ["@identifier"] = identifier,
                    })
                    if Config.Packs[pack].sellable.item == 'money' then
                        t3.addMoney({target = _source, money = Config.Packs[pack].sellable.amount})
                    else
                        t3.addItem({target = _source, item = Config.Packs[pack].sellable.item, qty = Config.Packs[pack].sellable.amount})
                    end
                    t3.notify({target = _source, title = "Trading Cards", msg = Lang['Sold'], type = "success"})
                end
            end)
        end
    end)
    RegisterNetEvent('t3_tradingcards:cheater')
    AddEventHandler('t3_tradingcards:cheater', function()
        local _source = source
        local name = GetPlayerName(_source)
        print(name.." is trying to exploit NUI")
    end)

    if not Config.OldInv then
        RegisterCommand('cardconvert', function(source, args, rawcommand)
            if source > 0 then
                if tonumber(args[1]) then
                    local target = tonumber(args[1])
                    for k,v in pairs(Config.Packs) do
                        for k2,v2 in pairs(v.main) do
                            local x = t3.getItemsByName({target = target, item = v2.name})
                            if #x > 0 then
                                for k3,v3 in pairs(x) do
                                    t3.removeItem({target = target, item = v3.name, qty = v3.count})
                                    local imageUrl = buildCardImageUrl(v3.name)
                                    t3.addItem({target = target, item = 'tradingcard', qty = v3.count, metadata = {pack=k,card=v3.name,shiny=v2.shiny,imageurl=imageUrl,image=imageUrl,label=v3.name}})
                                end
                            end
                        end
                    end
                end
            end
        end, true)
    end

    RegisterCommand('convertalbums', function(source, args, rawcommand)
        if source > 0 then
            if tonumber(args[1]) then
                local target = tonumber(args[1])
                local x = t3.getItemsByName({target = target, item = 'album'})
                if #x > 0 then
                    for k,v in pairs(x) do
                        if not v.metadata then
                            if v.info then
                                v.metadata = v.info
                            end
                        end
                        if v.metadata.stored then
                            for k2,v2 in pairs(v.metadata.stored) do
                                if not v2.card then
                                    local old = v2
                                    local imageUrl = buildCardImageUrl(old.name)
                                    v.metadata.stored[k2] = { slot = old.slot, card = { card = old.name, shiny = old.shiny, imageurl = imageUrl, image = imageUrl, label = old.name, oldGrade = old.oldGrade, pack = v.metadata.pack } }
                                end
                            end
                        end
                        t3.setMetadata({target = target, item = v.name or v.item or 'album', slot = v.slot, metadata = v.metadata})
                    end
                end
            end
        end
    end, true)

    ---[[
    RegisterCommand('fixalbums', function(source, args, rawcommand)
        if source > 0 then
            if tonumber(args[1]) then
                local target = tonumber(args[1])
                local x = t3.getItemsByName({target = target, item = 'album'})
                if #x > 0 then
                    for k,v in pairs(x) do
                        if not v.metadata then
                            if v.info then
                                v.metadata = v.info
                            end
                        end
                        if v.metadata.stored then
                            for k2,v2 in pairs(v.metadata.stored) do
                                if v2.card then
                                    if not v2.card.pack then
                                        local old = v2
                                        local imageUrl = buildCardImageUrl(old.card.card)
                                        v.metadata.stored[k2] = { slot = old.slot, card = { card = old.card.card, shiny = old.card.shiny, imageurl = imageUrl, image = imageUrl, label = old.card.card, oldGrade = old.card.oldGrade, pack = v.metadata.pack } }
                                    end
                                end
                            end
                        end
                        t3.setMetadata({target = target, item = v.name or v.item or 'album', slot = v.slot, metadata = v.metadata})
                    end
                end
            end
        end
    end,  true)
    --]]

    RegisterCommand('givepack', function(source, args, rawcommand)
        if source > 0 then
            if Config.Packs[args[1]] then
                t3.addItem({target = source, item = 'boosterpack', qty = args[2] or 1, metadata = {pack=args[1],image=args[1]..'boosterpack',label=args[1]..'boosterpack'}})
            else
                t3.notify({target = source, title = "Trading Cards", msg = Lang['InvalidPack'],type = "error"})
            end
        end
    end, true)

    RegisterCommand('givealbum', function(source, args, rawcommand)
        if source > 0 then
            if Config.Packs[args[1]] then
                t3.addItem({target = source, item = 'album', qty = args[2] or 1, metadata = {pack=args[1],image=args[1]..'album',label=args[1]..'album'}})
            else
                t3.notify({target = source, title = "Trading Cards", msg = Lang['InvalidPack'],type = "error"})
            end
        end
    end, true)

    RegisterCommand('givecard', function(source, args, rawcommand)
        if source > 0 then
            if Config.Packs[args[1]] then
                for k,v in pairs(Config.Packs[args[1]].main) do
                    if v.name == args[2] then
                        local imageUrl = buildCardImageUrl(args[2])
                        t3.addItem({target = source, item = 'tradingcard', qty = args[3] or 1, metadata = {pack=args[1],card=args[2],shiny=Config.Packs[args[1]].main[args[2]].shiny,imageurl=imageUrl,image=imageUrl,label=args[2]}})
                        return
                    end
                end
                for k,v in pairs(Config.Packs[args[1]].fill) do
                    if v.name == args[2] then
                        local imageUrl = buildCardImageUrl(args[2])
                        t3.addItem({target = source, item = 'tradingcard', qty = args[3] or 1, metadata = {pack=args[1],card=args[2],shiny=Config.Packs[args[1]].fill[args[2]].shiny,imageurl=imageUrl,image=imageUrl,label=args[2]}})
                        return
                    end
                end
                t3.notify({target = source, title = "Trading Cards", msg = Lang['InvalidCard'],type = "error"})
            end
        end
    end, true)
end)