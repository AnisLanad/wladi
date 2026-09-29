from django.urls import path

from . import views

urlpatterns = [
    path("content", views.page_list, name="content-list"),
    path("content/<slug:slug>", views.page_detail, name="content-detail"),
    path("support/contact", views.contact, name="support-contact"),
]
