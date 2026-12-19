"""Données de démo pour les captures du guide admin (base de DEV uniquement).

Usage : docker exec -i laajouzi-backend-1 python manage.py shell < docs/guide-admin-src/seed_demo.py
Nettoyage : relancer avec DEMO_CLEAN=1 (supprime les clients @demo.lajouzi.dev et leurs commandes).
Tout ce qui est créé est rattaché à des comptes `*@demo.lajouzi.dev`.
"""
import io
import os
import random
from datetime import timedelta
from decimal import Decimal

from django.conf import settings
from django.contrib.auth import get_user_model
from django.core.files.base import ContentFile
from django.db import transaction
from django.utils import timezone

from apps.addresses.models import Address
from apps.catalog.models import Product
from apps.orders.models import (
    ConfirmationAttempt, Order, OrderItem, OrderStatus, OrderStatusHistory, PaymentReceipt,
)
from apps.orders.services import next_number
from apps.shipping.models import Commune, Wilaya

assert settings.DEBUG, "base de dev uniquement"
User = get_user_model()
DOMAIN = "demo.lajouzi.dev"

if os.getenv("DEMO_CLEAN"):
    users = User.objects.filter(email__endswith="@" + DOMAIN)
    Order.objects.filter(user__in=users).delete()
    users.delete()
    print("demo nettoyée")
    raise SystemExit

random.seed(7)
now = timezone.now()
admin = User.objects.get(email="admin@lajouzi.dev")

PEOPLE = [
    ("Amira", "Kaci", 16), ("Karim", "Benali", 31), ("Sofiane", "Haddad", 25), ("Lina", "Meziane", 9),
    ("Nassim", "Bouzid", 19), ("Yasmine", "Cherif", 15), ("Rayan", "Belkacem", 6), ("Imane", "Saadi", 23),
    ("Walid", "Mansouri", 13), ("Sarah", "Amrani", 5), ("Mehdi", "Toumi", 16), ("Nour", "Hamidi", 31),
    ("Anis", "Brahimi", 35), ("Kenza", "Ferhat", 16), ("Ilyes", "Rahmani", 42),
]
STREETS = ["Cité 500 logts, Bât. 12", "Rue Didouche Mourad", "Boulevard de l'ALN", "Lotissement El Nour, n° 8",
           "Rue des Martyrs", "Cité Djenane, Bloc C"]


def phone(i):
    return f"+2135{50 + i:02d}{random.randint(100000, 999999)}"


customers = []
for i, (fn, ln, wcode) in enumerate(PEOPLE):
    email = f"{fn.lower()}.{ln.lower()}@{DOMAIN}"
    user, created = User.objects.get_or_create(
        email=email, defaults=dict(first_name=fn, last_name=ln, phone=phone(i), is_verified=True),
    )
    if created:
        user.set_unusable_password()
        user.save()
        User.objects.filter(pk=user.pk).update(created_at=now - timedelta(days=random.randint(3, 80)))
    wilaya = Wilaya.objects.get(code=wcode)
    commune = Commune.objects.filter(wilaya=wilaya).order_by("id").first()
    addr = Address.objects.filter(user=user).first() or Address.objects.create(
        user=user, first_name=fn, last_name=ln, phone=user.phone, wilaya=wilaya, commune=commune,
        postcode=f"{wcode:02d}000", street=random.choice(STREETS), is_default=True,
    )
    customers.append((user, addr))

products = [p for p in Product.objects.filter(status=Product.Status.PUBLISHED) if p.price < 50000] or list(Product.objects.all())


def receipt_png(order):
    from PIL import Image, ImageDraw, ImageFont
    img = Image.new("RGB", (620, 860), "#ffffff")
    d = ImageDraw.Draw(img)
    try:
        big = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 34)
        mid = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 22)
    except OSError:
        big = mid = ImageFont.load_default()
    d.rectangle([0, 0, 620, 120], fill="#FFC20E")
    d.text((36, 40), "Reçu de versement", fill="#1a1a1a", font=big)
    rows = [("Date", (order.created_at + timedelta(hours=3)).strftime("%d/%m/%Y %H:%M")),
            ("Bénéficiaire", "SARL Ma Boutique"), ("Compte CCP", "0012345678 clé 67"),
            ("Donneur d'ordre", order.customer_name), ("Référence", order.number),
            ("Montant", f"{order.total:,.2f} DA".replace(",", " "))]
    y = 170
    for k, v in rows:
        d.text((36, y), k, fill="#777777", font=mid)
        d.text((300, y), v, fill="#111111", font=mid)
        y += 70
    d.line([36, y + 10, 584, y + 10], fill="#dddddd", width=2)
    d.text((36, y + 40), "Opération effectuée avec succès", fill="#00A844", font=mid)
    buf = io.BytesIO()
    img.save(buf, "PNG")
    return buf.getvalue()


# statut, jours dans le passé (min, max), poids
PLAN = (
    [("delivered", 4, 29)] * 20 + [("out_for_delivery", 1, 4)] * 3 + [("shipped", 1, 5)] * 5
    + [("preparing", 0, 2)] * 4 + [("confirmed", 0, 1)] * 3 + [("cancelled", 1, 25)] * 4
    + [("received", 0, 0)] * 7
)
FLOW = ["received", "confirmed", "preparing", "shipped", "out_for_delivery", "delivered"]

with transaction.atomic():
    if Order.objects.filter(user__email__endswith="@" + DOMAIN).exists():
        print("demo déjà présente")
        raise SystemExit
    for idx, (status, dmin, dmax) in enumerate(PLAN):
        user, addr = random.choice(customers)
        created = now - timedelta(days=random.randint(dmin, dmax), hours=random.randint(0, 9),
                                  minutes=random.randint(0, 59))
        if status == "received":
            created = now - timedelta(hours=random.randint(1, 7), minutes=random.randint(0, 59))
        mode = random.choice(["home", "home", "home", "stopdesk"])
        fee = Decimal("600.00") if mode == "home" else Decimal("400.00")
        method = "bank_transfer" if (status == "received" and idx % 3 == 0) or random.random() < 0.2 else "cod"
        picks = random.sample(products, k=random.choice([1, 1, 2, 3]))
        lines = [(p, random.choice([1, 1, 2])) for p in picks]
        subtotal = sum((p.price * q for p, q in lines), Decimal("0"))
        order = Order.objects.create(
            number=next_number(created), user=user, subtotal=subtotal, shipping_fee=fee,
            total=subtotal + fee, payment_method=method, status=status,
            payment_status="paid" if status == "delivered" else "pending",
            shipping={"mode": mode, "phone": addr.phone, "street": addr.street,
                      "wilaya": {"code": addr.wilaya_id, "name": addr.wilaya.name},
                      "commune": {"id": addr.commune_id, "name": addr.commune.name}, "country": "DZ",
                      "postcode": addr.postcode, "stopdesk": None, "first_name": addr.first_name,
                      "last_name": addr.last_name,
                      "mode_label": "Livraison à domicile" if mode == "home" else "Retrait en bureau Yalidine",
                      "delivery_days": "2-4" if mode == "home" else "2-3"},
            wilaya_code=addr.wilaya_id, customer_name=addr.full_name, customer_phone=addr.phone,
            delivery_mode=mode,
        )
        for p, q in lines:
            variant = p.variants.first()
            img = p.main_image
            OrderItem.objects.create(
                order=order, product=p, variant=variant, product_name=p.name, product_slug=p.slug,
                category_name=p.category.name if p.category_id else "",
                image=((img.thumbnail or img.image).url if img else ""),
                sku=(variant.sku if variant and variant.sku else p.sku or ""),
                options=(variant.options or {}) if variant else {}, quantity=q, unit_price=p.price,
            )
        # historique
        steps = FLOW[: FLOW.index(status) + 1] if status != "cancelled" else ["received", "cancelled"]
        t = created
        stamps = {}
        for s in steps:
            OrderStatusHistory.objects.create(order=order, status=s, changed_by=admin if s != "received" else user)
            stamps[s] = t
            t = t + timedelta(hours=random.randint(2, 20))
        for h in OrderStatusHistory.objects.filter(order=order):
            OrderStatusHistory.objects.filter(pk=h.pk).update(created_at=min(stamps[h.status], now))
        upd = dict(created_at=created, updated_at=min(t, now))
        if "confirmed" in stamps:
            upd["confirmed_at"] = min(stamps["confirmed"], now)
        if "shipped" in stamps:
            upd["shipped_at"] = min(stamps["shipped"], now)
            upd["tracking_number"] = f"YAL-2026-{random.randint(10000, 99999)}"
            upd["carrier_status"] = {"shipped": "En transit", "out_for_delivery": "Sorti en livraison",
                                     "delivered": "Livré"}[status]
        if status == "delivered":
            upd["delivered_at"] = min(stamps["delivered"], now)
        if status == "cancelled":
            upd.update(cancelled_at=min(stamps["cancelled"], now), cancelled_by=random.choice(["customer", "admin"]),
                       cancel_reason=random.choice(["changed_mind", "unreachable", "found_cheaper"]))
        Order.objects.filter(pk=order.pk).update(**upd)
        order.refresh_from_db()
        if status == "received":
            n = idx % 3
            for a in range(n):
                ConfirmationAttempt.objects.create(order=order, admin=admin, result="unreachable",
                                                   notes="Pas de réponse")
            if n:
                Order.objects.filter(pk=order.pk).update(
                    confirmation_attempts=n,
                    next_callback_at=now + timedelta(minutes=random.choice([-20, 25, 50])))
        if method == "bank_transfer" and status in ("received", "confirmed"):
            r = PaymentReceipt(order=order, content_type="image/png", original_name="recu.png")
            r.file.save(f"recu-{order.number}.png", ContentFile(receipt_png(order)), save=False)
            r.save()
            PaymentReceipt.objects.filter(pk=r.pk).update(submitted_at=created + timedelta(minutes=40))
            Order.objects.filter(pk=order.pk).update(payment_status="receipt_submitted")
print("demo ok:", Order.objects.filter(user__email__endswith="@" + DOMAIN).count(), "commandes")
