from django.urls import path
from mailman_web.urls import urlpatterns as base_urlpatterns
from oidc_adapter import OIDCLogoutView

urlpatterns = [
    path('accounts/logout/', OIDCLogoutView.as_view(), name='account_logout'),
] + base_urlpatterns
