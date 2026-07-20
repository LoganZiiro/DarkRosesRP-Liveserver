-- ============================================================
-- Homelands Phone (V2) - Alte Tabellen loeschen (Cleanup)
-- ============================================================
-- Dieses Skript raeumt die Datenbank fuer eine cleane Neuinstallation
-- des aktuellen Handys (Resource `phone`, [xxTesten]) auf.
--
-- REIHENFOLGE fuer eine cleane Neuinstallation:
--   1) DIESE Datei                          ausfuehren  (loeschen)
--   2) Danach 2_handy_komplett_install.sql  ausfuehren  (neu anlegen)
--
-- !!! WARNUNG !!!
-- Teil B loescht ALLE aktuellen Handy-Daten der Spieler (Kontakte,
-- SMS, Anruflisten, Guthaben, Social-Media-Accounts, Notizen usw.).
-- Wenn du die Spielerdaten BEHALTEN und nur den alten Muell entfernen
-- willst: nur Teil A + Teil C ausfuehren und Teil B auskommentiert lassen.
--
-- BEWUSST NICHT ANGEFASST:
--   Die `phone_*`-Tabellen (phone_calls, phone_contacts, phone_messages,
--   phone_settings, phone_players, phone_recents, ...) gehoeren zu den
--   anderen Handy-Resources `Homelands_Phone` (V1) und `DarkRoses_Phone`.
--   Beide sind in der server.cfg deaktiviert, ihre Tabellen bleiben aber
--   unberuehrt, falls noch Altdaten gebraucht werden. Diese werden hier
--   NICHT geloescht.
-- ============================================================

SET @OLD_FOREIGN_KEY_CHECKS = @@FOREIGN_KEY_CHECKS;
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
-- TEIL A: Alte/abgeloeste Reste des V2-Handys
--          (werden von der neuen Install-SQL NICHT mehr angelegt)
-- ============================================================

-- Instagram-App -> wurde durch "Spotlight" ersetzt
DROP TABLE IF EXISTS `homelands_instagram_story_views`;
DROP TABLE IF EXISTS `homelands_instagram_stories`;
DROP TABLE IF EXISTS `homelands_instagram_comment_likes`;
DROP TABLE IF EXISTS `homelands_instagram_comments`;
DROP TABLE IF EXISTS `homelands_instagram_likes`;
DROP TABLE IF EXISTS `homelands_instagram_posts`;
DROP TABLE IF EXISTS `homelands_instagram_blocks`;
DROP TABLE IF EXISTS `homelands_instagram_follows`;
DROP TABLE IF EXISTS `homelands_instagram_user_accounts`;
DROP TABLE IF EXISTS `homelands_instagram_accounts`;

-- Sonstige tote V2-Tabellen (werden vom aktuellen Code nicht mehr genutzt)
DROP TABLE IF EXISTS `homelands_statistics`;
DROP TABLE IF EXISTS `homelands_tor_accounts`;

-- ============================================================
-- TEIL B: Aktuelle V2-Tabellen  (nur fuer die CLEANE NEUINSTALLATION!)
--          -> loescht alle Spielerdaten des Handys.
--          Zum reinen Aufraeumen (Daten behalten) diesen Block
--          komplett auskommentieren.
-- ============================================================

-- --- Basis / Handy ------------------------------------------
DROP TABLE IF EXISTS `homelands_phone_note_shares`;
DROP TABLE IF EXISTS `homelands_phone_notes`;
DROP TABLE IF EXISTS `homelands_phone_layouts`;
DROP TABLE IF EXISTS `homelands_phone_groups`;
DROP TABLE IF EXISTS `homelands_phone_devicenames`;
DROP TABLE IF EXISTS `homelands_phone_sims`;
DROP TABLE IF EXISTS `homelands_phone_balances`;
DROP TABLE IF EXISTS `homelands_phone_settings`;
DROP TABLE IF EXISTS `homelands_phone_accounts`;
DROP TABLE IF EXISTS `homelands_payphones`;
DROP TABLE IF EXISTS `homelands_phones`;
DROP TABLE IF EXISTS `homelands_phone_news`;

-- --- Weazel News App ------------------------------------------
DROP TABLE IF EXISTS `homelands_weazelnews_comments`;
DROP TABLE IF EXISTS `homelands_weazelnews_articles`;

-- --- Twitter-App --------------------------------------------
DROP TABLE IF EXISTS `homelands_twitter_likes`;
DROP TABLE IF EXISTS `homelands_twitter_follows`;
DROP TABLE IF EXISTS `homelands_twitter_blocks`;
DROP TABLE IF EXISTS `homelands_twitter_tweets`;
DROP TABLE IF EXISTS `homelands_twitter_user_accounts`;
DROP TABLE IF EXISTS `homelands_twitter_accounts`;

-- --- Spotlight-App ------------------------------------------
DROP TABLE IF EXISTS `homelands_spotlight_story_views`;
DROP TABLE IF EXISTS `homelands_spotlight_stories`;
DROP TABLE IF EXISTS `homelands_spotlight_comment_likes`;
DROP TABLE IF EXISTS `homelands_spotlight_comments`;
DROP TABLE IF EXISTS `homelands_spotlight_likes`;
DROP TABLE IF EXISTS `homelands_spotlight_posts`;
DROP TABLE IF EXISTS `homelands_spotlight_blocks`;
DROP TABLE IF EXISTS `homelands_spotlight_follows`;
DROP TABLE IF EXISTS `homelands_spotlight_user_accounts`;
DROP TABLE IF EXISTS `homelands_spotlight_accounts`;

-- --- Threadly-App -------------------------------------------
DROP TABLE IF EXISTS `homelands_threadly_blocks`;
DROP TABLE IF EXISTS `homelands_threadly_follows`;
DROP TABLE IF EXISTS `homelands_threadly_likes`;
DROP TABLE IF EXISTS `homelands_threadly_posts`;
DROP TABLE IF EXISTS `homelands_threadly_user_accounts`;
DROP TABLE IF EXISTS `homelands_threadly_accounts`;

-- --- Lovely-App (Dating) ------------------------------------
DROP TABLE IF EXISTS `homelands_lovely_messages`;
DROP TABLE IF EXISTS `homelands_lovely_matches`;
DROP TABLE IF EXISTS `homelands_lovely_swipes`;
DROP TABLE IF EXISTS `homelands_lovely_profiles`;

-- --- Need it ? (Kleinanzeigen) ------------------------------
DROP TABLE IF EXISTS `needit_messages`;
DROP TABLE IF EXISTS `needit_conversations`;
DROP TABLE IF EXISTS `needit_bids`;
DROP TABLE IF EXISTS `needit_listings`;
DROP TABLE IF EXISTS `needit_wallet_log`;
DROP TABLE IF EXISTS `needit_wallet`;

-- --- App Store ----------------------------------------------
DROP TABLE IF EXISTS `homelands_appstore_reviews`;
DROP TABLE IF EXISTS `homelands_appstore_purchases`;

-- --- Spiele (Highscores) ------------------------------------
DROP TABLE IF EXISTS `homelands_guessit_scores`;
DROP TABLE IF EXISTS `homelands_sneaky_scores`;
DROP TABLE IF EXISTS `homelands_stack_scores`;

-- --- Geheime Apps (#06#) ------------------------------------
DROP TABLE IF EXISTS `homelands_crypto_transactions`;
DROP TABLE IF EXISTS `homelands_crypto_wallets`;
DROP TABLE IF EXISTS `homelands_blackmarket_orders`;
DROP TABLE IF EXISTS `homelands_plug_orders`;
DROP TABLE IF EXISTS `homelands_plug_dealers`;
DROP TABLE IF EXISTS `homelands_null_messages`;
DROP TABLE IF EXISTS `homelands_null_members`;
DROP TABLE IF EXISTS `homelands_null_groups`;
DROP TABLE IF EXISTS `homelands_null_users`;

-- ============================================================
-- TEIL C: Verwaiste Standalone-Twitter-Tabellen
--          (camelCase-Schema, von keiner Handy-Resource genutzt)
-- ============================================================
DROP TABLE IF EXISTS `twitter_likes`;
DROP TABLE IF EXISTS `twitter_tweets`;
DROP TABLE IF EXISTS `twitter_accounts`;

SET FOREIGN_KEY_CHECKS = @OLD_FOREIGN_KEY_CHECKS;

-- ============================================================
-- Fertig. Danach 2_handy_komplett_install.sql ausfuehren.
-- ============================================================
