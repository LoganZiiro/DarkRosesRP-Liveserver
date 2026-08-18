-- ============================================================
-- Homelands Phone - Update auf Version 1.0.3
-- ============================================================
-- Nur fuer bestehende Installationen (Update von 1.0.2). Bei einer
-- kompletten Neuinstallation reicht 2_handy_komplett_install.sql,
-- die Spalten sind dort bereits enthalten.
--
-- Fuegt die neue Einstellung "Benachrichtigung bei neuen Beitraegen"
-- fuer Threadly und Spotlight hinzu (Standard: an).

ALTER TABLE `homelands_threadly_accounts`
  ADD COLUMN `notify_new_posts` tinyint(1) DEFAULT 1;

ALTER TABLE `homelands_spotlight_accounts`
  ADD COLUMN `notify_new_posts` tinyint(1) DEFAULT 1;
