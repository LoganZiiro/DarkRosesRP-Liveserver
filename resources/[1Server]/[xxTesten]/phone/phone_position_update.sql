-- Update script to add phone_position column to existing homelands_phones table
-- Run this if you already have the phone system installed

ALTER TABLE `homelands_phones` 
ADD COLUMN `phone_position` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL 
AFTER `call_history`;
