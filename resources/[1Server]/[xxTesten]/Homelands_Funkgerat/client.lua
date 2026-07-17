local uiOpen = false

-- =========================================================
-- Hilfsfunktionen
-- =========================================================

-- Frequenz in eine kanonische Form bringen, damit "444.40" und "444.4"
-- nicht als unterschiedliche Frequenzen behandelt werden (YaCA vergleicht Strings).
local function normalizeFrequency(value)
    -- Klammern wichtig: gsub gibt zwei Werte zurueck, tonumber darf nur den String bekommen.
    local num = tonumber((tostring(value):gsub(',', '.')))
    if not num then
        return nil
    end

    if num < Config.MinFrequency or num > Config.MaxFrequency then
        return nil
    end

    local formatted = string.format('%.2f', num)
    formatted = formatted:gsub('0+$', ''):gsub('%.$', '')
    return formatted
end

local function collectState()
    -- String-Keys, damit die Tabelle als JSON-Objekt (nicht als 0-basiertes Array) bei der NUI ankommt.
    local channels = {}
    for i = 1, Config.ChannelCount do
        channels[tostring(i)] = {
            frequency = exports['yaca-voice']:getRadioFrequency(i),
            volume = exports['yaca-voice']:getRadioChannelVolume(i),
            stereo = exports['yaca-voice']:getRadioChannelStereo(i),
            muted = exports['yaca-voice']:isRadioChannelMuted(i),
        }
    end

    return {
        enabled = exports['yaca-voice']:isRadioEnabled(),
        primary = exports['yaca-voice']:getActiveRadioChannel(),
        secondary = exports['yaca-voice']:getSecondaryRadioChannel(),
        channelCount = Config.ChannelCount,
        channels = channels,
    }
end

local function pushState()
    if not uiOpen then
        return
    end

    SendNUIMessage({ action = 'state', state = collectState() })
end

-- =========================================================
-- UI oeffnen / schliessen
-- =========================================================

local function openUI()
    if uiOpen then
        return
    end

    -- Funk beim ersten Oeffnen automatisch aktivieren, damit YaCA die Kanaele initialisiert.
    if not exports['yaca-voice']:isRadioEnabled() then
        exports['yaca-voice']:enableRadio(true)
    end

    -- Sicherheitshalber den Server-Status syncen: Wenn yaca-voice mitten in der Session
    -- neugestartet wurde, haelt der Client "aktiviert" fuer wahr, der Server aber nicht -
    -- dann wuerde jede Frequenzaenderung serverseitig abgelehnt.
    TriggerServerEvent('server:yaca:enableRadio', true)

    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })
    pushState()

    -- Ohrhoerer-Status vom Server holen (kommt asynchron per Event zurueck).
    TriggerServerEvent('homelands_funk:requestSpeakerState')
end

local function closeUI()
    if not uiOpen then
        return
    end

    uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterCommand(Config.Command, function()
    if uiOpen then
        closeUI()
    else
        openUI()
    end
end, false)

RegisterKeyMapping(Config.Command, 'Funkgeraet oeffnen/schliessen', 'keyboard', Config.OpenKey)

-- =========================================================
-- NUI Callbacks
-- =========================================================

RegisterNUICallback('close', function(_, cb)
    closeUI()
    cb('ok')
end)

RegisterNUICallback('toggleRadio', function(data, cb)
    exports['yaca-voice']:enableRadio(data.state == true)
    pushState()
    cb('ok')
end)

RegisterNUICallback('setPrimary', function(data, cb)
    local channel = tonumber(data.channel)
    if channel and channel >= 1 and channel <= Config.ChannelCount then
        exports['yaca-voice']:setActiveRadioChannel(channel)
    end
    pushState()
    cb('ok')
end)

RegisterNUICallback('setSecondary', function(data, cb)
    local channel = tonumber(data.channel)
    local current = exports['yaca-voice']:getSecondaryRadioChannel()

    if channel == -1 then
        -- Sekundaerkanal ausschalten: YaCA toggelt bei erneutem Setzen desselben Kanals auf -1.
        if current ~= -1 then
            exports['yaca-voice']:setSecondaryRadioChannel(current)
        end
    elseif channel and channel >= 1 and channel <= Config.ChannelCount and channel ~= current then
        exports['yaca-voice']:setSecondaryRadioChannel(channel)
    end

    pushState()
    cb('ok')
end)

RegisterNUICallback('setFrequency', function(data, cb)
    local channel = tonumber(data.channel)
    local frequency = normalizeFrequency(data.frequency)

    if channel and channel >= 1 and channel <= Config.ChannelCount and frequency then
        exports['yaca-voice']:changeRadioFrequencyRaw(channel, frequency)
    end

    -- YaCA setzt die Frequenz asynchron ueber den Server - kurz warten, dann Status schicken.
    SetTimeout(400, pushState)
    cb('ok')
end)

RegisterNUICallback('leaveChannel', function(data, cb)
    local channel = tonumber(data.channel)
    if channel and channel >= 1 and channel <= Config.ChannelCount then
        exports['yaca-voice']:changeRadioFrequencyRaw(channel, '0')
    end

    SetTimeout(250, pushState)
    cb('ok')
end)

RegisterNUICallback('setVolume', function(data, cb)
    local channel = tonumber(data.channel)
    local volume = tonumber(data.volume)

    if channel and channel >= 1 and channel <= Config.ChannelCount and volume then
        exports['yaca-voice']:changeRadioChannelVolumeRaw(channel, volume / 100)
    end

    cb('ok')
end)

RegisterNUICallback('setStereo', function(data, cb)
    local channel = tonumber(data.channel)
    local mode = data.mode

    if channel and channel >= 1 and channel <= Config.ChannelCount
        and (mode == 'MONO_LEFT' or mode == 'STEREO' or mode == 'MONO_RIGHT') then
        exports['yaca-voice']:changeRadioChannelStereoRaw(channel, mode)
    end

    pushState()
    cb('ok')
end)

RegisterNUICallback('setMute', function(data, cb)
    local channel = tonumber(data.channel)
    if channel and channel >= 1 and channel <= Config.ChannelCount then
        exports['yaca-voice']:muteRadioChannelRaw(channel, data.state == true)
    end

    SetTimeout(250, pushState)
    cb('ok')
end)

RegisterNUICallback('toggleSpeaker', function(_, cb)
    TriggerServerEvent('homelands_funk:toggleSpeaker')
    cb('ok')
end)

-- =========================================================
-- Server -> Client
-- =========================================================

RegisterNetEvent('homelands_funk:speakerState', function(speakerEnabled)
    if uiOpen then
        -- speakerEnabled = Lautsprecher an = KEIN Ohrhoerer drin.
        SendNUIMessage({ action = 'speakerState', speaker = speakerEnabled == true })
    end
end)

-- =========================================================
-- YaCA Events -> UI aktuell halten
-- =========================================================

local function refreshOnYacaEvent()
    if uiOpen then
        pushState()
    end
end

AddEventHandler('yaca:external:setRadioFrequency', refreshOnYacaEvent)
AddEventHandler('yaca:external:setRadioVolume', refreshOnYacaEvent)
AddEventHandler('yaca:external:setRadioMuteState', refreshOnYacaEvent)
AddEventHandler('yaca:external:setRadioChannelStereo', refreshOnYacaEvent)
AddEventHandler('yaca:external:changedActiveRadioChannel', refreshOnYacaEvent)
AddEventHandler('yaca:external:changedSecondaryRadioChannel', refreshOnYacaEvent)
AddEventHandler('yaca:external:isRadioEnabled', refreshOnYacaEvent)

AddEventHandler('yaca:external:isRadioTalking', function(state, channel)
    if uiOpen then
        SendNUIMessage({ action = 'txState', state = state == true, channel = channel })
    end
end)

AddEventHandler('yaca:external:isRadioReceiving', function(state, channel)
    if uiOpen then
        SendNUIMessage({ action = 'rxState', state = state == true, channel = channel })
    end
end)

-- =========================================================
-- Diagnose
-- =========================================================

RegisterCommand('funkdiag', function()
    local okActive, speakerActive = pcall(function()
        return exports['yaca-voice']:isRadioSpeakerActive()
    end)

    print(('[Funk-Diag] Client: isRadioSpeakerActive=%s (Export vorhanden: %s)'):format(
        tostring(speakerActive), tostring(okActive)))
    print(('[Funk-Diag] Client: eigener Statebag yacaRadioSpeaker=%s'):format(
        json.encode(LocalPlayer.state.yacaRadioSpeaker)))
    print(('[Funk-Diag] Client: radioEnabled=%s | Freq CH1=%s | Freq CH2=%s'):format(
        tostring(exports['yaca-voice']:isRadioEnabled()),
        tostring(exports['yaca-voice']:getRadioFrequency(1)),
        tostring(exports['yaca-voice']:getRadioFrequency(2))))

    TriggerServerEvent('homelands_funk:diag')
end, false)

-- =========================================================
-- Aufraeumen
-- =========================================================

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() and uiOpen then
        SetNuiFocus(false, false)
    end
end)
