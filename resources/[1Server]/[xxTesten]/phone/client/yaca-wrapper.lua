-- YACA Voice Client Wrapper
-- This wrapper handles the client-side integration with YACA Voice System

local YacaWrapper = {}

-- Function to remove player from call (client-side)
function YacaWrapper.removePlayerFromCall()
    -- Try different possible export names that YACA might use
    if exports['yaca-voice'] then
        -- Try common variations
        if exports['yaca-voice']['removePlayerFromCall'] then
            exports['yaca-voice']:removePlayerFromCall()
        elseif exports['yaca-voice']['RemovePlayerFromCall'] then
            exports['yaca-voice']:RemovePlayerFromCall()
        elseif exports['yaca-voice']['leaveCall'] then
            exports['yaca-voice']:leaveCall()
        elseif exports['yaca-voice']['LeaveCall'] then
            exports['yaca-voice']:LeaveCall()
        elseif exports['yaca-voice']['endCall'] then
            exports['yaca-voice']:endCall()
        elseif exports['yaca-voice']['disconnect'] then
            exports['yaca-voice']:disconnect()
        else
            -- If no matching export found, trigger an event instead
            TriggerServerEvent('yaca:external:playerLeftCall')
            TriggerEvent('yaca:external:leaveCall')
        end
    end
end

-- Export the wrapper function
exports('yacaRemovePlayerFromCall', YacaWrapper.removePlayerFromCall)

return YacaWrapper