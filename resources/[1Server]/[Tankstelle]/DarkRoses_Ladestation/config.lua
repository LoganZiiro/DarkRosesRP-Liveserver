Config = {}

Config.ChargingProps = {
    {prop = 'prop_ev_station_1', speed = 1}, -- slow
    {prop = 'prop_parknmeter_01', speed = 2}, -- medium
    {prop = 'rogal_pcharger_prop', speed = 3} -- fast
}

Config.VehicleModels = { 't20', 'neon' } -- Add your electric vehicle models here

Config.ChargeRates = { [1] = 1.0, [2] = 2.0, [3] = 3.0 } -- Charge rate multiplier for each type of station