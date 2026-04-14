-- MySQL Queries for Lost & Found System
-- Use these queries to interact with the database

USE lost_and_found_db;

-- ===========================================
-- USER MANAGEMENT QUERIES
-- ===========================================

-- Get all users
SELECT user_id, name, email, role, created_at, is_flagged
FROM core_user
ORDER BY created_at DESC;

-- Get admin users only
SELECT user_id, name, email, created_at
FROM core_user
WHERE role = 'admin'
ORDER BY name;

-- Get flagged users (potential fraud)
SELECT user_id, name, email, total_claims, rejected_claims, fraud_score
FROM core_user
WHERE is_flagged = TRUE
ORDER BY fraud_score DESC;

-- ===========================================
-- ITEM MANAGEMENT QUERIES
-- ===========================================

-- Get all items
SELECT item_id, item_name, category, brand, color
FROM core_item
ORDER BY category, item_name;

-- Get items by category
SELECT item_name, category, brand, color
FROM core_item
WHERE category = 'Electronics'
ORDER BY item_name;

-- Search items by name
SELECT * FROM core_item
WHERE item_name LIKE '%phone%'
ORDER BY item_name;

-- ===========================================
-- REQUEST MANAGEMENT QUERIES
-- ===========================================

-- Get all pending lost requests
SELECT lr.request_id, u.name, u.email, lr.item_name, lr.location, lr.lost_date, lr.requested_at
FROM core_lost_request lr
JOIN core_user u ON lr.user_id = u.user_id
WHERE lr.status = 'pending'
ORDER BY lr.requested_at DESC;

-- Get all pending found requests
SELECT fr.request_id, u.name, u.email, fr.item_name, fr.location, fr.found_date, fr.requested_at
FROM core_found_request fr
JOIN core_user u ON fr.user_id = u.user_id
WHERE fr.status = 'pending'
ORDER BY fr.requested_at DESC;

-- Get approved requests count by user
SELECT u.name, u.email,
       COUNT(DISTINCT lr.request_id) as lost_approved,
       COUNT(DISTINCT fr.request_id) as found_approved
FROM core_user u
LEFT JOIN core_lost_request lr ON u.user_id = lr.user_id AND lr.status = 'approved'
LEFT JOIN core_found_request fr ON u.user_id = fr.user_id AND fr.status = 'approved'
GROUP BY u.user_id, u.name, u.email
ORDER BY (lost_approved + found_approved) DESC;

-- ===========================================
-- REPORT MANAGEMENT QUERIES
-- ===========================================

-- Get all lost reports
SELECT lr.lost_id, u.name as reporter, i.item_name, i.category, lr.location, lr.lost_date, lr.status
FROM core_lost_report lr
JOIN core_user u ON lr.user_id = u.user_id
JOIN core_item i ON lr.item_id = i.item_id
ORDER BY lr.lost_date DESC;

-- Get all found reports
SELECT fr.found_id, u.name as reporter, i.item_name, i.category, fr.location, fr.found_date, fr.status
FROM core_found_report fr
JOIN core_user u ON fr.user_id = u.user_id
JOIN core_item i ON fr.item_id = i.item_id
ORDER BY fr.found_date DESC;

-- Get available found items
SELECT fr.found_id, i.item_name, i.category, fr.location, fr.found_date, u.name as found_by
FROM core_found_report fr
JOIN core_item i ON fr.item_id = i.item_id
JOIN core_user u ON fr.user_id = u.user_id
WHERE fr.status = 'available'
ORDER BY fr.found_date DESC;

-- Get claimed items
SELECT fr.found_id, i.item_name, i.category, fr.location, fr.found_date,
       fu.name as found_by, cu.name as claimed_by, c.claim_date
FROM core_found_report fr
JOIN core_item i ON fr.item_id = i.item_id
JOIN core_user fu ON fr.user_id = fu.user_id
JOIN core_claim c ON fr.found_id = c.found_report_id
JOIN core_user cu ON c.user_id = cu.user_id
WHERE fr.status = 'claimed' AND c.status = 'approved'
ORDER BY c.claim_date DESC;

-- ===========================================
-- CLAIM MANAGEMENT QUERIES
-- ===========================================

-- Get all pending claims
SELECT c.claim_id, cu.name as claimant, cu.email, i.item_name, i.category,
       fr.location, fr.found_date, c.claim_date, c.similarity_score, c.fraud_score
FROM core_claim c
JOIN core_user cu ON c.user_id = cu.user_id
JOIN core_found_report fr ON c.found_report_id = fr.found_id
JOIN core_item i ON fr.item_id = i.item_id
WHERE c.status = 'pending'
ORDER BY c.claim_date DESC;

-- Get approved claims
SELECT c.claim_id, cu.name as claimant, i.item_name, c.claim_date, cv.verified_at, au.name as approved_by
FROM core_claim c
JOIN core_user cu ON c.user_id = cu.user_id
JOIN core_found_report fr ON c.found_report_id = fr.found_id
JOIN core_item i ON fr.item_id = i.item_id
JOIN core_claim_verification cv ON c.claim_id = cv.claim_id
JOIN core_user au ON cv.admin_id = au.user_id
WHERE c.status = 'approved' AND cv.status = 'approved'
ORDER BY cv.verified_at DESC;

-- Get claims with high fraud scores
SELECT c.claim_id, cu.name, cu.email, i.item_name, c.fraud_score, c.similarity_score, c.claim_date
FROM core_claim c
JOIN core_user cu ON c.user_id = cu.user_id
JOIN core_found_report fr ON c.found_report_id = fr.found_id
JOIN core_item i ON fr.item_id = i.item_id
WHERE c.fraud_score > 0.7
ORDER BY c.fraud_score DESC;

-- ===========================================
-- MATCHING QUERIES
-- ===========================================

-- Get all matches
SELECT m.match_id, m.similarity_score,
       li.item_name as lost_item, lu.name as lost_by, lr.lost_date,
       fi.item_name as found_item, fu.name as found_by, fr.found_date
FROM core_match m
JOIN core_lost_report lr ON m.lost_report_id = lr.lost_id
JOIN core_found_report fr ON m.found_report_id = fr.found_id
JOIN core_item li ON lr.item_id = li.item_id
JOIN core_item fi ON fr.item_id = fi.item_id
JOIN core_user lu ON lr.user_id = lu.user_id
JOIN core_user fu ON fr.user_id = fu.user_id
ORDER BY m.similarity_score DESC;

-- Get high similarity matches (>80%)
SELECT m.match_id, m.similarity_score,
       li.item_name, lr.location as lost_location, lr.lost_date,
       fi.item_name, fr.location as found_location, fr.found_date
FROM core_match m
JOIN core_lost_report lr ON m.lost_report_id = lr.lost_id
JOIN core_found_report fr ON m.found_report_id = fr.found_id
JOIN core_item li ON lr.item_id = li.item_id
JOIN core_item fi ON fr.item_id = fi.item_id
WHERE m.similarity_score > 0.8
ORDER BY m.similarity_score DESC;

-- ===========================================
-- STATISTICS QUERIES
-- ===========================================

-- Dashboard statistics
SELECT
    (SELECT COUNT(*) FROM core_user WHERE role = 'student') as total_students,
    (SELECT COUNT(*) FROM core_user WHERE is_flagged = TRUE) as flagged_users,
    (SELECT COUNT(*) FROM core_lost_request WHERE status = 'pending') as pending_lost_requests,
    (SELECT COUNT(*) FROM core_found_request WHERE status = 'pending') as pending_found_requests,
    (SELECT COUNT(*) FROM core_claim WHERE status = 'pending') as pending_claims,
    (SELECT COUNT(*) FROM core_found_report WHERE status = 'available') as available_items,
    (SELECT COUNT(*) FROM core_found_report WHERE status = 'claimed') as claimed_items;

-- Monthly statistics
SELECT
    DATE_FORMAT(created_at, '%Y-%m') as month,
    COUNT(*) as new_users
FROM core_user
WHERE created_at >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month DESC;

-- Category-wise lost/found statistics
SELECT
    i.category,
    COUNT(DISTINCT lr.lost_id) as lost_count,
    COUNT(DISTINCT fr.found_id) as found_count
FROM core_item i
LEFT JOIN core_lost_report lr ON i.item_id = lr.item_id
LEFT JOIN core_found_report fr ON i.item_id = fr.item_id
GROUP BY i.category
ORDER BY (lost_count + found_count) DESC;

-- ===========================================
-- ACTIVITY LOG QUERIES
-- ===========================================

-- Recent activities
SELECT al.log_id, u.name, u.email, al.action, al.timestamp
FROM core_activity_log al
LEFT JOIN core_user u ON al.user_id = u.user_id
ORDER BY al.timestamp DESC
LIMIT 50;

-- Admin activities
SELECT al.action, al.timestamp, u.name as admin_name
FROM core_activity_log al
JOIN core_user u ON al.user_id = u.user_id
WHERE u.role = 'admin'
ORDER BY al.timestamp DESC
LIMIT 20;

-- ===========================================
-- SEARCH QUERIES
-- ===========================================

-- Search lost items by location
SELECT lr.lost_id, i.item_name, i.category, lr.location, lr.lost_date, lr.description, u.name as reported_by
FROM core_lost_report lr
JOIN core_item i ON lr.item_id = i.item_id
JOIN core_user u ON lr.user_id = u.user_id
WHERE lr.location LIKE '%cafeteria%'
AND lr.status = 'open'
ORDER BY lr.lost_date DESC;

-- Search found items by category and date range
SELECT fr.found_id, i.item_name, i.brand, i.color, fr.location, fr.found_date, u.name as found_by
FROM core_found_report fr
JOIN core_item i ON fr.item_id = i.item_id
JOIN core_user u ON fr.user_id = u.user_id
WHERE i.category = 'Electronics'
AND fr.found_date BETWEEN '2024-01-01' AND '2024-12-31'
AND fr.status = 'available'
ORDER BY fr.found_date DESC;

-- ===========================================
-- MAINTENANCE QUERIES
-- ===========================================

-- Clean up old logs (older than 1 year)
DELETE FROM core_activity_log
WHERE timestamp < DATE_SUB(CURRENT_DATE, INTERVAL 1 YEAR);

-- Update user fraud scores based on rejected claims
UPDATE core_user u
SET fraud_score = (
    SELECT COALESCE(AVG(c.fraud_score), 0)
    FROM core_claim c
    WHERE c.user_id = u.user_id AND c.status = 'rejected'
)
WHERE u.user_id IN (
    SELECT DISTINCT user_id FROM core_claim WHERE status = 'rejected'
);

-- Mark users as flagged if they have high fraud scores
UPDATE core_user
SET is_flagged = TRUE
WHERE fraud_score > 0.8 AND total_claims > 5;

-- ===========================================
-- ADVANCED ANALYTICS QUERIES
-- ===========================================

-- Top locations for lost items
SELECT location, COUNT(*) as lost_count
FROM core_lost_report
GROUP BY location
ORDER BY lost_count DESC
LIMIT 10;

-- Most common item categories
SELECT category, COUNT(*) as item_count
FROM core_item
GROUP BY category
ORDER BY item_count DESC;

-- User engagement analysis
SELECT
    u.name,
    u.email,
    COUNT(DISTINCT lr.request_id) as lost_requests,
    COUNT(DISTINCT fr.request_id) as found_requests,
    COUNT(DISTINCT c.claim_id) as claims_made,
    u.created_at as joined_date
FROM core_user u
LEFT JOIN core_lost_request lr ON u.user_id = lr.user_id
LEFT JOIN core_found_request fr ON u.user_id = fr.user_id
LEFT JOIN core_claim c ON u.user_id = c.user_id
WHERE u.role = 'student'
GROUP BY u.user_id, u.name, u.email, u.created_at
ORDER BY (lost_requests + found_requests + claims_made) DESC;

-- Success rate analysis
SELECT
    'Lost Requests' as type,
    COUNT(*) as total,
    SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) as approved,
    ROUND((SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) as success_rate
FROM core_lost_request
UNION ALL
SELECT
    'Found Requests' as type,
    COUNT(*) as total,
    SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) as approved,
    ROUND((SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) as success_rate
FROM core_found_request
UNION ALL
SELECT
    'Claims' as type,
    COUNT(*) as total,
    SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) as approved,
    ROUND((SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) as success_rate
FROM core_claim;