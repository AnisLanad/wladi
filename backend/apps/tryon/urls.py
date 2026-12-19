from django.urls import path

from . import views

urlpatterns = [
    path("tryon", views.TryOnCreateView.as_view(), name="tryon-create"),
    path("tryon/config", views.TryOnConfigView.as_view(), name="tryon-config"),
    path("tryon/<uuid:pk>", views.TryOnDetailView.as_view(), name="tryon-detail"),
]
