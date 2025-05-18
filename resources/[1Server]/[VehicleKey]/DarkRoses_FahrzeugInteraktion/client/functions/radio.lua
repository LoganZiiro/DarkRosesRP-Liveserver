
radioStations = {
	{ name = "RADIO_OFF",                       label = "Radio Off"                     },
	{ name = "RADIO_19_USER",                   label = "Self Radio"                    },
    { name = "RADIO_01_CLASS_ROCK",             label = "Los Santos Rock Radio"         },
	{ name = "RADIO_02_POP",                    label = "Non Stop Pop FM"               },
	{ name = "RADIO_03_HIPHOP_NEW",             label = "Radio Los Santos"              },
	{ name = "RADIO_04_PUNK",                   label = "Channel X"                     },
	{ name = "RADIO_05_TALK_01",                label = "West Coast Talk Radio"         },-- NOT WORKING?
	{ name = "RADIO_06_COUNTRY",                label = "Rebel Radio"                   },
	{ name = "RADIO_07_DANCE_01",               label = "Soulwax FM"                    },
	{ name = "RADIO_08_MEXICAN",                label = "East Los FM"                   },
	{ name = "RADIO_09_HIPHOP_OLD",             label = "West Coast Classics"           },
	{ name = "RADIO_11_TALK_02",                label = "Blaine County Radio"           },
	{ name = "RADIO_12_REGGAE",                 label = "The Blue Ark"                  },
	{ name = "RADIO_13_JAZZ",                   label = "World Wide FM"                 },
	{ name = "RADIO_14_DANCE_02",               label = "Flylo FM"                      },
	{ name = "RADIO_15_MOTOWN",                 label = "The Lowdown 91.9"              },
	{ name = "RADIO_16_SILVERLAKE",             label = "Radio Mirror Park"             },
	{ name = "RADIO_17_FUNK",                   label = "Space 103.2"                   },
	{ name = "RADIO_18_90S_ROCK",               label = "Vinewood Boulevard Radio"      },
	{ name = "RADIO_20_THELAB",                 label = "The Lab"                       },
	{ name = "RADIO_21_DLC_XM17",               label = "Blonded Los Santos 97.8 FM"    },
	{ name = "RADIO_22_DLC_BATTLE_MIX1_RADIO",  label = "Los Santos Underground Radio"  }
}

function ToggleRadio(vehicle, station)
    TriggerServerEvent("VI:toggleRadioNet", NetworkGetNetworkIdFromEntity(vehicle), station)
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleRadioOnVehicle(vehicle, station)
    if (IsAnyPedInVehicle(vehicle)) then
        SetRadio(vehicle, station)
    else
        UseNPCForFunction(vehicle, function()
            SetRadio(vehicle, station)
        end)
    end
end

RegisterNetEvent("VI:toggleRadioOnPlayer")
AddEventHandler("VI:toggleRadioOnPlayer", function(vehicleNetId, station)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle)) then
        ToggleRadioOnVehicle(vehicle, station)
    end
end)

function SetRadio(vehicle, station)
    if (not GetIsVehicleEngineRunning(vehicle)) then
        SetVehicleEngineOn(vehicle, true, false, false)
    else
        SetVehicleEngineOn(vehicle, false, true, false)
        SetVehicleEngineOn(vehicle, true, true, false)
    end
    while (not GetIsVehicleEngineRunning(vehicle)) do
        Citizen.Wait(0)
    end

    SetVehicleRadioEnabled(vehicle, station ~= "RADIO_OFF")
    SetVehRadioStation(vehicle, station)
end


local radioLoudToggle = false

function ToggleRadioLoud(vehicle)
    radioLoudToggle = not radioLoudToggle
    
    TriggerServerEvent("VI:toggleRadioLoudNet", NetworkGetNetworkIdFromEntity(vehicle), radioLoudToggle)
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleRadioLoudOnVehicle(vehicle, loud)
    if (IsAnyPedInVehicle(vehicle)) then
        SetVehicleRadioLoud(vehicle, loud)
    else
        UseNPCForFunction(vehicle, function()
            SetVehicleRadioLoud(vehicle, loud)
        end)
    end
end

RegisterNetEvent("VI:toggleRadioLoudOnPlayer")
AddEventHandler("VI:toggleRadioLoudOnPlayer", function(vehicleNetId, loud)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle)) then
        ToggleRadioLoudOnVehicle(vehicle, loud)
    end
end)


-- IsVehicleRadioLoud(vehicle)
