if Config.Grading.enable and Config.OldInv then
    print("ERROR: CANNOT ENABLE GRADING IF METADATA IS NOT ENABLED")
    print("PLEASE DISABLE GRADING OR ENABLE METADATA")
end
math.randomseed(os.time())
Cache, N = {}, 0
Grades = Config.Grades

local function debugPrint(...)
    if Config.Debug then
        print('[t3_tradingcards][grading]', ...)
    end
end

local function formatGradeSuffix(grade)
    if not grade then
        return nil
    end
    local gradeStr = tostring(grade):gsub(',', '.'):match('^%s*(.-)%s*$')
    if not gradeStr or gradeStr == '' then
        return nil
    end
    gradeStr = gradeStr:gsub('%.', '')
    if gradeStr == '' then
        return nil
    end
    return gradeStr
end

local function buildCardImageUrl(cardName, grade)
    local card = cardName or 'none'
    if grade then
        local suffix = formatGradeSuffix(grade)
        if suffix then
            return ('nui://inventory_images/images/%s-graded-%s.webp'):format(card, suffix)
        end
        return ('nui://inventory_images/images/%s-graded.webp'):format(card)
    end
    return ('nui://inventory_images/images/%s.webp'):format(card)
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
RegisterServerEvent('t3_tradingcards:tryGradeCards', function()
    local _source = source
    local x = t3.getItemsByName({target = _source, item = 'tradingcard'})
    debugPrint(('tryGradeCards src=%s raw=%s'):format(_source, json.encode(x)))
    local ret = {}
    for k,v in pairs(x) do
        if not v.metadata then
            if v.info then
                v.metadata = v.info
            end
        end
        if not hasValidGrade(v.metadata) then
            table.insert(ret, v)
            debugPrint(('candidate slot=%s name=%s meta=%s'):format(v.slot or 'nil', v.name or 'nil', json.encode(v.metadata)))
        else
            debugPrint(('skip slot=%s name=%s grade=%s'):format(v.slot or 'nil', v.name or 'nil', json.encode(v.metadata and v.metadata.grade)))
        end
    end
    debugPrint(('graded menu count=%s'):format(#ret))
    TriggerClientEvent('t3_tradingcards:openGradeMenu', _source, ret)
end)
RegisterServerEvent('t3_tradingcards:gradeCard', function(data)
    local _source = source
    local money = t3.getMoney({target = _source, account = 'money'})
    if t3.removeMoney({target = _source, money = Config.Grading.cost}) then
        Citizen.CreateThread(function()
            local x = t3.getItemBySlot({target = _source, slot = data.slot})
            t3.removeItem({target = _source, item = 'tradingcard', qty = 1, slot = data.slot})
            t3.notify(_source, {msg = data.card..Lang['CardSent'], title = "Trading Cards", type = "success"})
            local canGrade = true
            local identifier = t3.getIdentifier({target = _source})
            if not Cache[identifier] then
                Cache[identifier] = {}
            end
            N = N+1
            local key = "K"..N
            Cache[identifier][key] = {data = data, graded = false}
            for k,v in pairs(Config.Blacklist) do
                if v.pack == data.pack and v.card == data.card then
                    canGrade = false
                end
            end
            if canGrade then
                local n = math.random(100)
                local grade = 0
                for k,v in ipairs(Grades) do
                    if n >= v.chance then
                        grade = tonumber(v.grade)
                    end
                end
                if not x.metadata then
                    if x.info then
                        x.metadata = x.info
                    end
                end
                if x.metadata.oldGrade and grade > x.metadata.oldGrade then grade = x.metadata.oldGrade end
                Wait(50)
                Cache[identifier][key].data.grade = grade
            end
            Citizen.Wait(Config.Grading.time*1000)
            Cache[identifier][key].graded = true
            if canGrade then
                t3.notify(_source, {msg = data.card..Lang['Graded'], title = "Trading Cards", type = "success"})
            else
                t3.notify(_source, {msg = data.card..Lang['NotGraded'], title = "Trading Cards", type = "error"})
            end
            TriggerClientEvent('t3_tradingcards:updateGraded', _source, true)
        end)
    else
        t3.notify(_source, {msg = Lang['NoFunds'], title = "Trading Cards", type = "error"})
    end
end)
t3.createCallback({cb = 't3_tradingcards:anyGraded', func = function(source, cb)
    local _source = source
    local identifier = t3.getIdentifier({target = _source})
    if Cache[identifier] then
        ret = {}
        for k,v in pairs(Cache[identifier]) do
            table.insert(ret, v)
        end
        cb(ret)
    else
        cb({})
    end
end})
function tablelength(T)
    local count = 0
    for _ in pairs(T) do count = count + 1 end
    return count
end
RegisterServerEvent('t3_tradingcards:colGradedCards', function()
    local _source = source
    local identifier = t3.getIdentifier({target = _source})
    if Cache[identifier] then
        for k,v in pairs(Cache[identifier]) do
            if v.graded then
                local cardName = v.data.card or 'none'
                local imageUrl = buildCardImageUrl(cardName, v.data.grade)
                local metadata = {
                    pack = v.data.pack,
                    card = v.data.card,
                    shiny = v.data.shiny,
                    imageurl = imageUrl,
                    image = imageUrl,
                    label = v.data.card,
                    grade = v.data.grade
                }
                t3.addItem({target = _source, item = 'tradingcard', qty = 1, metadata = metadata})
                Cache[identifier][k] = nil
            end
        end
        TriggerClientEvent('t3_tradingcards:updateGraded', _source, false)
        if tablelength(Cache[identifier]) == 0 then
            Cache[identifier] = nil
        end
    end
end)
RegisterServerEvent('t3_tradingcards:removeGrade', function(data)
    local _source = source
    local x = t3.getItemsByName({target = _source, item = 'tradingcard'})
    for k,v in pairs(x) do
        if not v.metadata then
            if v.info then
                v.metadata = v.info
            end
        end
        if v.metadata.pack == data.pack and v.metadata.card == data.name and v.metadata.grade == data.grade then
            x = v
            break
        end
    end
    x.metadata.oldGrade = data.grade
    x.metadata.grade = nil
    if x.metadata then
        local cardName = x.metadata.card or 'none'
        local imageUrl = buildCardImageUrl(cardName)
        x.metadata.imageurl = imageUrl
        x.metadata.image = imageUrl
    end
    t3.setMetadata({target = _source, slot = x.slot, metadata = x.metadata})
end)