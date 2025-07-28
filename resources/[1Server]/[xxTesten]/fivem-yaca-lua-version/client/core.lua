-- client/core.lua

YACA.Core.isTalking = false
YACA.Core.currentVoiceRangeIndex = Config.DefaultVoiceRange or 2 -- Standard auf "Normal" falls nicht in Config
YACA.Core.playerServerId = GetPlayerServerId(PlayerId())

function YACA.Core.Init()
    if Config.Debug then
        print('^[YACA-LUA]^: Core-Modul initialisiert für Spieler-ID: ' .. YACA.Core.playerServerId)
    end
    -- Setze die initiale native Sprachreichweite.
    -- Die NUI wird ihre Einstellungen erhalten, sobald sie 'nuiReady' sendet.
    local currentRange = YACA.Core.GetCurrentVoiceRange()
    if currentRange then
        NetworkSetTalkerProximity(currentRange.range)
    end
end

function YACA.Core.SetTalking(state)
    if YACA.Core.isTalking == state then return end

    YACA.Core.isTalking = state

    if Config.Debug then
        print('^[YACA-LUA]^: Spieler (' .. YACA.Core.playerServerId .. ') SetTalking: ' .. tostring(state))
    end

    -- NUI über Sprechstatus informieren
    if YACA.NUI and YACA.NUI.SetTalkingState then
        YACA.NUI.SetTalkingState(YACA.Core.isTalking)
    end

    -- TODO:
    -- 2. Informiere den Server (und damit andere Clients) über den Sprechstatus
    -- TriggerServerEvent('YACA:playerTalking', state)
end

function YACA.Core.CycleVoiceRange()
    YACA.Core.currentVoiceRangeIndex = YACA.Core.currentVoiceRangeIndex + 1
    if YACA.Core.currentVoiceRangeIndex > #Config.VoiceRanges then
        YACA.Core.currentVoiceRangeIndex = 1
    end

    YACA.Core.UpdateVoiceRangeEffects() -- Diese Funktion wird nun auch die NUI informieren

    if Config.Debug then
        local currentRange = YACA.Core.GetCurrentVoiceRange()
        print('^[YACA-LUA]^: Spieler (' .. YACA.Core.playerServerId .. ') Sprachreichweite geändert zu: ' .. currentRange.name .. ' (' .. currentRange.range .. 'm)')
    end
end

function YACA.Core.GetCurrentVoiceRange()
    return Config.VoiceRanges[YACA.Core.currentVoiceRangeIndex]
end

function YACA.Core.UpdateVoiceRangeEffects()
    local currentRange = YACA.Core.GetCurrentVoiceRange()
    if currentRange then
        NetworkSetTalkerProximity(currentRange.range)

        -- NUI über die aktuellen Voice-Settings informieren
        if YACA.NUI and YACA.NUI.UpdateVoiceSettings then
            YACA.NUI.UpdateVoiceSettings({
                rangeName = currentRange.name,
                rangeValue = currentRange.range
            })
        end
    end
end