local pluginData = {
    name = "yaca_plugin",
    description = "Yaca-Voice Plugin for Visn_ARE",
    author = "LoganZiro",
    version = "1.0"
}

RegisterServerPlugin(pluginData, function(print)
    print("Yaca-Voice ARE Plugin loaded")

        RegisterNetEvent('yaca_voice_plugin:setDeathStatus')
        AddEventHandler('yaca_voice_plugin:setDeathStatus', function(isDead)
	    if isDead then
            exports["yaca-voice"]:setPlayerAliveStatus(source, false)
        else
            exports["yaca-voice"]:setPlayerAliveStatus(source, true)
        end
    end)
end)