from django.urls import path

from . import views

urlpatterns = [
    path("promotions", views.PromotionListView.as_view(), name="promotions"),
]
