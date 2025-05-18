local ESX = nil
local currentPlayerCategory = nil
local screenEffectActive = false

CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Wait(10)
    end
end)

-- Function to determine weight category based on current weight percentage
local function GetWeightCategory(weightPercentage)
    if weightPercentage < Config.Player.Thresholds.Light then
        return "Light"
    elseif weightPercentage < Config.Player.Thresholds.Medium then
        return "Medium"
    elseif weightPercentage < Config.Player.Thresholds.Heavy then
        return "Heavy"
    else
        return "Overload"
    end
end

-- Function to get current player weight from TGIANN_Inventory
local function GetPlayerWeight()
    -- Use the client-side exports that are actually available
    local currentWeight = exports["tgiann-inventory"]:GetPlayerWeight() or 0
    local maxWeight = exports["tgiann-inventory"]:GetPlayerMaxWeight() or 1
    
    -- Ensure we have numeric values
    if type(currentWeight) ~= "number" then currentWeight = 0 end
    if type(maxWeight) ~= "number" or maxWeight <= 0 then maxWeight = 1 end
    
    -- Calculate percentage
    local weightPercentage = (currentWeight / maxWeight) * 100
    
    return currentWeight, maxWeight, weightPercentage
end

-- Apply weight effects to player
local function ApplyPlayerWeightEffects(category)
    local ped = PlayerPedId()
    
    -- Ensure category is valid
    if not category or not Config.Player.SpeedMultipliers[category] then
        category = "Light" -- Default to Light if category is invalid
    end
    
    -- Apply speed modifications
    local speedMultiplier = Config.Player.SpeedMultipliers[category]
    SetPedMoveRateOverride(ped, speedMultiplier)
    
    -- Apply stamina drain multiplier
    local staminaDrainMult = Config.Player.StaminaDrain[category]
    -- This will be applied in the stamina drain event
    
    -- Screen effects for heavy loads
    if (category == "Heavy" or category == "Overload") and Config.Player.Effects.EnableScreenEffect and not screenEffectActive then
        screenEffectActive = true
        
        -- Apply slight drunk effect to simulate being encumbered
        if category == "Overload" then
            ShakeGameplayCam("DRUNK_SHAKE", 0.5)
            SetTimecycleModifier("spectator5")
        else
            ShakeGameplayCam("DRUNK_SHAKE", 0.3)
            SetTimecycleModifier("spectator3")
        end
        
        -- Clear effects after time
        SetTimeout(Config.Player.Effects.EffectTime, function()
            screenEffectActive = false
            ShakeGameplayCam("DRUNK_SHAKE", 0.0)
            ClearTimecycleModifier()
        end)
    end
    
    -- Notify player of weight category change
    if Config.Player.Effects.NotifyEnabled and currentPlayerCategory ~= category then
        local notifyConfig = Config.Notifications.Player[category] or {}
        local title = notifyConfig.Title or "Gewicht"
        local message = notifyConfig.Message or "Dein Gewicht beeinflusst deine Bewegung"
        local type = notifyConfig.Type or "primary"
        local duration = Config.Player.Effects.NotifyDuration or 3000
        
        exports["DarkRoses_Notify"]:Notify(
            title, 
            message, 
            type, 
            duration
        )
        currentPlayerCategory = category
    end
end

-- Modify stamina drain based on weight
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        
        if IsPedRunning(ped) or IsPedSprinting(ped) then
            local _, _, weightPercentage = GetPlayerWeight()
            local category = GetWeightCategory(weightPercentage)
            local staminaDrainMult = Config.Player.StaminaDrain[category]
            
            -- Apply extra stamina drain if carrying heavy items
            if category ~= "Light" then
                local currentStamina = GetPlayerStamina(PlayerId())
                local newStamina = currentStamina - (0.2 * (staminaDrainMult - 1))
                if newStamina < 0 then newStamina = 0 end
                
                -- Only drain extra stamina, normal drain is handled by the game
                SetPlayerStamina(PlayerId(), newStamina)
            end
        end
        
        Wait(500) -- Check stamina drain more frequently
    end
end)

-- Main weight effect loop
CreateThread(function()
    while true do
        local currentWeight, maxWeight, weightPercentage = GetPlayerWeight()
        
        -- Ensure we have valid percentages
        if type(weightPercentage) ~= "number" then weightPercentage = 0 end
        
        local category = GetWeightCategory(weightPercentage)
        
        ApplyPlayerWeightEffects(category)
        
        Wait(Config.UpdateInterval.Player)
    end
end)

-- Reset effects when player respawns
AddEventHandler('playerSpawned', function()
    currentPlayerCategory = nil
    if screenEffectActive then
        screenEffectActive = false
        ShakeGameplayCam("DRUNK_SHAKE", 0.0)
        ClearTimecycleModifier()
    end
end)

-- Reset when resource stops
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    local ped = PlayerPedId()
    SetPedMoveRateOverride(ped, 1.0)
    
    if screenEffectActive then
        screenEffectActive = false
        ShakeGameplayCam("DRUNK_SHAKE", 0.0)
        ClearTimecycleModifier()
    end
end)