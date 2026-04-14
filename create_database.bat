@echo off
echo Creating Lost & Found Database...
echo.

REM Change this path if your MySQL is installed elsewhere
set MYSQL_PATH="C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"

echo Connecting to MySQL and creating database...
echo You may be prompted for password...
echo.

%MYSQL_PATH% -u root -p < mysql_database.sql

if %errorlevel% equ 0 (
    echo.
    echo ✅ Database created successfully!
    echo.
    echo You can now connect to 'lost_and_found_db' in MySQL Workbench
) else (
    echo.
    echo ❌ Database creation failed.
    echo.
    echo Try using MySQL Workbench instead:
    echo 1. Open Workbench
    echo 2. Connect to localhost
    echo 3. File → Open SQL Script → mysql_database.sql
    echo 4. Execute the script
)

pause