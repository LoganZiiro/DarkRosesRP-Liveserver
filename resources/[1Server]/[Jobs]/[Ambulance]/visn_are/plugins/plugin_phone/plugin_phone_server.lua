local pluginData = {
    name = "phone_plugin",
    description = "Phone Plugin for Visn_ARE",
    author = "LoganZiro",
    version = "1.0"
}

RegisterServerPlugin(pluginData, function(print)
    print("Phone ARE Plugin loaded")

        RegisterNetEvent('phone_plugin:setDeathStatus')
        AddEventHandler('phone_plugin:setDeathStatus', function(isDead)
	    if isDead then
            print("Phone gesperrt 1")
            exports['phone']:onPlayerDied(source)
            print("Phone gesperrt 2")
        else
            print("Phone freigegeben 1")
            exports['phone']:onPlayerRevived(source)
            print("Phone freigegeben 2")
        end
    end)
end)