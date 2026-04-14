from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth import login, authenticate, logout
from django.contrib.auth.forms import AuthenticationForm
from django.contrib import messages
from django.contrib.auth.decorators import login_required, user_passes_test
from django.http import JsonResponse
from django.views.decorators.http import require_POST
from difflib import SequenceMatcher
from .models import (
    Item, Lost_Report, Found_Report, Lost_Request, Found_Request,
    Claim, Match, Activity_Log, Claim_Verification, User
)
from .forms import CustomUserCreationForm, LostItemForm, FoundItemForm

def is_admin(user):
    return user.is_staff or user.role == 'admin'

def home(request):
    lost_items = Lost_Report.objects.exclude(status='closed').order_by('-lost_date')[:6]
    found_items = Found_Report.objects.exclude(status='returned').order_by('-found_date')[:6]
    
    return render(request, 'core/home.html', {
        'lost_items': lost_items,
        'found_items': found_items,
    })

def register(request):
    if request.method == 'POST':
        form = CustomUserCreationForm(request.POST)
        if form.is_valid():
            user = form.save()
            login(request, user)
            messages.success(request, "Registration successful.")
            return redirect('home')
        else:
            messages.error(request, "Unsuccessful registration. Invalid information.")
    else:
        form = CustomUserCreationForm()
    return render(request, 'core/register.html', {'form': form})

def login_view(request):
    if request.method == 'POST':
        form = AuthenticationForm(request, data=request.POST)
        if form.is_valid():
            username = form.cleaned_data.get('username')
            password = form.cleaned_data.get('password')
            user = authenticate(username=username, password=password)
            if user is not None:
                login(request, user)
                messages.info(request, f"You are now logged in as {username}.")
                return redirect('home')
            else:
                messages.error(request,"Invalid username or password.")
        else:
            messages.error(request,"Invalid username or password.")
    else:
        form = AuthenticationForm()
    return render(request, 'core/login.html', {'form': form})

def logout_view(request):
    logout(request)
    messages.info(request, "You have successfully logged out.") 
    return redirect('home')

@login_required(login_url='login')
def report_lost(request):
    if request.method == 'POST':
        form = LostItemForm(request.POST)
        if form.is_valid():
            form.save(request.user)
            messages.success(request, "Your Lost Item Request was submitted to admins for approval!")
            return redirect('home')
    else:
        form = LostItemForm()
    return render(request, 'core/report_lost.html', {'form': form, 'type': 'Lost'})

@login_required(login_url='login')
def report_found(request):
    if request.method == 'POST':
        form = FoundItemForm(request.POST)
        if form.is_valid():
            form.save(request.user)
            messages.success(request, "Your Found Item Request was submitted to admins for approval!")
            return redirect('home')
    else:
        form = FoundItemForm()
    return render(request, 'core/report_found.html', {'form': form, 'type': 'Found'})


# ============ ADMIN FUNCTIONS ============

def similarity_score(a, b):
    """Calculate similarity between two strings (0 to 1)"""
    return SequenceMatcher(None, a.lower(), b.lower()).ratio()

def find_matches(description, category, exclude_id=None):
    """Find potential matches between lost and found items"""
    matches = []
    found_items = Found_Report.objects.filter(status='available').exclude(pk=exclude_id)
    
    for found in found_items:
        # Calculate similarity scores
        desc_score = similarity_score(description, found.description)
        cat_score = 1.0 if category == found.item.category else 0.3
        overall_score = (desc_score * 0.6) + (cat_score * 0.4)
        
        if overall_score > 0.5:
            matches.append({
                'found_report': found,
                'score': round(overall_score, 2)
            })
    
    return sorted(matches, key=lambda x: x['score'], reverse=True)

@login_required(login_url='login')
@user_passes_test(is_admin, login_url='login')
def admin_dashboard(request):
    """Admin dashboard showing pending requests and statistics"""
    lost_requests = Lost_Request.objects.filter(status='pending').count()
    found_requests = Found_Request.objects.filter(status='pending').count()
    pending_claims = Claim.objects.filter(status='pending').count()
    total_users = User.objects.filter(role='student').count()
    flagged_users = User.objects.filter(is_flagged=True).count()
    
    context = {
        'lost_requests': lost_requests,
        'found_requests': found_requests,
        'pending_claims': pending_claims,
        'total_users': total_users,
        'flagged_users': flagged_users,
    }
    return render(request, 'core/admin_dashboard.html', context)

@login_required(login_url='login')
@user_passes_test(is_admin, login_url='login')
def approve_lost_request(request, request_id):
    """Approve a lost item request and create Lost_Report"""
    lost_req = get_object_or_404(Lost_Request, request_id=request_id)
    
    # Check if already approved
    if lost_req.status == 'approved':
        messages.warning(request, "This request has already been approved.")
        return redirect('admin_dashboard')
    
    if request.method == 'POST':
        try:
            category = request.POST.get('category', 'Other').strip()
            if not category:
                category = 'Other'
            
            # Check for duplicate Lost_Report
            existing_report = Lost_Report.objects.filter(
                user=lost_req.user,
                item__item_name=lost_req.item_name,
                location=lost_req.location
            ).first()
            
            if existing_report:
                messages.warning(request, "A lost report for this item already exists from this location.")
                return redirect('admin_dashboard')
            
            # Create or get item
            item, created = Item.objects.get_or_create(
                item_name=lost_req.item_name,
                defaults={
                    'category': category,
                    'description': lost_req.description
                }
            )
            
            # Create lost report
            lost_report = Lost_Report.objects.create(
                user=lost_req.user,
                item=item,
                location=lost_req.location,
                lost_date=lost_req.lost_date,
                description=lost_req.description,
                status='open'
            )
            
            # Update request status
            lost_req.status = 'approved'
            lost_req.save()
            
            # Log activity
            Activity_Log.objects.create(
                user=request.user,
                action=f"Approved lost report for {lost_req.item_name}"
            )
            
            messages.success(request, f"Lost request approved successfully! Item is now searchable.")
            return redirect('admin_dashboard')
        except Exception as e:
            messages.error(request, f"Error approving request: {str(e)}")
    
    return render(request, 'core/approve_lost_request.html', {'lost_req': lost_req})

@login_required(login_url='login')
@user_passes_test(is_admin, login_url='login')
def approve_found_request(request, request_id):
    """Approve a found item request and create Found_Report"""
    found_req = get_object_or_404(Found_Request, request_id=request_id)
    
    # Check if already approved
    if found_req.status == 'approved':
        messages.warning(request, "This request has already been approved.")
        return redirect('admin_dashboard')
    
    if request.method == 'POST':
        try:
            category = request.POST.get('category', 'Other').strip()
            if not category:
                category = 'Other'
            
            # Check for duplicate Found_Report
            existing_report = Found_Report.objects.filter(
                user=found_req.user,
                item__item_name=found_req.item_name,
                location=found_req.location
            ).first()
            
            if existing_report:
                messages.warning(request, "A found report for this item already exists from this location.")
                return redirect('admin_dashboard')
            
            # Create or get item
            item, created = Item.objects.get_or_create(
                item_name=found_req.item_name,
                defaults={
                    'category': category,
                    'description': found_req.description
                }
            )
            
            # Create found report
            found_report = Found_Report.objects.create(
                user=found_req.user,
                item=item,
                location=found_req.location,
                found_date=found_req.found_date,
                description=found_req.description,
                status='available'
            )
            
            # Auto-match with lost reports
            lost_items = Lost_Report.objects.filter(status='open')
            match_count = 0
            for lost in lost_items:
                score = similarity_score(lost.description, found_req.description)
                if score > 0.5:
                    Match.objects.create(
                        lost_report=lost,
                        found_report=found_report,
                        similarity_score=score
                    )
                    match_count += 1
            
            # Update request status
            found_req.status = 'approved'
            found_req.save()
            
            # Log activity
            Activity_Log.objects.create(
                user=request.user,
                action=f"Approved found report for {found_req.item_name}"
            )
            
            messages.success(request, f"Found request approved successfully! Item is now available for claims.")
            return redirect('admin_dashboard')
        except Exception as e:
            messages.error(request, f"Error approving request: {str(e)}")
    
    return render(request, 'core/approve_found_request.html', {'found_req': found_req})

@login_required(login_url='login')
@user_passes_test(is_admin, login_url='login')
def manage_matches(request):
    """View and manage item matches"""
    matches = Match.objects.all().order_by('-similarity_score')
    
    context = {
        'matches': matches
    }
    return render(request, 'core/manage_matches.html', context)

@login_required(login_url='login')
@user_passes_test(is_admin, login_url='login')
def approve_claim(request, claim_id):
    """Admin approves a claim"""
    claim = get_object_or_404(Claim, claim_id=claim_id)
    
    if request.method == 'POST':
        remarks = request.POST.get('remarks', '')
        status = request.POST.get('status', 'approved')
        
        # Update claim
        claim.status = status
        claim.save()
        
        # Create verification record
        Claim_Verification.objects.create(
            claim=claim,
            admin=request.user,
            status=status,
            remarks=remarks
        )
        
        # Update found item status
        if status == 'approved':
            claim.found_report.status = 'claimed'
            claim.found_report.save()
            messages.success(request, "Claim approved!")
        else:
            messages.info(request, "Claim rejected!")
        
        # Log activity
        Activity_Log.objects.create(
            user=request.user,
            action=f"{status.capitalize()} claim #{claim.claim_id}"
        )
        
        return redirect('admin_dashboard')
    
    return render(request, 'core/approve_claim.html', {'claim': claim})

@login_required(login_url='login')
@user_passes_test(is_admin, login_url='login')
def manage_lost_requests(request):
    """Admin manages pending lost requests"""
    pending_requests = Lost_Request.objects.filter(status='pending').order_by('-requested_at')
    
    context = {
        'pending_requests': pending_requests,
        'request_type': 'lost'
    }
    return render(request, 'core/manage_requests.html', context)

@login_required(login_url='login')
@user_passes_test(is_admin, login_url='login')
def manage_found_requests(request):
    """Admin manages pending found requests"""
    pending_requests = Found_Request.objects.filter(status='pending').order_by('-requested_at')
    
    context = {
        'pending_requests': pending_requests,
        'request_type': 'found'
    }
    return render(request, 'core/manage_requests.html', context)

@login_required(login_url='login')
@user_passes_test(is_admin, login_url='login')
def manage_claims(request):
    """Admin manages pending claims"""
    pending_claims = Claim.objects.filter(status='pending').order_by('-claim_date')
    
    context = {
        'pending_claims': pending_claims
    }
    return render(request, 'core/manage_claims.html', context)

@login_required(login_url='login')
def my_claims(request):
    """User views their claims"""
    claims = Claim.objects.filter(user=request.user).order_by('-claim_date')
    
    context = {
        'claims': claims
    }
    return render(request, 'core/my_claims.html', context)

@login_required(login_url='login')
def available_items(request):
    """View available found items and claim them"""
    available = Found_Report.objects.filter(status='available').order_by('-found_date')
    
    context = {
        'available_items': available
    }
    return render(request, 'core/available_items.html', context)

@login_required(login_url='login')
def claim_item(request, found_id):
    """Claim a found item"""
    found_report = get_object_or_404(Found_Report, found_id=found_id)
    
    if request.method == 'POST':
        claim_description = request.POST.get('claim_description', '')
        
        try:
            # Create claim
            claim = Claim.objects.create(
                user=request.user,
                found_report=found_report,
                claim_description=claim_description,
                status='pending',
                similarity_score=0.8,  # Default, can be calculated
                fraud_score=0.0  # Can be calculated based on AI
            )
            
            # Log activity
            Activity_Log.objects.create(
                user=request.user,
                action=f"Made claim on item: {found_report.item.item_name}"
            )
            
            messages.success(request, "Claim submitted! Awaiting admin approval.")
            return redirect('my_claims')
        except Exception as e:
            messages.error(request, f"Error submitting claim: {str(e)}")
    
    return render(request, 'core/claim_item.html', {'found_report': found_report})

