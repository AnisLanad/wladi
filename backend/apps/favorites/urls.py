from django.urls import path

from . import views

urlpatterns = [
    path("favorites", views.FavoriteListView.as_view(), name="favorites"),
    path("favorites/ids", views.FavoriteIdsView.as_view(), name="favorites-ids"),
    path("favorites/merge", views.FavoriteMergeView.as_view(), name="favorites-merge"),
    path(
        "favorites/<uuid:product_id>",
        views.FavoriteDetailView.as_view(),
        name="favorite-detail",
    ),
]
