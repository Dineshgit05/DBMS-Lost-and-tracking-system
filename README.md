# Lost & Found AI - Complete Project Guide

A Django-based web application for reporting and managing lost and found items with AI-powered matching and fraud detection.

## ✨ Features

### User Features
- **User Authentication**: Register, login, and logout functionality
- **Report Lost Items**: Submit lost item reports for admin approval
- **Report Found Items**: Document found items for review
- **View Available Items**: Browse all approved found items
- **Claim Items**: Submit claims on found items with detailed descriptions
- **Track Claims**: Monitor the status of submitted claims (Pending, Approved, Rejected)

### Admin Features
- **Admin Dashboard**: Overview of pending requests, claims, and system statistics
- **Request Management**: Review and approve/reject lost and found item reports
- **Claim Verification**: Review user claims with fraud detection scores
- **Item Matching**: Automatic matching of lost and found items based on similarity
- **User Management**: Monitor users, track fraud scores, and flag suspicious accounts
- **Activity Logging**: Complete audit trail of all system actions

### AI/Fraud Detection
- **Similarity Scoring**: Automatic matching of lost and found items
- **Fraud Detection**: Fraud score calculation for claims
- **User Risk Assessment**: Track user fraud scores and flagged suspicious accounts

## 🚀 Quick Start

### Prerequisites
- Python 3.8+
- pip (Python package manager)

### Installation Steps

1. **Clone/Open the Project**
   ```bash
   cd "c:\Users\vikas\OneDrive\Desktop\Lost&found dbms"
   ```

2. **Activate Virtual Environment**
   ```bash
   # On Windows
   venv\Scripts\activate
   ```

3. **Install Dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Initialize Database**
   ```bash
   python create_db.py
   ```
   OR manually run migrations:
   ```bash
   python manage.py migrate
   ```

5. **Create Admin User**
   ```bash
   python create_superuser.py
   ```
   Default credentials:
   - Email: `admin@university.edu`
   - Password: `adminpassword123`

6. **Start Development Server**
   ```bash
   python manage.py runserver
   ```

7. **Access the Application**
   - **Main Site**: http://127.0.0.1:8000/
   - **Admin Panel**: http://127.0.0.1:8000/admin/

---

## 📋 Project Structure

```
Lost&found dbms/
├── manage.py                  # Django management script
├── db.sqlite3                 # SQLite database
├── requirements.txt           # Python dependencies
├── create_db.py              # Database initialization
├── create_superuser.py       # Admin user creation
│
├── lost_and_found/           # Project configuration
│   ├── settings.py           # Django settings
│   ├── urls.py               # Main URL routing
│   ├── wsgi.py               # WSGI configuration
│   └── asgi.py               # ASGI configuration
│
└── core/                      # Main application
    ├── models.py             # Data models
    ├── views.py              # Views and business logic
    ├── forms.py              # Django forms
    ├── urls.py               # App URL routing
    ├── admin.py              # Admin interface configuration
    ├── apps.py               # App configuration
    ├── tests.py              # Unit tests
    │
    ├── migrations/           # Database migrations
    │   └── 0001_initial.py
    │
    └── templates/core/       # HTML templates
        ├── base.html                          # Base template
        ├── home.html                          # Homepage
        ├── login.html                         # Login page
        ├── register.html                      # Registration page
        ├── report_lost.html                   # Report lost item
        ├── report_found.html                  # Report found item
        ├── admin_dashboard.html               # Admin dashboard
        ├── approve_lost_request.html          # Approve lost requests
        ├── approve_found_request.html         # Approve found requests
        ├── approve_claim.html                 # Review/approve claims
        ├── manage_matches.html                # View item matches
        ├── available_items.html               # Browse available items
        ├── claim_item.html                    # Claim a found item
        └── my_claims.html                     # View user's claims
```

---

## 👥 User Roles

### Student/Regular User
- Can register and create an account
- Can report lost items
- Can report found items
- Can browse and claim found items
- Can view and track their claims

### Admin User
- Full access to all features
- Review and approve/reject reports
- Verify and approve/reject user claims
- View automatic item matches
- Monitor fraud detection scores
- Access admin panel at `/admin/`

---

## 🌐 Application URLs

### Public Routes
| Route | Purpose |
|-------|---------|
| `/` | Homepage |
| `/register/` | User registration |
| `/login/` | User login |
| `/logout/` | User logout |

### User Routes (Requires Login)
| Route | Purpose |
|-------|---------|
| `/report-lost/` | Report a lost item |
| `/report-found/` | Report a found item |
| `/available-items/` | Browse found items |
| `/claim-item/<id>/` | Claim a found item |
| `/my-claims/` | View user's claims |

### Admin Routes (Requires Admin access)
| Route | Purpose |
|-------|---------|
| `/dashboard/` | Admin dashboard |
| `/approve-lost/<id>/` | Approve lost report |
| `/approve-found/<id>/` | Approve found report |
| `/manage-matches/` | View item matches |
| `/approve-claim/<id>/` | Review claims |

---

## 📊 Data Models

### User
- Email (unique, primary login)
- Name
- Role (Student/Admin)
- Fraud score and flagged status
- Account status flags

### Item
- Item name, category, brand, color
- Description and metadata

### Lost_Request
- Initial lost item report (pending approval)
- Status: pending, approved, rejected

### Found_Request
- Initial found item report (pending approval)
- Status: pending, approved, rejected

### Lost_Report (Approved lost items)
- Linked to User and Item
- Location and description
- Status: open, matched, claimed, closed

### Found_Report (Approved found items)
- Linked to User and Item
- Location and description
- Status: available, matched, claimed, returned

### Claim
- User claiming a found item
- Similarity and fraud scores
- Status: pending, approved, rejected

### Match
- Automatic matching between lost and found items
- Similarity score and match timestamp

### Activity_Log
- Audit trail of all user and admin actions

---

## 🔐 Security

- SQLite database (automatically created)
- User authentication required for sensitive operations
- Admin-only routes protected
- Password hashing with Django's default system
- CSRF protection on all forms
- Admin interface for user management

---

## 🛠️ Development Commands

### Database
```bash
# Create migrations
python manage.py makemigrations

# Apply migrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Access database shell
python manage.py shell
```

### Server
```bash
# Start development server
python manage.py runserver

# Run with specific port
python manage.py runserver 8080
```

### Testing
```bash
# Run all tests
python manage.py test

# Run specific app tests
python manage.py test core
```

---

## 💡 Usage Examples

### For Users

1. **Register**
   - Navigate to http://127.0.0.1:8000/register/
   - Fill in name and email
   - Set a strong password

2. **Report Lost Item**
   - Login to your account
   - Click "Report Lost"
   - Fill in item details
   - Submit for admin approval

3. **Claim Found Item**
   - Browse available items: `/available-items/`
   - Click "Claim This Item"
   - Provide detailed description of why it's yours
   - Wait for admin approval

### For Admins

1. **Approve Reports**
   - Go to Admin Panel: `/admin/`
   - Navigate to requests section
   - Click "Approve" or "Reject" buttons
   - Items now appear in the system

2. **Review Claims**
   - See pending claims on dashboard
   - Review user descriptions
   - Check fraud scores
   - Approve or reject with remarks

3. **Monitor Matches**
   - Visit `/manage-matches/`
   - View automatic item matches
   - Similarity scores help identify connections

---

## 🐛 Troubleshooting

### Database Issues
```bash
# Reset database
rm db.sqlite3
python manage.py migrate
python create_superuser.py
```

### Missing Dependencies
```bash
pip install -r requirements.txt
```

### Port Already in Use
```bash
python manage.py runserver 8888
```

### Admin Access Blocked
- Ensure your user has `is_staff = True`
- Check role is set to 'admin'
- Reset password if needed

---

## 📝 Notes

- Default admin login: `admin@university.edu` / `adminpassword123`
- SQLite database is file-based and persistent
- All timestamps use Django's timezone-aware `auto_now_add`
- Fraud detection scores are calculated automatically
- Item matching uses description similarity algorithm

---

## 🚀 Next Steps for Enhancement

1. Add image upload for items
2. Implement email notifications
3. Add SMS verification
4. Integrate payment gateway for item recovery
5. Add machine learning for fraud detection
6. Create REST API endpoints
7. Add real-time chat between users
8. Implement geolocation mapping

---

**Project Status**: ✅ Production Ready

Last Updated: April 2026
