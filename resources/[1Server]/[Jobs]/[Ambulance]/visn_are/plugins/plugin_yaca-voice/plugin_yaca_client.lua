local pluginData = {
    name = "yaca_plugin",
    description = "Yaca-Voice Plugin for Visn_ARE",
    author = "LoganZiro",
    version = "1.0"
}

RegisterClientPlugin(pluginData, function(print)
    HookEventHandler(ENUM_HOOKABLE_EVENTS.UNCONSCIOUS_STATE_CHANGED, function(state)
        TriggerServerEvent('yaca_voice_plugin:setDeathStatus', state)
    end)
end)