-- ════════════════════════════════════════════════════════════════════════════════════
-- ITEM SYSTEM - PROP PLACEMENT VIA ITEMS
-- ════════════════════════════════════════════════════════════════════════════════════

lib.locale(Config.locale or 'en')

-- Store placed objects for ox_target
local placedItemObjects = {}

-- ════════════════════════════════════════════════════════════════════════════════════
-- HELPER FUNCTIONS
-- ════════════════════════════════════════════════════════════════════════════════════

-- Get player job (compatible with multiple frameworks)
local function getPlayerJob()
    -- ESX
    if GetResourceState('es_extended') == 'started' then
        local ESX = exports['es_extended']:getSharedObject()
        local playerData = ESX.GetPlayerData()
        if playerData and playerData.job then
            return playerData.job.name
        end
    end
    
    -- QBCore
    if GetResourceState('qb-core') == 'started' then
        local QBCore = exports['qb-core']:GetCoreObject()
        local PlayerData = QBCore.Functions.GetPlayerData()
        if PlayerData and PlayerData.job then
            return PlayerData.job.name
        end
    end
    
    -- Default fallback
    return "unemployed"
end

-- Create prop preview model for menu
local function createPropPreview(model, coords)
    if not IsModelValid(model) and not IsModelValid(GetHashKey(model)) then
        return nil
    end
    
    lib.requestModel(GetHashKey(model))
    local obj = CreateObject(GetHashKey(model), coords.x, coords.y, coords.z, false, false, false)
    SetEntityAlpha(obj, 150, false)
    SetEntityCollision(obj, false, false)
    FreezeEntityPosition(obj, true)
    
    return obj
end

-- ════════════════════════════════════════════════════════════════════════════════════
-- PERMISSION SELECTION DIALOG
-- ════════════════════════════════════════════════════════════════════════════════════

local function showPermissionDialog(model, itemName)
    -- Direkt das Berechtigungs-Dropdown anzeigen
    local permissionOptions = {
        {
            type = 'select',
            label = locale('permission_title'),
            description = locale('permission_description'),
            required = true,
            options = {
                { value = 'none', label = locale('permission_none'), description = locale('permission_none_desc') },
                { value = 'job', label = locale('permission_job'), description = locale('permission_job_desc') },
                { value = 'everyone', label = locale('permission_everyone'), description = locale('permission_everyone_desc') }
            },
            default = 'none'
        }
    }
    
    local input = lib.inputDialog(locale('permission_title'), permissionOptions)
    
    if not input then 
        return nil 
    end
    
    local permissionType = input[1]
    local playerJob = getPlayerJob()
    
    return {
        permissionType = permissionType,
        permissionJob = permissionType == 'job' and playerJob or nil,
        createdByJob = playerJob
    }
end

-- ════════════════════════════════════════════════════════════════════════════════════
-- PROP SELECTION MENU
-- ════════════════════════════════════════════════════════════════════════════════════

local function showPropSelectionMenu(itemName, itemGroup)
    local options = {}
    
    for _, prop in ipairs(itemGroup.props) do
        table.insert(options, {
            title = prop.label,
            description = prop.description,
            icon = 'cube',
            metadata = {
                {label = 'Modell', value = prop.model}
            },
            onSelect = function()
                -- Get permission settings
                local permissions = showPermissionDialog(prop.model, itemName)
                
                if not permissions then
                    lib.notify({
                        title = "",
                        description = "Platzierung abgebrochen",
                        type = "error"
                    })
                    return
                end
                
                -- Validate model
                if not IsModelValid(prop.model) and not IsModelValid(GetHashKey(prop.model)) then
                    lib.notify({
                        title = "",
                        description = string.format(locale('invalid_model'), prop.model),
                        type = "error"
                    })
                    return
                end
                
                -- Start placement mode
                local offset = GetEntityCoords(cache.ped) + GetEntityForwardVector(cache.ped) * 3
                lib.requestModel(GetHashKey(prop.model))
                local obj = CreateObject(GetHashKey(prop.model), offset.x, offset.y, offset.z, false, false, false)
                SetEntityCoords(obj, offset.x, offset.y, offset.z, false, false, false, false)
                
                -- Use gizmo for positioning
                local data = useGizmo(obj)
                removeObject(obj)
                SetModelAsNoLongerNeeded(GetHashKey(prop.model))
                
                if data then
                    DebugPrint(string.format("^2[DEBUG] Item Placement: Model=%s, Pos=(%.2f, %.2f, %.2f), Permission=%s^0",
                        prop.model, data.position.x, data.position.y, data.position.z, permissions.permissionType))
                    
                    -- Send to server with permissions and default spawn settings
                    TriggerServerEvent("glitch-spawnobjects:createItemObject", 
                        prop.model, 
                        data, 
                        nil, -- sceneType
                        nil, -- duration (permanent for items)
                        0,   -- projectId (no project for items)
                        permissions.permissionType,
                        permissions.permissionJob,
                        permissions.createdByJob,
                        itemName,
                        Config.defaultObjectSettings.hasCollision, -- hasCollision
                        Config.defaultObjectSettings.isFrozen -- isFrozen
                    )
                    
                    lib.notify({
                        title = "",
                        description = locale('prop_placed_success'),
                        type = "success",
                        duration = 3000
                    })
                else
                    DebugPrint("^1[DEBUG] No data returned from useGizmo!^0")
                end
            end
        })
    end
    
    lib.registerContext({
        id = 'item_prop_selection',
        title = string.format(locale('item_use_title'), itemGroup.label),
        options = options,
        onExit = function()
            -- Cleanup any previews if needed
        end
    })
    
    lib.showContext('item_prop_selection')
end

-- ════════════════════════════════════════════════════════════════════════════════════
-- ITEM USE EXPORT/EVENT
-- ════════════════════════════════════════════════════════════════════════════════════

-- Export for inventory systems to call
exports('useMapBuilderItem', function(itemName)
    if not Config.enableItemSystem then
        lib.notify({
            title = "",
            description = "Item-System ist nicht aktiviert!",
            type = "error"
        })
        return
    end
    
    local itemGroup = Config.itemGroups[itemName]
    
    if not itemGroup or not itemGroup.props or #itemGroup.props == 0 then
        lib.notify({
            title = "",
            description = locale('invalid_item'),
            type = "error",
            duration = 3000
        })
        return
    end
    
    -- Show prop selection menu
    showPropSelectionMenu(itemName, itemGroup)
end)

-- Event-based item use (alternative to export)
RegisterNetEvent('glitch-mapbuilder:useItem', function(itemName)
    exports[GetCurrentResourceName()]:useMapBuilderItem(itemName)
end)

-- ════════════════════════════════════════════════════════════════════════════════════
-- OX_TARGET INTEGRATION
-- ════════════════════════════════════════════════════════════════════════════════════

-- Get player identifier (compatible with multiple frameworks)
local function getPlayerIdentifier()
    local playerData = lib.callback.await('glitch-spawnobjects:getPlayerIdentifier', false)
    return playerData or 'unknown'
end

-- Check if player has permission to interact with object
local function hasPermission(object)
    if not object.permission_type then
        return true -- No permission set, allow all (legacy objects)
    end
    
    if object.permission_type == 'everyone' then
        return true
    end
    
    if object.permission_type == 'none' then
        -- Nur Ersteller darf bearbeiten/löschen
        local playerIdentifier = getPlayerIdentifier()
        return playerIdentifier == object.identifier
    end
    
    if object.permission_type == 'job' then
        local playerJob = getPlayerJob()
        return playerJob == object.created_by_job
    end
    
    return false
end

-- Helper function to register ox_target for an object
local function registerObjectTarget(newProp)
    if not newProp.permission_type then
        return -- Only add target to objects with permissions (item-placed objects)
    end
    
    if GetResourceState('ox_target') ~= 'started' then
        return
    end
    
    -- Wait for object to be spawned
    CreateThread(function()
        Wait(1000) -- Give time for object to render
        
        local objectEntity = GetClosestObjectOfType(
            newProp.posX, newProp.posY, newProp.posZ,
            3.0,
            GetHashKey(newProp.model),
            false, false, false
        )
        
        if objectEntity ~= 0 then
            placedItemObjects[newProp.id] = {
                entity = objectEntity,
                data = newProp
            }
            
            -- Add ox_target options
            if GetResourceState('ox_target') == 'started' then
                exports.ox_target:addLocalEntity(objectEntity, {
                    {
                        name = 'mapbuilder_delete_' .. newProp.id,
                        icon = 'fa-solid fa-trash',
                        label = locale('delete_object'),
                        canInteract = function(entity, distance, coords, name, bone)
                            return hasPermission(newProp)
                        end,
                        onSelect = function(data)
                            local confirm = lib.alertDialog({
                                header = locale('delete_object'),
                                content = 'Objekt wirklich löschen?',
                                centered = true,
                                cancel = true
                            })
                            
                            if confirm == 'confirm' then
                                TriggerServerEvent('glitch-spawnobjects:deleteSyncedObject', newProp.id)
                            end
                        end
                    },
                    {
                        name = 'mapbuilder_edit_' .. newProp.id,
                        icon = 'fa-solid fa-pen',
                        label = locale('edit_object'),
                        canInteract = function(entity, distance, coords, name, bone)
                            return hasPermission(newProp)
                        end,
                        onSelect = function(data)
                            local editOptions = {
                                {
                                    title = 'Objekt verschieben',
                                    description = 'Verschiebe das Objekt an eine neue Position',
                                    icon = 'arrows-alt',
                                    onSelect = function()
                                        -- Move object - recreate it for editing
                                        local existingObj = GetClosestObjectOfType(
                                            newProp.posX, newProp.posY, newProp.posZ,
                                            3.0,
                                            GetHashKey(newProp.model),
                                            false, false, false
                                        )
                                        
                                        if existingObj ~= 0 then
                                            -- Temporarily remove the existing object
                                            DeleteEntity(existingObj)
                                        end
                                        
                                        -- Create new object for editing
                                        lib.requestModel(GetHashKey(newProp.model))
                                        local obj = CreateObject(GetHashKey(newProp.model), newProp.posX, newProp.posY, newProp.posZ, false, false, false)
                                        SetEntityCoords(obj, newProp.posX, newProp.posY, newProp.posZ, false, false, false, false)
                                        SetEntityRotation(obj, newProp.rotX, newProp.rotY, newProp.rotZ, 2, true)
                                        
                                        local data = useGizmo(obj)
                                        
                                        if data then
                                            removeObject(obj)
                                            TriggerServerEvent("glitch-spawnobjects:updateSyncedObject", newProp.model, data, newProp.id)
                                        else
                                            -- If cancelled, recreate the original object
                                            removeObject(obj)
                                            TriggerServerEvent('glitch-spawnobjects:requestSyncedObjects')
                                        end
                                        
                                        SetModelAsNoLongerNeeded(GetHashKey(newProp.model))
                                    end
                                },
                                {
                                    title = locale('change_permission'),
                                    description = 'Ändere die Zugriffsberechtigung',
                                    icon = 'lock',
                                    onSelect = function()
                                        local permissions = showPermissionDialog(newProp.model, 'edit')
                                        
                                        if permissions then
                                            TriggerServerEvent('glitch-spawnobjects:updateObjectPermission', 
                                                newProp.id, 
                                                permissions.permissionType,
                                                permissions.permissionJob
                                            )
                                        end
                                    end
                                }
                            }
                            
                            lib.registerContext({
                                id = 'mapbuilder_edit_menu',
                                title = locale('edit_object'),
                                options = editOptions
                            })
                            
                            lib.showContext('mapbuilder_edit_menu')
                        end
                    }
                })
            end
        end
    end)
end

-- Register ox_target options for newly placed objects
RegisterNetEvent('glitch-spawnobjects:addNewSyncedObject', function(newProp)
    registerObjectTarget(newProp)
end)

-- Initialize ox_target for existing objects after they are loaded
CreateThread(function()
    Wait(5000) -- Wait for all objects to be loaded and rendered
    
    if GetResourceState('ox_target') ~= 'started' then
        DebugPrint("^3[MapBuilder]^7 ox_target not started, skipping target registration")
        return
    end
    
    -- Get all synced objects from client/main.lua
    local result = lib.callback.await('glitch-spawnobjects:getAllObjects', false)
    
    if result and #result > 0 then
        local registeredCount = 0
        for _, prop in ipairs(result) do
            if prop.permission_type then
                registerObjectTarget(prop)
                registeredCount = registeredCount + 1
            end
        end
        
        DebugPrint(string.format("^2[MapBuilder]^7 Registered ox_target for %d existing objects", registeredCount))
    end
end)

-- Cleanup when object is deleted
RegisterNetEvent('glitch-spawnobjects:receiveDeletedSyncedObject', function(id)
    if placedItemObjects[id] then
        if GetResourceState('ox_target') == 'started' then
            exports.ox_target:removeLocalEntity(placedItemObjects[id].entity)
        end
        placedItemObjects[id] = nil
    end
end)

-- Update object permissions on client
RegisterNetEvent('glitch-spawnobjects:updateObjectPermissionClient', function(objectId, permissionType, permissionJob)
    if placedItemObjects[objectId] then
        placedItemObjects[objectId].data.permission_type = permissionType
        placedItemObjects[objectId].data.permission_job = permissionJob
        
        DebugPrint(string.format("^2[MapBuilder]^7 Updated permissions for object %s: Type=%s, Job=%s", 
            objectId, tostring(permissionType), tostring(permissionJob)))
    end
end)

DebugPrint("^2[MapBuilder]^7 Item System loaded successfully!")

