--- RPEmotes by TayMcKenzieNZ, Mathu_lmn and MadsL, maintained by TayMcKenzieNZ ---
--- Download OFFICIAL version and updates ONLY at https://www.buymeacoffee.com/taymckenzienz/e/235726 ---



if Config.RagdollEnabled then
    RegisterCommand('ragdoll', function() ToggleRagdoll() end, false)
    RegisterKeyMapping("ragdoll", "Ragdoll your character", "keyboard", Config.RagdollKeybind)

    local inRagdoll = false
    function ToggleRagdoll()
        if IsInAnimation and not Config.RagdollWhileEmote then
            EmoteChatMessage(Config.Languages[lang]['ragdoll_while_emote'])
            return
        end
        DestroyAllProps()
        if not IsPedOnFoot(PlayerPedId()) then return end

        if inRagdoll then
            inRagdoll = false
        else
            inRagdoll = true
            Citizen.CreateThread(function()
                while inRagdoll do
                    Citizen.Wait(0)
                    SetPedRagdollForceFall(PlayerPedId())
                    ResetPedRagdollTimer(PlayerPedId())
                    SetPedToRagdoll(PlayerPedId(), 1000, 1000, 3, 0, 0, 0)
                    ResetPedRagdollTimer(PlayerPedId())
                end
            end)
        end
    end
end
