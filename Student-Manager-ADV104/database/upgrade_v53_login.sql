-- V5.3 automatic-role login. Select your existing V5/V5.1/V5.2 database in phpMyAdmin first.
-- Back up before importing. MySQL/MariaDB DDL auto-commits.
-- Adds one nullable, unique field; preserves every account and password hash.
-- Safe to import again when the column was created by this script.
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
 WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='staff_accounts' AND COLUMN_NAME='email'),
 'SELECT 1', 'ALTER TABLE staff_accounts ADD COLUMN email VARCHAR(100) NULL AFTER username');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS
 WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='staff_accounts' AND INDEX_NAME='uq_staff_email'),
 'SELECT 1', 'ALTER TABLE staff_accounts ADD UNIQUE KEY uq_staff_email (email)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
-- Existing staff email addresses are unknown: enter real addresses through Admin > Staff accounts.
-- Students can use the email already stored in students after account activation.
