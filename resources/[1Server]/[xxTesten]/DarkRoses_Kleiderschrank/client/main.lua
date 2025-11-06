local ESX = exports["es_extended"]:getSharedObject()
local PlayerData = {}
local isNearWardrobe = false
local currentWardrobe = nil

-- ox_lib ist bereits über shared_script verfügbar

-- Initialisierung
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
end)

-- Blips erstellen
CreateThread(function()
    for _, wardrobe in pairs(Config.Wardrobes) do
        if wardrobe.blip.enabled then
            local blip = AddBlipForCoord(wardrobe.coords.x, wardrobe.coords.y, wardrobe.coords.z)
            SetBlipSprite(blip, wardrobe.blip.sprite)
            SetBlipColour(blip, wardrobe.blip.color)
            SetBlipScale(blip, wardrobe.blip.scale)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(wardrobe.blip.name)
            EndTextCommandSetBlipName(blip)
        end
    end
end)

-- 3D Text anzeigen
CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        
        isNearWardrobe = false
        currentWardrobe = nil
        
        for i, wardrobe in pairs(Config.Wardrobes) do
            local distance = #(playerCoords - wardrobe.coords)
            
            if distance < Config.InteractionDistance then
                sleep = 0
                isNearWardrobe = true
                currentWardrobe = i
                
                if Config.Use3DText then
                    DrawText3D(wardrobe.coords.x, wardrobe.coords.y, wardrobe.coords.z + 1.0, "[E] " .. wardrobe.label)
                end
                
                if IsControlJustReleased(0, 38) then -- E Taste
                    OpenWardrobeMenu()
                end
                break
            end
        end
        
        Wait(sleep)
    end
end)

-- 3D Text Funktion
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local camCoords = GetGameplayCamCoord()
    local distance = #(camCoords - vector3(x, y, z))
    
    local scale = (1 / distance) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    scale = scale * fov
    
    if onScreen then
        SetTextScale(0.0 * scale, 0.55 * scale)
        SetTextFont(0)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(2, 0, 0, 0, 150)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

-- Hauptmenü öffnen
function OpenWardrobeMenu()
    lib.registerContext({
        id = 'wardrobe_main_menu',
        title = 'Kleiderschrank',
        options = {
            {
                title = 'Outfit speichern',
                description = 'Speichere dein aktuelles Outfit',
                icon = 'floppy-disk',
                onSelect = function()
                    print('^2[Wardrobe] Outfit speichern wurde geklickt')
                    -- Context-Menü schließen
                    lib.hideContext()
                    -- Kurze Verzögerung
                    Wait(100)
                    SaveOutfit()
                end
            },
            {
                title = 'Outfit anziehen',
                description = 'Ziehe ein gespeichertes Outfit an',
                icon = 'shirt',
                onSelect = function()
                    LoadOutfitMenu()
                end
            },
            {
                title = 'Outfit löschen',
                description = 'Lösche ein gespeichertes Outfit',
                icon = 'trash',
                onSelect = function()
                    DeleteOutfitMenu()
                end
            }
        }
    })
    
    lib.showContext('wardrobe_main_menu')
end

-- Outfit speichern
function SaveOutfit()
    print('^2[Wardrobe] SaveOutfit aufgerufen')
    
    -- Öffne Input-Dialog in einem Thread, um Timing-Probleme zu vermeiden
    CreateThread(function()
        Wait(300) -- Warte etwas länger, damit das Context-Menü vollständig geschlossen ist
        
        -- Verwende inputDialog mit korrekter Syntax
        local inputResult = lib.inputDialog('Outfit speichern', {
            {
                type = 'input',
                label = 'Outfit Name',
                description = 'Gib einen Namen für dein Outfit ein',
                required = true,
                min = 1,
                max = 50
            }
        })
        
        print('^2[Wardrobe] inputDialog Ergebnis:', inputResult and json.encode(inputResult) or 'nil')
        
        -- Prüfe ob der Dialog abgebrochen wurde
        if not inputResult then
            print('^1[Wardrobe] Dialog wurde abgebrochen - verwende Fallback Keyboard Input')
            -- Fallback: Verwende einen einfachen Keyboard-Input
            local outfitName = GetUserInput('Outfit Name: ', 50)
            if outfitName and outfitName ~= '' then
                print('^2[Wardrobe] Fallback Input Name:', outfitName)
                ProcessOutfitSave(outfitName)
            else
                lib.notify({
                    title = 'Info',
                    description = 'Kein Name eingegeben',
                    type = 'inform'
                })
            end
            return
        end
        
        -- Prüfe ob Eingabe vorhanden ist
        if not inputResult[1] or inputResult[1] == '' then
            print('^1[Wardrobe] Keine Eingabe erhalten oder leer')
            lib.notify({
                title = 'Info',
                description = 'Bitte gib einen Namen ein',
                type = 'inform'
            })
            return
        end
        
        local outfitName = inputResult[1]
        print('^2[Wardrobe] Outfit Name:', outfitName)
        ProcessOutfitSave(outfitName)
    end)
end

-- Funktion: Sammle aktuelle Kleidung vom Ped
function GetCurrentPedClothing()
    local ped = PlayerPedId()
    local skinData = {}
    
    -- Geschlecht bestimmen (0 = männlich, 1 = weiblich)
    local model = GetEntityModel(ped)
    if model == GetHashKey("mp_m_freemode_01") then
        skinData.sex = 0
    elseif model == GetHashKey("mp_f_freemode_01") then
        skinData.sex = 1
    else
        -- Fallback: Prüfe anhand der Kleidung
        skinData.sex = GetPedDrawableVariation(ped, 0) == 0 and 0 or 1
    end
    
    -- Ped Model
    skinData.ped = model
    
    -- Haare
    skinData.hair_1 = GetPedDrawableVariation(ped, 2)
    skinData.hair_2 = GetPedTextureVariation(ped, 2)
    local hairColor = GetPedHairColor(ped)
    skinData.hair_color_1 = hairColor
    skinData.hair_color_2 = GetPedHairColor(ped, 1) or hairColor
    
    -- Oberkörper
    skinData.tshirt_1 = GetPedDrawableVariation(ped, 8)
    skinData.tshirt_2 = GetPedTextureVariation(ped, 8)
    skinData.torso_1 = GetPedDrawableVariation(ped, 11)
    skinData.torso_2 = GetPedTextureVariation(ped, 11)
    skinData.decals_1 = GetPedDrawableVariation(ped, 10)
    skinData.decals_2 = GetPedTextureVariation(ped, 10)
    
    -- Arme
    skinData.arms = GetPedDrawableVariation(ped, 3)
    skinData.arms_2 = GetPedTextureVariation(ped, 3)
    
    -- Hosen
    skinData.pants_1 = GetPedDrawableVariation(ped, 4)
    skinData.pants_2 = GetPedTextureVariation(ped, 4)
    
    -- Schuhe
    skinData.shoes_1 = GetPedDrawableVariation(ped, 6)
    skinData.shoes_2 = GetPedTextureVariation(ped, 6)
    
    -- Maske
    skinData.mask_1 = GetPedDrawableVariation(ped, 1)
    skinData.mask_2 = GetPedTextureVariation(ped, 1)
    
    -- Weste
    skinData.bproof_1 = GetPedDrawableVariation(ped, 9)
    skinData.bproof_2 = GetPedTextureVariation(ped, 9)
    
    -- Kette
    skinData.chain_1 = GetPedDrawableVariation(ped, 7)
    skinData.chain_2 = GetPedTextureVariation(ped, 7)
    
    -- Helm
    local helmetProp = GetPedPropIndex(ped, 0)
    skinData.helmet_1 = helmetProp >= 0 and helmetProp or -1
    skinData.helmet_2 = helmetProp >= 0 and GetPedPropTextureIndex(ped, 0) or -1
    
    -- Brille
    local glassesProp = GetPedPropIndex(ped, 1)
    skinData.glasses_1 = glassesProp >= 0 and glassesProp or -1
    skinData.glasses_2 = glassesProp >= 0 and GetPedPropTextureIndex(ped, 1) or -1
    
    -- Ohrringe
    local earsProp = GetPedPropIndex(ped, 2)
    skinData.ears_1 = earsProp >= 0 and earsProp or -1
    skinData.ears_2 = earsProp >= 0 and GetPedPropTextureIndex(ped, 2) or -1
    
    -- Uhr
    local watchesProp = GetPedPropIndex(ped, 6)
    skinData.watches_1 = watchesProp >= 0 and watchesProp or -1
    skinData.watches_2 = watchesProp >= 0 and GetPedPropTextureIndex(ped, 6) or -1
    
    -- Armband
    local braceletsProp = GetPedPropIndex(ped, 7)
    skinData.bracelets_1 = braceletsProp >= 0 and braceletsProp or -1
    skinData.bracelets_2 = braceletsProp >= 0 and GetPedPropTextureIndex(ped, 7) or -1
    
    -- Tasche
    skinData.bags_1 = GetPedDrawableVariation(ped, 5)
    skinData.bags_2 = GetPedTextureVariation(ped, 5)
    
    -- Augenfarbe
    skinData.eye_color = GetPedEyeColor(ped)
    
    -- Gesichtsmerkmale (wichtig für tgiann-clothing)
    for i = 0, 19 do
        local feature = GetPedFaceFeature(ped, i)
        if feature then
            if i == 0 then skinData.face_md_weight = feature end
            if i == 1 then skinData.skin_md_weight = feature end
        end
    end
    
    -- Setze Standardwerte für fehlende Gesichtsmerkmale
    skinData.face_md_weight = skinData.face_md_weight or 0.0
    skinData.skin_md_weight = skinData.skin_md_weight or 0.0
    
    -- Zusätzliche Standardwerte für tgiann-clothing
    skinData.mom = 0
    skinData.dad = 0
    skinData.dad_texture = 0
    skinData.mom_texture = 0
    
    print('^2[Wardrobe] Aktuelle Kleidung gesammelt')
    return skinData
end

-- Hilfsfunktion zum Speichern des Outfits
function ProcessOutfitSave(outfitName)
    print('^2[Wardrobe] ProcessOutfitSave aufgerufen für:', outfitName)
    
    -- Sammle aktuelle Kleidung direkt vom Ped
    local skinData = GetCurrentPedClothing()
    
    if not skinData or not next(skinData) then
        print('^1[Wardrobe] Fehler beim Sammeln der Kleidung')
        lib.notify({
            title = 'Fehler',
            description = 'Fehler beim Abrufen des aktuellen Outfits',
            type = 'error'
        })
        return
    end
    
    print('^2[Wardrobe] Skin Data gesammelt:', json.encode(skinData))
    
    -- Speichere das Outfit
    SaveOutfitToServer(outfitName, skinData)
end

-- Funktion zum Speichern auf dem Server
function SaveOutfitToServer(outfitName, skinData)
    print('^2[Wardrobe] Speichere Outfit auf Server:', outfitName)
    
    -- Sende direkt an Server (ohne Callback, da wir ein Event verwenden)
    TriggerServerEvent('DarkRoses:Wardrobe:RequestSaveOutfit', outfitName, skinData)
    
    -- Zeige Benachrichtigung (wird auch vom Server gesendet, aber als Fallback)
    lib.notify({
        title = 'Info',
        description = 'Outfit wird gespeichert...',
        type = 'inform'
    })
end

-- Fallback: Einfacher Keyboard-Input
function GetUserInput(title, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', title)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", "", "", "", "", maxLength)
    
    while UpdateOnscreenKeyboard() == 0 do
        DisableAllControlActions(0)
        Wait(0)
    end
    
    if GetOnscreenKeyboardResult() then
        return GetOnscreenKeyboardResult()
    end
    return nil
end

-- Outfit Menü zum Anziehen
function LoadOutfitMenu()
    ESX.TriggerServerCallback('DarkRoses:Wardrobe:GetOutfits', function(outfits)
        if not outfits or #outfits == 0 then
            lib.notify({
                title = 'Info',
                description = 'Du hast keine gespeicherten Outfits',
                type = 'inform'
            })
            return
        end
        
        local menuOptions = {}
        for _, outfit in pairs(outfits) do
            table.insert(menuOptions, {
                title = outfit.name,
                description = 'Gespeichert am: ' .. outfit.created_at,
                icon = 'shirt',
                onSelect = function()
                    local outfitId = outfit.id
                    
                    -- Outfit laden
                    ESX.TriggerServerCallback('DarkRoses:Wardrobe:GetOutfit', function(outfitData)
                        if outfitData and outfitData.skin_data then
                            local skinData = json.decode(outfitData.skin_data)
                            ApplyOutfit(skinData)
                            
                            lib.notify({
                                title = 'Erfolg',
                                description = 'Outfit "' .. outfitData.name .. '" wurde angezogen',
                                type = 'success'
                            })
                        else
                            lib.notify({
                                title = 'Fehler',
                                description = 'Fehler beim Laden des Outfits',
                                type = 'error'
                            })
                        end
                    end, outfitId)
                end
            })
        end
        
        lib.registerContext({
            id = 'wardrobe_load_menu',
            title = 'Outfit anziehen',
            options = menuOptions
        })
        
        lib.showContext('wardrobe_load_menu')
    end)
end

-- Outfit löschen Menü
function DeleteOutfitMenu()
    ESX.TriggerServerCallback('DarkRoses:Wardrobe:GetOutfits', function(outfits)
        if not outfits or #outfits == 0 then
            lib.notify({
                title = 'Info',
                description = 'Du hast keine gespeicherten Outfits',
                type = 'inform'
            })
            return
        end
        
        local menuOptions = {}
        for _, outfit in pairs(outfits) do
            table.insert(menuOptions, {
                title = outfit.name,
                description = 'Gespeichert am: ' .. outfit.created_at,
                icon = 'trash',
                onSelect = function()
                    -- Bestätigung
                    local confirm = lib.alertDialog({
                        header = 'Outfit löschen',
                        content = 'Möchtest du das Outfit "' .. outfit.name .. '" wirklich löschen?',
                        centered = true,
                        cancel = true
                    })
                    
                    if confirm == 'confirm' then
                        TriggerServerEvent('DarkRoses:Wardrobe:DeleteOutfit', outfit.id)
                        
                        lib.notify({
                            title = 'Erfolg',
                            description = 'Outfit wurde gelöscht',
                            type = 'success'
                        })
                    end
                end
            })
        end
        
        lib.registerContext({
            id = 'wardrobe_delete_menu',
            title = 'Outfit löschen',
            options = menuOptions
        })
        
        lib.showContext('wardrobe_delete_menu')
    end)
end

-- Outfit anwenden
function ApplyOutfit(skinData)
    if not skinData then return end
    
    -- Skin Daten anwenden
    exports["tgiann-clothing"]:SetPedAppearance(PlayerPedId(), skinData)
    
    -- Skin speichern
    exports["tgiann-clothing"]:SaveSkin()
    
    -- Skin aktualisieren
    exports["tgiann-clothing"]:RefreshSkin()
end


-- Export für andere Scripts
exports('OpenWardrobeMenu', OpenWardrobeMenu)

-- Resource-Stop: Schließe alle offenen Menüs
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        -- Schließe ox_lib Context-Menüs
        if lib and lib.hideContext then
            pcall(function()
                lib.hideContext()
            end)
        end
        
        -- Versuche ESX-Menüs zu schließen (falls welche offen sind)
        if ESX and ESX.UI then
            pcall(function()
                if ESX.UI.Menu then
                    ESX.UI.Menu.CloseAll()
                end
            end)
        end
    end
end)

