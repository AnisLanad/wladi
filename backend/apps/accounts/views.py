from rest_framework import status
from rest_framework.decorators import (
    api_view,
    authentication_classes,
    permission_classes,
    throttle_classes,
)
from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from . import services
from .throttles import LoginThrottle, OtpThrottle, RegisterThrottle
from .serializers import (
    AvatarSerializer,
    CodeSerializer,
    DeleteAccountSerializer,
    EmailSerializer,
    GoogleLoginSerializer,
    LoginSerializer,
    PasswordChangeSerializer,
    ProfileUpdateSerializer,
    RefreshSerializer,
    RegisterSerializer,
    ResetPasswordSerializer,
    UserPreferencesSerializer,
    UserSerializer,
)


def _validated(serializer_class, request):
    serializer = serializer_class(data=request.data)
    serializer.is_valid(raise_exception=True)
    return serializer.validated_data


def public_endpoint(throttle=None):
    """Route sans authentification, avec limitation de debit optionnelle."""

    def decorator(view):
        # Pas d'authentification JWT : un Bearer expire ne doit pas bloquer la route.
        view = authentication_classes([])(permission_classes([AllowAny])(view))
        return throttle_classes([throttle] if throttle else [])(view)

    return decorator


@api_view(["POST"])
@public_endpoint(RegisterThrottle)
def register(request):
    user = services.register(**_validated(RegisterSerializer, request))
    return Response(
        {
            "user": UserSerializer(user).data,
            "message": "Compte créé. Un code de vérification a été envoyé par email.",
        },
        status=status.HTTP_201_CREATED,
    )


@api_view(["POST"])
@public_endpoint(LoginThrottle)
def login(request):
    return Response(services.login(request, **_validated(LoginSerializer, request)))


@api_view(["POST"])
@public_endpoint(LoginThrottle)
def google_login(request):
    """Connexion / inscription avec Google (jeton d'identite Firebase)."""
    return Response(services.google_login(request, **_validated(GoogleLoginSerializer, request)))


@api_view(["POST"])
@public_endpoint(OtpThrottle)
def verify_email(request):
    return Response(services.verify_email(request=request, **_validated(CodeSerializer, request)))


@api_view(["POST"])
@public_endpoint(OtpThrottle)
def resend_code(request):
    services.resend_verification(**_validated(EmailSerializer, request))
    return Response({"message": "Si un compte non vérifié existe, un nouveau code a été envoyé."})


@api_view(["POST"])
@public_endpoint(OtpThrottle)
def forgot_password(request):
    services.forgot_password(**_validated(EmailSerializer, request))
    return Response({"message": "Si un compte existe pour cet email, un code a été envoyé."})


@api_view(["POST"])
@public_endpoint(OtpThrottle)
def check_reset_code(request):
    data = _validated(CodeSerializer, request)
    services.check_otp(data["email"], "reset", data["code"], consume=False)
    return Response({"valid": True})


@api_view(["POST"])
@public_endpoint(OtpThrottle)
def reset_password(request):
    services.reset_password(**_validated(ResetPasswordSerializer, request))
    return Response({"message": "Mot de passe modifié. Vous pouvez vous connecter."})


@api_view(["POST"])
@public_endpoint()
def logout(request):
    services.revoke_refresh(_validated(RefreshSerializer, request)["refresh"])
    return Response(status=status.HTTP_204_NO_CONTENT)


@api_view(["GET"])
def me(request):
    return Response(UserSerializer(request.user).data)


@api_view(["POST"])
@public_endpoint()
def refresh(request):
    """Rotation du refresh token (l'ancien est blackliste) ; refuse une session revoquee."""
    return Response(services.rotate_refresh(_validated(RefreshSerializer, request)["refresh"]))


@api_view(["POST"])
@public_endpoint(LoginThrottle)
def admin_login(request):
    return Response(services.admin_login(request, **_validated(LoginSerializer, request)))


# --- Profil client (Module 9) ----------------------------------------------

def _session_id(request):
    token = getattr(request, "auth", None)
    return token.get(services.SESSION_CLAIM) if token is not None else None


class UserMeView(APIView):
    """GET / PATCH / DELETE /api/users/me (suppression = anonymisation)."""

    def get(self, request):
        return Response(UserSerializer(request.user).data)

    def patch(self, request):
        data = _validated(ProfileUpdateSerializer, request)
        return Response(UserSerializer(services.update_customer_profile(request.user, data)).data)

    def delete(self, request):
        serializer = DeleteAccountSerializer(data=request.data, context={"user": request.user})
        serializer.is_valid(raise_exception=True)
        services.delete_customer_account(request.user, **serializer.validated_data)
        return Response(status=status.HTTP_204_NO_CONTENT)


class UserAvatarView(APIView):
    """POST (multipart `avatar`) / DELETE /api/users/me/avatar"""

    parser_classes = (MultiPartParser, FormParser)

    def post(self, request):
        data = _validated(AvatarSerializer, request)
        user = services.set_customer_avatar(request.user, data["avatar"], request)
        return Response(UserSerializer(user).data)

    def delete(self, request):
        return Response(UserSerializer(services.set_customer_avatar(request.user, None)).data)


@api_view(["POST"])
def change_password(request):
    serializer = PasswordChangeSerializer(data=request.data, context={"user": request.user})
    serializer.is_valid(raise_exception=True)
    services.change_customer_password(
        request.user, **serializer.validated_data, current_session_id=_session_id(request)
    )
    return Response({"message": "Mot de passe modifié."})


class UserPreferencesView(APIView):
    """GET / PATCH /api/users/me/preferences"""

    def get(self, request):
        return Response(UserPreferencesSerializer(services.preferences_for(request.user)).data)

    def patch(self, request):
        serializer = UserPreferencesSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        prefs = services.update_preferences(request.user, serializer.validated_data)
        return Response(UserPreferencesSerializer(prefs).data)


@api_view(["GET"])
def summary(request):
    """Compteurs de l'ecran Profil (Figma 34) : `{ orders, cart, favorites }`."""
    return Response(services.profile_summary(request.user))
