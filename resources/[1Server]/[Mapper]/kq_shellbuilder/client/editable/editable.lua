
function IsPlayerUnreachable()
    local playerPed = PlayerPedId()
    return IsPedRagdoll(playerPed) or IsEntityDead(playerPed)
end

function DisableInputs()
    -- https://docs.fivem.net/docs/game-references/controls/#controls
    local inputs = {13, 14, 15, 16, 99, 17, 241, 242}
    
    for k, input in pairs(inputs) do
        DisableControlAction(0, input, true)
    end
end

function DrawMissionText(text, time)
    SetTextEntry_2("STRING")
    AddTextComponentString(text)
    DrawSubtitleTimed(time or 1000, 1)
end
