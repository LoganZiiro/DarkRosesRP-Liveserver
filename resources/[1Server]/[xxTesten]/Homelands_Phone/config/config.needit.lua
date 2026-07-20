-- Need it ? - Kleinanzeigen App
--
-- Handelspunkte: Nur dort koennen Direktverkaeufe und Auktionen erstellt
-- werden (Items/Fahrzeug werden eingezogen) und nur dort wird die Ware
-- abgeholt bzw. zurueckgeholt. Reine Anzeigen gehen von ueberall.
Config.NeedIt = {
  enabled = true,

  -- Handelspunkte (beliebig erweiterbar)
  -- coords       = Punkt fuer Abgabe/Abholung (Marker)
  -- vehicleSpawn = Spawnpunkt fuer Fahrzeuge (x, y, z, heading)
  points = {
    {
      label = "Need it ? Station Legion Square",
      coords = vector3(215.8, -810.1, 30.7),
      vehicleSpawn = vector4(228.5, -800.3, 30.6, 160.0),
    },
    {
      label = "Need it ? Station Sandy Shores",
      coords = vector3(1961.5, 3740.5, 32.3),
      vehicleSpawn = vector4(1968.5, 3746.5, 32.2, 210.0),
    },
  },

  radius = 12.0,   -- Umkreis in Metern um den Punkt, in dem Erstellen/Abholen erlaubt ist

  blip = {
    enabled = true,
    sprite = 616,  -- Handschlag
    color = 2,     -- gruen
    scale = 0.8,
    label = "Need it ? Handelspunkt",
  },

  marker = {
    enabled = true,
    type = 1,      -- Zylinder
    size = vector3(2.0, 2.0, 0.8),
    color = { r = 16, g = 185, b = 129, a = 120 }, -- Need it ? Gruen
    drawDistance = 40.0,
  },

  -- Verkauf
  saleFeePercent = 5,        -- Verkaufsprovision in % (0 = keine Gebuehr)
  minPrice = 1,              -- Mindestpreis / Mindeststartgebot
  maxPrice = 10000000,       -- Maximalpreis
  maxActiveListings = 6,     -- maximale aktive Anzeigen pro Spieler
  maxItemsPerListing = 5,    -- maximale verschiedene Items pro Anzeige

  -- Auktionen
  auction = {
    durations = { 15, 30, 60, 180, 360, 720, 1440 }, -- waehlbare Laufzeiten in Minuten
    antiSnipeSeconds = 60,   -- Gebot in der letzten Minute -> Countdown zurueck auf 60s
    minRaise = 10,           -- Mindesterhoehung pro Gebot
  },

  -- Kategorien (id wird gespeichert, label/icon zeigt die App an)
  categories = {
    { id = "fahrzeuge",  label = "Fahrzeuge" },
    { id = "elektronik", label = "Elektronik" },
    { id = "kleidung",   label = "Kleidung" },
    { id = "werkzeug",   label = "Werkzeug" },
    { id = "schmuck",    label = "Schmuck" },
    { id = "material",   label = "Material" },
    { id = "essen",      label = "Essen & Trinken" },
    { id = "sonstiges",  label = "Sonstiges" },
  },

  -- Items, die nicht verkauft werden duerfen
  blockedItems = {
    "money",
    "black_money",
  },
}
