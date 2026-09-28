from django.urls import path

from . import views

urlpatterns = [
    path("home", views.HomeView.as_view(), name="home"),
    path("categories", views.CategoryTreeView.as_view(), name="categories"),
    path(
        "categories/<slug:slug>/products",
        views.CategoryProductListView.as_view(),
        name="category-products",
    ),
    path("brands", views.BrandListView.as_view(), name="brands"),
    path("products", views.ProductListView.as_view(), name="products"),
    path("products/filters", views.ProductFiltersView.as_view(), name="product-filters"),
    path("products/<slug:slug>", views.ProductDetailView.as_view(), name="product-detail"),
    path("search", views.SearchSuggestionView.as_view(), name="search"),
    path("search/image", views.ImageSearchView.as_view(), name="search-image"),
]
