-- Business App Konfiguration
--
-- Die Business-App listet alle Gewerbe und Fraktionen der Stadt. Jeder Spieler
-- kann die App oeffnen, Firmenprofile ansehen, News lesen und Bewertungen
-- schreiben. Mitarbeiter (per Job erkannt) koennen die Leitstelle ihrer Firma
-- besetzen, News posten und die Oeffnungszeiten anpassen.
--
-- Leitstelle: Besetzt ein Mitarbeiter die Leitstelle, sehen alle Spieler in
-- der App einen gruenen "Leitstelle besetzt"-Status. Ist zusaetzlich die
-- Anruf-Umleitung aktiv, klingeln Anrufe auf die Firmen-Nummer (Standard-
-- Kontakt) direkt beim Leitstellen-Mitarbeiter.
Config.Business = {
  enabled = true,

  -- Kategorien fuer die Uebersicht (id muss eindeutig sein)
  categories = {
    { id = "fraktion", label = "Fraktionen" },
    { id = "gewerbe", label = "Gewerbe" },
    { id = "kanzlei", label = "Kanzleien" },
  },

  -- Gewerbe & Fraktionen
  --   id             = eindeutige ID (klein, ohne Leerzeichen)
  --   job            = ESX/QB Job-Name (darueber werden Mitarbeiter erkannt)
  --   label          = Anzeigename
  --   category       = Kategorie-ID von oben
  --   color          = Akzentfarbe (blue|sky|red|rose|amber|emerald|violet|zinc)
  --   description    = Kurzbeschreibung auf der Detailseite
  --   number         = Telefonnummer der Firma. Traegt man hier die Nummer eines
  --                    Standard-Kontakts ein (Config.DefaultContacts, z.B. "police"),
  --                    werden Anrufe darauf bei besetzter Leitstelle umgeleitet.
  --   email          = oeffentliche E-Mail-Adresse (nur Anzeige)
  --   address        = Adresse (nur Anzeige)
  --   logo           = optionales Logo (Bild-URL); ohne Logo wird ein farbiger
  --                    Buchstaben-Avatar angezeigt
  --   listEmployees  = true -> ALLE Mitarbeiter des Jobs werden automatisch mit
  --                    Name, Telefonnummer und E-Mail-Adresse aufgelistet
  --                    (gut fuer Kanzleien oder Versicherungen)
  --   minGradeDuty   = ab diesem Dienstgrad darf die Leitstelle besetzt werden (0 = jeder)
  --   minGradeManage = ab diesem Dienstgrad duerfen News gepostet und
  --                    Oeffnungszeiten angepasst werden
  --   dispatchLabel  = Bezeichnung der Leitstelle (Anzeige in der App)
  businesses = {
    {
      id = "police",
      job = "police",
      label = "Police Department",
      category = "fraktion",
      color = "blue",
      description = "Das Police Department von Los Santos. Wir sind rund um die Uhr für eure Sicherheit im Einsatz.",
      number = "police",
      email = "leitstelle@police.ls",
      address = "Mission Row, Los Santos",
      listEmployees = false,
      minGradeDuty = 0,
      minGradeManage = 2,
      dispatchLabel = "Leitstelle",
    },
    {
      id = "medic",
      job = "medic",
      label = "Medical Department",
      category = "fraktion",
      color = "red",
      description = "Das Medical Department kümmert sich um alle medizinischen Notfälle in Los Santos.",
      number = "medic",
      email = "leitstelle@medic.ls",
      address = "Pillbox Hill Medical Center",
      listEmployees = false,
      minGradeDuty = 0,
      minGradeManage = 2,
      dispatchLabel = "Leitstelle",
    },
    -- Beispiel Kanzlei mit automatischer Mitarbeiter-Liste:
    -- {
    --   id = "kanzlei_smith",
    --   job = "lawyer",
    --   label = "Kanzlei Smith & Partner",
    --   category = "kanzlei",
    --   color = "amber",
    --   description = "Ihre Kanzlei für Straf- und Zivilrecht in Los Santos.",
    --   email = "info@smith-partner.ls",
    --   address = "Pacific Bluffs, Los Santos",
    --   listEmployees = true,
    --   minGradeDuty = 0,
    --   minGradeManage = 1,
    --   dispatchLabel = "Kanzlei-Zentrale",
    -- },
  },

  -- News/Blog
  maxPostsPerBusiness = 50, -- aelteste Beitraege werden beim Ueberschreiten entfernt (0 = unbegrenzt)

  -- Bewertungen
  reviews = {
    enabled = true,
    employeesCanReview = false, -- duerfen Mitarbeiter die eigene Firma bewerten?
    maxLength = 500,
  },

  -- Anruf-Umleitung: Anrufe auf die Firmen-Nummer (Standard-Kontakt) klingeln
  -- bei besetzter Leitstelle direkt beim Leitstellen-Mitarbeiter. Sind mehrere
  -- Mitarbeiter in der Leitstelle, bekommt der erste freie den Anruf.
  -- Ist die Leitstelle nicht besetzt, greift das normale Verhalten (Mailbox).
  callRouting = {
    enabled = true,
  },

  -- EmergencyDispatch-Integration
  -- (https://docs.loverp-scripts.de/love-rp-de/emergencydispatch/home)
  -- Ist enabled = true, gehen Anrufe auf die unten gelisteten Standard-Kontakte
  -- NICHT mehr in die Business-App, sondern direkt an das EmergencyDispatch-Script.
  emergencyDispatch = {
    enabled = false,
    openTablet = true,  -- Notruf-Tablet beim Anrufer oeffnen (emergencydispatch:tablet:open)
    createCall = false, -- zusaetzlich sofort einen Notruf mit Position absetzen (emergencydispatch:emergencycall:new)
    message = "Telefonischer Notruf von %s", -- Meldungstext (%s = Handynummer des Anrufers)
    contacts = {
      -- [Standard-Kontakt-Nummer] = EmergencyDispatch-Jobname
      ["police"] = "police",
      ["medic"] = "ambulance",
    },
  },
}
