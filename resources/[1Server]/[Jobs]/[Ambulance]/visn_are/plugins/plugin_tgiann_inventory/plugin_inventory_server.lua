local pluginData = {
    name = "tgiann_plugin",
    description = "Tgiann-inventory Plugin for Visn_ARE",
    author = "LoganZiro",
    version = "1.0"
}

RegisterServerPlugin(pluginData, function(print)
    
        RegisterNetEvent('tgiann_inventory_plugin:setDeathStatus')
        AddEventHandler('tgiann_inventory_plugin:setDeathStatus', function(isDead)
	    if isDead then
            TriggerClientEvent("tgiann_inventory_plugin:setClientDeathStatus1", source, true)
        else
            TriggerClientEvent("tgiann_inventory_plugin:setClientDeathStatus2", source, false)
        end
    end)
end)