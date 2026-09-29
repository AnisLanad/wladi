from django.urls import path

from . import views

urlpatterns = [
    path("addresses", views.AddressListView.as_view(), name="addresses"),
    path("addresses/<uuid:pk>", views.AddressDetailView.as_view(), name="address-detail"),
    path(
        "addresses/<uuid:pk>/default", views.AddressDefaultView.as_view(), name="address-default"
    ),
]
