"""Carnet d'adresses du client connecte (Module 6)."""
from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.shipping.services import excluded_wilaya_codes

from . import services
from .serializers import AddressSerializer, AddressWriteSerializer


def _context():
    return {"excluded_codes": excluded_wilaya_codes()}


def _data(address):
    return AddressSerializer(address, context=_context()).data


class AddressListView(APIView):
    """GET (adresse par defaut en premier) / POST /api/addresses"""

    def get(self, request):
        addresses = services.user_addresses(request.user)
        data = AddressSerializer(addresses, many=True, context=_context()).data
        return Response({"data": data, "meta": {"page": 1, "limit": len(data), "total": len(data)}})

    def post(self, request):
        serializer = AddressWriteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        address = services.create_address(request.user, serializer.validated_data)
        return Response(_data(address), status=status.HTTP_201_CREATED)


class AddressDetailView(APIView):
    """GET / PATCH / DELETE /api/addresses/<id> (404 si l'adresse n'est pas au client)."""

    def get(self, request, pk):
        return Response(_data(services.get_address(request.user, pk)))

    def patch(self, request, pk):
        address = services.get_address(request.user, pk)
        serializer = AddressWriteSerializer(address, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        address = services.update_address(address, serializer.validated_data)
        return Response(_data(address))

    def delete(self, request, pk):
        services.delete_address(services.get_address(request.user, pk))
        return Response(status=status.HTTP_204_NO_CONTENT)


class AddressDefaultView(APIView):
    """POST /api/addresses/<id>/default"""

    def post(self, request, pk):
        address = services.set_default(services.get_address(request.user, pk))
        return Response(_data(address))
