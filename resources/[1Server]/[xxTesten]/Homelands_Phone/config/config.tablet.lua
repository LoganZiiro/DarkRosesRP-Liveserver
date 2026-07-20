-- Tablet
--
-- Das Tablet nutzt dieselbe Ober­flaeche wie das Handy, nur groesser
-- (eigener Rahmen, eigenes Homescreen-Layout, eigene Position/Groesse).
-- Telefonie-Apps (Anrufe/SMS/Kontakte/Voicemail) gibt es auf dem Tablet
-- nicht — alle anderen Apps (Spiele, Threadly, Lovely, ...) schon.
--
-- WICHTIG: 2_handy_komplett_install.sql importieren (Layout-Tabelle bekommt
-- eine device-Spalte). Das Item aus Config.Tablet.item muss im Inventar
-- existieren, wenn requireItem = true.
Config.Tablet = {
  enabled = true,

  command = "tablet",          -- Chat-Befehl /tablet + Keybind-Name
  openKey = "",                -- Standard-Taste (GTA-Keybind, "" = keine — in den GTA-Einstellungen belegbar)

  requireItem = true,          -- true = Spieler braucht das Item im Inventar
  item = "tablet",             -- Item-Name (auch als benutzbares Item registriert)

  model = "prop_cs_tablet",    -- Prop, das der Spieler in der Hand haelt

  defaultScale = 1.2,          -- Standard-Groesse des Tablet-UI (aenderbar in Einstellungen -> Position)

  -- Apps, die es auf dem Tablet NICHT gibt (Telefonie/SIM-gebunden)
  excludedApps = { "phone", "contacts", "messages", "voicemail" },
}
