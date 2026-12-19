from django.urls import path

from . import views

urlpatterns = [
    path("interests", views.InterestListView.as_view(), name="interests"),
    path("children", views.ChildListView.as_view(), name="children"),
    path("children/<uuid:pk>", views.ChildDetailView.as_view(), name="child-detail"),
    path("users/me/interests", views.MyInterestsView.as_view(), name="users-me-interests"),
]
