"""
Database initialization script for Lost & Found project.
This script runs Django migrations to set up the SQLite database.
"""
import os
import django
import sys

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'lost_and_found.settings')
django.setup()

from django.core.management import execute_from_command_line

# Run migrations
print("Running database migrations...")
execute_from_command_line(['manage.py', 'migrate'])
print("Database setup completed successfully!")
