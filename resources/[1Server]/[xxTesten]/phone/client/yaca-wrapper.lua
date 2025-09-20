-- YACA Voice Client Wrapper
-- This wrapper handles the client-side integration with YACA Voice System

local YacaWrapper = {}

-- Function to add player to call (client-side)
function YacaWrapper.addPlayerToCall(callId)
    print("[YACA Client Events] Joining call " .. tostring(callId))
    
    -- First, try event-based communication (most common for YACA)
    TriggerServerEvent('yaca:external:playerJoinedCall', callId)
    TriggerEvent('yaca:external:joinCall', callId)
    TriggerEvent('yaca:joinCall', callId)
    
    -- Legacy support: Try exports if available (wrapped in pcall to prevent errors)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        -- Try common variations
        local exportFunctions = {
            'addPlayerToCall',
            'AddPlayerToCall',
            'joinCall',
            'JoinCall',
            'enterCall',
            'connectToCall',
            'connect'
        }
        
        for _, funcName in ipairs(exportFunctions) do
            local exportSuccess, exportExists = pcall(function()
                return exports['yaca-voice'][funcName] ~= nil
            end)
            
            if exportSuccess and exportExists then
                local callSuccess, result = pcall(function()
                    return exports['yaca-voice'][funcName](callId)
                end)
                if callSuccess then
                    print(string.format("[YACA Client Wrapper] Successfully called export '%s' for call %s", funcName, tostring(callId)))
                    break
                end
            end
        end
    end
end

-- Function to remove player from call (client-side)
function YacaWrapper.removePlayerFromCall()
    print("[YACA Client Events] Leaving call")
    
    -- First, try event-based communication (most common for YACA)
    TriggerServerEvent('yaca:external:playerLeftCall')
    TriggerEvent('yaca:external:leaveCall')
    TriggerEvent('yaca:leaveCall')
    
    -- Legacy support: Try exports if available (wrapped in pcall to prevent errors)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        -- Try common variations
        local exportFunctions = {
            'removePlayerFromCall',
            'RemovePlayerFromCall',
            'leaveCall',
            'LeaveCall',
            'exitCall',
            'endCall',
            'disconnect',
            'disconnectFromCall'
        }
        
        for _, funcName in ipairs(exportFunctions) do
            local exportSuccess, exportExists = pcall(function()
                return exports['yaca-voice'][funcName] ~= nil
            end)
            
            if exportSuccess and exportExists then
                local callSuccess, result = pcall(function()
                    return exports['yaca-voice'][funcName]()
                end)
                if callSuccess then
                    print(string.format("[YACA Client Wrapper] Successfully called export '%s'", funcName))
                    break
                end
            end
        end
    end
end

-- Export the wrapper functions
exports('yacaAddPlayerToCall', YacaWrapper.addPlayerToCall)
exports('yacaRemovePlayerFromCall', YacaWrapper.removePlayerFromCall)

return YacaWrapper