-- News-App SQL
-- Diese Datei EINMALIG in der Datenbank ausfuehren.
--
-- Die Tabelle wird beim Ressourcen-Start ausserdem automatisch angelegt
-- (CREATE TABLE IF NOT EXISTS in apps/news/sv_news.lua). Dieser Import ist die
-- manuelle/idempotente Variante fuer bestehende Installationen.

CREATE TABLE IF NOT EXISTS `homelands_phone_news` (
  `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'news',
  `category` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `level` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `body` longtext COLLATE utf8mb4_unicode_ci,
  `image` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pinned` tinyint(1) NOT NULL DEFAULT 0,
  `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_job` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_label` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_color` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT 'blue',
  `created_at` bigint(20) NOT NULL DEFAULT 0,
  `updated_at` bigint(20) NOT NULL DEFAULT 0,
  `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `kind` (`kind`),
  KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
