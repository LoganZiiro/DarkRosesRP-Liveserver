-- client/functions/standing_orders_ui.lua

StandingOrdersUI = {}

local currentStandingOrders = {}
local selectedOrder = nil

-- Öffne Daueraufträge Tab
function StandingOrdersUI.OpenStandingOrdersTab()
    ESX.TriggerServerCallback('DarkRoses_Banking:getStandingOrders', function(orders)
        if orders then
            currentStandingOrders = orders
            StandingOrdersUI.UpdateStandingOrdersList()
        else
            Notifications.Show('Fehler beim Laden der Daueraufträge', 'error')
        end
    end)
end

-- Update Daueraufträge Liste
function StandingOrdersUI.UpdateStandingOrdersList()
    SendNUIMessage({
        action = 'updateStandingOrders',
        orders = currentStandingOrders,
        config = {
            intervals = Config.StandingOrders.intervals,
            maxAmount = Config.StandingOrders.maxAmount,
            minAmount = Config.StandingOrders.minAmount,
            maxOrdersPerAccount = Config.StandingOrders.maxOrdersPerAccount
        }
    })
end

-- Validiere Dauerauftrag vor Erstellung
function StandingOrdersUI.ValidateAndCreateStandingOrder(data)
    ESX.TriggerServerCallback('DarkRoses_Banking:validateStandingOrder', function(valid, result)
        if valid then
            -- Zeige Bestätigungsdialog
            SendNUIMessage({
                action = 'showStandingOrderConfirmation',
                data = data,
                validation = result
            })
        else
            Notifications.Show(result, 'error')
        end
    end, data)
end

-- Events für Daueraufträge
RegisterNetEvent('DarkRoses_Banking:updateStandingOrders')
AddEventHandler('DarkRoses_Banking:updateStandingOrders', function()
    StandingOrdersUI.OpenStandingOrdersTab()
end)

RegisterNetEvent('DarkRoses_Banking:openStandingOrdersAdmin')
AddEventHandler('DarkRoses_Banking:openStandingOrdersAdmin', function()
    ESX.TriggerServerCallback('DarkRoses_Banking:getAllStandingOrdersAdmin', function(orders)
        if orders then
            SendNUIMessage({
                action = 'openStandingOrdersAdmin',
                orders = orders
            })
        end
    end)
end)

-- NUI Callbacks für Daueraufträge

-- Dauerauftrag erstellen
RegisterNUICallback('createStandingOrder', function(data, cb)
    TriggerServerEvent('DarkRoses_Banking:createStandingOrder', data)
    cb('ok')
end)

-- Dauerauftrag validieren
RegisterNUICallback('validateStandingOrder', function(data, cb)
    ESX.TriggerServerCallback('DarkRoses_Banking:validateStandingOrder', function(valid, result)
        cb({valid = valid, message = result})
    end, data)
end)

-- Dauerauftrag löschen
RegisterNUICallback('deleteStandingOrder', function(data, cb)
    TriggerServerEvent('DarkRoses_Banking:deleteStandingOrder', data.orderId)
    cb('ok')
end)

-- Dauerauftrag pausieren
RegisterNUICallback('pauseStandingOrder', function(data, cb)
    TriggerServerEvent('DarkRoses_Banking:pauseStandingOrder', data.orderId)
    cb('ok')
end)

-- Dauerauftrag wieder aktivieren
RegisterNUICallback('resumeStandingOrder', function(data, cb)
    TriggerServerEvent('DarkRoses_Banking:resumeStandingOrder', data.orderId)
    cb('ok')
end)

-- Dauerauftrag Details laden
RegisterNUICallback('getStandingOrderDetails', function(data, cb)
    ESX.TriggerServerCallback('DarkRoses_Banking:getStandingOrderDetails', function(details)
        cb(details)
    end, data.orderId)
end)

-- Alle Daueraufträge laden
RegisterNUICallback('loadStandingOrders', function(data, cb)
    ESX.TriggerServerCallback('DarkRoses_Banking:getStandingOrders', function(orders)
        cb(orders or {})
    end)
end)

-- Export Funktionen
exports('OpenStandingOrdersTab', StandingOrdersUI.OpenStandingOrdersTab)