-- liquibase formatted sql
-- plugin-liquibase runs the upgrade scripts of a plugin in the alphabetical order of their paths, not in the order
-- of their versions: update_db_geocodes-1.0.12-2.0.0.sql runs before update_db_geocodes-1.0.3-1.0.4.sql, so on a
-- base below 1.0.7 it finds no geocodes_country_changes table and is marked as ran. This script sorts after every
-- 1.0.x script (1.9.9 documents the major switch, only the destination 2.0.0 is compared) and brings an upgraded
-- base to the schema of create_db_geocodes.sql:
-- * the column value_min_complete of geocodes_country_changes, once update_db_geocodes-1.0.6-1.0.7.sql has created
--   the table (update_db_geocodes-1.0.7-1.0.8.sql, which also added it, cannot run on MariaDB/MySQL);
-- * update_db_geocodes-1.0.6-1.0.7.sql created geocodes_country_changes.id_country_history as SERIAL (BIGINT
--   UNSIGNED with a UNIQUE index of its own), create_db_geocodes.sql creates it as INT AUTO_INCREMENT.
-- changeset geocodes:update_db_geocodes-1.9.9-2.0.0.sql
-- preconditions onFail:MARK_RAN onError:WARN
-- precondition-sql-check expectedResult:1 SELECT COUNT(1) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA=database() AND TABLE_NAME='geocodes_country_changes';
-- precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA=database() AND TABLE_NAME='geocodes_country_changes' AND COLUMN_NAME='value_min_complete';
ALTER TABLE geocodes_country_changes ADD COLUMN value_min_complete varchar(255) default '' AFTER value;
-- changeset geocodes:update_db_geocodes-1.9.9-2.0.0-rev1.sql dbms:mariadb,mysql
-- preconditions onFail:MARK_RAN onError:WARN
-- precondition-sql-check expectedResult:1 SELECT COUNT(1) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA=database() AND TABLE_NAME='geocodes_country_changes' AND COLUMN_NAME='id_country_history' AND DATA_TYPE='bigint';
-- precondition-sql-check expectedResult:1 SELECT COUNT(DISTINCT INDEX_NAME) FROM INFORMATION_SCHEMA.STATISTICS WHERE TABLE_SCHEMA=database() AND TABLE_NAME='geocodes_country_changes' AND INDEX_NAME='id_country_history';
SET SESSION sql_mode='NO_AUTO_VALUE_ON_ZERO';
ALTER TABLE geocodes_country_changes MODIFY id_country_history int NOT NULL AUTO_INCREMENT;
ALTER TABLE geocodes_country_changes DROP INDEX id_country_history;
