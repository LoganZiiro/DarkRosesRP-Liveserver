local function TriggerPlayerChainApply(player, useItem)
    TriggerClientEvent('kq_snowchains:client:useChain', player, useItem)
end

exports.kq_link:RegisterUsableItem(Config.items.chain, function(source)
    TriggerPlayerChainApply(source, true)
end)

exports('UseChain', function(event, item, inventory)
    if event == 'usingItem' then
        local player = inventory.id
        TriggerPlayerChainApply(player, true)
        return true
    end
end)

function RemovePlayerItem(player, item, amount)
    return exports.kq_link:RemovePlayerItem(player, item, amount or 1)
end

function AddPlayerItem(player, item, amount)
    return exports.kq_link:AddPlayerItem(player, item, amount or 1)
end
