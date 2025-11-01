-- Migration: Remove ui_position column from homelands_phone_settings
-- This field is now stored in the homelands_phones table as phone_position

-- Check if column exists and remove it
SET @sql = (
    SELECT IF(
        COUNT(*) > 0,
        'ALTER TABLE homelands_phone_settings DROP COLUMN ui_position;',
        'SELECT "Column ui_position does not exist, skipping.";'
    )
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
        AND TABLE_NAME = 'homelands_phone_settings'
        AND COLUMN_NAME = 'ui_position'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

