# Lost & Found System - MySQL Setup Guide

## Prerequisites

1. **MySQL Server** installed and running
   - Download from: https://dev.mysql.com/downloads/mysql/
   - Or use XAMPP/WAMP which includes MySQL

2. **MySQL Workbench** (optional but recommended)
   - Download from: https://dev.mysql.com/downloads/workbench/

## Setup Steps

### 1. Install Python Dependencies

```bash
pip install -r requirements.txt
```

### 2. Create MySQL Database

Run the `mysql_database.sql` script in MySQL:

**Option A: Using MySQL Workbench**
- Open MySQL Workbench
- Connect to your MySQL server
- Open `mysql_database.sql`
- Execute the script

**Option B: Using Command Line**
```bash
mysql -u root -p < mysql_database.sql
```

### 3. Configure Django Settings

Update `lost_and_found/settings.py`:

```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.mysql',
        'NAME': 'lost_and_found_db',
        'USER': 'root',  # Change to your MySQL username
        'PASSWORD': 'your_password',  # Change to your MySQL password
        'HOST': 'localhost',
        'PORT': '3306',
        'OPTIONS': {
            'init_command': "SET sql_mode='STRICT_TRANS_TABLES'",
        }
    }
}
```

### 4. Run Django Migrations

```bash
python manage.py makemigrations
python manage.py migrate
```

### 5. Create Superuser

```bash
python manage.py createsuperuser
```

### 6. Run the Development Server

```bash
python manage.py runserver
```

Visit: http://127.0.0.1:8000/

## Database Files

- `mysql_database.sql` - Complete database schema and sample data
- `mysql_queries.sql` - Useful queries for database operations
- `mysql_setup.sql` - Setup verification and additional commands

## MySQL Connection Details

- **Host:** localhost
- **Port:** 3306
- **Database:** lost_and_found_db
- **Username:** root (or your configured user)
- **Password:** (your MySQL password)

## Troubleshooting

### Connection Issues
- Make sure MySQL server is running
- Check username/password in settings.py
- Verify database exists: `SHOW DATABASES;`

### Migration Issues
- Ensure all tables are created correctly
- Check MySQL user has proper permissions
- Verify Django can connect to MySQL

### Import Errors
- Install mysql-connector-python: `pip install mysql-connector-python`
- Restart your Python environment after installation

## Sample Data

The database includes sample users, items, and requests for testing:

- Admin: admin@test.com / admin123
- Students: john@test.com, jane@test.com
- Sample items: iPhone 12, Wallet, Laptop, Keys

## Useful MySQL Commands

```sql
-- Connect to database
USE lost_and_found_db;

-- View all tables
SHOW TABLES;

-- View table structure
DESCRIBE core_user;

-- View sample data
SELECT * FROM core_user LIMIT 5;
```