-- Schwarzmarkt (geheime App, erreichbar ueber #06# im Waehlfeld)
--
-- Bezahlt wird ausschliesslich mit der Krypto-Waehrung aus der Wallet-App
-- (config.wallet.lua) - KEIN Bargeld!
--
-- Ablauf: Bestellen -> zufaellige Lieferzeit (siehe deliveryMin/MaxMinutes)
-- -> Standort kommt als Benachrichtigung -> grosse Kiste steht am Drop-Punkt
-- -> Kiste mit ox_target oeffnen -> Items landen im Inventar.
Config.Blackmarket = {
  enabled = true,

  -- Lieferzeit: zufaellig zwischen min und max (in Minuten)
  deliveryMinMinutes = 120, -- 2 Stunden
  deliveryMaxMinutes = 240, -- 4 Stunden

  maxActiveOrders = 3, -- maximale offene Bestellungen pro Spieler

  -- Kiste am Drop-Punkt
  crateModel = "prop_mil_crate_01", -- grosse Militaerkiste
  targetDistance = 2.5,  -- ab welcher Entfernung ox_target die Kiste anbietet
  collectRadius = 20.0,  -- Server-Check: max. Entfernung zur Kiste beim Oeffnen

  -- Moegliche Drop-Standorte (pro Bestellung wird einer zufaellig gewaehlt).
  -- z sollte ungefaehr Bodenhoehe sein, die Kiste wird automatisch auf den
  -- Boden gesetzt. w = Ausrichtung der Kiste (Heading).
  dropLocations = {
    vector4(1731.9, 3306.5, 41.2, 195.0),   -- Sandy Shores, Flugfeld-Rand
    vector4(-1571.3, 4478.5, 19.6, 90.0),   -- Raton Canyon, Flussufer
    vector4(1560.7, -2178.9, 77.7, 300.0),  -- El Burro Heights, Oelfeld
    vector4(2354.0, 1830.3, 101.2, 45.0),   -- Senora Desert, Windpark
    vector4(179.0, -2841.5, 5.0, 90.0),     -- Elysian Island, Docks
    vector4(-560.0, 5253.9, 70.5, 180.0),   -- Chiliad Wald, Paleto
  },

  -- Kategorien (id wird bei den Items eingetragen, label zeigt die App an)
  categories = {
    { id = "waffen",     label = "Waffen" },
    { id = "munition",   label = "Munition" },
    { id = "werkzeug",   label = "Werkzeug" },
    { id = "elektronik", label = "Elektronik" },
    { id = "sonstiges",  label = "Sonstiges" },
  },

  -- Angebot
  -- name      = Item-Name im Inventar (tgiann-inventory) - MUSS existieren!
  -- label     = Anzeigename in der App
  -- price     = Preis in Coins (siehe config.wallet.lua, 1 Coin = coinPrice $)
  -- category  = Kategorie-id von oben
  -- maxAmount = maximale Stueckzahl pro Bestellung (Standard: 5)
  -- description = optionaler Beschreibungstext in der App
  items = {
    { name = "lockpick", label = "Dietrich", price = 0.05, category = "werkzeug", maxAmount = 10, description = "Oeffnet so manche Tuer." },
    { name = "radio", label = "Funkgeraet", price = 0.1, category = "elektronik", maxAmount = 5, description = "Verschluesselte Frequenzen." },
    { name = "weapon_knife", label = "Messer", price = 0.5, category = "waffen", maxAmount = 1 },
    { name = "weapon_pistol", label = "Pistole", price = 1.5, category = "waffen", maxAmount = 1, description = "Seriennummer entfernt." },
    { name = "clip", label = "Magazin", price = 0.2, category = "munition", maxAmount = 10 },
  },
}
