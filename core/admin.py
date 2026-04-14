from django.contrib import admin
from django.utils.html import format_html
from .models import User, Item, Lost_Request, Found_Request, Lost_Report, Found_Report, Claim, Claim_Verification, Match, Activity_Log

@admin.register(User)
class UserAdmin(admin.ModelAdmin):
    list_display = ('name', 'email', 'role', 'fraud_status', 'total_claims', 'rejected_claims')
    list_filter = ('role', 'is_flagged', 'created_at')
    search_fields = ('name', 'email')
    readonly_fields = ('created_at',)
    fieldsets = (
        ('Basic Information', {'fields': ('name', 'email', 'role')}),
        ('Account Status', {'fields': ('is_active', 'is_staff', 'is_superuser')}),
        ('Fraud Detection', {'fields': ('fraud_score', 'is_flagged', 'total_claims', 'rejected_claims')}),
        ('Timestamps', {'fields': ('created_at',), 'classes': ('collapse',)}),
    )
    
    def fraud_status(self, obj):
        if obj.is_flagged:
            return format_html('<span style="color: red;">⚠️ FLAGGED</span>')
        return format_html('<span style="color: green;">✓ Clean</span>')
    fraud_status.short_description = 'Status'

@admin.register(Item)
class ItemAdmin(admin.ModelAdmin):
    list_display = ('item_name', 'category', 'brand', 'color')
    list_filter = ('category', 'brand')
    search_fields = ('item_name', 'category')

@admin.register(Lost_Request)
class LostRequestAdmin(admin.ModelAdmin):
    list_display = ('item_name', 'user', 'lost_date', 'status', 'requested_at')
    list_filter = ('status', 'lost_date')
    search_fields = ('item_name', 'user__email')
    actions = ['approve_request', 'reject_request']
    readonly_fields = ('requested_at',)
    fieldsets = (
        ('Item Information', {'fields': ('user', 'item_name', 'description', 'location')}),
        ('Dates', {'fields': ('lost_date', 'requested_at')}),
        ('Status', {'fields': ('status',)}),
    )
    
    def approve_request(self, request, queryset):
        queryset.update(status='approved')
    approve_request.short_description = "Approve selected Lost Requests"
    
    def reject_request(self, request, queryset):
        queryset.update(status='rejected')
    reject_request.short_description = "Reject selected Lost Requests"

@admin.register(Found_Request)
class FoundRequestAdmin(admin.ModelAdmin):
    list_display = ('item_name', 'user', 'found_date', 'status', 'requested_at')
    list_filter = ('status', 'found_date')
    search_fields = ('item_name', 'user__email')
    actions = ['approve_request', 'reject_request']
    readonly_fields = ('requested_at',)
    fieldsets = (
        ('Item Information', {'fields': ('user', 'item_name', 'description', 'location')}),
        ('Dates', {'fields': ('found_date', 'requested_at')}),
        ('Status', {'fields': ('status',)}),
    )
    
    def approve_request(self, request, queryset):
        queryset.update(status='approved')
    approve_request.short_description = "Approve selected Found Requests"
    
    def reject_request(self, request, queryset):
        queryset.update(status='rejected')
    reject_request.short_description = "Reject selected Found Requests"

@admin.register(Lost_Report)
class LostReportAdmin(admin.ModelAdmin):
    list_display = ('item', 'user', 'lost_date', 'status', 'location')
    list_filter = ('status', 'lost_date')
    search_fields = ('item__item_name', 'user__email', 'location')
    readonly_fields = ('lost_date',)
    fieldsets = (
        ('Item Information', {'fields': ('user', 'item', 'location', 'description')}),
        ('Dates', {'fields': ('lost_date',)}),
        ('Status', {'fields': ('status',)}),
    )

@admin.register(Found_Report)
class FoundReportAdmin(admin.ModelAdmin):
    list_display = ('item', 'user', 'found_date', 'status', 'location')
    list_filter = ('status', 'found_date')
    search_fields = ('item__item_name', 'user__email', 'location')
    readonly_fields = ('found_date',)
    fieldsets = (
        ('Item Information', {'fields': ('user', 'item', 'location', 'description')}),
        ('Dates', {'fields': ('found_date',)}),
        ('Status', {'fields': ('status',)}),
    )

@admin.register(Claim)
class ClaimAdmin(admin.ModelAdmin):
    list_display = ('claim_id', 'user', 'found_report', 'status', 'fraud_flag', 'claim_date')
    list_filter = ('status', 'fraud_flag', 'claim_date')
    search_fields = ('user__email', 'found_report__item__item_name')
    actions = ['mark_approved', 'mark_rejected', 'flag_fraud']
    fieldsets = (
        ('Claim Information', {'fields': ('user', 'found_report', 'claim_description')}),
        ('AI Analysis', {'fields': ('similarity_score', 'fraud_score', 'fraud_flag')}),
        ('Status', {'fields': ('status', 'claim_date')}),
    )
    readonly_fields = ('claim_date', 'similarity_score', 'fraud_score')
    
    def mark_approved(self, request, queryset):
        queryset.update(status='approved')
    mark_approved.short_description = "Mark selected claims as Approved"
    
    def mark_rejected(self, request, queryset):
        queryset.update(status='rejected')
    mark_rejected.short_description = "Mark selected claims as Rejected"
    
    def flag_fraud(self, request, queryset):
        queryset.update(fraud_flag=True)
    flag_fraud.short_description = "Flag selected claims as Fraudulent"

@admin.register(Claim_Verification)
class ClaimVerificationAdmin(admin.ModelAdmin):
    list_display = ('verification_id', 'claim', 'admin', 'status', 'verified_at')
    list_filter = ('status', 'verified_at')
    search_fields = ('claim__user__email', 'admin__email')
    readonly_fields = ('verified_at',)

@admin.register(Match)
class MatchAdmin(admin.ModelAdmin):
    list_display = ('match_id', 'lost_report', 'found_report', 'similarity_score', 'matched_at')
    list_filter = ('matched_at',)
    search_fields = ('lost_report__item__item_name', 'found_report__item__item_name')
    readonly_fields = ('matched_at', 'similarity_score')

@admin.register(Activity_Log)
class ActivityLogAdmin(admin.ModelAdmin):
    list_display = ('log_id', 'user', 'action', 'timestamp')
    list_filter = ('timestamp',)
    search_fields = ('user__email', 'action')
    readonly_fields = ('timestamp', 'action')
    
    def has_add_permission(self, request):
        return False
    
    def has_change_permission(self, request, obj=None):
        return False
    
    def has_delete_permission(self, request, obj=None):
        return request.user.is_superuser
