-- MySQL Setup and Migration Script
-- Run this after creating the database with mysql_database.sql

-- Connect to MySQL and run these commands:

-- 1. Create database user (optional but recommended)
-- CREATE USER 'lost_found_user'@'localhost' IDENTIFIED BY 'your_password_here';
-- GRANT ALL PRIVILEGES ON lost_and_found_db.* TO 'lost_found_user'@'localhost';
-- FLUSH PRIVILEGES;

-- 2. Verify database setup
USE lost_and_found_db;
SHOW TABLES;

-- 3. Check table structures
DESCRIBE core_user;
DESCRIBE core_item;
DESCRIBE core_lost_request;
DESCRIBE core_found_request;
DESCRIBE core_lost_report;
DESCRIBE core_found_report;
DESCRIBE core_claim;
DESCRIBE core_claim_verification;
DESCRIBE core_match;
DESCRIBE core_activity_log;

-- 4. Test sample queries
SELECT COUNT(*) as total_users FROM core_user;
SELECT COUNT(*) as pending_lost FROM core_lost_request WHERE status = 'pending';
SELECT COUNT(*) as pending_found FROM core_found_request WHERE status = 'pending';
SELECT COUNT(*) as available_items FROM core_found_report WHERE status = 'available';