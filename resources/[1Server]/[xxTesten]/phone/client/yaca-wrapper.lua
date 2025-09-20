-- YACA Voice Client Wrapper
-- This wrapper handles the client-side integration with YACA Voice System

local YacaWrapper = {}

-- Function to remove player from call (client-side)
function YacaWrapper.removePlayerFromCall()
    -- First, try event-based communication (most common for YACA)
    TriggerServerEvent('yaca:external:playerLeftCall')
    TriggerEvent('yaca:external:leaveCall')
    TriggerEvent('yaca:leaveCall')
    
    -- Legacy support: Try exports if available
    if exports['yaca-voice'] then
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
            if exports['yaca-voice'][funcName] then
                local success, result = pcall(function()
                    return exports['yaca-voice'][funcName](exports['yaca-voice'])
                end)
                if success then
                    print(string.format("[YACA Client Wrapper] Successfully called export '%s'", funcName))
                    break
                end
            end
        end
    end
end

-- Export the wrapper function
exports('yacaRemovePlayerFromCall', YacaWrapper.removePlayerFromCall)

return YacaWrapper