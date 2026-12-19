from django.urls import path

from . import views

urlpatterns = [
    path("search/image", views.ImageSearchView.as_view(), name="search-image"),
    path("search/image/config", views.ImageSearchConfigView.as_view(),
         name="search-image-config"),
]
