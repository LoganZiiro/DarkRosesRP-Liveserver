local attachedBikes = {}

RegisterServerEvent('NeonLight_2PersonnenFahrrad:server:SetBikeData')
AddEventHandler('NeonLight_2PersonnenFahrrad:server:SetBikeData', function(networkid, val)
    attachedBikes[networkid] = val
    TriggerClientEvent("NeonLight_2PersonnenFahrrad:client:SyncData", -1, attachedBikes)
end)

RegisterServerEvent('NeonLight_2PersonnenFahrrad:server:RequestData')
AddEventHandler('NeonLight_2PersonnenFahrrad:server:RequestData', function()
    TriggerClientEvent("NeonLight_2PersonnenFahrrad:client:SyncData", -1, attachedBikes)
end)