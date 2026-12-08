from urllib.parse import urlencode

from allauth.account.adapter import get_adapter
from allauth.account.views import LogoutView
from allauth.socialaccount.adapter import get_adapter as get_social_adapter
from allauth.socialaccount.providers.openid_connect.views import (
    OpenIDConnectOAuth2Adapter,
)
from django_mailman3.views.user_adapter import DisableSignupAdapter

OIDC_PROVIDER_ID = 'suseid'


class OIDCLogoutAdapter(DisableSignupAdapter):
    def get_logout_redirect_url(self, request):
        fallback_url = super().get_logout_redirect_url(request)

        try:
            oidc_adapter = OpenIDConnectOAuth2Adapter(request, OIDC_PROVIDER_ID)
            end_session_endpoint = oidc_adapter.openid_config.get('end_session_endpoint')
            if not end_session_endpoint:
                return fallback_url

            provider = get_social_adapter(request).get_provider(request, OIDC_PROVIDER_ID)
            params = {
                'client_id': provider.app.client_id,
                'post_logout_redirect_uri': request.build_absolute_uri('/'),
            }
            return f'{end_session_endpoint}?{urlencode(params)}'

        except Exception:
            return fallback_url


class OIDCLogoutView(LogoutView):
    def get_redirect_url(self):
        return get_adapter(self.request).get_logout_redirect_url(self.request)
