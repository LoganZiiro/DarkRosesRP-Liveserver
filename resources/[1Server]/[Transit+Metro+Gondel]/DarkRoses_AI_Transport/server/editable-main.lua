RegisterNetEvent('enyo-aitransport:sendBill', function(amount, transport)
    local src = source
    if Config.core == "qb-core" or Config.core == "qbox" then
        -- QBCore or Qbox Framework
        local Core = exports[Config.core]:GetCoreObject()
        local Player = Core.Functions.GetPlayer(src)
        if Player then
            -- Check if player has enough cash; fallback to bank if not
            if Player.PlayerData.money.cash >= amount then
                Player.Functions.RemoveMoney('cash', amount)  -- Deduct from cash
            else
                Player.Functions.RemoveMoney('bank', amount)  -- Deduct from bank
            end
        end
    elseif Config.core == "ESX" then
        -- ESX Framework
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            local bankBalance = xPlayer.getAccount('bank').money
            if bankBalance >= amount then
                xPlayer.removeAccountMoney('bank', amount)  -- Deduct from bank
            else
                xPlayer.showNotification('Insufficient funds in bank!')
            end
        end
    elseif Config.core == "vrp" then
        -- vRP Framework
        local vRP = Proxy.getInterface("vRP")
        local vRPclient = Tunnel.getInterface("vRP", "enyo-aitransport")
        local user_id = vRP.getUserId({src})
        if user_id then
            local bankBalance = vRP.getBankMoney({user_id})
            if bankBalance >= amount then
                vRP.setBankMoney({user_id, bankBalance - amount})  -- Deduct from bank
                vRPclient.notify(src, {"You have been billed $" .. amount .. "."})
            else
                vRPclient.notify(src, {"Insufficient funds in your bank account!"})
            end
        end
    else
        print("Unknown core framework specified in Config!")
        -- Use StatGetInt to get the current money value (MP0_WALLET_BALANCE)
        local currentMoney = GetStatInt("MP0_WALLET_BALANCE", -1)  -- Getting the current balance
        local newMoney = currentMoney - amount
        StatSetInt("MP0_WALLET_BALANCE", newMoney, true)
        SetMultiplayerWalletCash();
        SetMultiplayerBankCash();
        Wait(5000)
        RemoveMultiplayerWalletCash();
        RemoveMultiplayerBankCash();

    end
end)
