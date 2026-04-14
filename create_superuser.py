import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'lost_and_found.settings')
django.setup()

from core.models import User

if not User.objects.filter(email='admin@university.edu').exists():
    User.objects.create_superuser(
        email='admin@university.edu',
        name='System Admin',
        password='adminpassword123'
    )
    print("Superuser created: admin@university.edu / adminpassword123")
else:
    print("Superuser already exists.")
