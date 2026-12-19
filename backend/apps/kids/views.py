"""Enfants et centres d'interet de l'utilisateur connecte (Module 14)."""
from django.shortcuts import get_object_or_404
from rest_framework import generics, status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from . import services
from .models import Interest
from .serializers import (
    ChildrenReplaceSerializer,
    ChildSerializer,
    InterestSelectionSerializer,
    InterestSerializer,
)


class InterestListView(generics.ListAPIView):
    """GET /api/interests — referentiel public (non pagine)."""

    permission_classes = (AllowAny,)
    serializer_class = InterestSerializer
    pagination_class = None
    filter_backends = ()
    queryset = Interest.objects.filter(is_active=True)

    def list(self, request, *args, **kwargs):
        return Response({"data": self.get_serializer(self.get_queryset(), many=True).data})


class ChildListView(APIView):
    """GET /api/children, POST /api/children (ajout), PUT /api/children (remplacement)."""

    def get(self, request):
        items = services.children_of(request.user)
        return Response({"data": ChildSerializer(items, many=True).data})

    def post(self, request):
        serializer = ChildSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        child = services.add_child(request.user, serializer.validated_data)
        return Response(ChildSerializer(child).data, status=status.HTTP_201_CREATED)

    def put(self, request):
        serializer = ChildrenReplaceSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        items = services.replace_children(request.user, serializer.validated_data["children"])
        return Response({"data": ChildSerializer(items, many=True).data})


class ChildDetailView(APIView):
    """PATCH / DELETE /api/children/<id> — uniquement ses propres enfants (sinon 404)."""

    def _get(self, request, pk):
        return get_object_or_404(services.children_of(request.user), pk=pk)

    def patch(self, request, pk):
        child = self._get(request, pk)
        serializer = ChildSerializer(child, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)

    def delete(self, request, pk):
        self._get(request, pk).delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class MyInterestsView(APIView):
    """GET / PUT /api/users/me/interests."""

    def get(self, request):
        items = services.user_interests(request.user)
        return Response({"data": InterestSerializer(items, many=True).data})

    def put(self, request):
        serializer = InterestSelectionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        items = services.set_interests(request.user, serializer.validated_data["interests"])
        return Response({"data": InterestSerializer(items, many=True).data})
