"""Regles metier du panier (Module 5).

- quantite >= 1, <= stock disponible (sauf precommande), <= `max_qty_per_order` ;
- prix toujours recalcules cote serveur a la lecture (le client n'envoie jamais de prix) ;
- produit non publie -> ligne `unavailable` ; seules les lignes cochees et disponibles
  comptent dans le total et autorisent le checkout.
"""
from dataclasses import dataclass
from decimal import Decimal

from django.db import transaction
from django.db.models import Q
from rest_framework import status

from apps.backoffice.models import StoreSettings
from apps.catalog.models import Product, ProductVariant
from apps.core.exceptions import ApiError
from apps.promotions import services as promotion_services

from .models import Cart, CartItem

# Nombre maximum de lignes acceptees par la fusion / l'apercu d'un panier invite.
MERGE_LIMIT = 100
RECOMMENDATION_LIMIT = 10
ZERO = Decimal("0.00")


class LineStatus:
    AVAILABLE = "available"
    UNAVAILABLE = "unavailable"
    OUT_OF_STOCK = "out_of_stock"
    INSUFFICIENT_STOCK = "insufficient_stock"


def max_qty_per_order():
    return StoreSettings.load().max_qty_per_order


def _business_error(message, code, **details):
    return ApiError(
        message,
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        error_code=code,
        details=details or None,
    )


# --- Prix / stock -----------------------------------------------------------------

def current_price(product, variant):
    if variant is not None and variant.price is not None:
        return variant.price
    return product.price


def available_stock(product, variant):
    """Stock disponible de la ligne ; `None` = illimite (precommande autorisee)."""
    if product.allow_backorder:
        return None
    stock = variant.stock if variant is not None else product.stock
    return max(stock, 0)


def max_quantity(product, variant, limit):
    """Quantite maximale commandable pour une ligne (0 = rupture)."""
    stock = available_stock(product, variant)
    return limit if stock is None else min(limit, stock)


def check_quantity(product, variant, quantity, limit=None):
    """Leve une erreur 422 si la quantite demandee n'est pas commandable."""
    if product.status != Product.Status.PUBLISHED:
        raise _business_error("Ce produit n'est plus disponible.", "PRODUCT_UNAVAILABLE")
    limit = max_qty_per_order() if limit is None else limit
    if quantity > limit:
        raise _business_error(
            f"Quantité maximale par article : {limit}.",
            "MAX_QUANTITY_EXCEEDED",
            max_quantity=limit,
        )
    stock = available_stock(product, variant)
    if stock is not None and stock <= 0:
        raise _business_error("Ce produit est en rupture de stock.", "OUT_OF_STOCK", available=0)
    if stock is not None and quantity > stock:
        raise _business_error(
            f"Stock insuffisant : {stock} disponible(s).",
            "INSUFFICIENT_STOCK",
            available=stock,
        )


def resolve_variant(product, variant_id=None, options=None):
    """Variante designee par id ou par options (`{size, color}`).

    Sans precision, prend la variante par defaut (ajout rapide du « + » des cartes) :
    la premiere en stock, sinon la premiere. `None` si le produit n'a pas de variante.
    """
    variants = list(product.variants.all())
    if variant_id is not None:
        for variant in variants:
            if variant.pk == variant_id:
                return variant
        raise _business_error("Cette variante n'existe pas pour ce produit.", "INVALID_VARIANT")
    if options:
        wanted = {k: str(v).strip().lower() for k, v in options.items() if v not in (None, "")}
        for variant in variants:
            opts = {k: str(v).strip().lower() for k, v in (variant.options or {}).items()}
            if all(opts.get(k) == v for k, v in wanted.items()):
                return variant
        raise _business_error("Cette combinaison taille / couleur n'existe pas.", "INVALID_VARIANT")
    if not variants:
        return None
    return next((v for v in variants if v.stock > 0), variants[0])


# --- Lecture ----------------------------------------------------------------------

@dataclass
class CartLine:
    """Ligne calculee (panier en base ou panier invite a apercevoir)."""

    product: Product
    variant: ProductVariant | None
    quantity: int
    selected: bool
    item: CartItem | None = None
    previous_price: Decimal | None = None

    unit_price: Decimal = ZERO
    status: str = LineStatus.AVAILABLE
    available: int | None = None
    max_quantity: int = 0

    @property
    def line_total(self):
        return self.unit_price * self.quantity

    @property
    def price_changed(self):
        return self.previous_price is not None and self.previous_price != self.unit_price

    @property
    def is_backorder(self):
        stock = self.variant.stock if self.variant is not None else self.product.stock
        return self.product.allow_backorder and stock <= 0

    @property
    def is_orderable(self):
        return self.status == LineStatus.AVAILABLE


def evaluate(line, limit):
    """Renseigne prix courant, statut et bornes de quantite d'une ligne."""
    product, variant = line.product, line.variant
    line.unit_price = current_price(product, variant)
    line.available = available_stock(product, variant)
    line.max_quantity = max_quantity(product, variant, limit)
    if product.status != Product.Status.PUBLISHED:
        line.status = LineStatus.UNAVAILABLE
    elif line.available is not None and line.available <= 0:
        line.status = LineStatus.OUT_OF_STOCK
    elif line.quantity > line.max_quantity:
        line.status = LineStatus.INSUFFICIENT_STOCK
    else:
        line.status = LineStatus.AVAILABLE
    return line


def summarize(lines, limit, *, coupon=None, user=None):
    selected = [line for line in lines if line.selected]
    orderable = [line for line in selected if line.is_orderable]
    subtotal = sum((line.line_total for line in orderable), ZERO)
    savings = sum(
        (
            (line.product.compare_at_price - line.unit_price) * line.quantity
            for line in orderable
            if line.product.compare_at_price and line.product.compare_at_price > line.unit_price
        ),
        ZERO,
    )
    # Code promo (Module 12) : revalide a chaque lecture ; un code devenu invalide
    # (seuil, expiration...) reste attache au panier avec son erreur et une remise nulle.
    discount, coupon_info = ZERO, None
    if coupon is not None:
        discount, error = promotion_services.evaluate_coupon(coupon, user, subtotal)
        coupon_info = promotion_services.coupon_payload(coupon, discount=discount, error=error)
    return {
        "count": len(lines),
        "quantity": sum(line.quantity for line in lines),
        "selected_count": len(selected),
        "subtotal": subtotal,
        "savings": savings,
        "discount": discount,
        "total": subtotal - discount,
        "coupon": coupon_info,
        "currency": StoreSettings.load().currency,
        "max_qty_per_order": limit,
        "has_issues": any(not line.is_orderable for line in lines),
        "can_checkout": bool(selected) and len(orderable) == len(selected),
    }


def _items_queryset(cart):
    return cart.items.select_related(
        "product", "product__category", "product__category__parent", "product__brand", "variant"
    ).prefetch_related("product__images")


def get_cart(user):
    cart, _ = Cart.objects.select_related("coupon").get_or_create(user=user)
    return cart


def read_cart(user):
    """Lignes du panier avec prix recalcules ; met a jour l'instantane de prix."""
    cart = get_cart(user)
    limit = max_qty_per_order()
    lines, changed = [], []
    for item in _items_queryset(cart):
        line = evaluate(
            CartLine(
                product=item.product,
                variant=item.variant,
                quantity=item.quantity,
                selected=item.selected,
                item=item,
                previous_price=item.unit_price,
            ),
            limit,
        )
        if line.price_changed:
            item.unit_price = line.unit_price
            changed.append(item)
        lines.append(line)
    if changed:
        CartItem.objects.bulk_update(changed, ["unit_price"])
    return lines, summarize(lines, limit, coupon=cart.coupon, user=user)


def preview(entries):
    """Panier invite (local au mobile) evalue avec les prix / stocks du serveur.

    Les produits inconnus et les variantes disparues sont ignores (le mobile les retire).
    """
    limit = max_qty_per_order()
    entries = entries[:MERGE_LIMIT]
    products = {
        p.pk: p
        for p in Product.objects.filter(pk__in=[e["product_id"] for e in entries])
        .select_related("category", "category__parent", "brand")
        .prefetch_related("images", "variants")
    }
    lines, seen = [], set()
    for entry in entries:
        product = products.get(entry["product_id"])
        if product is None:
            continue
        try:
            variant = resolve_variant(product, entry.get("variant_id"))
        except ApiError:
            continue
        key = (product.pk, variant.pk if variant else None)
        if key in seen:
            continue
        seen.add(key)
        lines.append(
            evaluate(
                CartLine(
                    product=product,
                    variant=variant,
                    quantity=entry["quantity"],
                    selected=entry.get("selected", True),
                ),
                limit,
            )
        )
    return lines, summarize(lines, limit)


# --- Ecriture ---------------------------------------------------------------------

def _locked_cart(user):
    cart = get_cart(user)
    return Cart.objects.select_for_update().get(pk=cart.pk)


@transaction.atomic
def add_item(user, product, variant, quantity):
    """Ajoute au panier ; une ligne existante (meme produit + variante) est cumulee."""
    cart = _locked_cart(user)
    item = CartItem.objects.filter(cart=cart, product=product, variant=variant).first()
    total = quantity + (item.quantity if item else 0)
    check_quantity(product, variant, total)
    price = current_price(product, variant)
    if item is None:
        item = CartItem.objects.create(
            cart=cart, product=product, variant=variant, quantity=total, unit_price=price
        )
    else:
        item.quantity, item.unit_price, item.selected = total, price, True
        item.save(update_fields=["quantity", "unit_price", "selected", "updated_at"])
    cart.save(update_fields=["updated_at"])
    return item


@transaction.atomic
def update_item(item, *, quantity=None, selected=None):
    fields = ["updated_at"]
    if quantity is not None and quantity != item.quantity:
        # Diminuer la quantite reste toujours possible (resorber une ligne en exces).
        if quantity > item.quantity:
            check_quantity(item.product, item.variant, quantity)
        item.quantity = quantity
        fields.append("quantity")
    if selected is not None:
        item.selected = selected
        fields.append("selected")
    item.save(update_fields=fields)
    item.cart.save(update_fields=["updated_at"])
    return item


def remove_item(item):
    cart = item.cart
    item.delete()
    cart.save(update_fields=["updated_at"])


def clear(user):
    get_cart(user).items.all().delete()


def select_all(user, selected):
    get_cart(user).items.update(selected=selected)


@transaction.atomic
def merge(user, entries):
    """Reprend le panier invite dans le compte a la connexion.

    Les quantites s'ajoutent a celles du compte puis sont plafonnees (stock, max par
    article) ; les produits inconnus, non publies ou en rupture sont ignores.
    """
    cart = _locked_cart(user)
    limit = max_qty_per_order()
    entries = entries[:MERGE_LIMIT]
    products = {
        p.pk: p
        for p in Product.objects.published()
        .filter(pk__in=[e["product_id"] for e in entries])
        .prefetch_related("variants")
    }
    existing = {(i.product_id, i.variant_id): i for i in cart.items.all()}
    for entry in entries:
        product = products.get(entry["product_id"])
        if product is None:
            continue
        try:
            variant = resolve_variant(product, entry.get("variant_id"))
        except ApiError:
            continue
        key = (product.pk, variant.pk if variant else None)
        item = existing.get(key)
        wanted = entry["quantity"] + (item.quantity if item else 0)
        quantity = min(wanted, max_quantity(product, variant, limit))
        if quantity <= 0:
            continue
        price = current_price(product, variant)
        if item is None:
            existing[key] = CartItem.objects.create(
                cart=cart,
                product=product,
                variant=variant,
                quantity=quantity,
                unit_price=price,
                selected=entry.get("selected", True),
            )
        else:
            item.quantity, item.unit_price = quantity, price
            item.save(update_fields=["quantity", "unit_price", "updated_at"])
    cart.save(update_fields=["updated_at"])


# --- Recommandations --------------------------------------------------------------

def recommendations(product_ids, limit=RECOMMENDATION_LIMIT):
    """« You might also like » : meilleures ventes des categories du panier, puis
    meilleures ventes du catalogue ; jamais un produit deja present dans le panier."""
    published = Product.objects.published()
    in_cart = list(Product.objects.filter(pk__in=product_ids).select_related("category"))
    category_ids = {p.category_id for p in in_cart if p.category_id}
    parent_ids = {p.category.parent_id or p.category_id for p in in_cart if p.category_id}
    excluded = [p.pk for p in in_cart]

    picked = []
    if category_ids:
        related = (
            published.filter(Q(category_id__in=category_ids) | Q(category__parent_id__in=parent_ids))
            .exclude(pk__in=excluded)
            .order_by("-sold_count", "-created_at")
            .values_list("pk", flat=True)[:limit]
        )
        picked = list(related)
    if len(picked) < limit:
        popular = (
            published.exclude(pk__in=excluded + picked)
            .order_by("-sold_count", "-created_at")
            .values_list("pk", flat=True)[: limit - len(picked)]
        )
        picked += list(popular)

    products = {
        p.pk: p
        for p in published.filter(pk__in=picked)
        .select_related("category", "category__parent", "brand")
        .prefetch_related("images")
    }
    return [products[pk] for pk in picked if pk in products]


# --- Code promo (Module 12) -------------------------------------------------------

def apply_coupon(user, code):
    """Attache un code au panier ; 422 explicite s'il n'est pas utilisable maintenant
    (sous-total = lignes cochees et disponibles)."""
    coupon = promotion_services.find_coupon(code)
    _, summary = read_cart(user)
    promotion_services.validate_coupon(coupon, user, summary["subtotal"])
    Cart.objects.filter(pk=get_cart(user).pk).update(coupon=coupon)
    return coupon


def remove_coupon(user):
    Cart.objects.filter(pk=get_cart(user).pk).update(coupon=None)
