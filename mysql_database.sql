-- MySQL Database Creation Script for Lost & Found System
-- Run this script in MySQL Workbench or command line

-- Create database
CREATE DATABASE IF NOT EXISTS lost_and_found_db;
USE lost_and_found_db;

-- Create tables

-- User table (extends Django's auth system)
CREATE TABLE core_user (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(254) UNIQUE NOT NULL,
    role ENUM('student', 'admin') DEFAULT 'student',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    -- AI/Fraud Fields
    total_claims INT DEFAULT 0,
    rejected_claims INT DEFAULT 0,
    fraud_score FLOAT DEFAULT 0.0,
    is_flagged BOOLEAN DEFAULT FALSE,

    -- Django auth fields
    password VARCHAR(128) NOT NULL,
    last_login DATETIME NULL,
    is_superuser BOOLEAN DEFAULT FALSE,
    is_staff BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    date_joined DATETIME DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_email (email),
    INDEX idx_role (role)
);

-- Item table
CREATE TABLE core_item (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    item_name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    description TEXT,
    brand VARCHAR(100),
    color VARCHAR(50),

    INDEX idx_category (category),
    INDEX idx_item_name (item_name)
);

-- Lost Request table
CREATE TABLE core_lost_request (
    request_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    item_name VARCHAR(255) NOT NULL,
    description TEXT,
    location VARCHAR(255) NOT NULL,
    lost_date DATE NOT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    requested_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES core_user(user_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_requested_at (requested_at)
);

-- Found Request table
CREATE TABLE core_found_request (
    request_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    item_name VARCHAR(255) NOT NULL,
    description TEXT,
    location VARCHAR(255) NOT NULL,
    found_date DATE NOT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    requested_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES core_user(user_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_requested_at (requested_at)
);

-- Lost Report table
CREATE TABLE core_lost_report (
    lost_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    item_id INT NOT NULL,
    location VARCHAR(255) NOT NULL,
    lost_date DATE NOT NULL,
    description TEXT,
    status ENUM('open', 'matched', 'claimed', 'closed') DEFAULT 'open',

    FOREIGN KEY (user_id) REFERENCES core_user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES core_item(item_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_lost_date (lost_date)
);

-- Found Report table
CREATE TABLE core_found_report (
    found_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    item_id INT NOT NULL,
    location VARCHAR(255) NOT NULL,
    found_date DATE NOT NULL,
    description TEXT,
    status ENUM('available', 'matched', 'claimed', 'returned') DEFAULT 'available',

    FOREIGN KEY (user_id) REFERENCES core_user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES core_item(item_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_found_date (found_date)
);

-- Claim table
CREATE TABLE core_claim (
    claim_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    found_report_id INT NOT NULL,
    claim_description TEXT,
    claim_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',

    -- AI Fields
    similarity_score FLOAT DEFAULT 0.0,
    fraud_score FLOAT DEFAULT 0.0,
    fraud_flag BOOLEAN DEFAULT FALSE,

    FOREIGN KEY (user_id) REFERENCES core_user(user_id) ON DELETE CASCADE,
    FOREIGN KEY (found_report_id) REFERENCES core_found_report(found_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_claim_date (claim_date)
);

-- Claim Verification table
CREATE TABLE core_claim_verification (
    verification_id INT AUTO_INCREMENT PRIMARY KEY,
    claim_id INT NOT NULL,
    admin_id INT NOT NULL,
    status ENUM('approved', 'rejected') NOT NULL,
    remarks TEXT,
    verified_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (claim_id) REFERENCES core_claim(claim_id) ON DELETE CASCADE,
    FOREIGN KEY (admin_id) REFERENCES core_user(user_id) ON DELETE CASCADE,
    INDEX idx_verified_at (verified_at)
);

-- Match table
CREATE TABLE core_match (
    match_id INT AUTO_INCREMENT PRIMARY KEY,
    lost_report_id INT NOT NULL,
    found_report_id INT NOT NULL,
    similarity_score FLOAT DEFAULT 0.0,
    matched_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (lost_report_id) REFERENCES core_lost_report(lost_id) ON DELETE CASCADE,
    FOREIGN KEY (found_report_id) REFERENCES core_found_report(found_id) ON DELETE CASCADE,
    INDEX idx_similarity_score (similarity_score),
    INDEX idx_matched_at (matched_at)
);

-- Activity Log table
CREATE TABLE core_activity_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    action VARCHAR(255) NOT NULL,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES core_user(user_id) ON DELETE SET NULL,
    INDEX idx_timestamp (timestamp),
    INDEX idx_action (action)
);

-- Create indexes for better performance
CREATE INDEX idx_user_email ON core_user(email);
CREATE INDEX idx_user_role ON core_user(role);
CREATE INDEX idx_item_category ON core_item(category);
CREATE INDEX idx_lost_request_status ON core_lost_request(status);
CREATE INDEX idx_found_request_status ON core_found_request(status);
CREATE INDEX idx_lost_report_status ON core_lost_report(status);
CREATE INDEX idx_found_report_status ON core_found_report(status);
CREATE INDEX idx_claim_status ON core_claim(status);

-- Insert sample data
INSERT INTO core_user (name, email, role, password, is_staff, is_superuser) VALUES
('Admin User', 'admin@test.com', 'admin', 'pbkdf2_sha256$600000$test', TRUE, TRUE),
('John Doe', 'john@test.com', 'student', 'pbkdf2_sha256$600000$test', FALSE, FALSE),
('Jane Smith', 'jane@test.com', 'student', 'pbkdf2_sha256$600000$test', FALSE, FALSE);

INSERT INTO core_item (item_name, category, description, brand, color) VALUES
('iPhone 12', 'Electronics', 'Black smartphone', 'Apple', 'Black'),
('Wallet', 'Accessories', 'Brown leather wallet', 'Generic', 'Brown'),
('Laptop', 'Electronics', 'Gaming laptop', 'Dell', 'Black'),
('Keys', 'Accessories', 'House and car keys', NULL, 'Silver');

COMMIT;