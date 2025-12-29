local player, coords, graded = nil, {}, false
Citizen.CreateThread(function()
    while Framework == nil do
        Citizen.Wait(5)
    end
    if Framework == 'ESX' then
        RegisterNetEvent('esx:playerLoaded')
        AddEventHandler('esx:playerLoaded', function(xPlayer)
            t3.triggerCallback({cb = 't3_tradingcards:anyGraded',func = function(result)
                if #result ~= 0 then
                    graded = true
                end
            end})
        end)
    elseif Framework == 'QB' then
        RegisterNetEvent('QBCore:Client:OnPlayerLoaded')
        AddEventHandler('QBCore:Client:OnPlayerLoaded', function(Player)
            t3.triggerCallback({cb = 't3_tradingcards:anyGraded',func = function(result)
                if #result ~= 0 then
                    graded = true
                end
            end})
        end)
    end
    t3.showMetadata({metadata = {{name="grade",label="Grade"}}})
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
local function draw3DTextG(x,y,z,text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoord())
    local dist = GetDistanceBetweenCoords(px, py, pz, x, y, z, 1)
    local scale = ((1 / dist) * 2) * (1 / GetGameplayCamFov()) * 100
    if onScreen then
        SetTextColour(Config.Grading.textSettings.color.r, Config.Grading.textSettings.color.g, Config.Grading.textSettings.color.b, Config.Grading.textSettings.color.a)
        SetTextScale(0.0 * scale, 0.35 * scale)
        SetTextFont(Config.Grading.textSettings.font)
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
function loadModel(model)
    while not HasModelLoaded(GetHashKey(model)) do
        RequestModel(GetHashKey(model))
        Citizen.Wait(50)
    end
end
--Marker thread
if Config.Grading.enable then
    if not Config.Grading.useExport then
        if Config.Grading.type == 'marker' then
            Citizen.CreateThread(function()
                local m = Config.Grading.marker
                while true do
                    local sleep = 1000
                    local dist = #(coords - m.loc)
                    if dist < m.drawDist then
                        sleep = 1
                        DrawMarker(m.type,m.loc.x,m.loc.y,m.loc.z,0.0,0.0,0.0,0.0,0.0,0.0,m.scale.x,m.scale.y,m.scale.z,m.color.r,m.color.g,m.color.b,m.color.a,false,false,2)
                        if dist <= 2.0 then
                            if graded then
                                draw3DTextG(m.loc.x,m.loc.y,m.loc.z+1.0,Lang['ColGraded'])
                                if IsControlJustReleased(0, 38) then
                                    TriggerServerEvent('t3_tradingcards:colGradedCards')
                                end
                            else
                                draw3DTextG(m.loc.x,m.loc.y,m.loc.z+1.0,Lang['Grade'])
                                if IsControlJustReleased(0, 38) then
                                    TriggerServerEvent('t3_tradingcards:tryGradeCards')
                                end
                            end
                        end
                    end
                    Citizen.Wait(sleep)
                end
            end)
        elseif Config.Grading.type == 'npc' then
            Citizen.CreateThread(function()
                local n = Config.Grading.npc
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
                            if graded then
                                draw3DTextG(n.loc.x,n.loc.y,n.loc.z+1.0,Lang['ColGraded'])
                                if IsControlJustReleased(0, 38) then
                                    TriggerServerEvent('t3_tradingcards:colGradedCards')
                                end
                            else
                                draw3DTextG(n.loc.x,n.loc.y,n.loc.z+1.0,Lang['Grade'])
                                if IsControlJustReleased(0, 38) then
                                    TriggerServerEvent('t3_tradingcards:tryGradeCards')
                                end
                            end
                    end
                    Citizen.Wait(sleep)
                end
            end)
        end
    end
end

if Inventory == 'avp-grid' then
    RegisterNetEvent('t3_tradingcards:openGradeMenu')
    AddEventHandler('t3_tradingcards:openGradeMenu', function(list)
        if #list ~= 0 and list ~= {} then
            if Config.Selling.contextType == 'qb' or Config.Selling.contextType == 'nh_v1' or Config.Selling.contextType == 'zf' then
                local menu = {{id=1,header = Lang['GradeTitle'],txt=Lang['GradeDesc'],isMenuHeader = true},}
                for k,v in pairs(list) do
                    table.insert(menu, {
                        id = k+1,
                        header = v.meta.card,
                        txt = Lang['Currency']..format_int(Config.Grading.cost),
                        params = {
                            event = 't3_tradingcards:gradeCard',
                            args = {pack = v.meta.pack, card = v.meta.card, shiny = v.meta.shiny, slot = v.itemHash},
                        }
                    })
                end
                if Config.Selling.contextType == 'nh_v1' or Config.Selling.contextType == 'zf' then
                    TriggerEvent('nh-context:sendMenu', menu)
                elseif Config.Selling.contextType == 'qb' then
                    TriggerEvent('qb-menu:client:openMenu', menu)
                end
            end
        else
            t3.notify({msg = Lang['NoCards'], title = "Trading Cards", type = "error"})
        end
    end)
else
    RegisterNetEvent('t3_tradingcards:openGradeMenu')
    AddEventHandler('t3_tradingcards:openGradeMenu', function(list)
        if #list ~= 0 and list ~= {} then
            if Config.Selling.contextType == 'qb' or Config.Selling.contextType == 'nh_v1' or Config.Selling.contextType == 'zf' then
                local menu = {{id=1,header = Lang['GradeTitle'],txt=Lang['GradeDesc'],isMenuHeader = true},}
                for k,v in pairs(list) do
                    table.insert(menu, {
                        id = k+1,
                        header = v.metadata.card,
                        txt = Lang['Currency']..format_int(Config.Grading.cost),
                        params = {
                            event = 't3_tradingcards:gradeCard',
                            args = {pack = v.metadata.pack, card = v.metadata.card, shiny = v.metadata.shiny, slot = v.slot},
                        }
                    })
                end
                if Config.Selling.contextType == 'nh_v1' or Config.Selling.contextType == 'zf' then
                    TriggerEvent('nh-context:sendMenu', menu)
                elseif Config.Selling.contextType == 'qb' then
                    TriggerEvent('qb-menu:client:openMenu', menu)
                end
            elseif Config.Selling.contextType == 'nh_v2' then
                local menu = {{header = Lang['GradeTitle'],context=Lang['GradeDesc']},}
                for k,v in pairs(list) do
                    table.insert(menu, {
                        header = v.metadata.card,
                        context = Lang['Currency']..format_int(Config.Grading.cost),
                        event = 't3_tradingcards:gradeCard',
                        args = {pack = v.metadata.pack, card = v.metadata.card, shiny = v.metadata.shiny, slot = v.slot},
                    })
                end
                TriggerEvent('nh-context:createMenu', menu)
            elseif Config.Selling.contextType == 'ox' then
                local menu = {id="grading_menu",title = Lang['GradeTitle'],description=Lang['GradeDesc'],options={}}
                for k,v in pairs(list) do
                    table.insert(menu.options, {
                        title = v.metadata.card,
                        description = Lang['Currency']..format_int(Config.Grading.cost),
                        event = 't3_tradingcards:gradeCard',
                        args = {pack = v.metadata.pack, card = v.metadata.card, shiny = v.metadata.shiny, slot = v.slot},
                    })
                end
                lib.registerContext(menu)
                lib.showContext("grading_menu")
            end
        else
            t3.notify({msg = Lang['NoCards'], title = "Trading Cards", type = "error"})
        end
    end)
end
RegisterNetEvent('t3_tradingcards:gradeCard')
AddEventHandler('t3_tradingcards:gradeCard', function(data)
    TriggerServerEvent('t3_tradingcards:gradeCard', data)
end)
RegisterNetEvent('t3_tradingcards:updateGraded')
AddEventHandler('t3_tradingcards:updateGraded', function(data)
    graded = data
end)

RegisterNUICallback("removeGrade", function(data)
    TriggerServerEvent('t3_tradingcards:removeGrade', data)
end)

function gradedCardsToCollect()
    return graded
end
exports('gradedCardsToCollect', gradedCardsToCollect)

function gradingMenu()
    TriggerServerEvent('t3_tradingcards:tryGradeCards')
end
exports('gradingMenu', gradingMenu)

function collectGradedCards()
    if graded then
        TriggerServerEvent('t3_tradingcards:colGradedCards')
    end
end
exports('collectGradedCards', collectGradedCards)