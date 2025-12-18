local pluginData = {
    name = "phone_plugin",
    description = "Phone Plugin for Visn_ARE",
    author = "LoganZiro",
    version = "1.0"
}

RegisterClientPlugin(pluginData, function(print)
    HookEventHandler(ENUM_HOOKABLE_EVENTS.UNCONSCIOUS_STATE_CHANGED, function(state)
        TriggerServerEvent('phone_plugin:setDeathStatus', state)
    end)
end)