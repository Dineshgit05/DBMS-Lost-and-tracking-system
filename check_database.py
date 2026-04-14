#!/usr/bin/env python
"""
Database Viewer Script for Lost & Found System
Run this to quickly check your MySQL database status
"""

import mysql.connector
from mysql.connector import Error

def check_database():
    try:
        # Connect to MySQL
        connection = mysql.connector.connect(
            host='localhost',
            user='root',  # Change if different
            password='',  # Add your password
            database='lost_and_found_db'
        )

        if connection.is_connected():
            print("✅ Connected to MySQL database")
            cursor = connection.cursor()

            # Show database info
            cursor.execute("SELECT DATABASE();")
            db_name = cursor.fetchone()
            print(f"📊 Current Database: {db_name[0]}")

            # Show tables
            cursor.execute("SHOW TABLES;")
            tables = cursor.fetchall()
            print(f"\n📋 Tables ({len(tables)}):")
            for table in tables:
                print(f"  - {table[0]}")

            # Show record counts
            print("\n📈 Record Counts:")
            table_counts = {
                'core_user': 'Users',
                'core_item': 'Items',
                'core_lost_request': 'Lost Requests',
                'core_found_request': 'Found Requests',
                'core_lost_report': 'Lost Reports',
                'core_found_report': 'Found Reports',
                'core_claim': 'Claims'
            }

            for table, name in table_counts.items():
                try:
                    cursor.execute(f"SELECT COUNT(*) FROM {table};")
                    count = cursor.fetchone()[0]
                    print(f"  - {name}: {count}")
                except:
                    print(f"  - {name}: Table not found")

            # Show pending items
            print("\n⏳ Pending Items:")
            cursor.execute("SELECT COUNT(*) FROM core_lost_request WHERE status = 'pending';")
            pending_lost = cursor.fetchone()[0]
            print(f"  - Pending Lost Requests: {pending_lost}")

            cursor.execute("SELECT COUNT(*) FROM core_found_request WHERE status = 'pending';")
            pending_found = cursor.fetchone()[0]
            print(f"  - Pending Found Requests: {pending_found}")

            cursor.execute("SELECT COUNT(*) FROM core_claim WHERE status = 'pending';")
            pending_claims = cursor.fetchone()[0]
            print(f"  - Pending Claims: {pending_claims}")

            print("\n✅ Database check completed!")

    except Error as e:
        print(f"❌ Error connecting to MySQL: {e}")
        print("\n🔧 Troubleshooting:")
        print("1. Make sure MySQL server is running")
        print("2. Check your username/password in this script")
        print("3. Ensure database 'lost_and_found_db' exists")
        print("4. Run: mysql -u root -p lost_and_found_db")
        print("4. Run: mysql -u root -p lost_and_found_db")

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()

if __name__ == "__main__":
    check_database()