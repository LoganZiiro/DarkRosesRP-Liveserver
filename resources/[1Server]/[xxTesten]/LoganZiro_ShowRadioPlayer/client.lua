local radioPlayerCount = 0
local currentFrequency = ""
local currentChannel = 0
local isRadioOpen = false
local showUI = true

RegisterNUICallback('hideUI', function(data, cb)
    showUI = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterCommand('toggleradioui', function()
    showUI = not showUI
    if showUI then
        SendNUIMessage({
            type = "updateCounter",
            count = radioPlayerCount,
            frequency = currentFrequency,
            show = true
        })
    else
        SendNUIMessage({
            type = "hideCounter"
        })
    end
end, false)

function updateUI()
    if showUI and isRadioOpen and currentChannel > 0 and radioPlayerCount > 0 then
        SendNUIMessage({
            type = "updateCounter",
            count = radioPlayerCount,
            frequency = currentFrequency,
            show = true
        })
    else
        SendNUIMessage({
            type = "hideCounter"
        })
    end
end

function countPlayersInChannel(channel)
    local count = 0
    for _, player in ipairs(GetActivePlayers()) do
        local success, playerChannel = pcall(function()
            return exports['yaca-voice']:getActiveRadioChannel()
        end)
        
        if success and playerChannel == channel then
            count = count + 1
        end
    end
    return count
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000) 
        
        local success, result = pcall(function()
            if GetResourceState('yaca-voice') == 'started' then
                st
                local isRadioEnabled = exports['yaca-voice']:isRadioEnabled()
                
                if isRadioEnabled then
                    local activeChannel = exports['yaca-voice']:getActiveRadioChannel()
                    
                    if activeChannel and activeChannel > 0 then
                        currentChannel = activeChannel
                        isRadioOpen = true
                        
                        local frequency = exports['yaca-voice']:getRadioFrequency()
                        currentFrequency = frequency or tostring(activeChannel)
                        
                        
                        radioPlayerCount = 1
                        
                    else
                        currentChannel = 0
                        currentFrequency = ""
                        isRadioOpen = false
                        radioPlayerCount = 0
                    end
                else
                    currentChannel = 0
                    currentFrequency = ""
                    isRadioOpen = false
                    radioPlayerCount = 0
                end
                
                updateUI()
            end
        end)
        
        if not success then
            currentChannel = 0
            currentFrequency = ""
            isRadioOpen = false
            radioPlayerCount = 0
            updateUI()
        end
    end
end)