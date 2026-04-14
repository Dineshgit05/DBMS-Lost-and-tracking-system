from django import forms
from django.contrib.auth import get_user_model
from django.contrib.auth.forms import UserCreationForm
from .models import Lost_Request, Found_Request

User = get_user_model()

CATEGORY_CHOICES = [
    ('Electronics', 'Electronics'),
    ('Clothing', 'Clothing'),
    ('Accessories', 'Accessories'),
    ('Documents', 'Documents'),
    ('Keys', 'Keys'),
    ('Bags', 'Bags'),
    ('Jewelry', 'Jewelry'),
    ('Sports', 'Sports Equipment'),
    ('Other', 'Other'),
]

class CustomUserCreationForm(UserCreationForm):
    class Meta:
        model = User
        fields = ('name', 'email')

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        # We don't use username in our custom model, UserCreationForm uses it implicitly so we must override it
        if 'username' in self.fields:
            del self.fields['username']

class LostItemForm(forms.Form):
    item_name = forms.CharField(max_length=255, widget=forms.TextInput(attrs={'class': 'form-control', 'placeholder': 'Item name'}))
    category = forms.ChoiceField(choices=CATEGORY_CHOICES, widget=forms.Select(attrs={'class': 'form-control'}))
    description = forms.CharField(widget=forms.Textarea(attrs={'rows': 3, 'class': 'form-control', 'placeholder': 'Describe the item...'}))
    location = forms.CharField(max_length=255, widget=forms.TextInput(attrs={'class': 'form-control', 'placeholder': 'Where was it lost?'}))
    lost_date = forms.DateField(widget=forms.DateInput(attrs={'type': 'date', 'class': 'form-control'}))
    
    def save(self, user):
        """Save form data as Lost_Request"""
        return Lost_Request.objects.create(
            user=user,
            item_name=self.cleaned_data['item_name'],
            description=self.cleaned_data['description'],
            location=self.cleaned_data['location'],
            lost_date=self.cleaned_data['lost_date']
        )

class FoundItemForm(forms.Form):
    item_name = forms.CharField(max_length=255, widget=forms.TextInput(attrs={'class': 'form-control', 'placeholder': 'Item name'}))
    category = forms.ChoiceField(choices=CATEGORY_CHOICES, widget=forms.Select(attrs={'class': 'form-control'}))
    description = forms.CharField(widget=forms.Textarea(attrs={'rows': 3, 'class': 'form-control', 'placeholder': 'Describe the item...'}))
    location = forms.CharField(max_length=255, widget=forms.TextInput(attrs={'class': 'form-control', 'placeholder': 'Where was it found?'}))
    found_date = forms.DateField(widget=forms.DateInput(attrs={'type': 'date', 'class': 'form-control'}))
    
    def save(self, user):
        """Save form data as Found_Request"""
        return Found_Request.objects.create(
            user=user,
            item_name=self.cleaned_data['item_name'],
            description=self.cleaned_data['description'],
            location=self.cleaned_data['location'],
            found_date=self.cleaned_data['found_date']
        )
