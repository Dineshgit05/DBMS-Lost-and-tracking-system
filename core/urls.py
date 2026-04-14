from django.urls import path
from . import views

urlpatterns = [
    # Authentication
    path('', views.home, name='home'),
    path('register/', views.register, name='register'),
    path('login/', views.login_view, name='login'),
    path('logout/', views.logout_view, name='logout'),
    
    # User Reports
    path('report-lost/', views.report_lost, name='report_lost'),
    path('report-found/', views.report_found, name='report_found'),
    
    # Claims
    path('available-items/', views.available_items, name='available_items'),
    path('claim-item/<int:found_id>/', views.claim_item, name='claim_item'),
    path('my-claims/', views.my_claims, name='my_claims'),
    
    # Admin Dashboard
    path('dashboard/', views.admin_dashboard, name='admin_dashboard'),
    path('approve-lost/<int:request_id>/', views.approve_lost_request, name='approve_lost_request'),
    path('approve-found/<int:request_id>/', views.approve_found_request, name='approve_found_request'),
    path('manage-matches/', views.manage_matches, name='manage_matches'),
    path('manage-lost-requests/', views.manage_lost_requests, name='manage_lost_requests'),
    path('manage-found-requests/', views.manage_found_requests, name='manage_found_requests'),
    path('manage-claims/', views.manage_claims, name='manage_claims'),
    path('approve-claim/<int:claim_id>/', views.approve_claim, name='approve_claim'),
]
