from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.urls import include, path

# Back-office Next.js : chaque app expose ses routes admin dans `admin_urls.py`
# (permission IsAdmin imposee, cf. apps/core/admin_api.py et le controle core.E001).
admin_api_patterns = [
    path("", include("apps.accounts.admin_urls")),
    path("", include("apps.backoffice.admin_urls")),
    path("", include("apps.catalog.admin_urls")),
    path("", include("apps.shipping.admin_urls")),
    path("", include("apps.orders.admin_urls")),
    path("", include("apps.content.admin_urls")),
    path("", include("apps.notifications.admin_urls")),
    path("", include("apps.reviews.admin_urls")),
    path("", include("apps.promotions.admin_urls")),
    path("", include("apps.dashboard.admin_urls")),
    path("", include("apps.tryon.admin_urls")),
    path("", include("apps.imagesearch.admin_urls")),
]

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/admin/", include(admin_api_patterns)),
    path("api/", include("apps.core.urls")),
    path("api/", include("apps.accounts.urls")),
    path("api/", include("apps.catalog.urls")),
    path("api/", include("apps.favorites.urls")),
    path("api/", include("apps.cart.urls")),
    path("api/", include("apps.shipping.urls")),
    path("api/", include("apps.addresses.urls")),
    path("api/", include("apps.orders.urls")),
    path("api/", include("apps.content.urls")),
    path("api/", include("apps.notifications.urls")),
    path("api/", include("apps.reviews.urls")),
    path("api/", include("apps.promotions.urls")),
    path("api/", include("apps.kids.urls")),
    path("api/", include("apps.tryon.urls")),
    path("api/", include("apps.imagesearch.urls")),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
