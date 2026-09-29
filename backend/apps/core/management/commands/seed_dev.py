"""Donnees de developpement : `python manage.py seed_dev`.

Idempotent : relancer la commande ne cree pas de doublons.
Chaque module metier ajoute ses donnees dans une methode `seed_<module>`
appelee depuis `handle` (catalogue : Module 3).
"""
import os

from django.conf import settings
from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction

DEV_ADMIN = {"email": "admin@lajouzi.dev", "first_name": "Admin", "last_name": "Lajouzi"}
DEV_CUSTOMER = {
    "email": "client@lajouzi.dev",
    "first_name": "Yacine",
    "last_name": "Belouifa",
    "phone": "+213555000000",
}


class Command(BaseCommand):
    help = "Insere des donnees de developpement (utilisateurs, puis donnees des modules)."

    def handle(self, *args, **options):
        if not settings.DEBUG:
            raise CommandError("seed_dev est reserve a l'environnement de developpement (DEBUG=true).")

        password = os.getenv("DEV_SEED_PASSWORD", "motdepasse123")
        with transaction.atomic():
            admin = self.seed_users(password)
            self.seed_backoffice(admin)
            self.seed_catalog()
            self.seed_support()
            self.seed_reviews()
            self.seed_promotions(admin)

        self.stdout.write(self.style.SUCCESS("Donnees de developpement inserees."))

    def seed_users(self, password):
        User = get_user_model()

        admin, created = User.objects.get_or_create(
            email=DEV_ADMIN["email"],
            defaults={
                **{k: v for k, v in DEV_ADMIN.items() if k != "email"},
                "is_staff": True,
                "is_superuser": True,
                "is_verified": True,
                "role": User.Role.ADMIN,
            },
        )
        if created:
            admin.set_password(password)
            admin.save()
        self._report("admin", admin.email, created)

        customer, created = User.objects.get_or_create(
            email=DEV_CUSTOMER["email"],
            defaults={
                **{k: v for k, v in DEV_CUSTOMER.items() if k != "email"},
                "is_verified": True,
            },
        )
        if created:
            customer.set_password(password)
            customer.save()
        self._report("client", customer.email, created)
        return admin

    def seed_support(self):
        """Deux messages « Nous contacter » de demo (Module 9) ; les pages sont creees par migration."""
        from apps.content.models import SupportTicket

        demo = (
            ("Karim B.", "karim@example.dz", SupportTicket.Subject.DELIVERY,
             "Bonjour, ma commande n'est toujours pas arrivée à Oran, pouvez-vous vérifier ?"),
            ("Sara M.", "sara@example.dz", SupportTicket.Subject.PAYMENT,
             "J'ai envoyé mon reçu CCP hier, combien de temps pour la validation ?"),
        )
        for name, email, subject, message in demo:
            _, created = SupportTicket.objects.get_or_create(
                email=email, defaults={"name": name, "subject": subject, "message": message}
            )
            self._report("message support", email, created)

    def seed_reviews(self):
        """Avis de demo (Module 11) : 4 clients fictifs notent les 6 premiers produits
        publies ; un avis reste en moderation. La note moyenne de ces produits est
        recalculee (les autres gardent la note fictive du seed catalogue)."""
        from apps.catalog.models import Product
        from apps.reviews.models import Review
        from apps.reviews.services import recompute_rating

        User = get_user_model()
        reviewers = []
        for first, last in (("Amira", "Kaci"), ("Nassim", "Haddad"), ("Lina", "Bensalem"),
                            ("Karim", "Touati")):
            email = f"{first.lower()}.{last[0].lower()}@demo.lajouzi.dev"
            user, created = User.objects.get_or_create(
                email=email,
                defaults={"first_name": first, "last_name": last, "is_verified": True},
            )
            if created:
                user.set_unusable_password()
                user.save()
            reviewers.append(user)

        comments = (
            (5, "Parfait", "Produit conforme à la description. Livraison rapide à "
             "Constantine, emballage soigné."),
            (4, "Très bien", "Bonne qualité, taille un peu grande. Je recommande."),
            (5, "", "Deuxième commande, toujours aussi satisfaite !"),
            (3, "Correct", "Couleur légèrement différente de la photo, mais bonne finition."),
        )
        products = list(Product.objects.published().order_by("created_at")[:6])
        created_count = 0
        for index, product in enumerate(products):
            for offset, user in enumerate(reviewers):
                rating, title, comment = comments[(index + offset) % len(comments)]
                pending = index == 0 and offset == len(reviewers) - 1
                _, created = Review.objects.get_or_create(
                    user=user, product=product,
                    defaults={
                        "rating": rating, "title": title, "comment": comment,
                        "status": Review.Status.PENDING if pending else Review.Status.APPROVED,
                    },
                )
                created_count += created
            recompute_rating(product.pk)
        self.stdout.write(f"  - avis de demo : {created_count} cree(s)")

    def seed_promotions(self, admin):
        """Codes promo et promotion de demo (Module 12). La promotion « Summer sale »
        (30 %, 30 jours) porte sur 4 produits publies sans prix barre ; elle n'est
        creee qu'une fois (relancer le seed ne remise pas deux fois)."""
        from datetime import timedelta
        from decimal import Decimal

        from django.utils import timezone

        from apps.catalog.models import Product
        from apps.promotions import services
        from apps.promotions.models import Coupon, Promotion

        now = timezone.now()
        coupons = (
            ("BACK2SCHOOL", "Back to school", Coupon.Type.PERCENT, "10", "3000", True,
             "10 % dès 3000 DZD d'achat."),
            ("BIENVENUE500", "Bienvenue", Coupon.Type.FIXED, "500", "5000", True,
             "500 DZD offerts sur votre première commande."),
            ("LIVRAISON", "Livraison offerte", Coupon.Type.FREE_SHIPPING, "0", None, False,
             "Frais de livraison offerts."),
        )
        created_count = 0
        for code, name, kind, value, minimum, public, description in coupons:
            _, created = Coupon.objects.get_or_create(
                code=code,
                defaults={
                    "name": name, "type": kind, "value": Decimal(value),
                    "min_order_amount": Decimal(minimum) if minimum else None,
                    "is_public": public, "description": description,
                    "ends_at": now + timedelta(days=90), "created_by": admin,
                },
            )
            created_count += created
        self.stdout.write(f"  - codes promo de demo : {created_count} cree(s)")

        if Promotion.objects.filter(name="Summer sale").exists():
            return
        products = list(
            Product.objects.published().filter(compare_at_price__isnull=True)
            .order_by("-sold_count")[:4]
        )
        if products:
            services.save_promotion(admin, {
                "name": "Summer sale", "description": "30% OFF on selected items",
                "discount_type": "percent", "value": Decimal("30"),
                "starts_at": now - timedelta(minutes=1), "ends_at": now + timedelta(days=30),
            }, products)
            self.stdout.write(f"  - promotion de demo : {len(products)} produit(s)")

    def seed_backoffice(self, admin):
        from apps.backoffice.models import AdminNotification, StoreSettings

        store = StoreSettings.load()
        if not store.contact_email:
            store.contact_email = "contact@lajouzi.dev"
            store.contact_phone = "+213550000000"
            store.save()
        self.stdout.write("  - parametres boutique : ok")

        from apps.orders.models import PaymentSettings

        payment = PaymentSettings.load()
        if not payment.bank_name:
            # Exemple des maquettes (Figma 29 / Settings > Payment), modifiable dans l'admin.
            payment.bank_name = "CPA — Crédit Populaire d'Algérie"
            payment.ccp_account = "0012345678 — Clé 67"
            payment.rib = "002 00012 345678901 23"
            payment.account_holder = "SARL Lajouzi"
            payment.save()
        self.stdout.write("  - parametres de paiement : ok")

        if not AdminNotification.objects.filter(recipient=admin).exists():
            Kind = AdminNotification.Kind
            AdminNotification.objects.bulk_create(
                AdminNotification(recipient=admin, kind=kind, title=title, body=body, link=link)
                for kind, title, body, link in (
                    (Kind.NEW_ORDER, "8 commandes à confirmer", "Délai dépassé · action requise",
                     "/confirmations"),
                    (Kind.PENDING_RECEIPT, "3 reçus en attente", "Validation manuelle requise",
                     "/validations"),
                    (Kind.STOCK_ALERT, "2 produits en rupture", "Stock à réapprovisionner",
                     "/catalogue"),
                )
            )
            self.stdout.write("  - notifications admin de demo : creees")

    def seed_catalog(self):
        from apps.catalog.seed import seed_catalog

        for line in seed_catalog():
            self.stdout.write(f"  - {line}")

    def _report(self, label, email, created):
        state = "cree" if created else "deja present"
        self.stdout.write(f"  - {label} {email} : {state}")
