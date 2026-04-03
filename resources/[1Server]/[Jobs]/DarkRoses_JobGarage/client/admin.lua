-- ===================================
-- ADMIN MENÜ - CLIENT
-- ===================================

-- Debug-Funktion
local function DebugPrint(...)
    if Config and Config.Debug then
        print(...)
    end
end

-- Vollständiges Garage-Payload für Server-Updates (NPC/Blip gehen nicht verloren)
local function BuildGarageUpdatePayload(garage, patch)
    patch = patch or {}
    return {
        label = patch.label ~= nil and patch.label or garage.label,
        coords = patch.coords ~= nil and patch.coords or garage.coords,
        heading = patch.heading ~= nil and patch.heading or garage.heading,
        radius = patch.radius ~= nil and patch.radius or garage.radius,
        parkingTimeout = patch.parkingTimeout ~= nil and patch.parkingTimeout or garage.parkingTimeout,
        allowedJobs = patch.allowedJobs ~= nil and patch.allowedJobs or (garage.allowedJobs or {}),
        allowedVehicles = patch.allowedVehicles ~= nil and patch.allowedVehicles or (garage.allowedVehicles or {}),
        spawnPoints = patch.spawnPoints ~= nil and patch.spawnPoints or garage.spawnPoints,
        npc = patch.npc ~= nil and patch.npc or garage.npc,
        blip = patch.blip ~= nil and patch.blip or garage.blip,
    }
end

-- Admin-Menü öffnen (über Command)
RegisterCommand(Config.AdminCommand, function()
    OpenAdminMenu()
end)

function OpenAdminMenu()
    ESX.TriggerServerCallback('homelands_garage:admin:getGarages', function(allGarages)
        if not allGarages then
            ShowNotification(_('no_permission'), 'error')
            return
        end
        
        local elements = {
            {
                title = _('create_garage'),
                description = _('create_garage_desc'),
                icon = 'plus',
                onSelect = function()
                    CreateGarageDialog()
                end
            }
        }
        
        -- Liste alle Garagen
        for idx, garage in ipairs(allGarages) do
            table.insert(elements, {
                title = garage.label,
                description = _('garage_info', garage.name, garage.isCustom and _('custom_yes') or _('custom_no')),
                icon = 'warehouse',
                onSelect = function()
                    EditGarageMenu(garage)
                end
            })
        end
        
        lib.registerContext({
            id = 'admin_garage_menu',
            title = _('admin_menu'),
            options = elements
        })
        
        lib.showContext('admin_garage_menu')
    end)
end

function CreateGarageDialog()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local playerHeading = GetEntityHeading(playerPed)
    
    local input = lib.inputDialog(_('create_garage_title'), {
        {type = 'input', label = _('garage_name'), required = true, description = _('garage_name_desc')},
        {type = 'input', label = _('garage_label'), required = true, description = _('garage_label_desc')},
        {type = 'number', label = _('radius'), default = 50.0, required = true, description = _('radius_desc')},
        {type = 'number', label = _('parking_timeout'), default = 7200, required = true, description = _('parking_timeout_desc')},
        {type = 'input', label = _('allowed_jobs'), description = _('allowed_jobs_desc')},
        {type = 'input', label = _('allowed_vehicles'), description = _('allowed_vehicles_desc')},
    })
    
    if not input then return end
    
    local allowedJobs = {}
    if input[5] and input[5] ~= '' then
        for job in string.gmatch(input[5], '([^,]+)') do
            table.insert(allowedJobs, job:gsub("%s+", ""))
        end
    end
    
    local allowedVehicles = {}
    if input[6] and input[6] ~= '' then
        for vehicle in string.gmatch(input[6], '([^,]+)') do
            table.insert(allowedVehicles, vehicle:gsub("%s+", ""))
        end
    end
    
    -- Spawn-Punkte hinzufügen
    local spawnPoints = {}
    
    -- Spawn-Punkt 1
    local spawnCoords1 = GetOffsetFromEntityInWorldCoords(playerPed, 5.0, 0.0, 0.0)
    table.insert(spawnPoints, {
        coords = vector3(spawnCoords1.x, spawnCoords1.y, spawnCoords1.z),
        heading = playerHeading
    })
    
    -- Spawn-Punkt 2
    local spawnCoords2 = GetOffsetFromEntityInWorldCoords(playerPed, 5.0, 3.0, 0.0)
    table.insert(spawnPoints, {
        coords = vector3(spawnCoords2.x, spawnCoords2.y, spawnCoords2.z),
        heading = playerHeading
    })
    
    local garageData = {
        name = input[1],
        label = input[2],
        coords = vector3(playerCoords.x, playerCoords.y, playerCoords.z),
        heading = playerHeading,
        radius = input[3],
        parkingTimeout = input[4],
        allowedJobs = allowedJobs,
        allowedVehicles = allowedVehicles,
        spawnPoints = spawnPoints,
        blip = MergeGarageBlipConfig(nil)
    }
    
    TriggerServerEvent('homelands_garage:admin:createGarage', garageData)
end

function EditGarageMenu(garage)
    local elements = {
        {
            title = _('edit_garage'),
            description = _('edit_garage_desc'),
            icon = 'edit',
            onSelect = function()
                EditGarageDialog(garage)
            end
        },
        {
            title = _('manage_spawn_points'),
            description = _('manage_spawn_points_desc'),
            icon = 'map-pin',
            onSelect = function()
                ManageSpawnPoints(garage)
            end
        },
        {
            title = _('manage_npc'),
            description = _('manage_npc_desc'),
            icon = 'user',
            onSelect = function()
                ManageNPC(garage)
            end
        },
        {
            title = _('manage_blip'),
            description = _('manage_blip_desc'),
            icon = 'map',
            onSelect = function()
                ManageBlip(garage)
            end
        }
    }
    
    if garage.isCustom then
        table.insert(elements, {
            title = _('delete_garage'),
            description = _('delete_garage_desc'),
            icon = 'trash',
            iconColor = 'red',
            onSelect = function()
                local alert = lib.alertDialog({
                    header = _('delete_confirm_header'),
                    content = _('delete_confirm_content', garage.label),
                    centered = true,
                    cancel = true,
                    labels = {
                        confirm = _('confirm'),
                        cancel = _('cancel')
                    }
                })
                
                if alert == 'confirm' then
                    TriggerServerEvent('homelands_garage:admin:deleteGarage', garage.name)
                end
            end
        })
    end
    
    lib.registerContext({
        id = 'edit_garage_menu',
        title = garage.label,
        menu = 'admin_garage_menu',
        options = elements
    })
    
    lib.showContext('edit_garage_menu')
end

function EditGarageDialog(garage)
    local jobsStr = table.concat(garage.allowedJobs or {}, ',')
    local vehiclesStr = table.concat(garage.allowedVehicles or {}, ',')
    
    local input = lib.inputDialog(_('edit_garage_title', garage.label), {
        {type = 'input', label = _('garage_label'), default = garage.label, required = true, description = _('garage_label_desc')},
        {type = 'number', label = _('radius'), default = garage.radius, required = true, description = _('radius_desc')},
        {type = 'number', label = _('parking_timeout'), default = garage.parkingTimeout, required = true, description = _('parking_timeout_desc')},
        {type = 'input', label = _('allowed_jobs'), default = jobsStr, description = _('allowed_jobs_desc')},
        {type = 'input', label = _('allowed_vehicles'), default = vehiclesStr, description = _('allowed_vehicles_desc')},
    })
    
    if not input then return end
    
    local allowedJobs = {}
    if input[4] and input[4] ~= '' then
        for job in string.gmatch(input[4], '([^,]+)') do
            table.insert(allowedJobs, job:gsub("%s+", ""))
        end
    end
    
    local allowedVehicles = {}
    if input[5] and input[5] ~= '' then
        for vehicle in string.gmatch(input[5], '([^,]+)') do
            table.insert(allowedVehicles, vehicle:gsub("%s+", ""))
        end
    end
    
    local garageData = BuildGarageUpdatePayload(garage, {
        label = input[1],
        radius = input[2],
        parkingTimeout = input[3],
        allowedJobs = allowedJobs,
        allowedVehicles = allowedVehicles
    })
    
    TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
end

function ManageSpawnPoints(garage)
    local elements = {
        {
            title = _('add_spawn_at_position'),
            description = 'Füge einen Spawn-Punkt an deiner aktuellen Position hinzu',
            icon = 'plus',
            onSelect = function()
                local playerPed = PlayerPedId()
                local playerCoords = GetEntityCoords(playerPed)
                local playerHeading = GetEntityHeading(playerPed)
                
                local newSpawnPoint = {
                    coords = vector3(playerCoords.x, playerCoords.y, playerCoords.z),
                    heading = playerHeading
                }
                
                -- Kopiere bestehende Spawn-Punkte
                local spawnPoints = {}
                if garage.spawnPoints then
                    for idx, point in ipairs(garage.spawnPoints) do
                        table.insert(spawnPoints, point)
                    end
                end
                
                -- Füge neuen Punkt hinzu
                table.insert(spawnPoints, newSpawnPoint)
                
                local garageData = BuildGarageUpdatePayload(garage, { spawnPoints = spawnPoints })
                
                TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
                ShowNotification(_('spawn_point_added'), 'success')
            end
        }
    }
    
    -- Zeige bestehende Spawn-Punkte
    if garage.spawnPoints and #garage.spawnPoints > 0 then
        table.insert(elements, {
            title = '───────────────',
            description = '',
            disabled = true
        })
        
        for idx, point in ipairs(garage.spawnPoints) do
            table.insert(elements, {
                title = _('spawn_point') .. ' ' .. idx,
                description = _('spawn_point_info', idx, point.coords.x, point.coords.y, point.coords.z),
                icon = 'map-pin',
                iconColor = 'blue',
                onSelect = function()
                    -- Teleportiere zum Spawn-Punkt
                    local playerPed = PlayerPedId()
                    SetEntityCoords(playerPed, point.coords.x, point.coords.y, point.coords.z, false, false, false, true)
                    SetEntityHeading(playerPed, point.heading)
                    ShowNotification(_('teleported_to_spawn', idx), 'info')
                end
            })
            
            table.insert(elements, {
                title = _('remove_spawn_point') .. ' ' .. idx,
                description = 'Entferne diesen Spawn-Punkt',
                icon = 'trash',
                iconColor = 'red',
                onSelect = function()
                    local alert = lib.alertDialog({
                        header = _('remove_spawn_point'),
                        content = 'Möchtest du Spawn-Punkt ' .. idx .. ' wirklich entfernen?',
                        centered = true,
                        cancel = true,
                        labels = {
                            confirm = _('confirm'),
                            cancel = _('cancel')
                        }
                    })
                    
                    if alert == 'confirm' then
                        -- Kopiere Spawn-Punkte ohne den zu entfernenden
                        local spawnPoints = {}
                        for i, p in ipairs(garage.spawnPoints) do
                            if i ~= idx then
                                table.insert(spawnPoints, p)
                            end
                        end
                        
                        local garageData = BuildGarageUpdatePayload(garage, { spawnPoints = spawnPoints })
                        
                        TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
                        ShowNotification(_('spawn_point_removed'), 'success')
                    end
                end
            })
        end
    else
        table.insert(elements, {
            title = _('no_spawn_points'),
            description = '',
            disabled = true
        })
    end
    
    lib.registerContext({
        id = 'spawn_points_menu',
        title = _('manage_spawn_points') .. ' - ' .. garage.label,
        menu = 'admin_garage_menu',
        options = elements
    })
    
    lib.showContext('spawn_points_menu')
end

function ManageNPC(garage)
    local elements = {
        {
            title = _('set_npc_extra_coords'),
            description = _('set_npc_extra_coords_desc'),
            icon = 'plus',
            onSelect = function()
                local playerPed = PlayerPedId()
                local playerCoords = GetEntityCoords(playerPed)
                
                -- Hole bestehende NPC-Konfiguration oder erstelle neue
                local npcConfig = garage.npc or {}
                if not npcConfig.enabled then
                    -- Wenn NPC nicht aktiviert, verwende Default-Werte
                    npcConfig = {}
                    for k, v in pairs(Config.DefaultNPC) do
                        npcConfig[k] = v
                    end
                end
                
                -- Setze Extra-Koordinate mit Heading
                local playerHeading = GetEntityHeading(playerPed)
                npcConfig.extraCoords = {
                    coords = vector3(playerCoords.x, playerCoords.y, playerCoords.z),
                    heading = playerHeading
                }
                npcConfig.enabled = true
                
                local garageData = BuildGarageUpdatePayload(garage, { npc = npcConfig })
                
                TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
                ShowNotification(_('npc_extra_coords_set'), 'success')
            end
        }
    }
    
    -- Zeige aktuelle Extra-Koordinate falls vorhanden
    if garage.npc and garage.npc.extraCoords then
        table.insert(elements, {
            title = '───────────────',
            description = '',
            disabled = true
        })
        
        -- Zeige Extra-Koordinate Info (kompatibel mit alter und neuer Struktur)
        local extraCoords = garage.npc.extraCoords
        local coordsDisplay, headingDisplay
        if type(extraCoords) == 'table' and extraCoords.coords then
            -- Neue Struktur
            coordsDisplay = string.format('%.1f, %.1f, %.1f', extraCoords.coords.x, extraCoords.coords.y, extraCoords.coords.z)
            headingDisplay = extraCoords.heading or 0.0
        else
            -- Alte Struktur (Kompatibilität)
            coordsDisplay = string.format('%.1f, %.1f, %.1f', extraCoords.x, extraCoords.y, extraCoords.z)
            headingDisplay = garage.npc.heading or 0.0
        end
        
        table.insert(elements, {
            title = _('npc_extra_coords_info', extraCoords.coords and extraCoords.coords.x or extraCoords.x, extraCoords.coords and extraCoords.coords.y or extraCoords.y, extraCoords.coords and extraCoords.coords.z or extraCoords.z, headingDisplay),
            description = _('teleport_to_npc_extra'),
            icon = 'map-pin',
            iconColor = 'blue',
            onSelect = function()
                local playerPed = PlayerPedId()
                local coords = extraCoords.coords or extraCoords
                local heading = extraCoords.heading or garage.npc.heading or 0.0
                SetEntityCoords(playerPed, coords.x, coords.y, coords.z, false, false, false, true)
                SetEntityHeading(playerPed, heading)
                ShowNotification(_('teleport_to_npc_extra'), 'info')
            end
        })
        
        table.insert(elements, {
            title = _('remove_npc_extra_coords'),
            description = 'Entferne die Extra-Koordinate',
            icon = 'trash',
            iconColor = 'red',
            onSelect = function()
                local alert = lib.alertDialog({
                    header = _('remove_npc_extra_coords'),
                    content = 'Möchtest du die NPC Extra-Koordinate wirklich entfernen?',
                    centered = true,
                    cancel = true,
                    labels = {
                        confirm = _('confirm'),
                        cancel = _('cancel')
                    }
                })
                
                if alert == 'confirm' then
                    -- Hole bestehende NPC-Konfiguration
                    local npcConfig = garage.npc or {}
                    if not npcConfig.enabled then
                        npcConfig = {}
                        for k, v in pairs(Config.DefaultNPC) do
                            npcConfig[k] = v
                        end
                    end
                    
                    -- Entferne Extra-Koordinate
                    npcConfig.extraCoords = nil
                    
                    local garageData = BuildGarageUpdatePayload(garage, { npc = npcConfig })
                    
                    TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
                    ShowNotification(_('npc_extra_coords_removed'), 'success')
                end
            end
        })
    else
        table.insert(elements, {
            title = _('npc_extra_coords_none'),
            description = '',
            disabled = true
        })
    end
    
    -- Trennlinie
    table.insert(elements, {
        title = '───────────────',
        description = '',
        disabled = true
    })
    
    -- NPC-Modell ändern
    table.insert(elements, {
        title = _('edit_npc_model'),
        description = _('edit_npc_model_desc'),
        icon = 'user',
        onSelect = function()
            EditNPCModel(garage)
        end
    })
    
    -- NPC-Szenario ändern
    table.insert(elements, {
        title = _('edit_npc_scenario'),
        description = _('edit_npc_scenario_desc'),
        icon = 'hand',
        onSelect = function()
            EditNPCScenario(garage)
        end
    })
    
    -- Zeige aktuelles Modell und Szenario
    if garage.npc then
        table.insert(elements, {
            title = '───────────────',
            description = '',
            disabled = true
        })
        
        table.insert(elements, {
            title = _('npc_model_current', garage.npc.model or Config.DefaultNPC.model),
            description = '',
            disabled = true
        })
        
        local scenarioText = garage.npc.scenario or _('npc_scenario_none')
        table.insert(elements, {
            title = _('npc_scenario_current', scenarioText),
            description = '',
            disabled = true
        })
    end
    
    lib.registerContext({
        id = 'npc_menu',
        title = _('manage_npc') .. ' - ' .. garage.label,
        menu = 'admin_garage_menu',
        options = elements
    })
    
    lib.showContext('npc_menu')
end

-- Häufig genutzte Blip-Sprites (GTA-IDs)
local CommonBlipSprites = {
    { id = 357, label = 'Garage / Lager' },
    { id = 50, label = 'Fahrzeug' },
    { id = 225, label = 'Werkstatt' },
    { id = 446, label = 'LKW / Transport' },
    { id = 523, label = 'Helikopter' },
    { id = 410, label = 'Boot' },
    { id = 60, label = 'Polizei' },
    { id = 61, label = 'Medizin' },
    { id = 72, label = 'Shop' },
    { id = 478, label = 'Industrie' },
}

function ManageBlip(garage)
    local function saveBlipState(partial)
        local cur = MergeGarageBlipConfig(garage.blip)
        for k, v in pairs(partial) do
            cur[k] = v
        end
        local toSave = {
            enabled = cur.enabled,
            sprite = cur.sprite,
            color = cur.color,
            scale = cur.scale,
            shortRange = cur.shortRange,
            display = cur.display,
            name = cur.name
        }
        TriggerServerEvent('homelands_garage:admin:setGarageBlip', garage.name, toSave)
        garage.blip = toSave
    end
    
    local st = MergeGarageBlipConfig(garage.blip)
    
    local elements = {
        {
            title = st.enabled and _('blip_disable') or _('blip_enable'),
            description = _('blip_toggle_desc'),
            icon = st.enabled and 'toggle-on' or 'toggle-off',
            onSelect = function()
                saveBlipState({ enabled = not st.enabled })
                ManageBlip(garage)
            end
        },
        {
            title = _('blip_sprite_menu'),
            description = _('blip_sprite_menu_desc') .. ' (' .. tostring(st.sprite) .. ')',
            icon = 'shapes',
            onSelect = function()
                local spriteOpts = {}
                for _, entry in ipairs(CommonBlipSprites) do
                    table.insert(spriteOpts, {
                        title = entry.label .. ' (' .. entry.id .. ')',
                        description = entry.id == st.sprite and '✓' or '',
                        icon = entry.id == st.sprite and 'check' or 'circle',
                        onSelect = function()
                            saveBlipState({ sprite = entry.id })
                            ManageBlip(garage)
                        end
                    })
                end
                table.insert(spriteOpts, {
                    title = '───────────────',
                    description = '',
                    disabled = true
                })
                table.insert(spriteOpts, {
                    title = _('blip_sprite_custom'),
                    description = _('blip_sprite_custom_desc'),
                    icon = 'hashtag',
                    onSelect = function()
                        local input = lib.inputDialog(_('blip_sprite_menu'), {
                            { type = 'number', label = _('blip_sprite_id'), default = st.sprite, min = 0, max = 921, required = true }
                        })
                        if input and input[1] then
                            saveBlipState({ sprite = math.floor(input[1]) })
                            ManageBlip(garage)
                        end
                    end
                })
                lib.registerContext({
                    id = 'blip_sprite_sub',
                    title = _('blip_sprite_menu'),
                    menu = 'blip_menu',
                    options = spriteOpts
                })
                lib.showContext('blip_sprite_sub')
            end
        },
        {
            title = _('blip_color'),
            description = _('blip_color_desc') .. ' (' .. tostring(st.color) .. ')',
            icon = 'palette',
            onSelect = function()
                local input = lib.inputDialog(_('blip_color'), {
                    { type = 'number', label = _('blip_color_id'), default = st.color, min = 0, max = 85, required = true, description = _('blip_color_hint') }
                })
                if input and input[1] ~= nil then
                    saveBlipState({ color = math.floor(input[1]) })
                    ManageBlip(garage)
                end
            end
        },
        {
            title = _('blip_scale'),
            description = _('blip_scale_desc') .. ' (' .. string.format('%.2f', st.scale) .. ')',
            icon = 'maximize',
            onSelect = function()
                local input = lib.inputDialog(_('blip_scale'), {
                    { type = 'number', label = _('blip_scale_value'), default = st.scale, min = 0.3, max = 2.0, required = true }
                })
                if input and input[1] then
                    saveBlipState({ scale = input[1] + 0.0 })
                    ManageBlip(garage)
                end
            end
        },
        {
            title = _('blip_short_range'),
            description = (st.shortRange and _('blip_short_yes') or _('blip_short_no')) .. ' – ' .. _('blip_short_range_desc'),
            icon = 'street-view',
            onSelect = function()
                saveBlipState({ shortRange = not st.shortRange })
                ManageBlip(garage)
            end
        },
        {
            title = _('blip_display'),
            description = _('blip_display_desc') .. ' (' .. tostring(st.display) .. ')',
            icon = 'eye',
            onSelect = function()
                local input = lib.inputDialog(_('blip_display'), {
                    { type = 'number', label = _('blip_display_id'), default = st.display, min = 0, max = 8, required = true, description = _('blip_display_hint') }
                })
                if input and input[1] ~= nil then
                    saveBlipState({ display = math.floor(input[1]) })
                    ManageBlip(garage)
                end
            end
        },
        {
            title = _('blip_map_name'),
            description = _('blip_map_name_desc'),
            icon = 'font',
            onSelect = function()
                local input = lib.inputDialog(_('blip_map_name'), {
                    { type = 'input', label = _('blip_map_name_label'), default = st.name or '', required = false, description = _('blip_map_name_hint') }
                })
                if input then
                    local nameVal = input[1]
                    if nameVal == '' then
                        nameVal = nil
                    end
                    saveBlipState({ name = nameVal })
                    ManageBlip(garage)
                end
            end
        },
        {
            title = '───────────────',
            description = _('blip_docs_hint'),
            disabled = true
        }
    }
    
    lib.registerContext({
        id = 'blip_menu',
        title = _('manage_blip') .. ' – ' .. garage.label,
        menu = 'edit_garage_menu',
        options = elements
    })
    
    lib.showContext('blip_menu')
end

-- Häufig verwendete NPC-Modelle
local CommonNPCModels = {
    'mp_m_waremech_01',
    's_m_y_cop_01',
    's_m_m_doctor_01',
    's_m_y_construct_01',
    's_m_y_construct_02',
    's_m_m_securoguard_01',
    's_m_y_ammucity_01',
    's_m_y_autopsy_01',
    's_m_y_barman_01',
    's_m_y_busboy_01',
    's_m_y_chef_01',
    's_m_y_clown_01',
    's_m_y_dockwork_01',
    's_m_y_factory_01',
    's_m_y_garbage',
    's_m_y_marine_01',
    's_m_y_marine_02',
    's_m_y_marine_03',
    's_m_y_pilot_01',
    's_m_y_pilot_02',
    's_m_y_prismuscl_01',
    's_m_y_robber_01',
    's_m_y_sheriff_01',
    's_m_y_swat_01',
    's_m_y_waretech_01',
    's_m_m_autoshop_01',
    's_m_m_autoshop_02',
    's_m_m_dockwork_01',
    's_m_m_fiboffice_01',
    's_m_m_fiboffice_02',
    's_m_m_highsec_01',
    's_m_m_highsec_02',
    's_m_m_lathandy_01',
    's_m_m_lifeinvad_01',
    's_m_m_linecook',
    's_m_m_lsmetro_01',
    's_m_m_movprem_01',
    's_m_m_postal_01',
    's_m_m_postal_02',
    's_m_m_scientist_01',
    's_m_m_security_01',
    's_m_m_trucker_01',
    's_m_m_ups_01',
    's_m_m_ups_02',
}

-- Häufig verwendete NPC-Szenarien
local CommonNPCScenarios = {
    {value = nil, label = _('npc_scenario_none')},
    {value = 'WORLD_HUMAN_STAND_IMPATIENT', label = 'Stand Impatient'},
    {value = 'WORLD_HUMAN_CLIPBOARD', label = 'Clipboard'},
    {value = 'WORLD_HUMAN_GUARD_STAND', label = 'Guard Stand'},
    {value = 'WORLD_HUMAN_COP_IDLES', label = 'Cop Idle'},
    {value = 'WORLD_HUMAN_AA_COFFEE', label = 'Coffee'},
    {value = 'WORLD_HUMAN_SMOKING', label = 'Smoking'},
    {value = 'WORLD_HUMAN_DRINKING', label = 'Drinking'},
    {value = 'WORLD_HUMAN_MOBILE_FILM_SHOCKING', label = 'Mobile Phone'},
    {value = 'WORLD_HUMAN_BINOCULARS', label = 'Binoculars'},
    {value = 'WORLD_HUMAN_CHEERING', label = 'Cheering'},
    {value = 'WORLD_HUMAN_CONST_DRILL', label = 'Drilling'},
    {value = 'WORLD_HUMAN_HAMMERING', label = 'Hammering'},
    {value = 'WORLD_HUMAN_WELDING', label = 'Welding'},
    {value = 'WORLD_HUMAN_GARDENER_LEAF_BLOWER', label = 'Leaf Blower'},
    {value = 'WORLD_HUMAN_GARDENER_PLANT', label = 'Planting'},
    {value = 'WORLD_HUMAN_JANITOR', label = 'Janitor'},
    {value = 'WORLD_HUMAN_MAID_CLEAN', label = 'Cleaning'},
    {value = 'WORLD_HUMAN_MUSICIAN', label = 'Musician'},
    {value = 'WORLD_HUMAN_PAPARAZZI', label = 'Paparazzi'},
    {value = 'WORLD_HUMAN_PICNIC', label = 'Picnic'},
    {value = 'WORLD_HUMAN_STAND_MOBILE', label = 'Stand Mobile'},
    {value = 'WORLD_HUMAN_TOURIST_MAP', label = 'Tourist Map'},
}

function EditNPCModel(garage)
    local currentModel = (garage.npc and garage.npc.model) or Config.DefaultNPC.model
    
    local modelOptions = {}
    for _, model in ipairs(CommonNPCModels) do
        table.insert(modelOptions, {
            title = model,
            description = model == currentModel and '✓ Aktuell' or '',
            icon = model == currentModel and 'check' or 'user',
            onSelect = function()
                -- Hole bestehende NPC-Konfiguration
                local npcConfig = garage.npc or {}
                if not npcConfig.enabled then
                    npcConfig = {}
                    for k, v in pairs(Config.DefaultNPC) do
                        npcConfig[k] = v
                    end
                end
                
                -- Setze neues Modell
                npcConfig.model = model
                npcConfig.enabled = true
                
                local garageData = BuildGarageUpdatePayload(garage, { npc = npcConfig })
                
                TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
                ShowNotification(_('npc_model_updated'), 'success')
            end
        })
    end
    
    -- Option: Eigenes Modell eingeben
    table.insert(modelOptions, {
        title = '───────────────',
        description = '',
        disabled = true
    })
    
    table.insert(modelOptions, {
        title = 'Eigenes Modell eingeben',
        description = 'Gib einen NPC-Modell-Namen ein',
        icon = 'edit',
        onSelect = function()
            local input = lib.inputDialog(_('npc_model'), {
                {type = 'input', label = 'NPC-Modell', default = currentModel, required = true, description = 'z.B. s_m_y_cop_01'}
            })
            
            if input and input[1] then
                -- Hole bestehende NPC-Konfiguration
                local npcConfig = garage.npc or {}
                if not npcConfig.enabled then
                    npcConfig = {}
                    for k, v in pairs(Config.DefaultNPC) do
                        npcConfig[k] = v
                    end
                end
                
                -- Setze neues Modell
                npcConfig.model = input[1]
                npcConfig.enabled = true
                
                local garageData = BuildGarageUpdatePayload(garage, { npc = npcConfig })
                
                TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
                ShowNotification(_('npc_model_updated'), 'success')
            end
        end
    })
    
    lib.registerContext({
        id = 'npc_model_menu',
        title = _('edit_npc_model'),
        menu = 'npc_menu',
        options = modelOptions
    })
    
    lib.showContext('npc_model_menu')
end

function EditNPCScenario(garage)
    local currentScenario = (garage.npc and garage.npc.scenario) or nil
    
    local scenarioOptions = {}
    for _, scenario in ipairs(CommonNPCScenarios) do
        table.insert(scenarioOptions, {
            title = scenario.label,
            description = (scenario.value == currentScenario) and '✓ Aktuell' or '',
            icon = (scenario.value == currentScenario) and 'check' or 'hand',
            onSelect = function()
                -- Hole bestehende NPC-Konfiguration
                local npcConfig = garage.npc or {}
                if not npcConfig.enabled then
                    npcConfig = {}
                    for k, v in pairs(Config.DefaultNPC) do
                        npcConfig[k] = v
                    end
                end
                
                -- Setze neues Szenario
                npcConfig.scenario = scenario.value
                npcConfig.enabled = true
                
                local garageData = BuildGarageUpdatePayload(garage, { npc = npcConfig })
                
                TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
                ShowNotification(_('npc_scenario_updated'), 'success')
            end
        })
    end
    
    -- Option: Eigenes Szenario eingeben
    table.insert(scenarioOptions, {
        title = '───────────────',
        description = '',
        disabled = true
    })
    
    table.insert(scenarioOptions, {
        title = 'Eigenes Szenario eingeben',
        description = 'Gib einen Szenario-Namen ein',
        icon = 'edit',
        onSelect = function()
            local input = lib.inputDialog(_('npc_scenario'), {
                {type = 'input', label = 'NPC-Szenario', default = currentScenario or '', required = false, description = 'z.B. WORLD_HUMAN_STAND_IMPATIENT (leer = kein Szenario)'}
            })
            
            if input then
                -- Hole bestehende NPC-Konfiguration
                local npcConfig = garage.npc or {}
                if not npcConfig.enabled then
                    npcConfig = {}
                    for k, v in pairs(Config.DefaultNPC) do
                        npcConfig[k] = v
                    end
                end
                
                -- Setze neues Szenario (nil wenn leer)
                npcConfig.scenario = (input[1] and input[1] ~= '') and input[1] or nil
                npcConfig.enabled = true
                
                local garageData = BuildGarageUpdatePayload(garage, { npc = npcConfig })
                
                TriggerServerEvent('homelands_garage:admin:updateGarage', garage.name, garageData)
                ShowNotification(_('npc_scenario_updated'), 'success')
            end
        end
    })
    
    lib.registerContext({
        id = 'npc_scenario_menu',
        title = _('edit_npc_scenario'),
        menu = 'npc_menu',
        options = scenarioOptions
    })
    
    lib.showContext('npc_scenario_menu')
end

DebugPrint('[Homelands Garage] Admin-Client-Script erfolgreich geladen')

