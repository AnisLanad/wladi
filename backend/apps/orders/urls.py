from django.urls import path

from . import views

urlpatterns = [
    path("payment-methods", views.PaymentMethodsView.as_view(), name="payment-methods"),
    path("orders", views.OrderCreateView.as_view(), name="orders"),
    path("orders/preview", views.CheckoutPreviewView.as_view(), name="orders-preview"),
    path("orders/<uuid:pk>", views.OrderDetailView.as_view(), name="order-detail"),
    path("orders/<uuid:pk>/cancel", views.OrderCancelView.as_view(), name="order-cancel"),
    path("orders/<uuid:pk>/receipt", views.OrderReceiptView.as_view(), name="order-receipt"),
    path("orders/<uuid:pk>/reorder", views.OrderReorderView.as_view(), name="order-reorder"),
    path(
        "orders/<uuid:pk>/receipt/file",
        views.OrderReceiptFileView.as_view(),
        name="order-receipt-file",
    ),
]
