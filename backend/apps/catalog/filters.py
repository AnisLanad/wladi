"""Filtrage / tri / recherche des listes produits (publiques et admin)."""
import uuid

from django.contrib.postgres.search import SearchQuery, SearchRank
from django.db.models import F, Q

from . import services
from .models import (
    SEARCH_CONFIG,
    AgeRange,
    Audience,
    Category,
    Product,
    product_search_vector,
)

PUBLIC_SORTS = {
    "newest": ("-published_at", "-created_at"),
    "price_asc": ("price", "-created_at"),
    "price_desc": ("-price", "-created_at"),
    "popular": ("-sold_count", "-rating_avg"),
    "rating": ("-rating_avg", "-rating_count"),
}


def search(queryset, q):
    """Full-text Postgres (index GIN) + correspondance partielle sur nom / marque / categorie."""
    q = (q or "").strip()
    if not q:
        return queryset
    query = SearchQuery(q, config=SEARCH_CONFIG, search_type="websearch")
    return (
        queryset.annotate(search=product_search_vector(), rank=SearchRank(F("search"), query))
        .filter(
            Q(search=query)
            | Q(name__icontains=q)
            | Q(sku__iexact=q)
            | Q(brand__name__icontains=q)
            | Q(category__name__icontains=q)
        )
    )


def category_ids(slug):
    category = Category.objects.filter(slug=slug).first()
    return services.category_and_descendants(category) if category else []


def uuid_list(raw):
    """Identifiants produits `?ids=` : les valeurs invalides sont ignorees."""
    values = []
    for value in (raw or "").split(","):
        try:
            values.append(uuid.UUID(value.strip()))
        except ValueError:
            continue
    return values


def filter_products(queryset, params):
    """`params` : donnees validees par `ProductQuerySerializer`."""
    if params.get("ids") is not None:
        queryset = queryset.filter(pk__in=uuid_list(params["ids"]))
    if params.get("category"):
        queryset = queryset.filter(category_id__in=category_ids(params["category"]))
    if params.get("brand"):
        values = [v for v in params["brand"].split(",") if v]
        ids = [int(v) for v in values if v.isdigit()]
        queryset = queryset.filter(Q(brand__slug__in=values) | Q(brand_id__in=ids))
    if params.get("min_price") is not None:
        queryset = queryset.filter(price__gte=params["min_price"])
    if params.get("max_price") is not None:
        queryset = queryset.filter(price__lte=params["max_price"])
    for key in ("size", "color"):
        if params.get(key):
            wanted = Q()
            for value in params[key].split(","):
                wanted |= Q(**{f"variants__options__{key}__iexact": value.strip()})
            queryset = queryset.filter(wanted)
    for key in ("fit", "season"):
        if params.get(key):
            queryset = queryset.filter(**{f"{key}__in": params[key].split(",")})
    if params.get("age"):
        ages = [a for a in (v.strip() for v in params["age"].split(",")) if a in AgeRange.values]
        if ages:
            queryset = queryset.filter(Q(age_ranges__overlap=ages) | Q(age_ranges=[]))
    if params.get("audience") and params["audience"] != Audience.UNISEX:
        queryset = queryset.filter(audience__in=[params["audience"], Audience.UNISEX])
    if params.get("min_rating") is not None:
        queryset = queryset.filter(rating_avg__gte=params["min_rating"])
    if params.get("in_stock") is True:
        queryset = queryset.filter(Q(stock__gt=0) | Q(allow_backorder=True))
    elif params.get("in_stock") is False:
        queryset = queryset.with_stock_status(Product.StockStatus.OUT_OF_STOCK)

    if params.get("on_sale"):
        queryset = queryset.filter(compare_at_price__gt=F("price"))
    if params.get("promotion"):
        queryset = queryset.filter(
            promotion_items__promotion_id=params["promotion"],
            promotion_items__promotion__is_applied=True,
        )

    q = params.get("q")
    queryset = search(queryset, q)
    sort = params.get("sort") or ("relevance" if q else "newest")
    if sort == "relevance" and q:
        order = ("-rank", "-sold_count")
    else:
        order = PUBLIC_SORTS.get(sort, PUBLIC_SORTS["newest"])
    # `distinct` : les jointures sur variantes peuvent dupliquer les produits.
    return queryset.distinct().order_by(*order)
