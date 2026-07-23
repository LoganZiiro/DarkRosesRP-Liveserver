-- Plug (geheime App, erreichbar ueber #06# im Waehlfeld)
--
-- Strassenverkauf: Dienst in der App starten -> nach zufaelliger Wartezeit
-- meldet sich ein Kunde (NPC) an einem zufaelligen Standort. Den Kunden mit
-- ox_target "Verkaufen" bedienen -> Items werden abgezogen, Geld gibt es
-- direkt auf das eingestellte Konto (Standard: Schwarzgeld).
--
-- Reputation: Erfolgreiche Verkaeufe geben Pluspunkte, verpasste/abgebrochene
-- Kunden Minuspunkte. Der Ruf bestimmt die Wartezeit auf Kunden (weniger Ruf
-- = deutlich weniger Kunden) und den Preisbonus.
--
-- Polizei: Beamte (siehe police.jobs) koennen wartende Kunden befragen.
-- Dabei laeuft ein Memory-Minispiel auf Zeit. Bei Erfolg gibt es mit etwas
-- Glueck Infos - z.B. einige Stellen der Telefonnummer des Dealers.
Config.Plug = {
  enabled = true,

  currency = "$",
  paymentAccount = "black_money", -- ESX-Konto fuer die Bezahlung: 'money' | 'black_money' | 'bank'

  -- Wartezeit bis sich ein Kunde meldet (Minuten, wird zufaellig gewuerfelt
  -- und anschliessend mit dem waitMultiplier des Ruf-Levels multipliziert)
  waitMinMinutes = 10,
  waitMaxMinutes = 40,

  -- Zeitfenster, in dem der Kunde bedient werden muss (Minuten).
  -- Danach verschwindet er und es gibt Minuspunkte auf den Ruf.
  expireMinutes = 10,

  targetDistance = 2.0, -- ab welcher Entfernung ox_target den Kunden anbietet
  sellRadius = 25.0,    -- Server-Check: max. Entfernung zum Kunden beim Verkauf

  -- NPC-Kunde
  ped = {
    -- Moegliche Ped-Modelle (pro Kunde wird eins zufaellig gewaehlt)
    models = {
      "a_m_y_stbla_02",
      "a_m_y_stlat_01",
      "a_m_m_skater_01",
      "a_m_y_soucent_02",
      "a_f_y_vinewood_02",
      "a_m_y_downtown_01",
      "a_m_y_genstreet_01",
      "a_f_y_soucent_02",
    },
    scenario = "WORLD_HUMAN_STAND_MOBILE", -- Idle-Animation (am Handy stehen)
    spawnDistance = 150.0,                 -- ab dieser Entfernung wird der NPC clientseitig gespawnt
    lingerAfterSaleSeconds = 60,           -- so lange bleibt der Kunde nach dem Kauf noch in der Naehe
                                           -- (in dieser Zeit kann die Polizei ihn noch befragen)
  },

  -- Moegliche Kunden-Standorte (pro Auftrag wird einer zufaellig gewaehlt,
  -- Standorte mit bereits wartendem Kunden werden gemieden).
  -- w = Blickrichtung (Heading) des NPCs.
  locations = {
    vector4(105.0, -1939.9, 20.8, 320.0),   -- Grove Street
    vector4(462.7, -1730.5, 29.3, 190.0),   -- El Rancho Blvd
    vector4(-121.9, -1731.6, 30.1, 210.0),  -- Carson Ave
    vector4(328.1, -2046.3, 20.9, 300.0),   -- Rancho, Jamestown St
    vector4(-1183.8, -1511.4, 4.4, 125.0),  -- Vespucci Beach
    vector4(-1084.9, -1671.9, 4.6, 40.0),   -- Vespucci Canals
    vector4(1207.0, -1275.6, 35.2, 90.0),   -- El Burro Heights
    vector4(896.9, -621.8, 58.4, 100.0),    -- Mirror Park
    vector4(84.3, -132.4, 54.8, 340.0),     -- Downtown Vinewood
    vector4(-556.0, 286.5, 82.2, 175.0),    -- Rockford Hills
    vector4(1961.1, 3742.5, 32.3, 300.0),   -- Sandy Shores
    vector4(1698.9, 4924.5, 42.1, 145.0),   -- Grapeseed
    vector4(-278.5, 6230.9, 31.5, 225.0),   -- Paleto Bay
  },

  -- Was die Kunden kaufen wollen (pro Auftrag wird ein Item + Menge gewuerfelt)
  -- name      = Item-Name im Inventar (tgiann-inventory) - MUSS existieren!
  -- label     = Anzeigename in der App
  -- price     = Preis pro Stueck (wird mit dem priceMultiplier des Ruf-Levels multipliziert)
  -- minAmount = kleinste Menge, die ein Kunde anfragt
  -- maxAmount = groesste Menge, die ein Kunde anfragt
  items = {
    { name = "weed",         label = "Gras",         price = 120, minAmount = 1, maxAmount = 5 },
    { name = "coke",         label = "Koks",         price = 350, minAmount = 1, maxAmount = 3 },
    { name = "meth",         label = "Meth",         price = 280, minAmount = 1, maxAmount = 3 },
    { name = "opium",        label = "Opium",        price = 200, minAmount = 1, maxAmount = 4 },
  },

  -- Reputation
  reputation = {
    start      = 10,  -- Startpunkte fuer neue Dealer
    min        = 0,
    max        = 100,
    perSale    = 2,   -- Pluspunkte pro erfolgreichem Verkauf
    perExpired = 5,   -- Minuspunkte, wenn der Kunde zu lange warten musste
    perAborted = 3,   -- Minuspunkte, wenn man mit wartendem Kunden den Dienst beendet

    -- Level von unten nach oben (minRep = ab so vielen Punkten gilt das Level)
    -- waitMultiplier  = streckt/verkuerzt die Wartezeit auf Kunden
    -- priceMultiplier = Preisbonus/-abzug auf die Item-Preise
    levels = {
      { minRep = 0,  label = "Unbekannt", waitMultiplier = 1.6,  priceMultiplier = 0.9 },
      { minRep = 15, label = "Laeufer",   waitMultiplier = 1.3,  priceMultiplier = 1.0 },
      { minRep = 35, label = "Dealer",    waitMultiplier = 1.0,  priceMultiplier = 1.1 },
      { minRep = 60, label = "Plug",      waitMultiplier = 0.8,  priceMultiplier = 1.2 },
      { minRep = 85, label = "Kingpin",   waitMultiplier = 0.65, priceMultiplier = 1.35 },
    },
  },

  -- Polizei-Befragung (Memory-Minispiel)
  police = {
    jobs = { "police" }, -- Jobs, die Kunden befragen duerfen

    memory = {
      pairs = 8,        -- Anzahl Kartenpaare (max. 12)
      timeSeconds = 40, -- Zeitlimit fuers Minispiel
    },

    -- Was gibt es bei erfolgreichem Minispiel? (Gewichte, muessen nicht 100 ergeben)
    rewards = {
      digits = 40, -- einige Stellen der Telefonnummer des Dealers
      item   = 25, -- was der Kunde kaufen wollte
      none   = 35, -- nichts Verwertbares
    },

    -- Wie viele Ziffern der Telefonnummer werden aufgedeckt (zufaellig in dem Bereich)
    digitsMin = 2,
    digitsMax = 4,
  },
}
