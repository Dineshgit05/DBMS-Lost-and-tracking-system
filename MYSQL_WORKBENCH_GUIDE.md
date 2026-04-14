# MySQL Workbench Quick Guide for Lost & Found Database

## Connection Setup

1. **Open MySQL Workbench**
2. **Create New Connection:**
   - Click the "+" icon next to "MySQL Connections"
   - **Connection Name:** Lost & Found DB
   - **Connection Method:** Standard (TCP/IP)
   - **Hostname:** localhost
   - **Port:** 3306
   - **Username:** root
   - **Password:** [Your MySQL password]
   - **Default Schema:** lost_and_found_db

3. **Test Connection:** Click "Test Connection"
4. **Connect:** Double-click the connection

## Exploring Your Database

### View Database Structure
- **Schemas Panel** (left sidebar) → lost_and_found_db → Tables
- **Right-click any table** → "Select Rows - Limit 1000"

### Useful Queries to Run

#### Basic Exploration
```sql
-- See all tables
SHOW TABLES;

-- View table structure
DESCRIBE core_user;
DESCRIBE core_item;

-- Count records in each table
SELECT 'Users' as Table_Name, COUNT(*) as Count FROM core_user
UNION ALL
SELECT 'Items', COUNT(*) FROM core_item
UNION ALL
SELECT 'Lost Requests', COUNT(*) FROM core_lost_request
UNION ALL
SELECT 'Found Requests', COUNT(*) FROM core_found_request;
```

#### View Sample Data
```sql
-- View all users
SELECT user_id, name, email, role, created_at FROM core_user;

-- View pending requests
SELECT lr.request_id, u.name, lr.item_name, lr.location, lr.status
FROM core_lost_request lr
JOIN core_user u ON lr.user_id = u.user_id
WHERE lr.status = 'pending';

-- View available found items
SELECT fr.found_id, i.item_name, fr.location, fr.found_date, u.name as found_by
FROM core_found_report fr
JOIN core_item i ON fr.item_id = i.item_id
JOIN core_user u ON fr.user_id = u.user_id
WHERE fr.status = 'available';
```

#### Statistics Queries
```sql
-- Dashboard statistics
SELECT
    (SELECT COUNT(*) FROM core_user WHERE role = 'student') as total_students,
    (SELECT COUNT(*) FROM core_lost_request WHERE status = 'pending') as pending_lost,
    (SELECT COUNT(*) FROM core_found_request WHERE status = 'pending') as pending_found,
    (SELECT COUNT(*) FROM core_claim WHERE status = 'pending') as pending_claims;

-- Items by category
SELECT category, COUNT(*) as count
FROM core_item
GROUP BY category
ORDER BY count DESC;
```

## MySQL Workbench Features

### Query Editor
- **New Query Tab:** Ctrl+T
- **Execute Query:** Ctrl+Enter or click lightning bolt
- **Query History:** View → Query History

### Data Export
- **Right-click table** → "Table Data Export Wizard"
- **Export to:** CSV, SQL, JSON, etc.

### Visual Query Builder
- **Query** menu → "Query Builder"
- Drag and drop tables to build complex queries

### Schema Inspector
- **Right-click table** → "Inspect Table"
- View indexes, triggers, foreign keys

## Troubleshooting

### Connection Issues
- **Error:** "Can't connect to MySQL server"
  - **Solution:** Make sure MySQL service is running
  - Check Windows Services → MySQL80

- **Error:** "Access denied"
  - **Solution:** Verify username/password
  - Try connecting as different user

### Database Not Found
- **Error:** "Unknown database"
  - **Solution:** Run the `mysql_database.sql` script first
  - Check if database was created: `SHOW DATABASES;`

## Your Database Tables

1. **core_user** - User accounts and profiles
2. **core_item** - Item catalog
3. **core_lost_request** - Pending lost item submissions
4. **core_found_request** - Pending found item submissions
5. **core_lost_report** - Approved lost item reports
6. **core_found_report** - Approved found item reports
7. **core_claim** - Item claim requests
8. **core_claim_verification** - Admin claim approvals
9. **core_match** - AI-generated item matches
10. **core_activity_log** - System activity tracking

## Quick Data Check

Run this query to verify your data:
```sql
SELECT
    'Users' as type, COUNT(*) as count FROM core_user
UNION ALL
SELECT 'Items', COUNT(*) FROM core_item
UNION ALL
SELECT 'Lost Requests', COUNT(*) FROM core_lost_request
UNION ALL
SELECT 'Found Requests', COUNT(*) FROM core_found_request
UNION ALL
SELECT 'Available Items', COUNT(*) FROM core_found_report WHERE status = 'available';
```