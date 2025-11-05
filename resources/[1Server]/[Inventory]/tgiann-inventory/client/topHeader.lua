-- headerClickMainFunction and headerClickShopFunction are test functions, you may need to edit them or delete them from config
function headerClickReportFunction()
    CloseInventory()
    ExecuteCommand("report")
end

function headerClickSettingsFunction()
    CloseInventory()
    while IsNuiFocused() do Wait(100) end
    ActivateFrontendMenu(`FE_MENU_VERSION_LANDING_MENU`, 0, -1)
end

function headerClickCraftFunction()
    TriggerEvent("tgiann-inventory:craft:openDefault")
end

RegisterNUICallback("headerClick", function(funcName, cb)
    _G[funcName]()
    cb("")
end)
