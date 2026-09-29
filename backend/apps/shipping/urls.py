from django.urls import path

from . import views

urlpatterns = [
    path("geo/wilayas", views.WilayaListView.as_view(), name="geo-wilayas"),
    path("geo/communes", views.CommuneListView.as_view(), name="geo-communes"),
    path("shipping/quote", views.ShippingQuoteView.as_view(), name="shipping-quote"),
    path("shipping/info", views.ShippingInfoView.as_view(), name="shipping-info"),
    path("shipping/stopdesks", views.StopdeskListView.as_view(), name="shipping-stopdesks"),
]
