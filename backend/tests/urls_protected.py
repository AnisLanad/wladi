"""URLconf isole utilise uniquement par les tests de permissions par defaut.

Expose une vue minimale sans `permission_classes` explicite afin de verifier
que `REST_FRAMEWORK.DEFAULT_PERMISSION_CLASSES = (IsAuthenticated,)` protege
bien toute route qui ne definit pas ses propres permissions.
"""
from django.urls import path
from rest_framework.response import Response
from rest_framework.views import APIView


class ProtectedPingView(APIView):
    def get(self, request):
        return Response({"ping": "pong"})


urlpatterns = [
    path("api/protected-ping", ProtectedPingView.as_view(), name="protected-ping"),
]
