math.randomseed(GetGameTimer())
local player, coords = nil, {}
local prop = nil
Cache = {}

local function normalizeClientItem(item, slotRef)
    if not item then
        return nil
    end
    if item.metadata and not item.info then
        item.info = item.metadata
    elseif item.info and not item.metadata then
        item.metadata = item.info
    elseif item.meta then
        item.metadata = item.meta
        if not item.info then
            item.info = item.meta
        end
    end
    if not item.slot and slotRef then
        item.slot = slotRef
    end
    return item
end

local function getItemMetadata(item)
    item = normalizeClientItem(item)
    if not item then
        return nil
    end
    return item.metadata or item.info or item.meta
end

local function getItemSlot(item)
    if not item then
        return nil
    end
    item = normalizeClientItem(item)
    return item.slot or item.itemSlot or item.slotId or item.hash
end

local function hasValidGrade(metadata)
    if not metadata then
        return false
    end

    local grade = metadata.grade
    if grade == nil then
        return false
    end

    if type(grade) == 'boolean' then
        return grade
    end

    if type(grade) == 'number' then
        return grade > 0
    end

    if type(grade) == 'string' then
        local trimmed = grade:match('^%s*(.-)%s*$'):lower()
        if trimmed == '' or trimmed == '0' or trimmed == '0.0' or trimmed == 'none' or trimmed == 'null' or trimmed == 'nil' or trimmed == 'ungraded' or trimmed == 'false' then
            return false
        end

        local normalized = trimmed:gsub(',', '.')
        local numeric = tonumber(normalized)
        if numeric then
            return numeric > 0
        end

        return false
    end

    return false
end

local function fetchItemBySlot(slot)
    if not slot then
        return nil
    end
    local p = promise.new()
    t3.triggerCallback({
        cb = 't3_tradingcards:getItemBySlot',
        func = function(result)
            p:resolve(result)
        end
    }, slot)
    local result = Citizen.Await(p)
    return normalizeClientItem(result, slot)
end
Citizen.CreateThread(function()
    while Framework == nil do
        Citizen.Wait(5)
    end
    Config.HTML.Packs = {}
    for k, v in pairs(Config.Packs) do
        Config.HTML.Packs[k] = {}
        for k2, v2 in pairs(v['main']) do
            table.insert(Config.HTML.Packs[k], v2)
        end
        for k2, v2 in pairs(v['fill']) do
            table.insert(Config.HTML.Packs[k], v2)
        end
    end
    if Framework == 'ESX' then
        RegisterNetEvent('esx:playerLoaded')
        AddEventHandler('esx:playerLoaded', function(xPlayer)
            SendNUIMessage({
                action = "setConfig",
                data = { config = Config.HTML, lang = Lang.HTML },
            })
        end)
    elseif Framework == 'QB' then
        RegisterNetEvent('QBCore:Client:OnPlayerLoaded')
        AddEventHandler('QBCore:Client:OnPlayerLoaded', function(Player)
            SendNUIMessage({
                action = "setConfig",
                data = { config = Config.HTML, lang = Lang.HTML },
            })
        end)
    end
    function loadModel(model)
        while not HasModelLoaded(GetHashKey(model)) do
            RequestModel(GetHashKey(model))
            Wait(50)
        end
    end

    function loadAnim(dict)
        while not HasAnimDictLoaded(dict) do
            RequestAnimDict(dict)
            Wait(50)
        end
    end

    RegisterNetEvent('t3_tradingcards:openPack')
    AddEventHandler('t3_tradingcards:openPack', function(pack)
        if Cache.openingCards then
            return
        end
        if not pack then
            print("no pack data to open?")
            return
        end
        local packConfig = Config.Packs[pack]
        if not packConfig then
            print(("t3_tradingcards: Pack '%s' nicht in Config definiert."):format(pack or "nil"))
            t3.notify({ title = "Trading Cards", msg = Lang['InvalidPack'] or "Ungültiges Pack", type = "error" })
            return
        end
        Cache.openingCards = true
        t3.closeInv()
        local coords = GetEntityCoords(PlayerPedId())
        loadModel("t3mpus_pokecard")
        prop = CreateObject(GetHashKey("t3mpus_pokecard"), coords.x, coords.y, coords.z + 1.2, true, true, true)
        AttachEntityToEntity(prop, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 28422), 0.06, 0.05, -0.032, -40.0,
            -130.0, -10.0, true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded("t3mpus_pokecard")
        loadAnim("delta@handle_cards")
        Citizen.CreateThread(function()
            TaskPlayAnim(PlayerPedId(), "delta@handle_cards", "open_pack_intro", 8.0, 8.0, -1, 18, 0.0, 0, 0, 0)
            Wait(2000)
            StopAnimTask(PlayerPedId(), "delta@handle_cards", "open_pack_intro", 1.0)
            TaskPlayAnim(PlayerPedId(), "delta@handle_cards", "remove_card_loop", 8.0, 8.0, -1, 18, 0.0, 0, 0, 0)
        end)
        Cache.cards = {}
        while #Cache.cards < packConfig.cardsPerPack.main do
            local randIndex = math.random(#packConfig.main)
            if math.random(1000) <= packConfig.main[randIndex].chance then
                local shiny = (packConfig.main[randIndex].shiny or false)
                table.insert(Cache.cards,
                    {
                        name = packConfig.main[randIndex].name,
                        shiny = shiny,
                        chance = packConfig.main[randIndex].chance,
                        pack = pack
                    })
            end
            Wait(0)
        end
        if #packConfig.fill > 0 then
            while #Cache.cards < packConfig.cardsPerPack.main + packConfig.cardsPerPack.fill do
                local randIndex = math.random(#packConfig.fill)
                if math.random(1000) <= packConfig.fill[randIndex].chance then
                    local shiny = (packConfig.fill[randIndex].shiny or false)
                    table.insert(Cache.cards,
                        {
                            name = packConfig.fill[randIndex].name,
                            shiny = shiny,
                            chance = packConfig.fill[randIndex].chance,
                            pack = pack
                        })
                end
                Wait(0)
            end
        end
        SetNuiFocus(true, true)
        if Config.EnableBlur then SetTimecycleModifier('hud_def_blur') end
        SendNUIMessage({
            action = "openPack",
            data = { packName = pack, cards = Cache.cards },
        })
    end)

    --[[
    function albumProp()
        local coords = GetEntityCoords(PlayerPedId())
        loadModel("t3mpus_pokebook")
        prop = CreateObject(GetHashKey("t3mpus_pokebook"), coords.x, coords.y, coords.z + 1.2, true, true, true)
        AttachEntityToEntity(prop, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 28422), 0.06, 0.05, -0.032, -40.0,
            -130.0, -10.0, true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded("t3mpus_pokebook")
        --loadAnim("delta@handle_cards")
        --Citizen.CreateThread(function()
        --    TaskPlayAnim(PlayerPedId(), "delta@handle_cards", "open_pack_intro", 8.0, 8.0, -1, 18, 0.0, 0, 0, 0)
        --end)
    end
    --]]

    if not Config.OldInv then
        t3.showMetadata({ metadata = { { name = "pack", label = "Pack" } } })

        local function handleUse(_, cb)
            cb(true)
        end

        local function resolveSlot(data, slot)
            local slotNumber = nil
            if type(slot) == 'table' then
                slotNumber = slot.slot or slot.itemSlot or slot.slotId
                return normalizeClientItem(slot, slotNumber)
            end
            if type(data) == 'table' and (data.metadata or data.info or data.meta) then
                slotNumber = data.slot or data.itemSlot or data.slotId or slot
                return normalizeClientItem(data, slotNumber)
            end
            local ref = slot or data
            if ref == nil then
                return nil
            end
            return fetchItemBySlot(ref)
        end

        exports('album', function(data, slot)
            slot = resolveSlot(data, slot)
            local metadata = getItemMetadata(slot) or {}
            local pack = metadata.pack
            if not pack then
                print("No metadata on this album item")
                return
            end
            local slots = (#Config.Packs[pack].main + #Config.Packs[pack].fill)
            handleUse(data, function(used)
                if used then
                    t3.triggerCallback({
                        cb = 't3_tradingcards:getStored',
                        func = function(result)
                            if result ~= {} then
                                SetNuiFocus(true, true)
                                if Config.EnableBlur then SetTimecycleModifier('hud_def_blur') end
                                Cache.album = { pack = { packName = pack, totalSlots = slots }, cards = result }
                                SendNUIMessage({
                                    action = "openAlbum",
                                    data = { pack = { packName = pack, totalSlots = slots }, cards = result },
                                })
                            end
                        end
                    }, pack, slot)
                    Cache.UsedSlot = getItemSlot(slot)
                end
            end)
        end)

        exports('boosterpack', function(data, slot)
            slot = resolveSlot(data, slot)
            local metadata = getItemMetadata(slot) or {}
            local pack = metadata.pack
            if not pack then
                print("No metadata on this boosterpack item")
                return
            end
            handleUse(data, function(used)
                if used then
                    TriggerEvent('t3_tradingcards:openPack', pack)
                end
            end)
        end)

        exports('useCard', function(data, slot)
            slot = resolveSlot(data, slot)
            local metadata = getItemMetadata(slot) or {}
            local pack = metadata.pack
            local card = metadata.card
            local shiny = metadata.shiny
            if not pack or not card then
                print("No metadata on this card item")
                return
            end
            handleUse(data, function(used)
                if used then
                    TriggerEvent('t3_tradingcards:openCard', pack, card, shiny, slot)
                end
            end)
        end)
    end

    RegisterNetEvent('t3_tradingcards:openAlbum')
    AddEventHandler('t3_tradingcards:openAlbum', function(pack, item)
        t3.closeInv()
        local slots = (#Config.Packs[pack].main + #Config.Packs[pack].fill)
        t3.triggerCallback({
            cb = 't3_tradingcards:getStored',
            func = function(result)
                if result ~= {} then
                    --albumProp()
                    SetNuiFocus(true, true)
                    if Config.EnableBlur then SetTimecycleModifier('hud_def_blur') end
                    Cache.album = { pack = { packName = pack, totalSlots = slots }, cards = result }
                    SendNUIMessage({
                        action = "openAlbum",
                        data = { pack = { packName = pack, totalSlots = slots }, cards = result },
                    })
                end
            end
        }, pack, item)
        if item then
            Cache.UsedSlot = item.slot
        end
    end)

    RegisterNetEvent('t3_tradingcards:openCard')
    AddEventHandler('t3_tradingcards:openCard', function(pack, name, shiny, item)
        t3.closeInv()
        Cache.openCard = { name = name, pack = pack, shiny = shiny, item = item }
        loadModel("t3_tradingcard")
        prop = CreateObject(GetHashKey("t3_tradingcard"), coords.x, coords.y, coords.z + 1.2, true, true, true)
        AttachEntityToEntity(prop, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 28422), 0.06, 0.05, -0.032, 140.0,
            -120.0, -10.0, true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded("t3_tradingcard")
        loadAnim("delta@handle_cards")
        TaskPlayAnim(PlayerPedId(), "delta@handle_cards", "view_card_intro", 8.0, 8.0, -1, 18, 0.0, 0, 0, 0)
        local grade = nil
        if item then
            Cache.Slot = getItemSlot(item)
            local metadata = getItemMetadata(item)
            if hasValidGrade(metadata) then
                grade = metadata.grade
            end
        end
        SetNuiFocus(true, true)
        if Config.EnableBlur then SetTimecycleModifier('hud_def_blur') end
        SendNUIMessage({
            action = "openCard",
            data = { packName = pack, name = name, shiny = shiny, grade = grade },
        })
    end)

    RegisterNetEvent('t3_tradingcards:getShown')
    AddEventHandler('t3_tradingcards:getShown', function(cardData, source)
        if Cache.openingCards then
            return
        end
        Cache.Source = source
        SetNuiFocus(true, true)
        if Config.EnableBlur then SetTimecycleModifier('hud_def_blur') end
        local shiny = { ["true"] = true, ["false"] = false }
        SendNUIMessage({
            action = "showCard",
            data = {
                packName = cardData.pack,
                name = cardData.name,
                shiny = shiny[cardData.shiny],
                grade = cardData.grade
            },
        })
    end)

    RegisterNetEvent('t3_tradingcards:closeFromTarget')
    AddEventHandler('t3_tradingcards:closeFromTarget', function(cardData)
        if Cache.openingCards then
            return
        end
        SendNUIMessage({
            action = "closeFromTarget",
            data = { packName = cardData.pack, name = cardData.name, shiny = cardData.shiny },
        })
    end)

    RegisterNetEvent('t3_tradingcards:closeFromSource')
    AddEventHandler('t3_tradingcards:closeFromSource', function(cardData)
        if Cache.openingCards then
            return
        end
        local shiny = { ["true"] = true, ["false"] = false }
        SendNUIMessage({
            action = "closeFromSource",
            data = { packName = cardData.pack, name = cardData.name, shiny = shiny[cardData.shiny] },
        })
    end)

    function format_int(number)
        local i, j, minus, int, fraction = tostring(number):find('([-]?)(%d+)([.]?%d*)')
        -- reverse the int-string and append a comma to all blocks of 3 digits
        int = int:reverse():gsub("(%d%d%d)", "%1,")
        -- reverse the int-string back remove an optional comma and put the
        -- optional minus and fractional part back
        return minus .. int:reverse():gsub("^,", "") .. fraction
    end

    RegisterNetEvent('t3_tradingcards:openSellMenu')
    AddEventHandler('t3_tradingcards:openSellMenu', function(packs)
        if #packs ~= 0 and packs ~= {} then
            if Config.Selling.contextType == 'qb' or Config.Selling.contextType == 'nh_v1' or Config.Selling.contextType == 'zf' then
                local menu = { { id = 1, header = Lang['SellTitle'], txt = Lang['SellDesc'], isMenuHeader = true }, }
                for k, v in pairs(packs) do
                    if Config.Packs[v.pack].sellable.item == 'money' then
                        table.insert(menu, {
                            id = k + 1,
                            header = Config.Packs[v.pack].sellable.label,
                            txt = Lang['Currency'] .. format_int(Config.Packs[v.pack].sellable.amount),
                            params = {
                                event = 't3_tradingcards:sellAlbum',
                                args = { pack = v },
                            }
                        })
                    else
                        table.insert(menu, {
                            id = k + 1,
                            header = Config.Packs[v.pack].sellable.label,
                            txt = Config.Packs[v.pack].sellable.item ..
                                ": x" .. format_int(Config.Packs[v.pack].sellable.amount),
                            params = {
                                event = 't3_tradingcards:sellAlbum',
                                args = { pack = v },
                            }
                        })
                    end
                end
                if Config.Selling.contextType == 'nh_v1' or Config.Selling.contextType == 'zf' then
                    TriggerEvent('nh-context:sendMenu', menu)
                elseif Config.Selling.contextType == 'qb' then
                    TriggerEvent('qb-menu:client:openMenu', menu)
                end
            elseif Config.Selling.contextType == 'nh_v2' then
                local menu = { { header = Lang['SellTitle'], context = Lang['SellDesc'] }, }
                for k, v in pairs(packs) do
                    if Config.Packs[v.pack].sellable.item == 'money' then
                        table.insert(menu, {
                            header = Config.Packs[v.pack].sellable.label,
                            context = Lang['Currency'] .. format_int(Config.Packs[v.pack].sellable.amount),
                            event = 't3_tradingcards:sellAlbum',
                            args = { pack = v },
                        })
                    else
                        table.insert(menu, {
                            id = k + 1,
                            header = Config.Packs[v.pack].sellable.label,
                            context = Config.Packs[v.pack].sellable.item ..
                                ": x" .. format_int(Config.Packs[v.pack].sellable.amount),
                            event = 't3_tradingcards:sellAlbum',
                            args = { pack = v },
                        })
                    end
                    TriggerEvent('nh-context:createMenu', menu)
                end
            elseif Config.Selling.contextType == 'ox' then
                local menu = { id = "album_menu", title = Lang['SellTitle'], description = Lang['SellDesc'], options = {} }
                for k, v in pairs(packs) do
                    if Config.Packs[v.pack].sellable.item == 'money' then
                        table.insert(menu.options, {
                            title = Config.Packs[v.pack].sellable.label,
                            description = Lang['Currency'] .. format_int(Config.Packs[v.pack].sellable.amount),
                            event = 't3_tradingcards:sellAlbum',
                            args = { pack = v },
                        })
                    else
                        table.insert(menu, {
                            title = Config.Packs[v.pack].sellable.label,
                            description = Config.Packs[v.pack].sellable.item ..
                                ": x" .. format_int(Config.Packs[v.pack].sellable.amount),
                            event = 't3_tradingcards:sellAlbum',
                            args = { pack = v },
                        })
                    end
                end
                lib.registerContext(menu)
                lib.showContext("album_menu")
            end
        else
            t3.notify({ title = "Trading Cards", msg = Lang['NoAlbums'], type = "error" })
        end
    end)

    RegisterNetEvent('t3_tradingcards:sellAlbum')
    AddEventHandler('t3_tradingcards:sellAlbum', function(data)
        TriggerServerEvent('t3_tradingcards:sellAlbum', data.pack)
    end)

    RegisterNUICallback("giveCard", function(data)
        local id = tonumber(data.id) + 1
        if not Cache.cards[id].given then
            if Config.AutoAddToAlbum then
                StoreCard({ pack = Cache.cards[id].pack, name = Cache.cards[id].name, shiny = Cache.cards[id].shiny },
                    true)
            else
                TriggerServerEvent('t3_tradingcards:giveCard', Cache.cards[id].name, Cache.cards[id].pack,
                    Cache.cards[id].shiny)
            end
            Cache.cards[id].given = true
            if DoesEntityExist(prop) and id ~= 1 then
                TaskPlayAnim(PlayerPedId(), "delta@handle_cards", "remove_card_loop", 8.0, 8.0, -1, 18, 0.0, 0, 0, 0)
            end
        else
            TriggerServerEvent('t3_tradingcards:cheater')
        end
    end)

    RegisterNUICallback("giveCardFromAlbum", function(d)
        if Cache.album and Cache.album.pack.packName == d.pack then
            local pass, cardIndex = false, nil
            for k, v in pairs(Cache.album.cards) do
                if v.card.card == d.name then
                    pass = true
                    cardIndex = k
                    break
                end
            end
            if pass == true then
                local data = {}
                for k, v in pairs(Config.Packs[d.pack].main) do
                    if v.name == d.name then
                        data = { slot = v.slot, card = Cache.album.cards[cardIndex].card }
                    end
                end
                if #data == 0 then
                    for k, v in pairs(Config.Packs[d.pack].fill) do
                        if v.name == d.name then
                            data = { slot = v.slot, card = Cache.album.cards[cardIndex].card }
                        end
                    end
                end
                Wait(200)
                if data ~= {} then
                    if cardIndex then
                        table.remove(Cache.album.cards, cardIndex)
                    end
                    TriggerServerEvent('t3_tradingcards:saveStored', d.pack, data, true, Cache.UsedSlot)
                    TriggerServerEvent('t3_tradingcards:giveCard', data.card.card, d.pack, data.card.shiny, data)
                else
                    print("Error, card not found in Config: " .. d.name)
                end
            else
                TriggerServerEvent('t3_tradingcards:cheater')
            end
        else
            TriggerServerEvent('t3_tradingcards:cheater')
        end
    end)

    RegisterNetEvent('t3_tradingcards:storeCard')
    AddEventHandler('t3_tradingcards:storeCard', function(slot)
        local metadata = getItemMetadata(slot) or {}
        card = { name = metadata.card, pack = metadata.pack, shiny = metadata.shiny, item = slot }
        StoreCard(card)
    end)

    function StoreCard(card, auto)
        local itemMetadata = getItemMetadata(card.item)
        if card.item and hasValidGrade(itemMetadata) then
            t3.notify({ title = "Trading Cards", msg = Lang['StoreGraded'], type = "error" })
            return
        end
        if card.item then
            slot = getItemSlot(card.item)
        else
            slot = Cache.Slot
        end
        local stored, failed = false, false
        t3.triggerCallback({
            cb = 't3_tradingcards:getStored',
            func = function(result)
                if result == 'failed' then
                    failed = true
                    if auto then
                        TriggerServerEvent('t3_tradingcards:giveCard', card.name, card.pack, card.shiny)
                    else
                        t3.notify({ title = "Trading Cards", msg = Lang['NoAlbum'], type = "error" })
                    end
                elseif result ~= {} then
                    for k, v in pairs(result) do
                        if v.card.card == card.name then
                            stored = true
                            if auto then
                                TriggerServerEvent('t3_tradingcards:giveCard', card.name, card.pack, card.shiny)
                                break
                            else
                                t3.notify({ title = "Trading Cards", msg = Lang['AlreadyStored'], type = "error" })
                            end
                        end
                    end
                end
            end
        }, card.pack)
        Wait(500)
        if stored == false and failed == false then
            local data = {}
            for k, v in pairs(Config.Packs[card.pack].main) do
                if v.name == card.name then
                    if card.item and itemMetadata then
                        data = { slot = v.slot, card = itemMetadata}
                    else
                        data = { slot = v.slot, card = { card = v.name, label = v.name, image = v.name, shiny = v.shiny, oldGrade = card.oldGrade, pack = card.pack }}
                    end
                end
            end
            if data.card == nil then
                for k2, v2 in pairs(Config.Packs[card.pack].fill) do
                    if v2.name == card.name then
                        if card.item and itemMetadata then
                            data = { slot = v2.slot, card = itemMetadata}
                        else
                            data = { slot = v2.slot, card = { card = v2.name, label = v2.name, image = v2.name, shiny = v2.shiny, oldGrade = card.oldGrade, pack = card.pack }}
                        end
                    end
                end
            end
            if data.card ~= nil then
                TriggerServerEvent('t3_tradingcards:saveStored', card.pack, data, false, slot, auto)
                t3.notify({ title = "Trading Cards", msg = Lang['Stored'] .. card.name, type = "success" })
            else
                print("Error, card not found in Config: " .. card.name)
            end
        end
    end

    RegisterNUICallback("storeCard", function(card)
        if Cache.openCard and Cache.openCard.name == card.name and Cache.openCard.pack == card.pack then
            card = Cache.openCard
            StoreCard(card)
        else
            TriggerServerEvent('t3_tradingcards:cheater')
        end
    end)

    RegisterNUICallback("showFriend", function(cardData)
        local shiny = { ["true"] = true, ["false"] = false }
        local closestPlayer, closestDistance = -1, 0
        if Framework == 'ESX' and FW and FW.Game and FW.Game.GetClosestPlayer then
            closestPlayer, closestDistance = FW.Game.GetClosestPlayer()
        elseif Framework == 'QB' and FW and FW.Functions and FW.Functions.GetClosestPlayer then
            closestPlayer, closestDistance = FW.Functions.GetClosestPlayer()
        end
        if closestPlayer ~= -1 and closestDistance < 5.0 then
            local targetId = GetPlayerServerId(closestPlayer)
            TriggerServerEvent('t3_tradingcards:showTarget', targetId, cardData)
            Cache.SentTo = targetId
            SendNUIMessage({
                action = "shown",
                data = { show = true, packName = cardData.pack, name = cardData.name, shiny = shiny[cardData.shiny] },
            })
        else
            SendNUIMessage({
                action = "shown",
                data = { show = false, packName = cardData.pack, name = cardData.name, shiny = shiny[cardData.shiny] },
            })
        end
    end)

    RegisterNUICallback("closeSource", function(data)
        TriggerServerEvent('t3_tradingcards:closeSource', Cache.Source, data)
        Cache.Source = nil
    end)

    RegisterNUICallback("closeTarget", function(data)
        if Cache.SentTo ~= nil then
            TriggerServerEvent('t3_tradingcards:closeTarget', Cache.SentTo, data)
            Cache.SentTo = nil
        end
    end)

    RegisterNUICallback("closeNUI", function()
        SetNuiFocus(false, false)
        if Config.EnableBlur then SetTimecycleModifier('default') end
        if DoesEntityExist(prop) then
            local handle = prop
            if IsEntityPlayingAnim(PlayerPedId(), "delta@handle_cards", "remove_card_loop", 3) then
                StopAnimTask(PlayerPedId(), "delta@handle_cards", "remove_card_loop", 1.0)
                Wait(50)
                TaskPlayAnim(PlayerPedId(), "delta@handle_cards", "open_pack_outro", 8.0, 8.0, -1, 16, 0.0, 0, 0, 0)
                Wait(1500)
            elseif IsEntityPlayingAnim(PlayerPedId(), "delta@handle_cards", "view_card_intro", 3) then
                StopAnimTask(PlayerPedId(), "delta@handle_cards", "view_card_intro", 1.0)
                Wait(50)
                TaskPlayAnim(PlayerPedId(), "delta@handle_cards", "view_card_outro", 8.0, 8.0, -1, 16, 0.0, 0, 0, 0)
                Wait(1500)
            end
            DeleteObject(handle)
        end
        Cache.album = nil
        Cache.cards = nil
        Cache.openCard = nil
        Cache.openingCards = nil
    end)

    -- Cache thread
    Citizen.CreateThread(function()
        while true do
            player = PlayerPedId()
            coords = GetEntityCoords(player)
            Citizen.Wait(500)
        end
    end)
    --Draw 3D Text
    local function draw3DText(x, y, z, text)
        local onScreen, _x, _y = World3dToScreen2d(x, y, z)
        local px, py, pz = table.unpack(GetGameplayCamCoord())
        local dist = GetDistanceBetweenCoords(px, py, pz, x, y, z, 1)
        local scale = ((1 / dist) * 2) * (1 / GetGameplayCamFov()) * 100
        if onScreen then
            SetTextColour(Config.Selling.textSettings.color.r, Config.Selling.textSettings.color.g,
                Config.Selling.textSettings.color.b, Config.Selling.textSettings.color.a)
            SetTextScale(0.0 * scale, 0.35 * scale)
            SetTextFont(Config.Selling.textSettings.font)
            SetTextProportional(1)
            SetTextCentre(true)
            SetTextDropshadow(1, 1, 1, 1, 255)
            BeginTextCommandWidth("STRING")
            AddTextComponentString(text)
            local height = GetTextScaleHeight(0.55 * scale, 4)
            local width = EndTextCommandGetWidth(4)
            SetTextEntry("STRING")
            AddTextComponentString(text)
            EndTextCommandDisplayText(_x, _y)
        end
    end
    --Marker thread
    if Config.Selling.enableAlbums or Config.Selling.enableCards then
        if not Config.Selling.useExport then
            if Config.Selling.type == 'marker' then
                Citizen.CreateThread(function()
                    local m = Config.Selling.marker
                    while true do
                        local sleep = 1000
                        local dist = #(coords - m.loc)
                        if dist < m.drawDist then
                            sleep = 1
                            DrawMarker(m.type, m.loc.x, m.loc.y, m.loc.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, m.scale.x,
                                m.scale.y,
                                m.scale.z, m.color.r, m.color.g, m.color.b, m.color.a, false, false, 2)
                            if dist <= 2.0 then
                                draw3DText(m.loc.x, m.loc.y, m.loc.z + 1.0, Lang['Marker'])
                                if IsControlJustReleased(0, 38) then
                                    TriggerServerEvent('t3_tradingcards:trySellAlbums')
                                end
                            end
                        end
                        Citizen.Wait(sleep)
                    end
                end)
            elseif Config.Selling.type == 'npc' then
                Citizen.CreateThread(function()
                    local n = Config.Selling.npc
                    loadModel(n.ped)
                    Ped = CreatePed(4, GetHashKey(n.ped), n.loc.x, n.loc.y, n.loc.z, n.heading, false, true)
                    FreezeEntityPosition(Ped, true)
                    SetEntityInvincible(Ped, true)
                    SetBlockingOfNonTemporaryEvents(Ped, true)
                    while true do
                        local sleep = 1000
                        local dist = #(coords - n.loc)
                        if dist < 2.0 then
                            sleep = 1
                            draw3DText(n.loc.x, n.loc.y, n.loc.z + 1.0, Lang['Marker'])
                            if IsControlJustReleased(0, 38) then
                                TriggerServerEvent('t3_tradingcards:trySellAlbums')
                            end
                        end
                        Citizen.Wait(sleep)
                    end
                end)
            end
        end
    end
    Wait(3000)
    SendNUIMessage({
        action = "setConfig",
        data = { config = Config.HTML, lang = Lang.HTML },
    })
    function openSellMenu()
        TriggerServerEvent('t3_tradingcards:trySellAlbums')
    end

    exports('openSellMenu', openSellMenu)
end)
