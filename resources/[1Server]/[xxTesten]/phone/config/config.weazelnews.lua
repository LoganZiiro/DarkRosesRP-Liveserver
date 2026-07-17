-- Weazel News App Konfiguration
--
-- Die App kann jeder Spieler mit installierter App oeffnen, veroeffentlichte
-- Artikel lesen und kommentieren. Nur die hier hinterlegten Jobs (ab dem
-- angegebenen Dienstgrad/Range) duerfen Artikel im Baukasten-Editor
-- verfassen, als Entwurf speichern, veroeffentlichen, bearbeiten und loeschen.
Config.WeazelNews = {
  enabled = true,

  -- Wer darf Artikel schreiben, bearbeiten und loeschen?
  --   job      = ESX/QB Job-Name
  --   minGrade = minimaler Dienstgrad/Range (0 = jeder Rang des Jobs darf)
  --   label    = Anzeigename der Redaktion (erscheint als Autor/Quelle)
  --   color    = Akzentfarbe (blue|red|amber|emerald|violet|sky|rose|zinc)
  editors = {
    { job = "weazelnews", minGrade = 0, label = "Weazel News Redaktion", color = "red" },
  },

  -- Kategorien fuer Artikel (id muss eindeutig sein)
  categories = {
    { id = "politik", label = "Politik" },
    { id = "alltag", label = "Alltag" },
    { id = "unterhaltung", label = "Unterhaltung" },
  },

  maxArticles = 200, -- aelteste veroeffentlichte Artikel werden beim Ueberschreiten entfernt (0 = unbegrenzt)
}
