TargetSystem = {}

-- Lokale Variablen für Performance
local bankZones = {}
local isInitialized = false

-- Sichere ox_target Prüfung
local function IsOxTargetAvailable()
    return exports.ox_target ~= nil
end

-- Initialisiere Bank Zonen
function TargetSystem.InitializeBankZones()
    -- Verhindere doppelte Initialisierung
    if isInitialized then
        print('^3[DarkRoses Banking]^7 Bank Targets bereits initialisiert')
        return
    end
    
    if not IsOxTargetAvailable() then
        print('^1[DarkRoses Banking]^7 ox_target nicht verfügbar!')
        return
    end
    
    if not Config or not Config.Locations or not Config.Locations.banks then
        print('^1[DarkRoses Banking]^7 Bank Konfiguration nicht gefunden!')
        return
    end
    
    local success, error = pcall(function()
        for i = 1, math.min(#Config.Locations.banks, 20) do -- Limitiere auf 20 Banken
            local bank = Config.Locations.banks[i]
            
            if bank and bank.coords and bank.coords.x and bank.coords.y and bank.coords.z then
                -- Erstelle ox_target Zone für Bank
                local zoneId = exports.ox_target:addSphereZone({
                    coords = bank.coords,
                    radius = 2.5,
                    debug = false,
                    options = {
                        {
                            name = 'banking_open_' .. i,
                            label = 'Bank öffnen',
                            icon = 'fas fa-university',
                            onSelect = function()
                                TriggerEvent('DarkRoses_Banking:openBankMenu')
                            end,
                            canInteract = function(entity, distance, coords, name)
                                return distance < 2.5
                            end
                        }
                    }
                })
                
                if zoneId then
                    bankZones[#bankZones + 1] = zoneId
                end
                
                -- Erstelle Blip wenn aktiviert
                if bank.blip and bank.blip.enabled then
                    local blip = AddBlipForCoord(bank.coords.x, bank.coords.y, bank.coords.z)
                    SetBlipSprite(blip, bank.blip.sprite or 108)
                    SetBlipDisplay(blip, 4)
                    SetBlipScale(blip, bank.blip.scale or 0.8)
                    SetBlipColour(blip, bank.blip.color or 2)
                    SetBlipAsShortRange(blip, true)
                    BeginTextCommandSetBlipName("STRING")
                    AddTextComponentString(bank.name or "Bank")
                    EndTextCommandSetBlipName(blip)
                end
            end
        end
        
        isInitialized = true
    end)
    
    if success then
        print('^2[DarkRoses Banking]^7 ' .. #bankZones .. ' Bank-Zonen initialisiert')
    else
        print('^1[DarkRoses Banking]^7 Fehler beim Initialisieren der Bank-Zonen: ' .. tostring(error))
    end
end

-- Cleanup beim Resource Stop
function TargetSystem.Cleanup()
    if not isInitialized or not IsOxTargetAvailable() then
        return
    end
    
    local success, error = pcall(function()
        -- Entferne Bank Zonen
        for i = 1, #bankZones do
            if bankZones[i] then
                exports.ox_target:removeZone(bankZones[i])
            end
        end
        bankZones = {}
        isInitialized = false
    end)
    
    if not success then
        print('^1[DarkRoses Banking]^7 Fehler beim Cleanup: ' .. tostring(error))
    end
end

-- Events für Target Interaktionen
RegisterNetEvent('DarkRoses_Banking:openBankMenu', function()
    -- Einfache Animation
    local playerPed = PlayerPedId()
    TaskStartScenarioInPlace(playerPed, "WORLD_HUMAN_STAND_MOBILE", 0, true)
    
    Wait(500)
    
    -- Öffne Bank UI
    if UIHandler and UIHandler.OpenBankUI then
        UIHandler.OpenBankUI()
    end
end)