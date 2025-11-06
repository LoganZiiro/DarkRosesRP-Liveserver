local playerOnDuty = false

-- if you are using a tatto shop you may need to edit this code
function editHairOverlay(playerPed, val)
    local isMale = GetEntityModel(playerPed) == 1885233650
    local pedDecoration = GetPedDecorations(playerPed) -- Get Old Tattoo Value
    ClearPedDecorations(playerPed)                     -- Reset All Tattos

    if val > 0 then
        local configData = isMale and config.hairOverlaysMale[val] or config.hairOverlaysFemale[val]
        if configData then
            AddPedDecorationFromHashes(playerPed, joaat(configData.collection), joaat(configData.overlay)) -- Apply new hair overlay
        end
    end

    for i = 1, #pedDecoration do                                                            -- Restore Old Tattoos
        local hash = utilty.toSigned(pedDecoration[i][2])
        if not config.hairOverlaysHash[hash] then                                           -- If not old hair overlay value
            AddPedDecorationFromHashes(playerPed, pedDecoration[i][1], pedDecoration[i][2]) -- Aply old tattoo
        end
    end
end

---@return boolean
function getOnDutyState()
    if config.framework == "qb" then
        return playerOnDuty
    else
        -- ESX does not have a duty system
        return false
    end
end

-- QB Core update player onDuty state
RegisterNetEvent('QBCore:Client:SetDuty', function(newDuty)
    playerOnDuty = newDuty
end)

---@param wardrobeType? "barber" | "clothing"
function openWardobeMenu(wardrobeType)
    assert((config.clothingAsItem and wardrobeType == "barber") or not config.clothingAsItem, "Clothing wardrobe menu is disabled when 'clothingAsItem' is enabled in the config! Pls use outfit stash event or export")

    local isMenuWardobe = wardrobeType == "barber" or wardrobeType == "clothing"
    assert(isMenuWardobe, ("Invalid wardrobe type: %s! Type must be 'berber' or 'clothing'"):format(tostring(wardrobeType)))

    uiUtilty.sendNui("changeStatePlayerWardrobeMenu", wardrobeType)
    SetNuiFocus(true, true)
end

exports('OpenWardobeMenu', openWardobeMenu)

function openOutfitStash(name)
    assert(config.clothingAsItem, "Outfit stash is disabled when 'clothingAsItem' is disabled in the config! Pls use wardrobe menu event or export")
    name = name or ("wardrobe_%s_%s"):format("default", PlayerData.citizenid or PlayerData.identifier)
    TriggerServerEvent("tgiann-clothing:server:openWardobeMenu", name)
end

exports('OpenOutfitStash', openOutfitStash)

RegisterNetEvent('tgiann-clothing:openWardobeMenu')
AddEventHandler('tgiann-clothing:openWardobeMenu', openWardobeMenu)

-- QB open outfit menu event
RegisterNetEvent('qb-clothing:client:openOutfitMenu')
AddEventHandler('qb-clothing:client:openOutfitMenu', openWardobeMenu)

RegisterNetEvent('tgiann-clothing:openOutfitStash')
AddEventHandler('tgiann-clothing:openOutfitStash', openOutfitStash)

RegisterNetEvent("tgiann-core:notifData")
---@param text string
---@param _ "primary" | "success" | "error"
---@param time? number
AddEventHandler("tgiann-core:notifData", function(text, _, time)
    uiUtilty.sendNui("notif", { text = text, time = time or 5000 })
end)

RegisterNetEvent('qb-clothing:client:loadPlayerClothing') -- QB Multichar load ped
AddEventHandler('qb-clothing:client:loadPlayerClothing', loadPedClothing)

function removeWeapon()
    TriggerEvent("inventory:client:removeWeapon")
end

function canRefreshSkin()
    --return not exports["qb-customs"]:inMechanicMenu()
    return true
end

function uiIsOpen(open)
    if open then
        TriggerEvent("tgiann-hud:ui", false)
        TriggerEvent("tgiann-lumihud:ui", false)
    else
        TriggerEvent("tgiann-hud:ui", true)
        TriggerEvent("tgiann-lumihud:ui", true)
    end
    if config.displayRadar then
        DisplayRadar(not open)
    end
end

function genderToModel(PlayerData)
    if config.framework == "qb" then
        return PlayerData.charinfo.gender == 1 and `mp_f_freemode_01` or `mp_m_freemode_01`
    else
        return PlayerData.sex == "f" and `mp_f_freemode_01` or `mp_m_freemode_01`
    end
end

function customCamActivated()

end

function teleportPlayer(x, y, z)
    SetEntityCoords(PlayerPedId(), x, y, z, false, false, false, false)
end

function canInspect()
    return true
end

function setHealth(ped, health)
    SetEntityHealth(ped, health)
end

function setArmour(ped, armor)
    SetPedArmour(ped, armor)
end

function skinLoaded(firstChar)
    ClearPedScubaGearVariation(PlayerPedId())
    TriggerEvent("esx_tatoo:loadTattoo")
    TriggerEvent("tgiann-bettercombat:setLastWalking")
    if config.framework == "esx" and firstChar then
        Wait(2000)
        RenderScriptCams(false, false, 1, true, true)
        DoScreenFadeIn(0)
    end
    SetFocusEntity(PlayerPedId())
end

function createFirstCharacterBefore()
    --exports["tgiann-wiki"]:startWiki()
    TriggerEvent("tgiann-main:afk-control", false)
    TriggerServerEvent("jsfour-idcard:give-idCard")
end

function firstCharacterCreated()
    if config.framework == "esx" then
        Wait(2000)
        RenderScriptCams(false, false, 1, true, true)
        DoScreenFadeIn(0)
    end
    SetFocusEntity(PlayerPedId())
    TriggerEvent("tgiann-main:afk-control", true)
    TriggerEvent('tgiann-main:checkProfileSettings')
end

function getHealthAndArmor(fristLoaded)
    local health, armor = fristLoaded and PlayerData?.metadata?.health or GetEntityHealth(PlayerPedId()), fristLoaded and PlayerData?.metadata?.armor or GetPedArmour(PlayerPedId())
    return health, armor
end

---@return string, number
function getPlayerJobNameGrade()
    if not PlayerData.job then PlayerData = tgiCoreExports:getPlayerData() end
    if not PlayerData.job then return "unemployed", 0 end
    if config.framework == "esx" then
        return PlayerData.job.name, tonumber(PlayerData.job.grade)
    else
        return PlayerData.job.name, tonumber(PlayerData.job.grade.level)
    end
end

---@param wardrobeType "barber" | "clothing"
---@return boolean, string @true, send error notification message
function editableCanOpenItemWardrobe(wardrobeType)
    return true, "editableCantOpenWardrobeItem"
end

local zoneEnter = function(index)
    if zoneInterVal then return end

    local store = config.stores[index]

    if store.jobs then
        local jobName = getPlayerJobNameGrade()
        if not lib.table.contains(store.jobs, jobName) then
            return
        end
    end

    exports["tgiann-core"]:contextOpen("tgiann_clothing_1", "H", store.shopType == "barber" and t("blipBarberShop") or store.shopType == "clothing" and t("blipClothingShop") or t("blipTattooShop"))

    zoneInterVal = SetInterval(function()
        if IsControlJustPressed(0, 74) then
            exports["tgiann-core"]:contextClose("tgiann_clothing_1")
            if store.shopType == "clothing" then
                uiUtilty.openMenu({
                    allowedMenus = { [0] = false, [1] = true, [2] = false, [3] = true, [4] = false },
                    clotheList = store.clotheList,
                    shopIndex = index,
                    menuType = "shop",
                })
            elseif store.shopType == "barber" then
                uiUtilty.openMenu({
                    allowedMenus = { [0] = false, [1] = false, [2] = true, [3] = false, [4] = false },
                    shopIndex = index,
                    menuType = "barber",
                })
            elseif store.shopType == "tattoo" and config.tattoo.active then
                uiUtilty.openMenu({
                    allowedMenus = { [0] = false, [1] = false, [2] = false, [3] = false, [4] = true },
                    shopIndex = index,
                    menuType = "tattoo",
                })
            end
        end
    end)
end

local zoneExit = function()
    if zoneInterVal then zoneInterVal = ClearInterval(zoneInterVal) end
    exports["tgiann-core"]:contextClose("tgiann_clothing_1")
end

for i = 1, #config.stores do
    local store = config.stores[i]

    if (store.shopType == "tatto" and config.tattoo.active) or store.shopType ~= "tatto" then
        zone = store.zone()
        zone.onEnter = function() zoneEnter(i) end
        zone.onExit = function() zoneExit() end
    end
end
