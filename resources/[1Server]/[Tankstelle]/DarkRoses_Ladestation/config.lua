Config = {}

Config.StationProps = {
    "prop_ev_station_1", -- Beispiel-Prop 1
    "prop_ev_station_2", -- Beispiel-Prop 2
    "rogal_pcharger_prop"  -- Beispiel-Prop 3
}

-- Ladegeschwindigkeit basierend auf den Props Zeit in Sekunden, um 1% zu laden, basierend auf der Geschwindigkeit
Config.ChargeSpeed = {
    ["prop_ev_station_1"] = 60, -- Langsam
    ["prop_ev_station_2"] = 30, -- Mittel
    ["rogal_pcharger_prop"] = 10  -- Schnell
}

-- Reichweite, um nach Ladestationen zu suchen
Config.SearchRadius = 50.0