-- ESX = nil
-- Citizen.CreateThread(function()
-- 	while ESX == nil do
-- 		TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
-- 		Citizen.Wait(0)
-- 	end

-- end)

ESX = exports["es_extended"]:getSharedObject()

local _menuPool
if cfg.useNativeUI then
    _menuPool = NativeUI.CreatePool()
end
local documentsMenu
local isDocOpen = false
local wasMenuOpen = false
local lastSubmenu
local savedDocs

local currentDocumentData 
local nativeUIThread = nil
local documentThread = nil

-- Initialisierung - nur einmal beim Start
Citizen.CreateThread(function()
    Wait(500)
    SendNUIMessage({type = "setCardLocation", position = cfg.cardsPosition})
end)

-- NativeUI Thread - wird nur gestartet wenn ein Menu offen ist
local function startNativeUIThread()
    if nativeUIThread == nil and cfg.useNativeUI then
        nativeUIThread = Citizen.CreateThread(function()
            while _menuPool:IsAnyMenuOpen() do
                _menuPool:ProcessMenus()
                Citizen.Wait(1)
            end
            nativeUIThread = nil
        end)
    end
end

-- Screenshot Key Handler
local function handleScreenshotKey()
    if isDocOpen and currentDocumentData ~= nil then
        -- flash animation
        DoScreenFadeOut(100)
        Citizen.Wait(100)
        DoScreenFadeIn(100)
        SendNUIMessage({type = "flash"})
        if currentDocumentData ~= nil then
            TriggerServerEvent('myDocuments:saveDocument', currentDocumentData.doctype, currentDocumentData)
            Wait(500)
            ESX.TriggerServerCallback('myDocuments:getSavedDocuments', function(data_)
                for k, v in pairs(data_) do
                    for k2, v2 in pairs(cfg.documentlist) do
                        if v.type == v2.type then
                            data_[k].label = v2.label
                            break
                        end
                    end
                end
                if (data_ ~= nil and #data_ > 0) then
                    SendNUIMessage({type = "refreshSavedDocs", data = data_})
                end
            end)
        end
    end
end

-- Abort Key Handler
local function handleAbortKey()
    if isDocOpen then
        SendNUIMessage({type = "closeAll"})
        isDocOpen = false
        documentThread = nil
        if (not cfg.useNativeUI) then
            if (wasMenuOpen) then
                SendNUIMessage({type = "showMenu"})
                SetNuiFocus(true, true)
            end
            wasMenuOpen = false
        else 
            if lastSubmenu ~= nil then
                lastSubmenu.SubMenu:Visible(true)
                startNativeUIThread()
            end
        end
    end
end

local persoPhotoState = {
    active = false
}

local function offsetFromPed(ped, offset)
    offset = offset or { x = 0.0, y = 0.0, z = 0.0 }
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local right = vector3(-forward.y, forward.x, 0.0)
    local up = vector3(0.0, 0.0, 1.0)

    return vector3(
        coords.x + (right.x * (offset.x or 0.0)) + (forward.x * (offset.y or 0.0)) + (up.x * (offset.z or 0.0)),
        coords.y + (right.y * (offset.x or 0.0)) + (forward.y * (offset.y or 0.0)) + (up.y * (offset.z or 0.0)),
        coords.z + (right.z * (offset.x or 0.0)) + (forward.z * (offset.y or 0.0)) + (up.z * (offset.z or 0.0))
    )
end

local function deactivatePersoPhotoCamera()
    if persoPhotoState.cameraHandle then
        RenderScriptCams(false, true, 300, true, true)
        DestroyCam(persoPhotoState.cameraHandle, false)
        persoPhotoState.cameraHandle = nil
    end
end

local function activatePersoPhotoCamera(ped)
    deactivatePersoPhotoCamera()

    local cameraCfg = cfg.persoPhoto and cfg.persoPhoto.camera or {}
    local camOffset = cameraCfg.offset or { x = 0.0, y = 0.5, z = 0.6 }
    local lookOffset = cameraCfg.lookAtOffset or { x = 0.0, y = 0.0, z = 0.6 }
    local fov = cameraCfg.fov or 20.0

    local camPos = offsetFromPed(ped, camOffset)
    local lookPos = offsetFromPed(ped, lookOffset)

    local cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", camPos.x, camPos.y, camPos.z, 0.0, 0.0, 0.0, fov, true, 2)
    PointCamAtCoord(cam, lookPos.x, lookPos.y, lookPos.z)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 0, true, true)
    persoPhotoState.cameraHandle = cam
end

local function getPersoPhotoPosition()
    local config = cfg.persoPhoto and cfg.persoPhoto.capturePosition or {}
    return {
        x = config.x or -1299.2642,
        y = config.y or -574.2675,
        z = config.z or 34.3749,
        heading = config.heading or 0.0
    }
end

local function parseZiplineResponse(rawData)
    if not rawData or rawData == '' then return nil end
    local ok, decoded = pcall(json.decode, rawData)
    if not ok or not decoded then return nil end
    if decoded.files and decoded.files[1] and decoded.files[1].url then return decoded.files[1].url end
    if decoded.url then return decoded.url end
    if decoded.data and decoded.data.url then return decoded.data.url end
    if decoded.file and decoded.file.url then return decoded.file.url end
    return nil
end

local function stopPersoPhoto(success, payload)
    if not persoPhotoState.active then return end

    local ped = PlayerPedId()
    ExecuteCommand('emotecancel')
    deactivatePersoPhotoCamera()

    if persoPhotoState.originalCoords then
        SetEntityCoordsNoOffset(
            ped,
            persoPhotoState.originalCoords.x,
            persoPhotoState.originalCoords.y,
            persoPhotoState.originalCoords.z,
            false, false, false
        )
    end

    if persoPhotoState.originalHeading then
        SetEntityHeading(ped, persoPhotoState.originalHeading)
    end

    local sessionId = persoPhotoState.sessionId
    persoPhotoState.active = false
    persoPhotoState.sessionId = nil
    persoPhotoState.originalCoords = nil
    persoPhotoState.originalHeading = nil
    persoPhotoState.controlThread = nil
    persoPhotoState.cameraHandle = nil

    local message = success and '~g~Foto wurde aufgenommen und hochgeladen.' or ('~r~Foto fehlgeschlagen: %s'):format(payload or 'Unbekannter Fehler')
    ShowNotification(message)

    if sessionId then
        if success and payload then
            TriggerServerEvent('myDocuments:persoPhotoResult', sessionId, true, { url = payload })
        else
            TriggerServerEvent('myDocuments:persoPhotoResult', sessionId, false, { error = payload or 'Unbekannter Fehler' })
        end
    end
end

local function uploadPersoPhoto()
    if not persoPhotoState.active then return end
    local settings = cfg.persoPhoto and cfg.persoPhoto.zipline or nil
    if not settings or not settings.url or settings.url == '' or not settings.apiToken or settings.apiToken == '' then
        stopPersoPhoto(false, 'Zipline nicht konfiguriert')
        return
    end

    local uploadUrl = settings.url
    if string.sub(uploadUrl, -1) ~= '/' then
        uploadUrl = uploadUrl .. '/'
    end
    uploadUrl = uploadUrl .. 'api/upload'

    local headers = {
        ['Authorization'] = settings.apiToken,
        ['Accept'] = 'application/json'
    }

    if settings.folderId and settings.folderId ~= '' then
        headers['x-zipline-folder'] = settings.folderId
    end

    local fieldName = settings.fieldName or 'file'

    local ok, _ = pcall(function()
        exports['screenshot-basic']:requestScreenshotUpload(uploadUrl, fieldName, { headers = headers }, function(data)
            local url = parseZiplineResponse(data)
            if url then
                stopPersoPhoto(true, url)
            else
                stopPersoPhoto(false, 'Ungültige Antwort vom Zipline-Server')
            end
        end)
    end)

    if not ok then
        stopPersoPhoto(false, 'screenshot-basic nicht verfügbar')
        return
    end

    ShowNotification('~g~Foto wird erstellt und hochgeladen ...')
end

local function startPersoPhotoControlThread()
    if persoPhotoState.controlThread then return end
    persoPhotoState.controlThread = true
    Citizen.CreateThread(function()
        while persoPhotoState.active do
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 32, true)
            DisableControlAction(0, 33, true)
            DisableControlAction(0, 34, true)
            DisableControlAction(0, 35, true)
            DisableControlAction(0, 44, true)
            DisableControlAction(0, 21, true)
            DisableControlAction(0, 22, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 263, true)
            DisableControlAction(0, 264, true)
            HideHudAndRadarThisFrame()
            Citizen.Wait(0)
        end
        persoPhotoState.controlThread = nil
    end)
end

local function handlePersoPhotoStart(data)
    if not data or not data.sessionId then return end
    if not cfg.persoPhoto or not cfg.persoPhoto.enabled then
        TriggerServerEvent('myDocuments:persoPhotoResult', data.sessionId, false, { error = 'Fotofunktion deaktiviert' })
        return
    end

    if persoPhotoState.active then
        TriggerServerEvent('myDocuments:persoPhotoResult', data.sessionId, false, { error = 'Bereits im Fotomodus' })
        return
    end

    local ped = PlayerPedId()
    if IsEntityDead(ped) or IsPedRagdoll(ped) then
        TriggerServerEvent('myDocuments:persoPhotoResult', data.sessionId, false, { error = 'Spieler ist nicht einsatzfähig' })
        return
    end

    persoPhotoState.active = true
    persoPhotoState.sessionId = data.sessionId
    persoPhotoState.originalCoords = GetEntityCoords(ped)
    persoPhotoState.originalHeading = GetEntityHeading(ped)

    if IsPedInAnyVehicle(ped, false) then
        TaskLeaveAnyVehicle(ped, 0, 16)
        local timeout = GetGameTimer() + 5000
        while IsPedInAnyVehicle(ped, false) and GetGameTimer() < timeout do
            Citizen.Wait(50)
        end
    end

    if data.requesterName and data.requesterName ~= '' then
        ShowNotification(('~b~%s~s~ möchte ein Ausweisfoto erstellen.'):format(data.requesterName))
    else
        ShowNotification('~b~Ein Ausweisfoto wird erstellt.')
    end

    DoScreenFadeOut(400)
    Citizen.Wait(450)

    local targetPos = getPersoPhotoPosition()
    SetEntityCoordsNoOffset(ped, targetPos.x, targetPos.y, targetPos.z, false, false, false)
    RequestCollisionAtCoord(targetPos.x, targetPos.y, targetPos.z)
    while not HasCollisionLoadedAroundEntity(ped) do
        Citizen.Wait(10)
    end
    SetEntityHeading(ped, targetPos.heading)
    ClearPedTasksImmediately(ped)
    ExecuteCommand('emotecancel')

    DoScreenFadeIn(400)
    Citizen.Wait(200)

    if cfg.persoPhoto.animation and cfg.persoPhoto.animation ~= '' then
        ExecuteCommand(('e %s'):format(cfg.persoPhoto.animation))
    end

    activatePersoPhotoCamera(ped)

    if cfg.persoPhoto.lockPlayer then
        startPersoPhotoControlThread()
    end

    Citizen.CreateThread(function()
        Citizen.Wait(cfg.persoPhoto.captureDelay or 2000)
        uploadPersoPhoto()
    end)
end

RegisterNetEvent('myDocuments:startPersoPhoto')
AddEventHandler('myDocuments:startPersoPhoto', function(data)
    handlePersoPhotoStart(data or {})
end)

local function stopDocumentThread()
    isDocOpen = false
    documentThread = nil
end

-- Document Thread - wird nur gestartet wenn ein Dokument offen ist
local function startDocumentThread()
    if documentThread == nil then
        documentThread = Citizen.CreateThread(function()
            while isDocOpen do
                if currentDocumentData ~= nil then
                    -- Verwende GetControlInstructionalButton für dynamische Anzeige
                    local screenshotButton = GetControlInstructionalButton(0, cfg.ScreenshotKey, true)
                    local abortButton = GetControlInstructionalButton(0, cfg.AbortKey, true)
                    
                    AddTextEntry('text', 
                    screenshotButton .. Translation[cfg.Locale]['infobar_1'] .. '~n~'
                    .. abortButton .. Translation[cfg.Locale]['infobar_2']
                    )
                    BeginTextCommandDisplayHelp('text')
                    EndTextCommandDisplayHelp(false, false, false, -1)

                    if IsControlJustReleased(0, cfg.ScreenshotKey) then
                        handleScreenshotKey()
                    end
                else
                    local abortButton = GetControlInstructionalButton(0, cfg.AbortKey, true)
                    AddTextEntry('text', abortButton .. Translation[cfg.Locale]['infobar_2'])
                    BeginTextCommandDisplayHelp('text')
                    EndTextCommandDisplayHelp(false, false, false, -1)
                end

                if IsControlJustReleased(0, cfg.AbortKey) then
                    handleAbortKey()
                end

                Citizen.Wait(1)
            end
            documentThread = nil
        end)
    end
end

exports("GetGiveableLicenses", function()
    return cfg.giveableLicenses
end)

-- Export für andere Scripts
exports("OpenDocuments", function()
    openDocuments()
end)

function openDocuments()
    if (not cfg.useNativeUI) then
        SendNUIMessage({type = "showMenu"})
        savedDocs = {}
        local ownedDocs = {}
        local giveableLicenses = {}
        ESX.TriggerServerCallback('myDocuments:getSavedDocuments', function(data)
            if (data ~= nil and #data > 0) then
                for k, v in pairs(data) do
                    for k2, v2 in pairs(cfg.documentlist) do
                        if v.type == v2.type then
                            data[k].label = v2.label
                            -- print('found label: ' .. data[k2].label)
                            break
                        end
                    end
                end

                savedDocs = data
            end

            ESX.TriggerServerCallback('myDocuments:getPlayerLicenses', function(mylicenses, myjob, myjobrank)
                -- print(myjobrank)
                for k, v in pairs(cfg.documentlist) do
                    
                    local gotThisDocument = false
                    if v.requiredJob == nil and v.requiredLicense == nil then
                        gotThisDocument = true
                    elseif v.requiredJob ~= nil then
                        if #v.requiredJob > 0 then
                            for k2, v2 in pairs(v.requiredJob) do
                                if v2 == myjob then
                                    gotThisDocument = true
                                    break
                                elseif k2 == #v.requiredJob then
                                    gotThisDocument = false
                                end 
                            end
                        else
                            gotThisDocument = true
                        end
                    end

                    if v.requiredLicense ~= nil then
                        if #mylicenses > 0 then
                            for k2, v2 in pairs(mylicenses) do
                                if Table_Contains(v.requiredLicense, v2.type) then
                                -- if v.requiredLicense == v2.type then
                                    gotThisDocument = true
                                    break
                                elseif k2 == #mylicenses then
                                    gotThisDocument = false
                                end
                            end
                        else
                            gotThisDocument = false
                        end
                        
                    end
        
                    if gotThisDocument then
                        table.insert(ownedDocs, {type = v.type, label = v.label})
                    end
        
                end

                local giveableLicenses = {}
                local targetLicenses = {}
                for k, v in pairs(cfg.giveableLicenses) do
                    
                    local gotThisDocument = false
                    if (v.requiredJob == nil) then
                        gotThisDocument = true
                    elseif v.requiredJob ~= nil then
                        if (#v.requiredJob > 0) then
                            for k2, v2 in pairs(v.requiredJob) do
                                if (v2 == myjob) then
                                    if v.requiredRank ~= nil and #v.requiredRank > 0 then
                                        for k3, v3 in pairs(v.requiredRank) do
                                            if v3 == myjobrank then
                                                -- print('can give ' .. v.type)
                                                gotThisDocument = true
                                                break
                                            end
                                        end
                                    else
                                        gotThisDocument = true
                                        break
                                    end
                                end 
                            end
                        else
                            gotThisDocument = true
                        end
                    end

                    if gotThisDocument then
                        table.insert(giveableLicenses, {type = v.type, label = v.label})
                    end
                end
                   
                SendNUIMessage({type = "openMenu", ownedDocs = ownedDocs, savedDocs = savedDocs, giveableLicenses = giveableLicenses, targetLicenses = targetLicenses})
                SetNuiFocus(true, true)
            end)
        end)
    else
        -- Schließe alle offenen Menüs und setze lastSubmenu zurück
        _menuPool:CloseAllMenus()
        lastSubmenu = nil
        
        -- Schließe und entferne altes Menü falls vorhanden
        if documentsMenu ~= nil then
            _menuPool:Remove(documentsMenu)
        end
    
        documentsMenu = NativeUI.CreateMenu('Meine Dokumente', nil)
        _menuPool:Add(documentsMenu)
    
        local savedDocsSub = _menuPool:AddSubMenu(documentsMenu, '~b~Gespeicherte Dokumente', nil)
        savedDocsSub.SubMenu.ParentItem:RightLabel('~b~→→→')
        ESX.TriggerServerCallback('myDocuments:getSavedDocuments', function(saveddocs)
            if saveddocs ~= nil and #saveddocs > 0 then
    
                for k, v in pairs(saveddocs) do
                    local typeLabel 
                    for j, docinfo in pairs(cfg.documentlist) do
                        if docinfo.type == v.type then
                            typeLabel = docinfo.label
                            break
                        end
                    end
        
                    local savedDoc_Sub = _menuPool:AddSubMenu(savedDocsSub.SubMenu, 'Bild von ~p~' .. typeLabel .. '.png', 'Aufgenommen am ~p~' .. v.timestamp)
                    local showItem = NativeUI.CreateItem('Anschauen', '~b~')
                    savedDoc_Sub.SubMenu:AddItem(showItem)
    
                    showItem.Activated = function(sender, index)
                        SendNUIMessage({type = "showCard", card = v.type, data = v.data})
                        lastSubmenu = savedDoc_Sub
                        savedDoc_Sub.SubMenu:Visible(false)
                
                        Citizen.Wait(120)
                        currentDocumentData = nil
                        isDocOpen = true
                        startDocumentThread()
                    end
    
                    local deleteItem = NativeUI.CreateItem('Löschen', '~b~')
                    savedDoc_Sub.SubMenu:AddItem(deleteItem)
    
                    deleteItem.Activated = function(sender, index)
                        TriggerServerEvent('myDocuments:removeObject', v.id)
                        ShowNotification('Das Bild ~p~' .. typeLabel .. '.png ~s~wurde erfolgreich ~g~gelöscht~s~')
                        _menuPool:CloseAllMenus()
                    end
               
                end
    
                
            end
        end)
    
        ESX.TriggerServerCallback('myDocuments:getPlayerLicenses', function(mylicenses, myjob)
            for k, v in pairs(cfg.documentlist) do
                
                local gotThisDocument = false
                if v.requiredJob == nil and v.requiredLicense == nil then
                    gotThisDocument = true
                elseif v.requiredJob ~= nil then
                    if #v.requiredJob > 0 then
                        for k2, v2 in pairs(v.requiredJob) do
                            if v2 == myjob then
                                gotThisDocument = true
                                break
                            elseif k2 == #v.requiredJob then
                                gotThisDocument = false
                            end 
                        end
                    else
                        gotThisDocument = true
                    end
                
                end
                if v.requiredLicense ~= nil then
                    if #mylicenses > 0 then
                        for k2, v2 in pairs(mylicenses) do
                            if Table_Contains(v.requiredLicense, v2.type) then
                            -- if v.requiredLicense == v2.type then
                                gotThisDocument = true
                                break
                            elseif k2 == #mylicenses then
                                gotThisDocument = false
                            end
                        end
                    else
                        gotThisDocument = false
                    end
                    
                end
    
                if gotThisDocument then
                    local docSub = _menuPool:AddSubMenu(documentsMenu, v.label, nil)
            
                    local showOwn = NativeUI.CreateItem('Anschauen', 'Schaue dir dein Dokument selber an')
                    docSub.SubMenu:AddItem(showOwn)
                
                    showOwn.Activated = function(sender, index)
                        showDocumentFromType(v.type)
                        
                        lastSubmenu = docSub
                        docSub.SubMenu:Visible(false)
                
                        Citizen.Wait(120)
                        isDocOpen = true
                        startDocumentThread()
                    end
                
                    local showOthers = NativeUI.CreateItem('Vorzeigen', 'Zeige jemand anderem dein Dokument')
                    docSub.SubMenu:AddItem(showOthers)
    
                    showOthers.Activated = function(sender, index)
                        
                        if getClosestPlayer(3.5) ~= nil then
                            _menuPool:CloseAllMenus()
                            startAnim()
                            TriggerServerEvent('myDocuments:showDocumentToSomebody', GetPlayerServerId(getClosestPlayer(3.5)), v.type)
                        else
                            ShowNotification('~r~Es ist niemand in deiner Nähe!')
                        end
                    end
    
                    _menuPool:RefreshIndex()
                    _menuPool:MouseEdgeEnabled(false)
                end
    
            end
        end)
    
        documentsMenu:Visible(true)
        _menuPool:MouseEdgeEnabled(false)
        startNativeUIThread()
    end
end

if cfg.useChangeMailCommand then
    RegisterCommand(cfg.changeMailCommand, function(source, args, rawCommand)
        if args[1] ~= nil then
            TriggerServerEvent('myDocuments:updateMail', args[1])
            ShowNotification(Translation[cfg.Locale]['mail_changed'])
        end
    
    end, false)
end


RegisterCommand(cfg.Command, function(source, args, rawCommand)
    openDocuments()
end, false)

-- Key Mapping für Tastendruck
if cfg.useKey then
    RegisterKeyMapping(cfg.Command, Translation[cfg.Locale]['keymapping_desc'], 'keyboard', tostring(cfg.Key))
end

-- Key Mapping für Screenshot (E-Taste) - Enter wird für Menüauswahl gebraucht
RegisterKeyMapping('mydocuments_screenshot', 'Dokument speichern', 'keyboard', 'E')

-- Key Mapping für Abort (Backspace) - Control ID 177 entspricht ESC, aber wir nutzen Backspace
RegisterKeyMapping('mydocuments_abort', 'Dokument schließen', 'keyboard', 'BACK')

-- Commands für die Key Mappings
RegisterCommand('mydocuments_screenshot', function()
    if isDocOpen and currentDocumentData ~= nil then
        handleScreenshotKey()
    end
end, false)

RegisterCommand('mydocuments_abort', function()
    if isDocOpen then
        handleAbortKey()
    end
end, false)


RegisterNetEvent('myDocuments:open')
AddEventHandler('myDocuments:open', function()
    openDocuments()
end)


RegisterNetEvent('myDocuments:showForeignDocument')
AddEventHandler('myDocuments:showForeignDocument', function(type, targetSource)
    showDocumentFromType(type, nil, targetSource)
    isDocOpen = true
    startDocumentThread()
end)

RegisterNUICallback("showMe", function(data, cb)
    if (data.id ~= nil) then
        for k, v in pairs(savedDocs) do
            if (v.id == data.id) then 
                SendNUIMessage({type = "showCard", card = v.type, data = v.data})
                break;
            end
        end
    else 
        showDocumentFromType(data.type, nil)
    end
    SetNuiFocus(false, false)
    isDocOpen = true
    wasMenuOpen = true
    startDocumentThread()
end)

RegisterNUICallback("showOther", function(data, cb)
    if getClosestPlayer(3.5) ~= nil then
        startAnim()
        TriggerServerEvent('myDocuments:showDocumentToSomebody', GetPlayerServerId(getClosestPlayer(3.5)), data.type)
    else
        ShowNotification(Translation[cfg.Locale]['no_nearby'])
    end
end)

RegisterNUICallback("delete", function(data, cb)
    TriggerServerEvent('myDocuments:removeObject', data.id)
end)

RegisterNUICallback("closeMenu", function(data, cb)
    SetNuiFocus(false, false)
end)

RegisterNUICallback("openLicenseMenu", function(data, cb)
    if (getClosestPlayer(3.5) ~= nil) then
        ESX.TriggerServerCallback('myDocuments:getPlayerData', function(userData, IDNumber)
            TriggerScreenblurFadeIn(0)
            ESX.TriggerServerCallback("myDocuments:getPlayerLicenses", function(serverTargetLicenses) 
                SendNUIMessage({type = "setName", name = userData.firstname .. " " .. userData.lastname, identifier = userData.identifier, targetLicenses = serverTargetLicenses})
            end, GetPlayerServerId(getClosestPlayer(3.5)))
        end, nil, GetPlayerServerId(getClosestPlayer(3.5)))
    else 
        ShowNotification(Translation[cfg.Locale]['no_nearby'])
    end
end)

RegisterNUICallback("addLicenses", function(data, cb)
    TriggerServerEvent("myDocuments:addLicenses", data.licenses, data.identifier)
end)

RegisterNUICallback("removeBlur", function(data, cb)
    TriggerScreenblurFadeOut(0)
end)

RegisterNetEvent("myDocuments:showNotification", function(msg)
    ShowNotification(msg)
end)

RegisterNetEvent('myDocuments:showDocumentItem')
AddEventHandler('myDocuments:showDocumentItem', function(type)
    TriggerEvent('myDocuments:showForeignDocument', type, nil)
    if getClosestPlayer(3.5) ~= nil then
        startAnim()
        TriggerServerEvent('myDocuments:showDocumentToSomebody', GetPlayerServerId(getClosestPlayer(3.5)), type)
    else
        ShowNotification('~r~Es ist niemand in deiner Nähe!')
    end
end)


function showDocumentFromType(type, identifier, targetSource)
    isDocOpen = true
    startDocumentThread()
    
    if type == 'idcard' then
        showIDCard(identifier, targetSource)
    elseif type == 'drive' then
        showDrivingLicense(identifier, targetSource)
    elseif type == 'hunting' then
        showHuntingLicense(identifier, targetSource)
    elseif type == 'fly' then
        showFlightLicense(identifier, targetSource)
    elseif type == 'boat' then
        showBoatLicense(identifier, targetSource)
    elseif type == 'weapon' then
        showWeaponLicense(identifier, targetSource)
    elseif type == 'lawyer' then
        showLawyerLicense(identifier, targetSource)
    elseif type == 'pd' then
        showPDLicense(identifier, targetSource)
    elseif type == 'md' then
        showMDLicense(identifier, targetSource)
    elseif type == 'businessCard' then
        showBusinessCard(identifier, targetSource)
    elseif type == 'visa' then
        showVisa(identifier, targetSource)
    end
end

function showBusinessCard(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerDataComplete', function(userData, IDNumber, propName, jobname, jobrank, propertyEntering, phoneNumberRes, playerImage)
        local s1
        local street1 = ''
        if propertyEntering ~= nil then
            s1 = Citizen.InvokeNative( 0x2EB41072B4C1E4C0, propertyEntering.x, propertyEntering.y, propertyEntering.z, Citizen.PointerValueInt(), Citizen.PointerValueInt() )
            street1 = GetStreetNameFromHashKey(s1)
        end

        local defaultMail = userData.firstname .. '.' .. userData.lastname .. cfg.defaultMailSuffix

        local phoneNumber = userData[cfg.phoneNumberColumn]
        if cfg.useSpecialPhoneColumn or cfg.useQSSmartphone then
            phoneNumber = phoneNumberRes
        end

        SendNUIMessage({type = "showCard", card = "businessCard", data = {
            ["name"] = string.upper(userData.firstname .. ' ' .. userData.lastname),
            ["job"] = jobname .. ' - ' .. jobrank, -- "Firma - Rank"
            ["number"] = phoneNumber,
            ["mail"] = userData.mainMailadres or defaultMail,
            ["address"] = propName .. ' <br> ' .. street1,
            ["sex"] = string.upper(userData.sex),
            ["playerImage"] = playerImage  -- Add this line to include the player image
        }})

        currentDocumentData = {
            doctype = "businessCard",
            name = string.upper(userData.firstname .. ' ' .. userData.lastname),
            job = jobname .. ' - ' .. jobrank,
            number = phoneNumber,
            mail = userData.mainMailadres or '-',
            address = propName .. ' <br> ' .. street1,
            sex = string.upper(userData.sex),
            playerImage = playerImage  -- Add this line to include the player image
        }
    end, identifier, targetSource)
end

function showMDLicense(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerDataWithJobRank', function(userData, IDNumber, jobrank, playerImage)
        SendNUIMessage({type = "showCard", card = "md", data = {
            ["name"] = userData.firstname .. ' ' .. userData.lastname,
            ["rank"] = jobrank,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["sex"] = string.upper(userData.sex),
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "md",
            name = userData.firstname .. ' ' .. userData.lastname,
            rank = jobrank,
            sign = userData.firstname .. ' ' .. userData.lastname,
            sex = string.upper(userData.sex),
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end

function showPDLicense(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerDataWithJobRank', function(userData, IDNumber, jobrank, playerImage)
        SendNUIMessage({type = "showCard", card = "pd", data = {
            ["name"] = userData.firstname .. ' ' .. userData.lastname,
            ["rank"] = jobrank,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["sex"] = string.upper(userData.sex),
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "pd",
            name = userData.firstname .. ' ' .. userData.lastname,
            rank = jobrank,
            sign = userData.firstname .. ' ' .. userData.lastname,
            sex = string.upper(userData.sex),
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end

function showLawyerLicense(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerDataWithProperties', function(userData, IDNumber, propName, propertyEntering, playerImage)
        SendNUIMessage({type = "showCard", card = "lawyer", data = {
            ["name"] = userData.firstname .. ' ' .. userData.lastname,
            ["address"] = propName,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["sex"] = string.upper(userData.sex),
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "lawyer",
            name = userData.firstname .. ' ' .. userData.lastname,
            address = propName,
            sign = userData.firstname .. ' ' .. userData.lastname,
            sex = string.upper(userData.sex),
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end

function showWeaponLicense(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerDataWithProperties', function(userData, IDNumber, propName, propertyEntering, playerImage)
        SendNUIMessage({type = "showCard", card = "weapon", data = {
            ["name"] = userData.lastname,
            ["firstname"] = userData.firstname,
            ["dob"] = userData.dateofbirth,
            ["address"] = propName,
            ["sex"] = string.upper(userData.sex),
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "weapon",
            name = userData.lastname,
            firstname = userData.firstname,
            dob = userData.dateofbirth,
            address = propName,
            sex = string.upper(userData.sex),
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end


function showBoatLicense(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerData', function(userData, IDNumber, playerImage)
        SendNUIMessage({type = "showCard", card = "boat", data = {
            ["name"] = userData.lastname,
            ["firstname"] = userData.firstname,
            ["dob"] = userData.dateofbirth,
            ["id"] = IDNumber,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["sex"] = string.upper(userData.sex),
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "boat",
            name = userData.lastname,
            firstname = userData.firstname,
            dob = userData.dateofbirth,
            id = IDNumber,
            sign = userData.firstname .. ' ' .. userData.lastname,
            sex = string.upper(userData.sex),
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end

function showFlightLicense(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerData', function(userData, IDNumber, playerImage)
        SendNUIMessage({type = "showCard", card = "fly", data = {
            ["name"] = userData.firstname .. ' ' .. userData.lastname,
            ["id"] = "License Nr. " .. IDNumber,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "fly",
            name = userData.firstname .. ' ' .. userData.lastname,
            id = "License Nr. " .. IDNumber,
            sign = userData.firstname .. ' ' .. userData.lastname,
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end

function showHuntingLicense(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerDataWithProperties', function(userData, IDNumber, propName, propertyEntering, playerImage)
        SendNUIMessage({type = "showCard", card = "hunting", data = {
            ["name"] = userData.firstname .. ' ' .. userData.lastname,
            ["address"] = propName,
            ["dob"] = userData.dateofbirth,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "hunting",
            name = userData.firstname .. ' ' .. userData.lastname,
            address = propName,
            dob = userData.dateofbirth,
            sign = userData.firstname .. ' ' .. userData.lastname,
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end

function showDrivingLicense(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerDataWithLicenses', function(userData, IDNumber, licenses, playerImage)
        -- Existing code ...
        local licenseList = ''
        if licenses ~= nil and #licenses > 0 then
            for k, v in pairs(licenses) do
                for k2, v2 in pairs(cfg.drivingLicenseContent) do
                    if v.type == v2.databasename then
                        licenseList = licenseList .. v2.label .. ' <br> '
                    end
                end
            end
        else
            licenseList = 'No license!'
        end

        SendNUIMessage({type = "showCard", card = "drive", data = {
            ["name"] = userData.lastname,
            ["firstname"] = userData.firstname,
            ["sex"] = string.upper(userData.sex),
            ["dob"] = userData.dateofbirth,
            ["id"] = IDNumber,
            ["classes"] = licenseList,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "drive",
            name = userData.lastname,
            firstname = userData.firstname,
            sex = string.upper(userData.sex),
            dob = userData.dateofbirth,
            id = IDNumber,
            classes = licenseList,
            sign = userData.firstname .. ' ' .. userData.lastname,
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end

function showIDCard(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerDataWithProperties', function(userData, IDNumber, propName, propertyEntering, playerImage)
        if userData.registerDate == nil then
            userData.registerDate = '1970-01-01'
        end
        SendNUIMessage({type = "showCard", card = "idcard", data = {
            ["name"] = userData.lastname,
            ["firstname"] = userData.firstname,
            ["address"] = propName,
            ["sex"] = string.upper(userData.sex),
            ["dob"] = userData.dateofbirth,
            ["id"] = IDNumber,
            ["doi"] = userData.registerDate,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["playerImage"] = playerImage  -- Add this line
        }})

        currentDocumentData = {
            doctype = "idcard",
            name = userData.lastname,
            firstname = userData.firstname,
            address = propName,
            sex = string.upper(userData.sex),
            dob = userData.dateofbirth,
            id = IDNumber,
            doi = userData.registerDate,
            sign = userData.firstname .. ' ' .. userData.lastname,
            playerImage = playerImage  -- Add this line
        }
    end, identifier, targetSource)
end

function showVisa(identifier, targetSource)
    ESX.TriggerServerCallback('myDocuments:getPlayerData', function(userData, IDNumber)
        SendNUIMessage({type = "showCard", card = "visa", data = {
            ["firstname"] = userData.firstname,
            ["lastname"] = userData.lastname,
            ["dob"] = userData.dateofbirth,
            ["id"] = IDNumber,
            ["sign"] = userData.firstname .. ' ' .. userData.lastname,
            ["sex"] = string.upper(userData.sex),
        }})

        currentDocumentData = {
            doctype = "visa",
            firstname = userData.firstname,
            lastname = userData.lastname,
            dob = userData.dateofbirth,
            id = IDNumber,
            sign = userData.firstname .. ' ' .. userData.lastname,
            sex = string.upper(userData.sex),
        }
    end, identifier, targetSource)
end

function startAnim()
 	
	Citizen.CreateThread(function()
		
	  RequestAnimDict("mp_common")
	  
	  while not HasAnimDictLoaded("mp_common") do
	    Citizen.Wait(0)
	  end
		TaskPlayAnim(PlayerPedId(), "mp_common", "givetake1_a" ,8.0, -8.0, -1, 0, 0, false, false, false )
		Wait(1600)
	end)
end

function ShowNotification(text)
	SetNotificationTextEntry('STRING')
    AddTextComponentString(text)
	DrawNotification(false, true)
end

Table_Contains = function(table, value)
    for k, v in pairs(table) do
        if v == value then
            return true
        end
    end
    return false
end