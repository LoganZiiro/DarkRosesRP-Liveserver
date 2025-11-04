ESX = exports['es_extended']:getSharedObject()

local currentLocationId = nil
local spawnedNPCs = {}

-- Funktion zum Spawnen eines NPCs
local function SpawnStorageNPC(location, index)
    local pedModel = `s_m_m_security_01` -- Security Guard Model
    
    RequestModel(pedModel)
    while not HasModelLoaded(pedModel) do
        Wait(100)
    end
    
    -- Spawne den NPC
    local npc = CreatePed(4, pedModel, location.coords.x, location.coords.y, location.coords.z - 1.0, location.heading, false, true)
    
    -- NPC Einstellungen
    SetEntityAsMissionEntity(npc, true, true)
    SetPedFleeAttributes(npc, 0, false)
    SetPedDiesWhenInjured(npc, false)
    SetPedKeepTask(npc, true)
    SetBlockingOfNonTemporaryEvents(npc, true)
    SetEntityInvincible(npc, true)
    FreezeEntityPosition(npc, true)
    
    -- Speichere NPC
    spawnedNPCs[index] = npc
    
    return npc
end

-- Initialisierung
CreateThread(function()
    -- Warte bis ox_target verfügbar ist
    while not exports.ox_target do
        Wait(100)
    end
    
    Wait(500)
    
    print('^2[DarkRoses Storage]^7 Initialisiere Lagerstandorte mit NPCs...')
    
    -- Erstelle Blips und NPCs für alle Standorte
    for i, location in ipairs(Config.StorageLocations) do
        -- Erstelle Blip
        if location.blip.enabled then
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, location.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, location.blip.scale)
            SetBlipColour(blip, location.blip.color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(location.name)
            EndTextCommandSetBlipName(blip)
        end
        
        -- Spawne NPC
        local npc = SpawnStorageNPC(location, i)
        local locationIndex = i  -- Speichere Index für Closure
        
        print('^3[DarkRoses Storage]^7 Spawne NPC an ' .. location.name .. ' (ID: ' .. npc .. ')')
        
        -- Füge ox_target zum NPC hinzu
        exports.ox_target:addLocalEntity(npc, {
            {
                name = 'storage_npc_' .. i,
                icon = location.target.icon,
                label = _U('target_label'),
                onSelect = function()
                    print('^2[DarkRoses Storage]^7 NPC aktiviert: ' .. location.name)
                    currentLocationId = locationIndex
                    OpenStorageMainMenu()
                end
            }
        })
        
        print('^2[DarkRoses Storage]^7 NPC erfolgreich erstellt an ' .. location.name)
    end
    
    print('^2[DarkRoses Storage]^7 Alle ' .. #Config.StorageLocations .. ' NPCs erfolgreich gespawnt!')
end)

-- Cleanup beim Resource Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    print('^3[DarkRoses Storage]^7 Resource wird gestoppt, lösche NPCs...')
    
    -- Lösche alle gespawnten NPCs
    for i, npc in pairs(spawnedNPCs) do
        if DoesEntityExist(npc) then
            DeleteEntity(npc)
            print('^3[DarkRoses Storage]^7 NPC ' .. i .. ' gelöscht')
        end
    end
    
    print('^2[DarkRoses Storage]^7 Cleanup abgeschlossen!')
end)

-- Event: Benachrichtigung für Besitzer bei Behördenzugriff
RegisterNetEvent('darkroses_storage:notifyOwner')
AddEventHandler('darkroses_storage:notifyOwner', function(data)
    lib.notify({
        title = _U('authority_access_title'),
        description = _U('authority_access_message', data.accessedBy, data.accessedByJob, data.storageNumber, data.time),
        type = 'warning',
        duration = 10000,
        position = 'top',
        icon = 'shield-halved'
    })
    
    -- Optional: Spiele Sound ab
    PlaySoundFrontend(-1, "TIMER_STOP", "HUD_MINI_GAME_SOUNDSET", true)
end)

-- Hauptmenü öffnen
function OpenStorageMainMenu()
    -- Prüfe ob Spieler einen autorisierten Job hat
    local playerData = ESX.GetPlayerData()
    local hasAuthorizedJob = false
    
    if playerData and playerData.job then
        for _, job in ipairs(Config.AuthorizedJobs) do
            if playerData.job.name == job then
                hasAuthorizedJob = true
                break
            end
        end
    end
    
    local menuOptions = {
        {
            title = _U('rent_new_storage'),
            description = _U('rent_new_storage_desc'),
            icon = 'box',
            onSelect = function()
                OpenCreateStorageMenu()
            end
        },
        {
            title = _U('open_storage'),
            description = _U('open_storage_desc'),
            icon = 'lock-open',
            onSelect = function()
                OpenAccessStorageMenu()
            end
        },
        {
            title = _U('manage_storages'),
            description = _U('manage_storages_desc'),
            icon = 'gear',
            onSelect = function()
                OpenManageStoragesMenu()
            end
        }
    }
    
    -- Füge Behörden-Menü hinzu, wenn autorisierter Job
    if hasAuthorizedJob then
        table.insert(menuOptions, {
            title = _U('authority_menu'),
            description = _U('authority_menu_desc'),
            icon = 'shield-halved',
            onSelect = function()
                OpenAuthorityMenu()
            end
        })
    end
    
    lib.registerContext({
        id = 'storage_main_menu',
        title = _U('main_menu_title'),
        options = menuOptions
    })
    
    lib.showContext('storage_main_menu')
end

-- Neues Lager erstellen Menü
function OpenCreateStorageMenu()
    ESX.TriggerServerCallback('darkroses_storage:getStorageSizes', function(sizes)
        local sizeOptions = {}
        
        for i, size in ipairs(sizes) do
            table.insert(sizeOptions, {
                title = size.label,
                description = _U('price_per_week', size.pricePerWeek, _UCurrency()),
                icon = 'box',
                onSelect = function()
                    SelectStorageWeeks(i)
                end
            })
        end
        
        lib.registerContext({
            id = 'storage_create_size',
            title = _U('select_size'),
            menu = 'storage_main_menu',
            options = sizeOptions
        })
        
        lib.showContext('storage_create_size')
    end)
end

-- Wochen auswählen
function SelectStorageWeeks(sizeIndex)
    local input = lib.inputDialog(_U('select_weeks'), {
        {
            type = 'number',
            label = _U('weeks_label', Config.MaxWeeksAdvance),
            description = _U('weeks_description'),
            required = true,
            min = 1,
            max = Config.MaxWeeksAdvance
        }
    })
    
    if not input then return end
    
    local weeks = tonumber(input[1])
    if not weeks or weeks < 1 or weeks > Config.MaxWeeksAdvance then
        Config.Notifications.error(_U('invalid_weeks'))
        return
    end
    
    SelectStoragePassword(sizeIndex, weeks)
end

-- Passwort setzen
function SelectStoragePassword(sizeIndex, weeks)
    local input = lib.inputDialog(_U('set_password'), {
        {
            type = 'input',
            label = _U('password_label'),
            description = _U('password_description'),
            required = true,
            min = 4,
            max = 50
        },
        {
            type = 'input',
            label = _U('password_confirm'),
            description = _U('password_confirm_desc'),
            required = true,
            min = 4,
            max = 50
        }
    })
    
    if not input then return end
    
    if input[1] ~= input[2] then
        Config.Notifications.error(_U('passwords_dont_match'))
        return
    end
    
    -- Erstelle Lager
    ESX.TriggerServerCallback('darkroses_storage:createStorage', function(result)
        if result.success then
            Config.Notifications.success(result.message)
        else
            Config.Notifications.error(result.message)
        end
    end, {
        sizeIndex = sizeIndex,
        password = input[1],
        locationId = currentLocationId,
        weeks = weeks
    })
end

-- Lager öffnen Menü
function OpenAccessStorageMenu()
    local dialogOptions = {
        {
            type = 'input',
            label = _U('storage_number'),
            description = _U('storage_number_desc'),
            required = true,
            min = 6,
            max = 6
        },
        {
            type = 'input',
            label = _U('password'),
            description = _U('password_desc'),
            required = true,
            password = true
        }
    }
    
    local input = lib.inputDialog(_U('open_storage_title'), dialogOptions)
    
    if not input then return end
    
    local storageNumber = input[1]
    local password = input[2]
    
    ESX.TriggerServerCallback('darkroses_storage:accessStorage', function(result)
        if result.success then
            Config.Notifications.success(_U('storage_opened'))
            
            -- Zeige Lager Info
            Config.Notifications.info(_U('storage_info', result.storage.owner, result.storage.size))
            
            -- Zeige Warnung wenn Lager überfällig ist
            if result.status == 'overdue' then
                Config.Notifications.error(_U('storage_status_overdue') .. ' - Bitte bezahle die überfällige Rechnung!')
            end
            
            -- Öffne Inventory direkt vom Client (TGIANN Inventory Export)
            local stashId = 'storage_' .. storageNumber
            local stashData = result.storage.invData
            
            print('^3[DarkRoses Storage]^7 Öffne Inventory: ' .. stashId)
            print('^3[DarkRoses Storage]^7 Slots: ' .. stashData.slots .. ' | Weight: ' .. stashData.maxweight)
            
            -- TGIANN Inventory Client Export
            exports['tgiann-inventory']:OpenInventory('stash', stashId, stashData)
            
            -- Verwaltungsoptionen sind über "Meine Lager verwalten" verfügbar
        else
            Config.Notifications.error(result.message)
        end
    end, storageNumber, password)
end

-- Besitzer Optionen nach dem Öffnen
function OpenOwnerOptionsMenu(storageNumber)
    lib.registerContext({
        id = 'storage_owner_options',
        title = _U('owner_options'),
        options = {
            {
                title = _U('change_password'),
                description = _U('change_password_desc'),
                icon = 'key',
                onSelect = function()
                    ChangeStoragePassword(storageNumber)
                end
            },
            {
                title = _U('anonymize_option'),
                description = _U('anonymize_option_desc', Config.AnonymizeCost, _UCurrency(), Config.AnonymizeCooldown),
                icon = 'user-secret',
                onSelect = function()
                    AnonymizeStorage(storageNumber)
                end
            }
        }
    })
    
    lib.showContext('storage_owner_options')
end

-- Passwort ändern
function ChangeStoragePassword(storageNumber)
    local input = lib.inputDialog(_U('change_password_title'), {
        {
            type = 'input',
            label = _U('old_password'),
            description = _U('old_password_desc'),
            required = true,
            password = true
        },
        {
            type = 'input',
            label = _U('new_password'),
            description = _U('new_password_desc'),
            required = true,
            min = 4,
            max = 50
        },
        {
            type = 'input',
            label = _U('new_password_confirm'),
            description = _U('new_password_confirm_desc'),
            required = true,
            min = 4,
            max = 50
        }
    })
    
    if not input then return end
    
    if input[2] ~= input[3] then
        Config.Notifications.error(_U('new_passwords_dont_match'))
        return
    end
    
    ESX.TriggerServerCallback('darkroses_storage:changePassword', function(result)
        if result.success then
            Config.Notifications.success(result.message)
        else
            Config.Notifications.error(result.message)
        end
    end, storageNumber, input[1], input[2])
end

-- Lager anonymisieren
function AnonymizeStorage(storageNumber)
    local alert = lib.alertDialog({
        header = _U('anonymize_title'),
        content = _U('anonymize_content', Config.AnonymizeCost, _UCurrency(), Config.AnonymizeCooldown),
        centered = true,
        cancel = true
    })
    
    if alert == 'confirm' then
        ESX.TriggerServerCallback('darkroses_storage:anonymizeStorage', function(result)
            if result.success then
                Config.Notifications.success(result.message)
                -- Aktualisiere die Lager-Liste nach Anonymisierung
                Wait(300)
                OpenManageStoragesMenu()
            else
                Config.Notifications.error(result.message)
            end
        end, storageNumber)
    end
end

-- Eigene Lager verwalten
function OpenManageStoragesMenu()
    ESX.TriggerServerCallback('darkroses_storage:getOwnedStorages', function(storages)
        if not storages or #storages == 0 then
            Config.Notifications.error(_U('no_storages'))
            return
        end
        
        local options = {}
        local hasOverdueWarning = false
        
        for _, storage in ipairs(storages) do
            local locationName = Config.StorageLocations[storage.location_id] and Config.StorageLocations[storage.location_id].name or _U('unknown_location')
            -- Normalisiere is_anonymous (wichtig!)
            storage.is_anonymous = tonumber(storage.is_anonymous) or 0
            
            -- Für Besitzer: Zeige anonymisierten Namen wenn anonymisiert
            local ownerDisplay = storage.is_anonymous == 1 and _U('hidden_name') or storage.owner_name
            -- Verwende das bereits formatierte Datum vom Server
            local formattedDate = storage.rent_paid_until_formatted or storage.rent_paid_until or "Unbekannt"
            
            -- Status-Berechnung (vom Server kommt bereits storage.status)
            local status = storage.status or 'active'
            local statusIcon = 'box'
            local statusColor = nil
            
            -- Status-spezifische Anzeige
            local statusText = ""
            if storage.is_anonymous == 1 then
                if storage.anonymize_cooldown_hours and storage.anonymize_cooldown_hours > 0 then
                    statusText = " | " .. _U('anonymized') .. " (" .. storage.anonymize_cooldown_hours .. "h verbleibend)"
                else
                    statusText = " | " .. _U('anonymized') .. " (wird automatisch sichtbar in " .. Config.AnonymizeCooldown .. "h)"
                end
            end
            
            -- Status-Information hinzufügen
            if status == 'overdue' then
                statusIcon = 'exclamation-triangle'
                statusText = statusText .. " | " .. _U('storage_status_overdue')
                hasOverdueWarning = true
                -- Zeige Warnung für überfällige Lager
                if storage.overdue_days and storage.overdue_days > 0 then
                    local daysLeft = Config.OverdueDays - storage.overdue_days
                    if daysLeft > 0 then
                        statusText = statusText .. " (" .. daysLeft .. " Tage bis Sperrung)"
                    end
                end
            elseif status == 'locked' then
                statusIcon = 'lock'
                statusText = statusText .. " | " .. _U('storage_status_locked')
                hasOverdueWarning = true
                -- Zeige überfällige Kosten
                if storage.overdue_cost then
                    statusText = statusText .. " | Kosten: " .. storage.overdue_cost .. _UCurrency()
                end
            elseif status == 'inactive' then
                statusIcon = 'ban'
                statusText = statusText .. " | " .. _U('storage_status_inactive')
                hasOverdueWarning = true
            end
            
            table.insert(options, {
                title = _U('storage_details', storage.storage_number),
                description = _U('storage_location', locationName, storage.storage_size, ownerDisplay, formattedDate) .. statusText,
                icon = statusIcon,
                onSelect = function()
                    OpenStorageManageOptions(storage)
                end
            })
        end
        
        -- Zeige Warnung wenn überfällige Lager vorhanden sind
        if hasOverdueWarning then
            Wait(500)
            for _, storage in ipairs(storages) do
                local status = storage.status or 'active'
                if status == 'overdue' and storage.overdue_days then
                    local daysLeft = Config.OverdueDays - storage.overdue_days
                    if daysLeft > 0 then
                        Config.Notifications.error(_U('overdue_warning', storage.storage_number, daysLeft))
                    end
                elseif status == 'locked' then
                    if storage.overdue_cost then
                        Config.Notifications.error(_U('storage_locked_pay_first'))
                        Config.Notifications.info(_U('overdue_cost_info', storage.overdue_cost, _UCurrency(), storage.late_fee or 0, _UCurrency()))
                    end
                end
            end
        end
        
        lib.registerContext({
            id = 'storage_manage_list',
            title = _U('my_storages'),
            menu = 'storage_main_menu',
            options = options
        })
        
        lib.showContext('storage_manage_list')
    end)
end

-- Einzelnes Lager verwalten
function OpenStorageManageOptions(storage)
    ESX.TriggerServerCallback('darkroses_storage:getStorageSizes', function(sizes)
        -- Normalisiere is_anonymous
        storage.is_anonymous = tonumber(storage.is_anonymous) or 0
        
        -- Finde aktuelle Größe
        local currentSize = nil
        for _, size in ipairs(sizes) do
            if size.name == storage.storage_size then
                currentSize = size
                break
            end
        end
        
        if not currentSize then
            Config.Notifications.error(_U('storage_size_not_found'))
            return
        end
        
        -- Status prüfen
        local status = storage.status or 'active'
        
        local options = {}
        
        -- Wenn überfällig oder gesperrt: Option zum Bezahlen hinzufügen (mit Strafgebühr)
        if status == 'overdue' or status == 'locked' then
            local overdueCost = storage.overdue_cost or (currentSize.pricePerWeek * Config.LateFeeMultiplier)
            local lateFee = storage.late_fee or (currentSize.pricePerWeek * (Config.LateFeeMultiplier - 1.0))
            
            table.insert(options, {
                title = _U('overdue_bill'),
                description = _U('overdue_bill_desc', overdueCost, _UCurrency()) .. ' (inkl. Strafgebühr: ' .. lateFee .. _UCurrency() .. ')',
                icon = 'dollar-sign',
                onSelect = function()
                    PayOverdueBill(storage.storage_number)
                end
            })
            -- Normale Miete verlängern ist bei überfälligen oder gesperrten Lagern NICHT verfügbar
        end
        
        -- Miete verlängern (nur wenn nicht inactive, nicht überfällig und nicht gesperrt)
        if status ~= 'inactive' and status ~= 'overdue' and status ~= 'locked' then
            table.insert(options, {
                title = _U('extend_rent'),
                description = _U('extend_rent_desc', currentSize.pricePerWeek, _UCurrency()),
                icon = 'calendar-plus',
                onSelect = function()
                    ExtendStorageRent(storage.storage_number, currentSize.pricePerWeek)
                end
            })
        end
        
        -- Passwort ändern (nur wenn nicht inactive)
        if status ~= 'inactive' then
            table.insert(options, {
                title = _U('change_password'),
                description = _U('change_password_desc'),
                icon = 'key',
                onSelect = function()
                    ChangeStoragePassword(storage.storage_number)
                end
            })
        end
        
        -- Nur Anonymisieren-Option hinzufügen wenn NICHT anonymisiert und NICHT inactive
        if storage.is_anonymous == 0 and status ~= 'inactive' then
            table.insert(options, {
                title = _U('anonymize'),
                description = _U('anonymize_desc', _U('visible'), Config.AnonymizeCost, _UCurrency()),
                icon = 'user-secret',
                onSelect = function()
                    AnonymizeStorage(storage.storage_number)
                end
            })
        end
        
        lib.registerContext({
            id = 'storage_manage_options',
            title = _U('storage_details', storage.storage_number),
            menu = 'storage_manage_list',
            options = options
        })
        
        lib.showContext('storage_manage_options')
    end)
end

-- Miete verlängern
function ExtendStorageRent(storageNumber, pricePerWeek)
    local input = lib.inputDialog(_U('extend_rent_title'), {
        {
            type = 'number',
            label = _U('extend_weeks_label'),
            description = _U('extend_weeks_desc', pricePerWeek, _UCurrency()),
            required = true,
            min = 1,
            max = Config.MaxWeeksAdvance
        }
    })
    
    if not input then return end
    
    local weeks = tonumber(input[1])
    if not weeks or weeks < 1 then
        Config.Notifications.error(_U('invalid_weeks'))
        return
    end
    
    ESX.TriggerServerCallback('darkroses_storage:extendRent', function(result)
        if result.success then
            Config.Notifications.success(result.message)
            -- Aktualisiere die Lager-Liste
            Wait(300)
            OpenManageStoragesMenu()
        else
            Config.Notifications.error(result.message)
        end
    end, storageNumber, weeks)
end

-- Überfällige Rechnung bezahlen
function PayOverdueBill(storageNumber)
    ESX.TriggerServerCallback('darkroses_storage:payOverdueBill', function(result)
        if result.success then
            Config.Notifications.success(result.message)
            if result.newRentUntil then
                Config.Notifications.info('Neue Miete bis: ' .. result.newRentUntil)
            end
            -- Aktualisiere die Lager-Liste
            Wait(300)
            OpenManageStoragesMenu()
        else
            Config.Notifications.error(result.message)
        end
    end, storageNumber)
end

-- Behörden-Menü
function OpenAuthorityMenu()
    local playerData = ESX.GetPlayerData()
    local hasTransferJob = false
    
    if playerData and playerData.job and playerData.job.name == Config.StorageTransferJob then
        hasTransferJob = true
    end
    
    local menuOptions = {
        {
            title = _U('authority_list_all'),
            description = _U('authority_list_all_desc'),
            icon = 'list',
            onSelect = function()
                OpenAuthorityStorageList()
            end
        }
    }
    
    -- Füge Transfer-Menü hinzu, wenn Spieler den Transfer-Job hat
    if hasTransferJob then
        table.insert(menuOptions, {
            title = _U('transfer_menu'),
            description = _U('transfer_menu_desc'),
            icon = 'gift',
            onSelect = function()
                OpenExpiredStoragesMenu()
            end
        })
    end
    
    lib.registerContext({
        id = 'authority_menu',
        title = _U('authority_menu'),
        menu = 'storage_main_menu',
        options = menuOptions
    })
    
    lib.showContext('authority_menu')
end

-- Behörden-Lagerliste
function OpenAuthorityStorageList()
    ESX.TriggerServerCallback('darkroses_storage:getAllStoragesForAuthority', function(storages)
        if not storages or #storages == 0 then
            Config.Notifications.error(_U('no_storages_found'))
            return
        end
        
        local storageOptions = {}
        
        for _, storage in ipairs(storages) do
            local description = _U('authority_storage_info', 
                storage.storage_size, 
                storage.location_name or _U('unknown_location')
            )
            
            if storage.is_locked == 1 then
                description = description .. '\n' .. _U('storage_locked_info', storage.locked_by or 'Unbekannt')
            end
            
            table.insert(storageOptions, {
                title = '#' .. storage.storage_number .. ' - ' .. storage.owner_name,
                description = description,
                icon = storage.is_locked == 1 and 'lock' or 'box',
                metadata = {
                    {label = _U('owner'), value = storage.owner_name},
                    {label = _U('size'), value = storage.storage_size},
                    {label = _U('location'), value = storage.location_name or _U('unknown_location')},
                    {label = _U('status'), value = storage.is_locked == 1 and _U('locked') or _U('unlocked')}
                },
                onSelect = function()
                    OpenAuthorityStorageActions(storage)
                end
            })
        end
        
        lib.registerContext({
            id = 'authority_storage_list',
            title = _U('authority_storage_list'),
            menu = 'authority_menu',
            options = storageOptions
        })
        
        lib.showContext('authority_storage_list')
    end)
end

-- Behörden-Lageraktionen
function OpenAuthorityStorageActions(storage)
    local actions = {
        {
            title = _U('authority_open_storage'),
            description = _U('authority_open_storage_desc'),
            icon = 'box-open',
            onSelect = function()
                -- Öffne Lager mit Behördenzugriff
                ESX.TriggerServerCallback('darkroses_storage:accessStorage', function(result)
                    if result.success then
                        Config.Notifications.success(_U('storage_opened'))
                        Config.Notifications.info(_U('storage_info', result.storage.owner, result.storage.size))
                        
                        -- Zeige Status-Warnung wenn vorhanden
                        if result.status == 'overdue' then
                            Config.Notifications.info(_U('storage_status_overdue'))
                        elseif result.status == 'locked' then
                            Config.Notifications.info(_U('storage_status_locked'))
                        elseif result.status == 'inactive' then
                            Config.Notifications.info(_U('storage_status_inactive'))
                        end
                        
                        -- Öffne Inventory direkt vom Client (TGIANN Inventory Export)
                        local stashId = 'storage_' .. storage.storage_number
                        local stashData = result.storage.invData
                        
                        print('^3[DarkRoses Storage]^7 Behördenzugriff - Öffne Inventory: ' .. stashId)
                        print('^3[DarkRoses Storage]^7 Slots: ' .. stashData.slots .. ' | Weight: ' .. stashData.maxweight)
                        
                        -- TGIANN Inventory Client Export
                        exports['tgiann-inventory']:OpenInventory('stash', stashId, stashData)
                    else
                        Config.Notifications.error(result.message)
                    end
                end, storage.storage_number, "") -- Leeres Passwort für Behörden
            end
        }
    }
    
    -- Füge Sperr/Entsperr-Option hinzu
    if storage.is_locked == 1 then
        table.insert(actions, {
            title = _U('authority_unlock_storage'),
            description = _U('authority_unlock_storage_desc'),
            icon = 'lock-open',
            onSelect = function()
                ESX.TriggerServerCallback('darkroses_storage:toggleStorageLock', function(result)
                    if result.success then
                        Config.Notifications.success(result.message)
                        OpenAuthorityStorageList() -- Aktualisiere Liste
                    else
                        Config.Notifications.error(result.message)
                    end
                end, storage.storage_number, false)
            end
        })
    else
        table.insert(actions, {
            title = _U('authority_lock_storage'),
            description = _U('authority_lock_storage_desc'),
            icon = 'lock',
            onSelect = function()
                local input = lib.inputDialog(_U('authority_lock_reason_title'), {
                    {
                        type = 'input',
                        label = _U('authority_lock_reason_label'),
                        description = _U('authority_lock_reason_desc'),
                        required = true,
                        min = 5,
                        max = 255
                    }
                })
                
                if not input then return end
                
                ESX.TriggerServerCallback('darkroses_storage:toggleStorageLock', function(result)
                    if result.success then
                        Config.Notifications.success(result.message)
                        OpenAuthorityStorageList() -- Aktualisiere Liste
                    else
                        Config.Notifications.error(result.message)
                    end
                end, storage.storage_number, true, input[1])
            end
        })
    end
    
    lib.registerContext({
        id = 'authority_storage_actions',
        title = _U('authority_storage_actions_title', storage.storage_number),
        menu = 'authority_storage_list',
        options = actions
    })
    
    lib.showContext('authority_storage_actions')
end

-- Abgelaufene Lager Menü
function OpenExpiredStoragesMenu()
    ESX.TriggerServerCallback('darkroses_storage:getExpiredStorages', function(storages)
        if not storages or #storages == 0 then
            Config.Notifications.error(_U('no_expired_storages'))
            return
        end
        
        local storageOptions = {}
        
        for _, storage in ipairs(storages) do
            table.insert(storageOptions, {
                title = '#' .. storage.storage_number .. ' - ' .. storage.owner_name,
                description = _U('expired_storage_info', 
                    storage.storage_size, 
                    storage.location_name or _U('unknown_location'),
                    storage.expired_since or _U('expired_recently')
                ),
                icon = 'clock',
                metadata = {
                    {label = _U('owner'), value = storage.owner_name},
                    {label = _U('size'), value = storage.storage_size},
                    {label = _U('location'), value = storage.location_name or _U('unknown_location')},
                    {label = 'Abgelaufen', value = storage.expired_since or _U('expired_recently')}
                },
                onSelect = function()
                    OpenExpiredStorageActions(storage)
                end
            })
        end
        
        lib.registerContext({
            id = 'expired_storages_list',
            title = _U('expired_storages'),
            menu = 'authority_menu',
            options = storageOptions
        })
        
        lib.showContext('expired_storages_list')
    end)
end

-- Aktionen für abgelaufenes Lager
function OpenExpiredStorageActions(storage)
    local actions = {
        {
            title = _U('transfer_storage'),
            description = _U('transfer_storage_desc'),
            icon = 'gift',
            onSelect = function()
                TransferStorage(storage.storage_number)
            end
        }
    }
    
    lib.registerContext({
        id = 'expired_storage_actions',
        title = _U('transfer_title') .. ' - #' .. storage.storage_number,
        menu = 'expired_storages_list',
        options = actions
    })
    
    lib.showContext('expired_storage_actions')
end

-- Lager weitergeben
function TransferStorage(storageNumber)
    local alert = lib.alertDialog({
        header = _U('transfer_title'),
        content = _U('transfer_confirm', storageNumber),
        centered = true,
        cancel = true
    })
    
    if alert == 'confirm' then
        Config.Notifications.info(_U('transfer_processing'))
        
        ESX.TriggerServerCallback('darkroses_storage:transferStorage', function(result)
            if result.success then
                Config.Notifications.success(result.message)
                -- Aktualisiere die Liste
                Wait(300)
                OpenExpiredStoragesMenu()
            else
                Config.Notifications.error(result.message)
            end
        end, storageNumber)
    end
end

-- Event: Spieler hat ein Lager zugewiesen bekommen
RegisterNetEvent('darkroses_storage:storageTransferred')
AddEventHandler('darkroses_storage:storageTransferred', function(data)
    lib.notify({
        title = _U('storage_transferred_to_you'),
        description = _U('storage_transferred_message', data.storageNumber),
        type = 'success',
        duration = 10000,
        position = 'top',
        icon = 'gift'
    })
    
    -- Warte kurz und öffne dann den Dialog für das neue Passwort
    Wait(1000)
    SetStoragePasswordAfterTransfer(data.storageNumber)
end)

-- Funktion: Neues Passwort für übertragenes Lager setzen
function SetStoragePasswordAfterTransfer(storageNumber)
    local input = lib.inputDialog(_U('new_password_for_storage', storageNumber), {
        {
            type = 'input',
            label = _U('new_password_label'),
            description = _U('new_password_desc'),
            required = true,
            min = 4,
            max = 50
        },
        {
            type = 'input',
            label = _U('new_password_confirm_label'),
            description = _U('new_password_confirm_desc'),
            required = true,
            min = 4,
            max = 50
        }
    })
    
    if not input then
        -- Wenn abgebrochen, versuche es später nochmal zu öffnen (optional)
        return
    end
    
    if input[1] ~= input[2] then
        Config.Notifications.error(_U('passwords_dont_match'))
        -- Versuche es nochmal
        Wait(1000)
        SetStoragePasswordAfterTransfer(storageNumber)
        return
    end
    
    ESX.TriggerServerCallback('darkroses_storage:setStoragePassword', function(result)
        if result.success then
            Config.Notifications.success(result.message)
            -- Zeige zusätzliche Info über geschenkte Miete
            if result.newRentUntil then
                Wait(500)
                Config.Notifications.info('Dein Lager ist bis ' .. result.newRentUntil .. ' bezahlt (1 Woche geschenkt)')
            end
        else
            Config.Notifications.error(result.message)
            -- Versuche es nochmal bei Fehler
            Wait(1000)
            SetStoragePasswordAfterTransfer(storageNumber)
        end
    end, storageNumber, input[1])
end

-- Test Commands (können später entfernt werden)
RegisterCommand('teststorage', function()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    print('^3[DarkRoses Storage Test]^7 Spieler Koordinaten: ' .. json.encode({
        x = playerCoords.x,
        y = playerCoords.y,
        z = playerCoords.z
    }))
    
    -- Prüfe alle Standorte
    for i, location in ipairs(Config.StorageLocations) do
        local distance = #(playerCoords - location.coords)
        print('^3[DarkRoses Storage Test]^7 ' .. location.name .. ' - Entfernung: ' .. math.floor(distance) .. 'm')
    end
end, false)

-- Direkter Test des Menüs (ohne ox_target)
RegisterCommand('storagemenu', function()
    print('^2[DarkRoses Storage]^7 Öffne Menü direkt (Test ohne ox_target)...')
    currentLocationId = 1 -- Setze auf ersten Standort
    OpenStorageMainMenu()
end, false)

-- Test: Zeige ox_target Debug Info
RegisterCommand('targetdebug', function()
    print('^3[DarkRoses Storage Debug]^7 ox_target Status:')
    if exports.ox_target then
        print('^2- ox_target ist verfügbar^0')
    else
        print('^1- ox_target ist NICHT verfügbar^0')
    end
end, false)

print('^2[DarkRoses Storage]^7 Client erfolgreich gestartet^0')
