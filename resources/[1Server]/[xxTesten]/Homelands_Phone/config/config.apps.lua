-- App-Konfiguration
--
-- Felder fuer Apps im App Store (default = false):
--   category    = "app" oder "game"  -> Tab "Apps" / "Spiele" im Store
--   price       = 0 oder Betrag      -> 0 = kostenlos, sonst einmaliger Kauf vom Handy-Guthaben
--   publisher   = Anbieter-Name (Anzeige auf der Detailseite)
--   description = Beschreibung auf der Detailseite
--   featured    = true               -> wird oben im Store als Banner hervorgehoben
Config.Apps = {
  {
    id = "phone",
    name = "Handy",
    default = true
  },
  {
    id = "contacts",
    name = "Kontakte",
    default = true
  },
  {
    id = "messages",
    name = "Nachrichten",
    default = true
  },
  {
    id = "settings",
    name = "Einstellungen",
    default = true
  },
  {
    id = "camera",
    name = "Kamera",
    default = true
  },
  {
    id = "gallery",
    name = "Galerie",
    default = true
  },
  {
    id = "appstore",
    name = "App Store",
    default = true
  },
  {
    id = "mail",
    name = "Mail",
    default = false,
    category = "app",
    price = 0,
    publisher = "QuantumOS",
    description = "Behalte dein Postfach im Blick. Empfange und verwalte E-Mails direkt auf deinem Handy.",
  },
  {
    id = "notes",
    name = "Notizen",
    default = true,
  },
  {
    id = "news",
    name = "Meldungen",
    default = true,
  },
  {
    id = "calculator",
    name = "Taschenrechner",
    default = true,
  },
  {
    id = "business",
    name = "Unternehmen",
    default = true,
  },

  -- None Default Apps
  {
    id = "spotlight",
    name = "Spotlight",
    default = false,
    category = "app",
    price = 0,
    publisher = "Spotlight Media",
    description = "Teile deine schönsten Momente mit Fotos und Stories. Folge Freunden und entdecke, was in der Stadt passiert.",
  },
  {
    id = "threadly",
    name = "Threadly",
    default = false,
    category = "app",
    price = 0,
    publisher = "Threadly Labs",
    description = "Die neue Art zu diskutieren: Erstelle Threads, tausche dich aus und finde Communities zu deinen Themen.",
  },
  {
    id = "lovely",
    name = "Lovely",
    default = false,
    category = "app",
    price = 5,
    featured = true,
    publisher = "Lovely GmbH",
    description = "Finde deinen Match in Los Santos! Swipe dich durch Profile, verteile Likes und lerne neue Leute aus der Stadt kennen.",
  },
  {
    id = "voicemail",
    name = "Voicemail",
    default = true,
  },
  {
    id = "weazelnews",
    name = "Weazel News",
    default = false,
    category = "app",
    price = 0,
    publisher = "Weazel News",
    description = "Los Santos' führender Nachrichtensender. Eilmeldungen, Politik, Alltag und Unterhaltung direkt aus der Stadt. Verfasse eigene Artikel im Baukasten-Editor und diskutiere mit in den Kommentaren.",
  },
  {
    id = "stack",
    name = "Stack",
    default = false,
    category = "game",
    price = 0,
    publisher = "QuantumOS Games",
    description = "Stapel die Kreise so hoch wie möglich! Klicke im richtigen Moment – der Überstand wird abgeschnitten und dein Kreis wird immer kleiner. Perfekte Treffer bringen ihn zurück. Miss dich in der Bestenliste mit ganz Los Santos!",
  },
  {
    id = "sneaky",
    name = "Sneaky",
    default = false,
    category = "game",
    price = 0,
    publisher = "QuantumOS Games",
    description = "Der Klassiker mit Biss! Steuere deine Schlange, sammle Futter und werde immer länger. Vorsicht vor den Kreissägeblättern – ein Treffer beendet das Spiel. Miss dich in der Bestenliste mit ganz Los Santos!",
  },
  {
    id = "guessit",
    name = "Guess it ?",
    default = false,
    category = "game",
    price = 0,
    publisher = "QuantumOS Games",
    description = "Errate das geheime Wort mit 5 Buchstaben in nur sechs Versuchen! Grün bedeutet richtiger Buchstabe am richtigen Platz, Gelb bedeutet richtiger Buchstabe am falschen Platz. Je weniger Versuche, desto mehr Punkte – miss dich in der Bestenliste mit ganz Los Santos!",
  },
  {
    id = "needit",
    name = "Need it ?",
    default = false,
    category = "app",
    price = 0,
    featured = true,
    publisher = "Need it Inc.",
    description = "Der Marktplatz von Los Santos! Erstelle Anzeigen, verkaufe Items und Fahrzeuge direkt über die Handelspunkte oder starte Auktionen. Verhandle per Preisvorschlag, biete bei Auktionen mit und zahle deine Verkaufserlöse jederzeit auf dein Konto aus.",
  },
}
