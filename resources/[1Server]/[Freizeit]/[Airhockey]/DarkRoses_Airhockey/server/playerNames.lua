RegisterNetEvent("airhockey:requestESXNames", function(player1Id, player2Id)
    local src = source
    local xPlayer1 = ESX.GetPlayerFromId(player1Id)
    local xPlayer2 = ESX.GetPlayerFromId(player2Id)

    local name1 = xPlayer1 and xPlayer1.getName() or "Unbekannt"
    local name2 = xPlayer2 and xPlayer2.getName() or "Unbekannt"

    TriggerClientEvent("airhockey:receiveESXNames", src, name1, name2)
end)