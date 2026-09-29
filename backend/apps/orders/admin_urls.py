from django.urls import path

from . import admin_views as views

urlpatterns = [
    path("orders", views.AdminOrderListView.as_view(), name="admin-orders"),
    path("orders/<uuid:pk>", views.AdminOrderDetailView.as_view(), name="admin-order-detail"),
    path(
        "orders/<uuid:pk>/confirm",
        views.AdminOrderConfirmView.as_view(),
        name="admin-order-confirm",
    ),
    path(
        "orders/<uuid:pk>/cancel", views.AdminOrderCancelView.as_view(), name="admin-order-cancel"
    ),
    path(
        "orders/<uuid:pk>/status", views.AdminOrderStatusView.as_view(), name="admin-order-status"
    ),
    path("orders/<uuid:pk>/ship", views.AdminOrderShipView.as_view(), name="admin-order-ship"),
    path(
        "orders/<uuid:pk>/receipt.pdf",
        views.AdminOrderDocumentView.as_view(),
        name="admin-order-document",
    ),
    path("receipts", views.AdminReceiptListView.as_view(), name="admin-receipts"),
    path(
        "receipts/<int:pk>/approve",
        views.AdminReceiptApproveView.as_view(),
        name="admin-receipt-approve",
    ),
    path(
        "receipts/<int:pk>/reject",
        views.AdminReceiptRejectView.as_view(),
        name="admin-receipt-reject",
    ),
    path("receipts/<int:pk>/file", views.AdminReceiptFileView.as_view(), name="admin-receipt-file"),
    path("settings/payment", views.PaymentSettingsView.as_view(), name="admin-settings-payment"),
    path(
        "settings/workflow", views.WorkflowSettingsView.as_view(), name="admin-settings-workflow"
    ),
    path("confirmations", views.AdminConfirmationListView.as_view(), name="admin-confirmations"),
    path(
        "confirmations/next",
        views.AdminConfirmationNextView.as_view(),
        name="admin-confirmation-next",
    ),
    path(
        "confirmations/<uuid:pk>",
        views.AdminConfirmationDetailView.as_view(),
        name="admin-confirmation-detail",
    ),
    path(
        "confirmations/<uuid:pk>/result",
        views.AdminConfirmationResultView.as_view(),
        name="admin-confirmation-result",
    ),
]
