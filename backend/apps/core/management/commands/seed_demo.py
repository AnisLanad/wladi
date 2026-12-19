"""Jeu de donnees de demonstration Wladi (enfants 0-18 ans) : `python manage.py seed_demo`.

Utilisable en production (contrairement a `seed_dev`) : rien n'est supprime sans `--purge`,
et chaque section est idempotente (catalogue par slug, clients par email ; commandes, avis,
favoris et panier ne sont crees que si les clients de demo n'en ont pas encore).

Options :
  --purge      retire d'abord les donnees de demo (detail dans PURGE_HELP ci-dessous) ;
               ne touche jamais aux comptes reels ni a leurs commandes
  --password   mot de passe des clients de demo (defaut : $DEMO_SEED_PASSWORD ou Demo1234!)
"""
import io
import logging
import os
from datetime import timedelta
from decimal import Decimal
from pathlib import Path

from django.contrib.auth import get_user_model
from django.core.files.base import ContentFile
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction
from django.utils import timezone
from PIL import Image, ImageDraw

from apps.core.demo import data as D

ASSETS = Path(__file__).resolve().parents[2] / "demo" / "assets"
logger = logging.getLogger(__name__)


def _asset(key):
    path = ASSETS / f"{key}.jpg"
    if not path.exists():
        raise CommandError(f"Visuel de demo introuvable : {path}")
    return ContentFile(path.read_bytes(), name=f"{key}.jpg")


def _thumb(key, size=(400, 400)):
    img = Image.open(ASSETS / f"{key}.jpg")
    img.thumbnail(size)
    buffer = io.BytesIO()
    img.save(buffer, format="WEBP", quality=80)
    return ContentFile(buffer.getvalue(), name=f"{key}.webp")


def _banner(key, size=(1200, 600)):
    """Recadrage centre au format banniere."""
    img = Image.open(ASSETS / f"{key}.jpg").convert("RGB")
    ratio = max(size[0] / img.width, size[1] / img.height)
    img = img.resize((round(img.width * ratio), round(img.height * ratio)))
    left = (img.width - size[0]) // 2
    top = (img.height - size[1]) // 2
    img = img.crop((left, top, left + size[0], top + size[1]))
    buffer = io.BytesIO()
    img.save(buffer, format="JPEG", quality=85)
    return ContentFile(buffer.getvalue(), name=f"banner-{key}.jpg")


def _receipt_image(order):
    """Faux recu de versement CCP (PNG) pour la file « Validations »."""
    img = Image.new("RGB", (900, 1200), (250, 250, 250))
    draw = ImageDraw.Draw(img)
    draw.rectangle((40, 40, 860, 1160), outline=(120, 120, 120), width=3)
    lines = [
        "ALGERIE POSTE — CCP", "RECU DE VERSEMENT", "",
        f"Beneficiaire : SARL Wladi", f"Compte : 0012345678 cle 67", "",
        f"Montant : {order.total:.2f} DZD", f"Motif : Commande {order.number}",
        f"Versant : {order.customer_name}", "",
        f"Date : {order.created_at:%d/%m/%Y %H:%M}", "", "Agence : Alger 1er Novembre",
    ]
    y = 90
    for line in lines:
        draw.text((80, y), line, fill=(30, 30, 30))
        y += 60
    buffer = io.BytesIO()
    img.save(buffer, format="PNG")
    return ContentFile(buffer.getvalue(), name=f"recu-{order.number}.png")


def _backdate(obj, when):
    """Force `created_at` / `updated_at` (auto_now*) apres creation."""
    fields = {}
    for name in ("created_at", "updated_at", "submitted_at"):
        if hasattr(obj, name):
            fields[name] = when
    type(obj).objects.filter(pk=obj.pk).update(**fields)


PURGE_HELP = (
    "Retire d'abord les donnees de demo, puis les recree. Supprime : les clients "
    f"@{D.DEMO_EMAIL_DOMAIN} (hors staff) avec leurs commandes, avis, favoris, panier, "
    "notifications et messages support ; les produits de demo (slugs actuels et anciens "
    "slugs du catalogue adulte) avec leurs images, variantes, avis, favoris et lignes de "
    "panier, y compris ceux des comptes reels ; les categories, marques et couleurs de demo "
    "devenues vides ; les bannieres, bandeaux, promotions et codes promo de demo (un code "
    "deja utilise par un compte reel est conserve) ; les notifications admin de demo. "
    "Conserve : tous les comptes reels (email hors @"
    f"{D.DEMO_EMAIL_DOMAIN}) et toutes leurs commandes intactes ; un produit de demo present "
    "dans une commande reelle est archive (statut « archive », sans categorie) au lieu "
    "d'etre supprime ; les produits, categories et marques crees hors demo ; la sequence "
    "des numeros de commande."
)


class Command(BaseCommand):
    help = ("Insere le jeu de donnees de demonstration Wladi (catalogue enfants 0-18 ans, "
            "clients, commandes). Idempotent ; --purge : " + PURGE_HELP)

    def add_arguments(self, parser):
        parser.add_argument("--purge", action="store_true", help=PURGE_HELP)
        parser.add_argument("--password", default=os.getenv("DEMO_SEED_PASSWORD", "Demo1234!"))

    def handle(self, *args, **options):
        self.now = timezone.now()
        self.password = options["password"]
        with transaction.atomic():
            if options["purge"]:
                self.purge()
            self.admin = self.ensure_admin()
            self.seed_settings()
            self.seed_catalog()
            self.seed_banners()
            self.seed_customers()
            self.seed_coupons()
            self.seed_promotion()
            self.seed_orders()
            self.seed_reviews()
            self.seed_favorites_and_cart()
            self.seed_support()
            self.seed_admin_notifications()
        self.stdout.write(self.style.SUCCESS(
            f"Donnees de demonstration en place. Clients de demo : "
            f"<prenom>.<nom>@{D.DEMO_EMAIL_DOMAIN} / {self.password}"
        ))

    # --- Outils ---------------------------------------------------------------------

    def log(self, message):
        self.stdout.write(f"  - {message}")

    def ensure_admin(self):
        User = get_user_model()
        admin = User.objects.filter(is_superuser=True, is_active=True).order_by("created_at").first()
        if admin is None:
            admin = User.objects.create_superuser("admin@demo.app", self.password,
                                                  first_name="Admin", last_name="Wladi")
            self.log(f"administrateur cree : {admin.email}")
        return admin

    def purge(self):
        """Retire les donnees de demo sans jamais toucher aux comptes reels ni a leurs
        commandes (cf. PURGE_HELP)."""
        from django.db.models import Q

        from apps.backoffice.models import AdminNotification
        from apps.catalog.models import Banner, Brand, Category, Color, Product, PromoStrip
        from apps.content.models import SupportTicket
        from apps.orders.models import Order, OrderItem
        from apps.promotions import services as promo_services
        from apps.promotions.models import Coupon, Promotion

        User = get_user_model()
        demo_users = User.objects.filter(email__iendswith=f"@{D.DEMO_EMAIL_DOMAIN}",
                                         is_staff=False)
        demo_orders = Order.objects.filter(user__in=demo_users)
        demo_order_links = [f"/orders/{pk}" for pk in demo_orders.values_list("pk", flat=True)]

        # 1. Promotions de demo : prix d'origine restaures avant suppression.
        for promotion in Promotion.objects.filter(
            name__in=[D.PROMOTION_NAME, *D.LEGACY_PROMOTION_NAMES]
        ):
            if promotion.is_applied:
                promo_services.revert_promotion(promotion)
            promotion.delete()

        # 2. Commandes des clients de demo (Order.user est PROTECT), puis les clients
        #    (cascade : avis, favoris, panier, notifications, adresses, enfants).
        count, _ = demo_orders.delete()
        self.log(f"purge commandes de demo : {count} objet(s)")
        tickets = SupportTicket.objects.filter(email__iendswith=f"@{D.DEMO_EMAIL_DOMAIN}")
        self.log(f"purge messages support de demo : {tickets.delete()[0]}")
        count, _ = demo_users.delete()
        self.log(f"purge clients de demo : {count} objet(s)")

        # 3. Produits de demo. Ceux qui figurent dans une commande reelle sont archives
        #    (la ligne de commande garde son lien) ; les autres sont supprimes (cascade :
        #    images, variantes, avis, favoris, lignes de panier, promotions).
        slugs = {row["slug"] for row in D.PRODUCTS + D.DRAFT_PRODUCTS}
        slugs.update(D.LEGACY_PRODUCT_SLUGS)
        products = Product.objects.filter(slug__in=slugs)
        in_real_orders = set(
            OrderItem.objects.filter(product__in=products).values_list("product_id", flat=True)
        )
        archived = products.filter(pk__in=in_real_orders).update(
            status=Product.Status.ARCHIVED, category=None, is_scheduled=False,
        )
        count, _ = products.exclude(pk__in=in_real_orders).delete()
        self.log(f"purge produits de demo : {count} objet(s), {archived} archive(s) "
                 f"(presents dans des commandes reelles)")

        # 4. Categories / marques / couleurs de demo, si plus rien ne les utilise.
        cat_slugs = {slug for slug, *_rest, children in D.CATEGORIES}
        cat_slugs.update(c[0] for *_r, children in D.CATEGORIES for c in children)
        cat_slugs.update(D.LEGACY_CATEGORY_SLUGS)
        kept = 0
        demo_categories = Category.objects.filter(slug__in=cat_slugs)
        for category in demo_categories.filter(parent__isnull=False):  # sous-categories
            if category.products.exists():
                kept += 1
            else:
                category.delete()
        for category in demo_categories.filter(parent__isnull=True):  # puis racines
            if category.products.exists() or category.children.exists():
                kept += 1
            else:
                category.delete()
        if kept:
            self.log(f"categories de demo conservees (produits hors demo) : {kept}")
        brands = Brand.objects.filter(name__in=[*D.BRANDS, *D.LEGACY_BRANDS],
                                      products__isnull=True)
        self.log(f"purge marques de demo : {brands.delete()[0]}")
        colors = Color.objects.filter(name__in=[c[0] for c in D.COLORS] + D.LEGACY_COLORS)
        self.log(f"purge couleurs de demo : {colors.delete()[0]}")

        # 5. Accueil, codes promo et notifications admin de demo.
        banners = Banner.objects.filter(title__in=[b[0] for b in D.BANNERS]
                                        + D.LEGACY_BANNER_TITLES)
        self.log(f"purge bannieres de demo : {banners.delete()[0]}")
        PromoStrip.objects.filter(text__in=[D.PROMO_STRIP, *D.LEGACY_PROMO_STRIPS]).delete()
        coupons = Coupon.objects.filter(code__in=[c[0] for c in D.COUPONS],
                                        redemptions__isnull=True)
        self.log(f"purge codes promo de demo : {coupons.delete()[0]}")
        notifications = AdminNotification.objects.filter(
            Q(link__in=demo_order_links)
            | Q(kind=AdminNotification.Kind.STOCK_ALERT, title="2 produits en rupture",
                body__in=[D.OUT_OF_STOCK_LABEL, "Denim jacket, Green bomber jacket"])
            | Q(kind=AdminNotification.Kind.PENDING_RECEIPT, title__endswith="reçu(s) en attente",
                body="Validation manuelle requise")
        )
        self.log(f"purge notifications admin de demo : {notifications.delete()[0]}")

    # --- Parametres -----------------------------------------------------------------

    def seed_settings(self):
        from apps.backoffice.models import StoreSettings
        from apps.orders.models import PaymentSettings

        store = StoreSettings.load()
        if not store.contact_email:
            store.contact_email = "contact@demo.app"
            store.contact_phone = "+213550000000"
            store.save()
        payment = PaymentSettings.load()
        if not payment.bank_name:
            payment.bank_name = "CPA — Crédit Populaire d'Algérie"
            payment.ccp_account = "0012345678 — Clé 67"
            payment.rib = "002 00012 345678901 23"
            payment.account_holder = "SARL Wladi"
            payment.save()
        self.log("parametres boutique / paiement : ok")

    # --- Catalogue ------------------------------------------------------------------

    def seed_catalog(self):
        from django.utils.text import slugify

        from apps.catalog.models import (
            Brand, Category, Color, Product, ProductAttribute, ProductImage, ProductVariant,
        )

        for position, (name, hex_value) in enumerate(D.COLORS):
            Color.objects.update_or_create(name=name, defaults={"hex": hex_value,
                                                                "position": position})
        self.brands = {
            name: Brand.objects.get_or_create(name=name, defaults={"slug": slugify(name)})[0]
            for name in D.BRANDS
        }

        self.categories = {}
        featured_rank = {slug: i for i, slug in enumerate(D.FEATURED_ORDER)}
        for position, (slug, name, image, featured, children) in enumerate(D.CATEGORIES):
            root = self._category(slug, name, image, featured, position, None, featured_rank)
            for child_position, (c_slug, c_name, c_image, c_featured) in enumerate(children):
                self._category(c_slug, c_name, c_image, c_featured, child_position, root,
                               featured_rank)

        created = 0
        for index, row in enumerate(D.PRODUCTS):
            product, was_created = Product.objects.get_or_create(
                slug=row["slug"],
                defaults={"name": row["name"], "sku": self._sku(f"WLD-{index + 1:04d}")},
            )
            created += was_created
            fit = row.get("fit", "")
            product.name = row["name"]
            product.category = self.categories[row["category"]]
            product.brand = self.brands.get(row.get("brand")) if row.get("brand") else None
            product.description = D.DESC[row.get("desc", "other")].format(fit=fit.lower())
            product.price = Decimal(row["price"])
            product.compare_at_price = Decimal(row["compare"]) if row.get("compare") else None
            product.status = Product.Status.PUBLISHED
            product.published_at = product.published_at or (self.now - timedelta(days=index))
            product.sold_count = row["sold"]
            product.rating_avg = Decimal(row["rating"])
            product.rating_count = row["rating_count"]
            product.fit = fit
            product.season = row.get("season", "")
            product.age_ranges = row["ages"]
            product.audience = row["audience"]
            product.allow_backorder = bool(row.get("backorder"))
            product.backorder_lead_time = row.get("backorder")
            product.save()

            if was_created or not product.images.exists():
                product.images.all().delete()
                for position, key in enumerate(row["images"]):
                    image = ProductImage(product=product, position=position)
                    image.image.save(f"{product.slug}-{position}.jpg", _asset(key), save=False)
                    image.thumbnail.save(f"{product.slug}-{position}.webp", _thumb(key),
                                         save=False)
                    image.save()
            product.attributes.all().delete()
            for position, (attr, value) in enumerate(row.get("attrs", [])):
                ProductAttribute.objects.create(product=product, name=attr, value=value,
                                                position=position)
            if was_created:
                sizes, colors = row.get("sizes", []), row.get("colors", [])
                combos = (
                    [{"size": s, "color": c} for s in sizes for c in colors] if sizes and colors
                    else [{"size": s} for s in sizes] if sizes
                    else [{"color": c} for c in colors] if colors
                    else [{}]
                )
                for n, options in enumerate(combos):
                    ProductVariant.objects.create(
                        product=product, options=options, sku=f"{product.sku}-{n + 1:02d}",
                        stock=row["stock"],
                    )
                product.stock = row["stock"] * len(combos)
                product.save(update_fields=["stock"])

        for row in D.DRAFT_PRODUCTS:
            product, was_created = Product.objects.get_or_create(
                slug=row["slug"],
                defaults={
                    "name": row["name"], "category": self.categories[row["category"]],
                    "brand": self.brands.get(row["brand"]) if row["brand"] else None,
                    "price": Decimal(row["price"]), "status": Product.Status.DRAFT,
                    "description": D.DESC["other"], "stock": 0,
                    "age_ranges": row["ages"], "audience": row["audience"],
                    "sku": self._sku(
                        f"WLD-{len(D.PRODUCTS) + D.DRAFT_PRODUCTS.index(row) + 1:04d}"),
                },
            )
            if was_created:
                if row["scheduled_days"]:
                    product.planned_launch_at = self.now + timedelta(days=row["scheduled_days"])
                    product.is_scheduled = True
                    product.save(update_fields=["planned_launch_at", "is_scheduled"])
                for position, key in enumerate(row["images"]):
                    image = ProductImage(product=product, position=position)
                    image.image.save(f"{product.slug}-{position}.jpg", _asset(key), save=False)
                    image.thumbnail.save(f"{product.slug}-{position}.webp", _thumb(key),
                                         save=False)
                    image.save()
        self.log(f"catalogue : {Category.objects.count()} categories, "
                 f"{Product.objects.count()} produits ({created} crees)")

    def _sku(self, sku):
        """SKU libre : suffixe aleatoire si un produit hors demo porte deja ce code."""
        import uuid

        from apps.catalog.models import Product

        if Product.objects.filter(sku=sku).exists():
            return f"{sku}-{uuid.uuid4().hex[:6].upper()}"
        return sku

    def _category(self, slug, name, image, featured, position, parent, featured_rank):
        from apps.catalog.models import Category

        category, created = Category.objects.get_or_create(
            slug=slug, defaults={"name": name, "parent": parent},
        )
        category.name = name
        category.parent = parent
        category.is_featured = featured
        # Position : ordre de la grille de l'accueil pour les mises en avant, sinon l'ordre
        # declare (les racines gardent l'ordre des onglets).
        category.position = featured_rank.get(slug, 50 + position) if parent else position
        if image and not category.image:
            category.image.save(f"{slug}.jpg", _asset(image), save=False)
        category.save()
        self.categories[slug] = category
        return category

    def seed_banners(self):
        from apps.catalog.models import Banner, PromoStrip

        for position, (title, subtitle, key, link, tab, crop) in enumerate(D.BANNERS):
            if Banner.objects.filter(title=title).exists():
                continue
            banner = Banner(title=title, subtitle=subtitle, tab=tab, position=position,
                            link=link)
            content = _banner(key) if crop else _asset(key)
            banner.image.save(f"banner-{position}.jpg", content, save=False)
            banner.save()
        PromoStrip.objects.get_or_create(text=D.PROMO_STRIP)
        self.log(f"bannieres : {Banner.objects.count()}")

    # --- Clients ------------------------------------------------------------------

    def seed_customers(self):
        from apps.addresses.models import Address

        User = get_user_model()
        self.customers = {}
        created = 0
        for key, first, last, phone, wilaya, commune, postcode, street in D.CUSTOMERS:
            email = f"{first}.{last.replace(' ', '')}@{D.DEMO_EMAIL_DOMAIN}".lower()
            user, was_created = User.objects.get_or_create(
                email=email,
                defaults={"first_name": first, "last_name": last, "phone": phone,
                          "is_verified": True},
            )
            if was_created:
                user.set_password(self.password)
                user.save()
                created += 1
            address, _ = Address.objects.get_or_create(
                user=user, street=street,
                defaults={"first_name": first, "last_name": last, "phone": phone,
                          "wilaya_id": wilaya, "commune_id": commune, "postcode": postcode,
                          "is_default": not user.addresses.filter(is_default=True).exists()},
            )
            self.customers[key] = (user, address)
        self.log(f"clients de demo : {len(D.CUSTOMERS)} ({created} crees)")

    # --- Promotions ----------------------------------------------------------------

    def seed_coupons(self):
        from apps.promotions.models import Coupon

        self.coupons = {}
        for code, name, kind, value, minimum, public, description in D.COUPONS:
            self.coupons[code], _ = Coupon.objects.get_or_create(
                code=code,
                defaults={
                    "name": name, "type": kind, "value": Decimal(value),
                    "min_order_amount": Decimal(minimum) if minimum else None,
                    "is_public": public, "description": description,
                    "ends_at": self.now + timedelta(days=90), "created_by": self.admin,
                },
            )
        self.log(f"codes promo : {len(self.coupons)}")

    def seed_promotion(self):
        from apps.catalog.models import Product
        from apps.promotions import services
        from apps.promotions.models import Promotion

        if Promotion.objects.filter(name=D.PROMOTION_NAME).exists():
            return
        products = list(Product.objects.filter(slug__in=D.SALE_PRODUCTS))
        services.save_promotion(self.admin, {
            "name": D.PROMOTION_NAME, "description": D.PROMOTION_DESCRIPTION,
            "discount_type": "percent", "value": Decimal("30"),
            "starts_at": self.now - timedelta(days=3), "ends_at": self.now + timedelta(days=30),
        }, products)
        self.log(f"promotion « {D.PROMOTION_NAME} » : {len(products)} produits")

    # --- Commandes -----------------------------------------------------------------

    def seed_orders(self):
        from apps.catalog.models import Product
        from apps.orders.models import Order
        from apps.orders.services import next_number

        demo_users = [user for user, _ in self.customers.values()]
        if Order.objects.filter(user__in=demo_users).exists():
            self.log("commandes de demo : deja presentes (non modifiees)")
            return
        self.products = {p.slug: p for p in Product.objects.prefetch_related("variants",
                                                                             "images")}
        # Les plus anciennes d'abord pour que les numeros suivent la chronologie.
        for spec in sorted(D.ORDERS, key=lambda s: -s[1]):
            self._order(spec, next_number)
        self.log(f"commandes de demo : {Order.objects.filter(user__in=demo_users).count()}")

    def _order(self, spec, next_number):
        from apps.notifications.models import Notification, NotificationType
        from apps.orders.models import (
            ConfirmationAttempt, Order, OrderItem, OrderStatus, PaymentMethod,
            PaymentReceipt, PaymentStatus,
        )
        from apps.orders.services import add_history, cancel_reason_label
        from apps.promotions.services import redeem
        from apps.shipping.models import DeliveryMode
        from apps.shipping.services import quote

        customer_key, days, status, method, lines, extra = spec
        user, address = self.customers[customer_key]
        created_at = self.now - timedelta(days=days)
        mode = extra.get("mode", DeliveryMode.HOME)

        subtotal = Decimal("0")
        prepared = []
        for slug, options, quantity in lines:
            product = self.products[slug]
            variant = next((v for v in product.variants.all() if v.options == options), None)
            unit_price = (variant.price if variant and variant.price else product.price)
            subtotal += unit_price * quantity
            prepared.append((product, variant, options, quantity, unit_price))

        shipping_quote = quote(address.wilaya, mode=mode, subtotal=subtotal)
        discount, label, coupon_code = Decimal("0"), "", ""
        coupon = self.coupons.get(extra.get("coupon", ""))
        if coupon is not None:
            discount, label, coupon_code = coupon.value, coupon.name, coupon.code
        shipping_fee = shipping_quote["fee"]
        order = Order.objects.create(
            number=next_number(created_at),
            user=user,
            status=OrderStatus.RECEIVED,
            subtotal=subtotal, discount=discount, discount_label=label, coupon_code=coupon_code,
            shipping_fee=shipping_fee, total=subtotal - discount + shipping_fee,
            payment_method=method,
            shipping={
                "first_name": address.first_name, "last_name": address.last_name,
                "phone": address.phone, "country": address.country,
                "wilaya": {"code": address.wilaya_id, "name": address.wilaya.name},
                "commune": {"id": address.commune_id, "name": address.commune.name},
                "postcode": address.postcode, "street": address.street,
                "mode": mode, "mode_label": DeliveryMode(mode).label,
                "delivery_days": shipping_quote["delivery_days"], "stopdesk": None,
            },
            wilaya_code=address.wilaya_id, customer_name=address.full_name,
            customer_phone=address.phone, delivery_mode=mode,
        )
        for product, variant, options, quantity, unit_price in prepared:
            main = product.images.first()
            OrderItem.objects.create(
                order=order, product=product, variant=variant, product_name=product.name,
                product_slug=product.slug,
                category_name=product.category.name if product.category_id else "",
                image=(main.thumbnail or main.image).url if main else "",
                sku=(variant.sku if variant and variant.sku else product.sku or ""),
                options=options, quantity=quantity, unit_price=unit_price,
                stock_deducted=quantity,
            )
            if status != OrderStatus.CANCELLED:
                holder = variant or product
                holder.stock = max(holder.stock - quantity, 0)
                holder.save(update_fields=["stock"])
                if variant is not None:
                    product.stock = sum(v.stock for v in product.variants.all())
                    product.save(update_fields=["stock"])
        if coupon is not None:
            redeem(coupon, user, order, discount)

        # Timeline : chaque etape atteinte est journalisee a une heure plausible.
        steps = {
            OrderStatus.RECEIVED: 0, OrderStatus.CONFIRMED: 1.25, OrderStatus.PREPARING: 2.5,
            OrderStatus.SHIPPED: 19, OrderStatus.OUT_FOR_DELIVERY: 48,
            OrderStatus.DELIVERED: 72,
        }
        order_of = list(steps)
        reached = order_of[:order_of.index(status) + 1] if status in steps else [
            OrderStatus.RECEIVED]
        stamps = {}
        for step in reached:
            when = created_at + timedelta(hours=steps[step])
            stamps[step] = when
            note = ""
            if step == OrderStatus.CONFIRMED:
                note = "Confirmée par téléphone"
            elif step == OrderStatus.SHIPPED and extra.get("tracking"):
                note = f"Suivi {extra['tracking']}"
            entry = add_history(order, step, actor=None if step == OrderStatus.RECEIVED
                                else self.admin, note=note)
            _backdate(entry, when)
            if step != OrderStatus.RECEIVED:
                notification = Notification.objects.create(
                    user=user, type=NotificationType.ORDER,
                    title=f"Commande {order.number}", body=OrderStatus(step).label,
                    data={"type": "order", "order_id": str(order.pk)},
                    read_at=when + timedelta(minutes=20) if days > 5 else None,
                )
                _backdate(notification, when)

        order.status = status
        order.confirmed_at = stamps.get(OrderStatus.CONFIRMED)
        order.shipped_at = stamps.get(OrderStatus.SHIPPED)
        order.delivered_at = stamps.get(OrderStatus.DELIVERED)
        order.tracking_number = extra.get("tracking", "")
        if status == OrderStatus.DELIVERED:
            order.payment_status = PaymentStatus.PAID

        # Appels de confirmation (Module 8).
        for n, result in enumerate(extra.get("calls", [])):
            when = created_at + timedelta(hours=2 + 4 * n)
            callback_at = self.now + timedelta(hours=3) if result == "callback_requested" else None
            attempt = ConfirmationAttempt.objects.create(
                order=order, admin=self.admin, result=result, callback_at=callback_at,
                notes="Rappeler après 18 h" if result == "callback_requested" else "",
            )
            _backdate(attempt, when)
            if result in ("unreachable", "wrong_number"):
                order.confirmation_attempts += 1
                order.next_callback_at = when + timedelta(minutes=30)
            elif result == "callback_requested":
                order.next_callback_at = callback_at

        # Annulation.
        if status == OrderStatus.CANCELLED:
            by, reason, note = extra["cancel"]
            when = created_at + timedelta(hours=6)
            order.cancel_reason = reason
            order.cancel_note = note
            order.cancelled_by = by
            order.cancelled_at = when
            order.next_callback_at = None
            entry = add_history(order, OrderStatus.CANCELLED,
                                actor=None if by == "customer" else self.admin,
                                note=" — ".join(p for p in (cancel_reason_label(reason), note)
                                                if p))
            _backdate(entry, when)

        # Recu de paiement (Module 7 : file « Validations »).
        receipt_status = extra.get("receipt")
        if receipt_status and method == PaymentMethod.BANK_TRANSFER:
            when = created_at + timedelta(hours=1)
            receipt = PaymentReceipt.objects.create(
                order=order, file=_receipt_image(order), content_type="image/png",
                original_name=f"recu-{order.number}.png",
            )
            if receipt_status == "approved":
                receipt.status = PaymentReceipt.Status.APPROVED
                receipt.validated_by = self.admin
                receipt.validated_at = when + timedelta(hours=2)
                receipt.save(update_fields=["status", "validated_by", "validated_at"])
                order.payment_status = (PaymentStatus.PAID if status == OrderStatus.DELIVERED
                                        else PaymentStatus.APPROVED)
            elif receipt_status == "rejected":
                receipt.status = PaymentReceipt.Status.REJECTED
                receipt.validated_by = self.admin
                receipt.validated_at = when + timedelta(hours=2)
                receipt.rejection_reason = "Montant illisible sur le reçu."
                receipt.save(update_fields=["status", "validated_by", "validated_at",
                                            "rejection_reason"])
                order.payment_status = PaymentStatus.REJECTED
            else:
                order.payment_status = PaymentStatus.RECEIPT_SUBMITTED
            _backdate(receipt, when)

        order.save()
        _backdate(order, created_at)
        Order.objects.filter(pk=order.pk).update(
            updated_at=max(stamps.values()) if stamps else created_at
        )

    # --- Avis, favoris, panier ----------------------------------------------------

    def seed_reviews(self):
        from apps.catalog.models import Product
        from apps.orders.models import Order, OrderStatus
        from apps.reviews.models import Review
        from apps.reviews.services import recompute_rating

        if Review.objects.filter(user__in=[u for u, _ in self.customers.values()]).exists():
            self.log("avis de demo : deja presents")
            return
        products = {p.slug: p for p in Product.objects.all()}
        for slug, customer, rating, title, comment, days, status in D.REVIEWS:
            user, _ = self.customers[customer]
            product = products[slug]
            order = Order.objects.filter(user=user, status=OrderStatus.DELIVERED,
                                         items__product=product).first()
            review = Review.objects.create(
                user=user, product=product, order=order, rating=rating, title=title,
                comment=comment, status=status,
                moderated_by=self.admin if status == "approved" else None,
                moderated_at=self.now - timedelta(days=days - 1) if status == "approved"
                else None,
            )
            _backdate(review, self.now - timedelta(days=days))
        for slug in {r[0] for r in D.REVIEWS}:
            # Les compteurs Figma (« 4.5 (234) ») sont conserves : on ne recalcule que si la
            # note moyenne des avis approuves est definie, en gardant le volume affiche.
            product = products[slug]
            shown = (product.rating_avg, product.rating_count)
            recompute_rating(product.pk)
            product.refresh_from_db()
            if product.rating_count < shown[1]:
                Product.objects.filter(pk=product.pk).update(
                    rating_avg=shown[0], rating_count=shown[1]
                )
        self.log(f"avis : {Review.objects.count()}")

    def seed_favorites_and_cart(self):
        from apps.cart.models import Cart, CartItem
        from apps.catalog.models import Product
        from apps.favorites.models import Favorite

        user, _ = self.customers["yacine"]
        if not Favorite.objects.filter(user=user).exists():
            for n, slug in enumerate(reversed(D.FAVORITES)):
                favorite = Favorite.objects.create(user=user, product=Product.objects.get(slug=slug))
                _backdate(favorite, self.now - timedelta(days=6 - n))
        cart, _ = Cart.objects.get_or_create(user=user)
        if not cart.items.exists():
            for slug, options, quantity in D.CART:
                product = Product.objects.get(slug=slug)
                variant = product.variants.filter(options=options).first()
                CartItem.objects.create(cart=cart, product=product, variant=variant,
                                        quantity=quantity, unit_price=product.price)
        self.log(f"favoris : {Favorite.objects.filter(user=user).count()}, "
                 f"panier : {cart.items.count()} ligne(s) ({user.email})")

    def seed_support(self):
        from apps.content.models import SupportTicket

        for name, customer, subject, message in D.SUPPORT_TICKETS:
            user, _ = self.customers[customer]
            SupportTicket.objects.get_or_create(
                email=user.email, message=message,
                defaults={"name": name, "subject": subject, "user": user, "phone": user.phone},
            )
        self.log(f"messages support : {SupportTicket.objects.count()}")

    def seed_admin_notifications(self):
        from apps.backoffice.models import AdminNotification
        from apps.backoffice.services import notify_admins
        from apps.orders.models import Order, OrderStatus, PaymentReceipt

        if AdminNotification.objects.filter(
            kind=AdminNotification.Kind.STOCK_ALERT, body=D.OUT_OF_STOCK_LABEL
        ).exists():
            return
        Kind = AdminNotification.Kind
        demo_users = [user for user, _ in self.customers.values()]
        for order in Order.objects.filter(status=OrderStatus.RECEIVED,
                                          user__in=demo_users).order_by("created_at")[:3]:
            notify_admins(Kind.NEW_ORDER, f"Nouvelle commande {order.number}",
                          body=f"{order.customer_name} · {order.total:.2f} {order.currency}",
                          link=f"/orders/{order.pk}")
        pending = PaymentReceipt.objects.filter(status=PaymentReceipt.Status.PENDING).count()
        if pending:
            notify_admins(Kind.PENDING_RECEIPT, f"{pending} reçu(s) en attente",
                          body="Validation manuelle requise", link="/validations")
        notify_admins(Kind.STOCK_ALERT, "2 produits en rupture",
                      body=D.OUT_OF_STOCK_LABEL, link="/catalogue")
        self.log(f"notifications admin : {AdminNotification.objects.count()}")
