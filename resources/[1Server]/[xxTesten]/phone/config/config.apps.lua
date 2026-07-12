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
    name = "Phone",
    default = true
  },
  {
    id = "contacts",
    name = "Contacts",
    default = true
  },
  {
    id = "messages",
    name = "Messages",
    default = true
  },
  {
    id = "settings",
    name = "Settings",
    default = true
  },
  {
    id = "camera",
    name = "Camera",
    default = true
  },
  {
    id = "gallery",
    name = "Gallery",
    default = true
  },
  {
    id = "appstore",
    name = "App Store",
    default = false,
    category = "app",
    price = 0,
    publisher = "cOS",
    description = "Der offizielle Store für dein Handy. Lade Apps und Spiele, kaufe Premium-Apps mit deinem Guthaben und bewerte deine Favoriten.",
  },
  {
    id = "mail",
    name = "Mail",
    default = false,
    category = "app",
    price = 0,
    publisher = "cOS",
    description = "Behalte dein Postfach im Blick. Empfange und verwalte E-Mails direkt auf deinem Handy.",
  },
  {
    id = "notes",
    name = "Notes",
    default = true,
  },
  {
    id = "calculator",
    name = "Calculator",
    default = true,
  },

  -- None Default Apps
  {
    id = "twitter",
    name = "Twitter",
    default = false,
    category = "app",
    price = 0,
    publisher = "Twitter Inc.",
    description = "Was gibt's Neues in Los Santos? Folge den heißesten Themen, teile deine Gedanken und bleib immer auf dem Laufenden.",
  },
  {
    id = "instagram",
    name = "Instagram",
    default = false,
    category = "app",
    price = 0,
    publisher = "Meta",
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
    price = 0,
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
    id = "stack",
    name = "Stack",
    default = false,
    category = "game",
    price = 0,
    publisher = "cOS Games",
    description = "Stapel die Kreise so hoch wie möglich! Klicke im richtigen Moment – der Überstand wird abgeschnitten und dein Kreis wird immer kleiner. Perfekte Treffer bringen ihn zurück. Miss dich im Leaderboard mit ganz Los Santos!",
  },
  {
    id = "sneaky",
    name = "Sneaky",
    default = false,
    category = "game",
    price = 0,
    publisher = "cOS Games",
    description = "Der Klassiker mit Biss! Steuere deine Schlange, sammle Futter und werde immer länger. Vorsicht vor den Kreissägeblättern – ein Treffer bedeutet Game Over. Miss dich im Leaderboard mit ganz Los Santos!",
  },
  {
    id = "guessit",
    name = "Guess it ?",
    default = false,
    category = "game",
    price = 0,
    publisher = "cOS Games",
    description = "Errate das geheime Wort mit 5 Buchstaben in nur sechs Versuchen! Grün bedeutet richtiger Buchstabe am richtigen Platz, Gelb bedeutet richtiger Buchstabe am falschen Platz. Je weniger Versuche, desto mehr Punkte – miss dich im Leaderboard mit ganz Los Santos!",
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
