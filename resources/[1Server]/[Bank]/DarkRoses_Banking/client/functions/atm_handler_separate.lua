-- ATM Handler - Komplett separates System
ATMHandler = {}

-- Lokale Variablen
local currentATMId = nil
local isATMUIOpen = false
local isInitialized = false

-- ATM Prop Models
local ATM_MODELS = {
    'prop_atm_01',
    'prop_atm_02', 
    'prop_atm_03',
    'prop_fleeca_atm'
}

-- Generiert ATM ID basierend auf Koordinaten (Client-seitig für Konsistenz)
local function GenerateATMID(coords)
    if not coords then return nil end
    
    local x = math.floor(coords.x * 100)
    local y = math.floor(coords.y * 100)
    local z = math.floor(coords.z * 100)
    return string.format("ATM_%d_%d_%d", x, y, z)
end

-- Sichere ox_target Prüfung
local function IsOxTargetAvailable()
    return exports.ox_target ~= nil
end

-- Initialisiert ATM Target System
function ATMHandler.InitializeATMTargets()
    -- Verhindere doppelte Initialisierung
    if isInitialized then
        print('^3[ATM Separate]^7 ATM Targets bereits initialisiert')
        return
    end
    
    if not IsOxTargetAvailable() then
        print('^1[ATM Separate]^7 ox_target nicht verfügbar für ATM System!')
        return
    end
    
    -- Sichere Config-Prüfung
    if not Config then
        print('^1[ATM Separate]^7 Config nicht verfügbar!')
        return
    end
    
    local success, error = pcall(function()
        -- ATM Model Targets
        exports.ox_target:addModel(ATM_MODELS, {
            {
                name = 'atm_use',
                label = 'ATM benutzen',
                icon = 'fas fa-credit-card',
                distance = 1.5,
                onSelect = function(data)
                    if data and data.entity then
                        local coords = GetEntityCoords(data.entity)
                        local atmId = GenerateATMID(coords)
                        if atmId then
                            ATMHandler.OpenATMMenu(atmId, coords)
                        end
                    end
                end
            },
            {
                name = 'atm_info',
                label = 'ATM Info anzeigen',
                icon = 'fas fa-info-circle',
                distance = 1.5,
                onSelect = function(data)
                    if data and data.entity then
                        local coords = GetEntityCoords(data.entity)
                        local atmId = GenerateATMID(coords)
                        if atmId then
                            ATMHandler.ShowATMInfo(atmId)
                        end
                    end
                end
            }
        })
        
        -- Manuelle ATM Koordinaten (nur wenn verfügbar)
        if Config.Locations and Config.Locations.atms then
            for i = 1, math.min(#Config.Locations.atms, 50) do -- Limitiere auf 50 ATMs
                local atmCoords = Config.Locations.atms[i]
                if atmCoords and atmCoords.x and atmCoords.y and atmCoords.z then
                    local atmId = GenerateATMID(atmCoords)
                    
                    if atmId then
                        exports.ox_target:addSphereZone({
                            coords = atmCoords,
                            radius = 1.5,
                            debug = false,
                            options = {
                                {
                                    name = 'atm_use_' .. atmId,
                                    label = 'ATM benutzen',
                                    icon = 'fas fa-credit-card',
                                    onSelect = function()
                                        ATMHandler.OpenATMMenu(atmId, atmCoords)
                                    end
                                },
                                {
                                    name = 'atm_info_' .. atmId,
                                    label = 'ATM Info anzeigen',
                                    icon = 'fas fa-info-circle',
                                    onSelect = function()
                                        ATMHandler.ShowATMInfo(atmId)
                                    end
                                }
                            }
                        })
                    end
                end
            end
        end
        
        isInitialized = true
    end)
    
    if success then
        print('^2[ATM Separate]^7 ATM Targets erfolgreich initialisiert')
    else
        print('^1[ATM Separate]^7 Fehler beim Initialisieren der ATM Targets: ' .. tostring(error))
    end
end

-- Öffnet ATM Menü (Separate UI)
function ATMHandler.OpenATMMenu(atmId, coords)
    if isATMUIOpen then 
        print('^3[ATM Separate]^7 ATM UI bereits geöffnet')
        return 
    end
    
    if not atmId then
        print('^1[ATM Separate]^7 Keine ATM ID bereitgestellt')
        return
    end
    
    print('^3[ATM Separate]^7 Versuche ATM zu öffnen: ' .. tostring(atmId))
    
    -- Erstelle ATM dynamisch falls nicht vorhanden
    ESX.TriggerServerCallback('DarkRoses_Banking:createATMIfNotExists', function(atmData)
        print('^3[ATM Separate]^7 Server Callback Antwort erhalten')
        
        if not atmData then
            print('^1[ATM Separate]^7 ATM konnte nicht erstellt werden')
            TriggerEvent('DarkRoses_Notify:Notify', 'ATM', 'ATM konnte nicht erstellt werden', 'error', 5000, 'fas fa-times-circle')
            return
        end
        
        print('^2[ATM Separate]^7 ATM Daten erhalten:', json.encode(atmData))
        
        -- ATM Status prüfen, aber UI trotzdem öffnen
        local statusText = {
            active = 'Aktiv',
            maintenance = 'Wartung',
            disabled = 'Außer Betrieb'
        }
        
        if atmData.status ~= 'active' then
            local errorMsg = 'ATM ist ' .. (statusText[atmData.status] or 'nicht verfügbar')
            print('^3[ATM Separate]^7 ' .. errorMsg .. ' - Öffne UI trotzdem für Statusanzeige')
            -- KEIN RETURN - UI wird trotzdem geöffnet (ohne Notify)
        end
        
        print('^2[ATM Separate]^7 ATM Status OK, lade Konten...')
        
        -- Lade Konten
        ESX.TriggerServerCallback('DarkRoses_Banking:getAccounts', function(accounts)
            print('^3[ATM Separate]^7 Konten Callback Antwort erhalten')
            
            if not accounts then
                print('^1[ATM Separate]^7 Fehler beim Laden der Konten')
                TriggerEvent('DarkRoses_Notify:Notify', 'ATM', 'Fehler beim Laden der Konten', 'error', 5000, 'fas fa-times-circle')
                return
            end
            
            print('^2[ATM Separate]^7 Konten geladen:', #accounts)
            
            currentATMId = atmId
            isATMUIOpen = true
            
            -- Animation
            local playerPed = PlayerPedId()
            TaskStartScenarioInPlace(playerPed, "PROP_HUMAN_ATM", 0, true)
            
            Wait(500)
            
            print('^2[ATM Separate]^7 Öffne separate ATM UI...')
            
            -- Öffne separate ATM UI
            SetNuiFocus(true, true)
            
            local messageData = {
                action = 'openATM',
                atmId = atmData.id,  -- Verwende kurze ID aus atmData
                atmData = atmData,
                accounts = accounts,
                config = {
                    maxWithdraw = Config.ATM and Config.ATM.maxWithdraw or 5000,
                    maxDeposit = Config.ATM and Config.ATM.maxDeposit or 25000,
                    maxTransfer = Config.ATM and Config.ATM.maxTransfer or 10000,
                    minWithdraw = Config.ATM and Config.ATM.minWithdraw or 1,
                    minDeposit = Config.ATM and Config.ATM.minDeposit or 1,
                    showATMId = true
                }
            }
            
            print('^3[ATM Separate]^7 Sende separate ATM NUI Message')
            
            SendNUIMessage(messageData)
            
            print('^2[ATM Separate]^7 Separate ATM UI geöffnet')
            
        end)
    end, atmId, coords)
end

-- Zeigt ATM Informationen an
function ATMHandler.ShowATMInfo(atmId)
    if not atmId then return end
    
    print('^3[ATM Separate]^7 Zeige ATM Info für:', atmId)
    
    ESX.TriggerServerCallback('DarkRoses_Banking:getATMStatus', function(atmData)
        if not atmData then
            print('^1[ATM Separate]^7 ATM nicht gefunden')
            TriggerEvent('DarkRoses_Notify:Notify', 'ATM', 'ATM nicht gefunden', 'error', 3000, 'fas fa-times-circle')
            return
        end
        
        local statusText = {
            active = 'Aktiv',
            maintenance = 'Wartung',
            disabled = 'Außer Betrieb'
        }
        
        -- Zeige ATM Info als Notify (verwende kurze ID falls verfügbar)
        local displayId = atmData.id or atmId
        TriggerEvent('DarkRoses_Notify:Notify', 
            '🏧 ATM Info',
            string.format('ID: %s | Status: %s', displayId, statusText[atmData.status] or 'Unbekannt'),
            'info',
            5000,
            'fas fa-info-circle'
        )
        
        print('^2[ATM Separate]^7 ATM Info angezeigt')
    end, atmId)
end

-- Schließt separate ATM UI
function ATMHandler.CloseATMUI()
    if not isATMUIOpen then return end
    
    print('^3[ATM Separate]^7 Schließe separate ATM UI')
    
    isATMUIOpen = false
    currentATMId = nil
    SetNuiFocus(false, false)
    
    SendNUIMessage({
        action = 'closeATM'
    })
    
    -- Stop Animation
    local playerPed = PlayerPedId()
    ClearPedTasksImmediately(playerPed)
    
    print('^2[ATM Separate]^7 Separate ATM UI geschlossen')
end

-- NUI Callbacks für separate ATM UI
RegisterNUICallback('closeATM', function(data, cb)
    print('^3[ATM Separate]^7 NUI Callback: closeATM')
    ATMHandler.CloseATMUI()
    cb('ok')
end)

RegisterNUICallback('atmDeposit', function(data, cb)
    print('^3[ATM Separate]^7 NUI Callback: atmDeposit')
    
    if not currentATMId then
        print('^1[ATM Separate]^7 Kein ATM ausgewählt')
        cb({success = false, message = 'Kein ATM ausgewählt'})
        return
    end
    
    TriggerServerEvent('DarkRoses_Banking:atmDeposit', data.iban, data.amount, currentATMId)
    cb({success = true})
end)

RegisterNUICallback('atmWithdraw', function(data, cb)
    print('^3[ATM Separate]^7 NUI Callback: atmWithdraw')
    
    if not currentATMId then
        print('^1[ATM Separate]^7 Kein ATM ausgewählt')
        cb({success = false, message = 'Kein ATM ausgewählt'})
        return
    end
    
    TriggerServerEvent('DarkRoses_Banking:atmWithdraw', data.iban, data.amount, currentATMId)
    cb({success = true})
end)

RegisterNUICallback('atmTransfer', function(data, cb)
    print('^3[ATM Separate]^7 NUI Callback: atmTransfer')
    
    if not currentATMId then
        print('^1[ATM Separate]^7 Kein ATM ausgewählt')
        cb({success = false, message = 'Kein ATM ausgewählt'})
        return
    end
    
    TriggerServerEvent('DarkRoses_Banking:atmTransfer', data.fromIban, data.toIban, data.amount, data.description, currentATMId)
    cb({success = true})
end)

RegisterNUICallback('atmBalanceCheck', function(data, cb)
    print('^3[ATM Separate]^7 NUI Callback: atmBalanceCheck')
    
    if not currentATMId then
        print('^1[ATM Separate]^7 Kein ATM ausgewählt')
        cb({success = false, message = 'Kein ATM ausgewählt'})
        return
    end
    
    -- Log Balance Check
    TriggerServerEvent('DarkRoses_Banking:atmBalanceCheck', data.iban, currentATMId)
    cb({success = true})
end)

-- Events für separate ATM UI
RegisterNetEvent('DarkRoses_Banking:openATMMenu')
AddEventHandler('DarkRoses_Banking:openATMMenu', function(atmId)
    print('^3[ATM Separate]^7 Event: openATMMenu mit ID:', atmId)
    ATMHandler.OpenATMMenu(atmId)
end)

RegisterNetEvent('DarkRoses_Banking:closeATMMenu')
AddEventHandler('DarkRoses_Banking:closeATMMenu', function()
    print('^3[ATM Separate]^7 Event: closeATMMenu')
    ATMHandler.CloseATMUI()
end)

RegisterNetEvent('DarkRoses_Banking:updateATMUI')
AddEventHandler('DarkRoses_Banking:updateATMUI', function()
    print('^3[ATM Separate]^7 Event: updateATMUI')
    
    if isATMUIOpen then
        -- Lade neue Kontodaten
        ESX.TriggerServerCallback('DarkRoses_Banking:getAccounts', function(accounts)
            if accounts then
                SendNUIMessage({
                    action = 'updateATMAccounts',
                    accounts = accounts
                })
            end
        end)
    end
end)

-- Debug Commands (nur wenn Debug aktiviert)
if Config and Config.Debug then
    RegisterCommand('atm_test_separate', function()
        print('^3[ATM Separate Debug]^7 Teste separate ATM UI direkt...')
        
        -- Simuliere ATM Öffnung mit Test-Daten
        currentATMId = "SEPARATE_ATM_TEST"
        isATMUIOpen = true
        SetNuiFocus(true, true)
        
        SendNUIMessage({
            action = 'openATM',
            atmId = 'SEPARATE_ATM_TEST',
            atmData = {
                status = 'active',
                model = 'test',
                coords_x = 0,
                coords_y = 0,
                coords_z = 0
            },
            accounts = {
                {
                    iban = 'LS123456',
                    account_name = 'Test Konto',
                    balance = 5000,
                    is_frozen = 0
                },
                {
                    iban = 'LS654321',
                    account_name = 'Zweitkonto',
                    balance = 1500,
                    is_frozen = 0
                }
            },
            config = {
                maxWithdraw = 5000,
                maxDeposit = 25000,
                maxTransfer = 10000,
                minWithdraw = 1,
                minDeposit = 1,
                showATMId = true
            }
        })
        
        print('^2[ATM Separate Debug]^7 Separate Test UI gesendet')
    end, false)
    
    RegisterCommand('atm_close_separate', function()
        print('^3[ATM Separate Debug]^7 Schließe separate Test UI')
        ATMHandler.CloseATMUI()
    end, false)
    
    RegisterCommand('atm_debug_separate', function()
        print('^3[ATM Separate Debug]^7 ATM Debug Info:')
        print('  Initialized:', isInitialized)
        print('  UI Open:', isATMUIOpen)
        print('  Current ATM ID:', currentATMId or 'None')
        print('  ox_target Available:', IsOxTargetAvailable())
    end, false)
end

-- Cleanup
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    if isInitialized and IsOxTargetAvailable() then
        pcall(function()
            exports.ox_target:removeModel(ATM_MODELS, {'atm_use', 'atm_info'})
        end)
    end
    
    ATMHandler.CloseATMUI()
    print('^3[ATM Separate]^7 ATM Handler cleanup abgeschlossen')
end)

-- Export Funktionen
exports('OpenATMMenu', ATMHandler.OpenATMMenu)
exports('ShowATMInfo', ATMHandler.ShowATMInfo)
exports('CloseATMUI', ATMHandler.CloseATMUI)