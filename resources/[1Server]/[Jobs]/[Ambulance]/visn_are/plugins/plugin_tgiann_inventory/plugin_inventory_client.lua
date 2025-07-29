local pluginData = {
    name = "tgiann_plugin",
    description = "Tgiann-inventory Plugin for Visn_ARE",
    author = "LoganZiro",
    version = "1.0"
}

RegisterClientPlugin(pluginData, function(print)

    HookEventHandler(ENUM_HOOKABLE_EVENTS.UNCONSCIOUS_STATE_CHANGED, function(state)
        TriggerServerEvent("tgiann_inventory_plugin:setDeathStatus", state)
    end)

    RegisterNetEvent("tgiann_inventory_plugin:setClientDeathStatus1")
    AddEventHandler("tgiann_inventory_plugin:setClientDeathStatus1", function(state)
        --print("[PLUGIN] Clientstatus erhalten:", state)
        TriggerEvent("tgiCore:playerdead", true)
    end)

    RegisterNetEvent("tgiann_inventory_plugin:setClientDeathStatus2")
    AddEventHandler("tgiann_inventory_plugin:setClientDeathStatus2", function(state)
        --print("[PLUGIN] Clientstatus erhalten:", state)
        TriggerEvent("tgiCore:playerdead", false)
    end)
end)