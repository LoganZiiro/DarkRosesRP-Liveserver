TargetSystem = {}

-- Lokale Variablen für Performance
local bankZones = {}
local atmModels = {
    'prop_atm_01',
    'prop_atm_02',
    'prop_atm_03',
    'prop_fleeca_atm'
}

-- Initialisiere Bank Zonen
function TargetSystem.InitializeBankZones()
    for i = 1, #Config.Locations.banks do
        local bank = Config.Locations.banks[i]
        
        -- Erstelle ox_target Zone für Bank
        local zoneId = exports.ox_target:addSphereZone({
            coords = bank.coords,
            radius = Config.TargetOptions.bank.distance,
            debug = Config.TargetOptions.bank.debug,
            options = {
                {
                    name = 'banking_open',
                    event = 'DarkRoses_Banking:openBankMenu',
                    icon = Config.TargetOptions.bank.icon,
                    label = 'Bank öffnen',
                    canInteract = function(entity, distance, coords, name)
                        return distance < Config.TargetOptions.bank.distance
                    end
                }
            }
        })
        
        bankZones[#bankZones + 1] = zoneId
        
        -- Erstelle Blip wenn aktiviert
        if bank.blip.enabled then
            local blip = AddBlipForCoord(bank.coords.x, bank.coords.y, bank.coords.z)
            SetBlipSprite(blip, bank.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, bank.blip.scale)
            SetBlipColour(blip, bank.blip.color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(bank.name)
            EndTextCommandSetBlipName(blip)
        end
    end
    
    print('^2[DarkRoses Banking]^7 ' .. #bankZones .. ' Bank-Zonen initialisiert')
end

-- Initialisiere ATM Target
function TargetSystem.InitializeATMTargets()
    -- Füge Target zu ATM Modellen hinzu
    exports.ox_target:addModel(atmModels, {
        {
            name = 'atm_use',
            event = 'DarkRoses_Banking:openATMMenu',
            icon = Config.TargetOptions.atm.icon,
            label = 'ATM benutzen',
            distance = Config.TargetOptions.atm.distance
        }
    })
    
    -- Zusätzliche ATM Koordinaten (für ATMs ohne Modell)
    for i = 1, #Config.Locations.atms do
        local atmCoord = Config.Locations.atms[i]
        
        exports.ox_target:addSphereZone({
            coords = atmCoord,
            radius = Config.TargetOptions.atm.distance,
            debug = Config.TargetOptions.atm.debug,
            options = {
                {
                    name = 'atm_use_coord',
                    event = 'DarkRoses_Banking:openATMMenu',
                    icon = Config.TargetOptions.atm.icon,
                    label = 'ATM benutzen'
                }
            }
        })
    end
    
    print('^2[DarkRoses Banking]^7 ATM Targets initialisiert')
end

-- Cleanup beim Resource Stop
function TargetSystem.Cleanup()
    -- Entferne Bank Zonen
    for i = 1, #bankZones do
        exports.ox_target:removeZone(bankZones[i])
    end
    
    -- Entferne ATM Model Targets
    exports.ox_target:removeModel(atmModels, {'atm_use'})
end

-- Events für Target Interaktionen
RegisterNetEvent('DarkRoses_Banking:openBankMenu')
AddEventHandler('DarkRoses_Banking:openBankMenu', function()
    -- Animation
    local playerPed = PlayerPedId()
    local dict = "anim@heists@prison_heiststation@cop_reactions"
    local anim = "cop_b_idle"
    
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end
    
    TaskPlayAnim(playerPed, dict, anim, 8.0, -8.0, 3000, 1, 0, false, false, false)
    
    Wait(500)
    
    -- Öffne Bank UI
    UIHandler.OpenBankUI()
end)

RegisterNetEvent('DarkRoses_Banking:openATMMenu')
AddEventHandler('DarkRoses_Banking:openATMMenu', function()
    -- Animation für ATM
    local playerPed = PlayerPedId()
    local dict = "anim@amb@prop_human_atm@interior@male@enter"
    local anim = "enter"
    
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end
    
    TaskPlayAnim(playerPed, dict, anim, 8.0, -8.0, 2000, 1, 0, false, false, false)
    
    Wait(1000)
    
    -- Öffne ATM UI (eingeschränkte Funktionen)
    UIHandler.OpenATMUI()
end)

-- Export Funktionen
exports('InitializeTargets', function()
    TargetSystem.InitializeBankZones()
    TargetSystem.InitializeATMTargets()
end)