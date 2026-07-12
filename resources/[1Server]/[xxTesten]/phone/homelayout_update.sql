-- Homescreen-Layout SQL (App-Reihenfolge + Ordner)
-- Diese Datei erstellt die Tabelle fuer das anpassbare Homescreen-Layout.
-- Einfach einmalig in der Datenbank ausfuehren.

CREATE TABLE IF NOT EXISTS `homelands_phone_layouts` (
  `identifier` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `layout` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Long-Press (gedrueckt halten) auf eine App = Bearbeitungsmodus (Apps wackeln)
-- Apps per Drag & Drop auf dem Homescreen umsortieren (auch ueber Seiten hinweg)
-- App auf eine andere App ziehen = Ordner wird erstellt
-- App auf einen Ordner ziehen = App wird in den Ordner gelegt
-- Ordner oeffnen: Name aendern (im Bearbeitungsmodus), Apps per "-" wieder herausnehmen
-- Layout wird pro Charakter in dieser Tabelle gespeichert
