-- DarkRoses_Gewichtsverhalten - Main Client File
local ESX = nil

-- Initialize ESX
CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Wait(10)
    end
    
    -- Display startup notification
    exports["DarkRoses_Notify"]:Notify(
        "Gewichtsverhalten", 
        "System aktiviert - Gewicht beeinflusst nun Bewegung und Fahrverhalten", 
        "success", 
        5000
    )
end)

-- Event handler for inventory updates
RegisterNetEvent('TGIANN_Inventory:weightUpdate')
AddEventHandler('TGIANN_Inventory:weightUpdate', function()
    -- Inventory weight changed, effects will be applied on next loop cycle
    -- This event can be used for immediate updates if needed
end)

-- Variable to track if effects are enabled
local effectsEnabled = true

-- Event to toggle weight effects
RegisterNetEvent('DarkRoses_Gewichtsverhalten:toggleEffects')
AddEventHandler('DarkRoses_Gewichtsverhalten:toggleEffects', function()
    effectsEnabled = not effectsEnabled
    
    -- Reset effects if disabled
    if not effectsEnabled then
        -- Reset player effects
        local ped = PlayerPedId()
        SetPedMoveRateOverride(ped, 1.0)
        ShakeGameplayCam("DRUNK_SHAKE", 0.0)
        ClearTimecycleModifier()
        
        -- Reset vehicle effects if in vehicle
        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            if vehicle then
                ModifyVehicleTopSpeed(vehicle, 1.0)
                -- Reset other vehicle handling parameters
            end
        end
    end
    
    -- Notify player of status
    local status = effectsEnabled and "aktiviert" or "deaktiviert"
    exports["DarkRoses_Notify"]:Notify(
        "Gewichtsverhalten", 
        "System " .. status, 
        effectsEnabled and "success" or "error", 
        3000
    )
end)

-- Command to toggle weight effects (for admin use)
RegisterCommand('togglegewicht', function(source, args)
    ESX.TriggerServerCallback('esx_admin:checkadmin', function(admin)
        if admin then
            TriggerEvent('DarkRoses_Gewichtsverhalten:toggleEffects')
            
            exports["DarkRoses_Notify"]:Notify(
                "Admin", 
                "Gewichtseffekte umgeschaltet", 
                "primary", 
                3000
            )
        else
            exports["DarkRoses_Notify"]:Notify(
                "Admin", 
                "Du hast keine Berechtigung", 
                "error", 
                3000
            )
        end
    end)
end, false)

-- Debug command to show current weight info
RegisterCommand('gewichtinfo', function()
    ESX.TriggerServerCallback('esx_admin:checkadmin', function(admin)
        if admin then
            -- Get player weight using client-side exports
            local playerWeight = exports["tgiann-inventory"]:GetPlayerWeight() or 0
            local playerMaxWeight = exports["tgiann-inventory"]:GetPlayerMaxWeight() or 1
            
            -- Ensure we have numeric values
            if type(playerWeight) ~= "number" then playerWeight = 0 end
            if type(playerMaxWeight) ~= "number" or playerMaxWeight <= 0 then playerMaxWeight = 1 end
            
            local playerPercentage = math.floor((playerWeight / playerMaxWeight) * 100)
            
            -- Get vehicle weight if in vehicle
            local ped = PlayerPedId()
            local vehicleInfo = "Nicht in einem Fahrzeug"
            
            if IsPedInAnyVehicle(ped, false) then
                local vehicle = GetVehiclePedIsIn(ped, false)
                local plate = GetVehicleNumberPlateText(vehicle)
                
                if plate then
                    plate = string.gsub(plate, " ", "")
                    
                    -- Since vehicle inventory is server-side only, we'll use TriggerServerEvent 
                    -- and handle the response with a callback
                    ESX.TriggerServerCallback('DarkRoses_Gewichtsverhalten:getVehicleWeight', function(vehWeight, vehMaxWeight, vehPercentage)
                        if vehWeight then
                            vehicleInfo = "Fahrzeug: " .. plate .. " - " .. vehWeight .. "/" .. vehMaxWeight .. " (" .. vehPercentage .. "%)"
                        else
                            vehicleInfo = "Fahrzeug: " .. plate .. " - Kein Zugriff auf Kofferraum"
                        end
                        
                        -- Display weight info (inside callback to ensure we have vehicle info)
                        TriggerEvent('chat:addMessage', {
                            color = {255, 255, 0},
                            multiline = true,
                            args = {"Gewicht Info", 
                                "Spieler: " .. playerWeight .. "/" .. playerMaxWeight .. " (" .. playerPercentage .. "%)\n" ..
                                vehicleInfo .. "\n" ..
                                "System Status: " .. (effectsEnabled and "Aktiviert" or "Deaktiviert")
                            }
                        })
                    end, plate)
                    return -- End function here, response will be handled in callback
                end
            end
            
            -- Display weight info (if not in vehicle)
            TriggerEvent('chat:addMessage', {
                color = {255, 255, 0},
                multiline = true,
                args = {"Gewicht Info", 
                    "Spieler: " .. playerWeight .. "/" .. playerMaxWeight .. " (" .. playerPercentage .. "%)\n" ..
                    vehicleInfo .. "\n" ..
                    "System Status: " .. (effectsEnabled and "Aktiviert" or "Deaktiviert")
                }
            })
        else
            exports["DarkRoses_Notify"]:Notify(
                "Admin", 
                "Du hast keine Berechtigung", 
                "error", 
                3000
            )
        end
    end)
end, false)