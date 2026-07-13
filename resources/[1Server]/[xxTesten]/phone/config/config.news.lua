-- News-App Konfiguration
--
-- Die News-App kann JEDER Spieler oeffnen und lesen. Nur die hier hinterlegten
-- Jobs (ab dem angegebenen Dienstgrad/Range) duerfen Beitraege schreiben,
-- bearbeiten oder loeschen. Beitraege sind entweder normale News oder
-- Warnungen -- eine Warnung schickt beim Veroeffentlichen (optional) allen
-- eingeschalteten Handys eine Benachrichtigung.
Config.News = {
  enabled = true,

  -- Wer darf News/Warnungen schreiben, bearbeiten und loeschen?
  --   job      = ESX/QB Job-Name
  --   minGrade = minimaler Dienstgrad/Range (0 = jeder Rang des Jobs darf)
  --   label    = Anzeigename der Redaktion (erscheint als Quelle/Autor)
  --   color    = Akzentfarbe des Beitrags (blue|red|amber|emerald|violet|sky|rose|zinc)
  editors = {
    { job = "government", minGrade = 0, label = "Regierung Los Santos", color = "blue" },
    { job = "police",     minGrade = 3, label = "Los Santos Police Dept.", color = "sky" },
    { job = "ambulance",  minGrade = 4, label = "Medical Center", color = "rose" },
    { job = "doj",        minGrade = 0, label = "Justizministerium", color = "violet" },
  },

  -- Kategorien fuer normale News-Beitraege (id muss eindeutig sein)
  categories = {
    { id = "general",  label = "Allgemein" },
    { id = "politics", label = "Politik" },
    { id = "economy",  label = "Wirtschaft" },
    { id = "event",    label = "Event" },
    { id = "traffic",  label = "Verkehr" },
  },

  -- Warnungen: eigene Beitragsart mit Dringlichkeitsstufe.
  warning = {
    notifyAll = true, -- true = beim Veroeffentlichen bekommen alle Spieler eine Benachrichtigung
    levels = {
      { id = "info",     label = "Hinweis" },
      { id = "warning",  label = "Warnung" },
      { id = "critical", label = "Katastrophe" },
    },
  },

  maxArticles = 150, -- aelteste Beitraege werden beim Ueberschreiten automatisch entfernt (0 = unbegrenzt)
}
