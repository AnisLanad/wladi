"""Commandes, paiements et validation des recus (Module 7).

- `Order` : instantanes (prix, adresse, tarif de livraison) figes a la creation ;
- `OrderStatusHistory` : journal de chaque changement de statut (timeline) ;
- `PaymentReceipt` : recu de virement / CCP envoye par le client, valide par l'admin ;
- `PaymentSettings` : moyens de paiement actifs et coordonnees bancaires (singleton).

Module 8 : `ConfirmationAttempt` (journal des appels de confirmation) et
`WorkflowSettings` (Settings > Workflow : confirmation telephonique, rupture).
"""
import uuid
from decimal import Decimal

from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel, UUIDModel

ZERO = Decimal("0.00")


class OrderStatus(models.TextChoices):
    RECEIVED = "received", "Commande reçue"
    CONFIRMED = "confirmed", "Confirmée par téléphone"
    PREPARING = "preparing", "En préparation"
    SHIPPED = "shipped", "Expédiée"
    OUT_FOR_DELIVERY = "out_for_delivery", "En cours de livraison"
    DELIVERED = "delivered", "Livrée"
    CANCELLED = "cancelled", "Annulée"


class PaymentMethod(models.TextChoices):
    COD = "cod", "Paiement à la livraison"
    BANK_TRANSFER = "bank_transfer", "Paiement par reçu"


class PaymentStatus(models.TextChoices):
    PENDING = "pending", "En attente"
    RECEIPT_SUBMITTED = "receipt_submitted", "Reçu envoyé"
    APPROVED = "approved", "Reçu approuvé"
    REJECTED = "rejected", "Reçu rejeté"
    PAID = "paid", "Payée"


class OrderSequence(models.Model):
    """Compteur annuel des numeros `CMD-YYYY-NNNNNN` (verrouille a l'incrementation)."""

    year = models.PositiveSmallIntegerField(primary_key=True)
    last_value = models.PositiveIntegerField(default=0)

    class Meta:
        verbose_name = "sequence de commandes"


class Order(UUIDModel, TimeStampedModel):
    number = models.CharField("numero", max_length=20, unique=True)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="orders"
    )
    status = models.CharField(
        max_length=20, choices=OrderStatus.choices, default=OrderStatus.RECEIVED, db_index=True
    )
    subtotal = models.DecimalField(max_digits=12, decimal_places=2, default=ZERO)
    discount = models.DecimalField(max_digits=12, decimal_places=2, default=ZERO)
    # Libelle de la remise affiche au recap (« Discount (Back to school) », Module 12).
    discount_label = models.CharField(max_length=120, blank=True)
    coupon_code = models.CharField(max_length=40, blank=True)
    shipping_fee = models.DecimalField(max_digits=12, decimal_places=2, default=ZERO)
    # Ligne « Tax » du recap : 0 tant que la TVA n'est pas definie (cdc).
    tax = models.DecimalField(max_digits=12, decimal_places=2, default=ZERO)
    total = models.DecimalField(max_digits=12, decimal_places=2, default=ZERO)
    currency = models.CharField(max_length=3, default="DZD")
    payment_method = models.CharField(max_length=20, choices=PaymentMethod.choices)
    payment_status = models.CharField(
        max_length=20, choices=PaymentStatus.choices, default=PaymentStatus.PENDING, db_index=True
    )
    # Instantane de livraison : {first_name, last_name, phone, wilaya: {code, name},
    # commune: {id, name}, postcode, street, mode, mode_label, delivery_days, stopdesk}.
    shipping = models.JSONField(default=dict)
    # Colonnes deduites de l'instantane, pour filtrer / trier la liste admin.
    wilaya_code = models.PositiveSmallIntegerField(null=True, blank=True, db_index=True)
    customer_name = models.CharField(max_length=170, blank=True)
    customer_phone = models.CharField(max_length=20, blank=True)
    delivery_mode = models.CharField(max_length=10, blank=True)
    delivery_service = models.CharField(max_length=40, default="yalidine")
    tracking_number = models.CharField(max_length=64, blank=True)
    notes = models.CharField(max_length=500, blank=True)
    cancel_reason = models.CharField(max_length=40, blank=True)
    cancel_note = models.CharField(max_length=500, blank=True)
    cancelled_by = models.CharField(max_length=10, blank=True)  # customer | admin
    confirmed_at = models.DateTimeField(null=True, blank=True)
    shipped_at = models.DateTimeField(null=True, blank=True)
    delivered_at = models.DateTimeField(null=True, blank=True)
    cancelled_at = models.DateTimeField(null=True, blank=True)
    # --- Confirmation telephonique (Module 8) ---
    # Appels sans reponse (injoignable / mauvais numero) : annulation au-dela du maximum.
    confirmation_attempts = models.PositiveSmallIntegerField(default=0)
    # Rappel planifie (injoignable -> delai de rappel ; rappel demande -> date choisie).
    next_callback_at = models.DateTimeField(null=True, blank=True, db_index=True)
    # Verrou souple de la file d'appels : un seul admin a la fois sur une commande.
    confirmation_locked_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )
    confirmation_locked_at = models.DateTimeField(null=True, blank=True)
    # Alerte « delai de confirmation depasse » deja envoyee (une fois par commande).
    confirmation_alerted_at = models.DateTimeField(null=True, blank=True)
    # --- Suivi transporteur (Module 8) ---
    carrier_status = models.CharField(max_length=80, blank=True)
    carrier_synced_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        verbose_name = "commande"
        ordering = ("-created_at",)
        indexes = [
            models.Index(fields=("user", "-created_at"), name="order_user_created"),
            models.Index(fields=("status", "-created_at"), name="order_status_created"),
        ]

    def __str__(self):
        return self.number

    @property
    def item_count(self):
        return sum(item.quantity for item in self.items.all())


class OrderItem(models.Model):
    """Ligne de commande ; le produit est fige (nom, image, options) au moment de l'achat."""

    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="items")
    # SET_NULL : la ligne reste lisible si le produit est supprime du catalogue.
    product = models.ForeignKey(
        "catalog.Product", on_delete=models.SET_NULL, null=True, blank=True,
        related_name="order_items",
    )
    variant = models.ForeignKey(
        "catalog.ProductVariant", on_delete=models.SET_NULL, null=True, blank=True,
        related_name="order_items",
    )
    product_name = models.CharField(max_length=200)
    product_slug = models.CharField(max_length=220, blank=True)
    category_name = models.CharField(max_length=120, blank=True)
    image = models.CharField(max_length=500, blank=True)
    sku = models.CharField(max_length=64, blank=True)
    options = models.JSONField(default=dict, blank=True)
    quantity = models.PositiveIntegerField()
    unit_price = models.DecimalField(max_digits=12, decimal_places=2)
    is_backorder = models.BooleanField(default=False)
    # Quantite reellement retiree du stock (restituee a l'annulation) ; inferieure a
    # `quantity` pour une precommande (le stock ne descend jamais sous 0).
    stock_deducted = models.PositiveIntegerField(default=0)

    class Meta:
        verbose_name = "article commande"
        verbose_name_plural = "articles commandes"
        ordering = ("id",)

    def __str__(self):
        return f"{self.quantity} x {self.product_name}"

    @property
    def line_total(self):
        return self.unit_price * self.quantity


class OrderStatusHistory(models.Model):
    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="history")
    status = models.CharField(max_length=20, choices=OrderStatus.choices)
    note = models.CharField(max_length=500, blank=True)
    changed_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "historique de statut"
        verbose_name_plural = "historique des statuts"
        ordering = ("created_at", "id")

    def __str__(self):
        return f"{self.order_id} → {self.status}"


def receipt_upload_to(instance, filename):
    # Nom aleatoire : le fichier n'est jamais servi directement (vue authentifiee).
    extension = filename.rsplit(".", 1)[-1].lower() if "." in filename else "bin"
    return f"receipts/{instance.order_id}/{uuid.uuid4().hex}.{extension}"


class PaymentReceipt(TimeStampedModel):
    class Status(models.TextChoices):
        PENDING = "pending", "À valider"
        APPROVED = "approved", "Approuvé"
        REJECTED = "rejected", "Rejeté"

    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="receipts")
    file = models.FileField(upload_to=receipt_upload_to)
    content_type = models.CharField(max_length=60, blank=True)
    original_name = models.CharField(max_length=200, blank=True)
    status = models.CharField(
        max_length=10, choices=Status.choices, default=Status.PENDING, db_index=True
    )
    submitted_at = models.DateTimeField(auto_now_add=True)
    validated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )
    validated_at = models.DateTimeField(null=True, blank=True)
    rejection_reason = models.CharField(max_length=300, blank=True)
    # Alerte « delai de validation depasse » deja envoyee (une seule fois par recu).
    overdue_notified_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        verbose_name = "reçu de paiement"
        verbose_name_plural = "reçus de paiement"
        ordering = ("-submitted_at",)
        constraints = [
            models.UniqueConstraint(
                fields=("order",),
                condition=models.Q(status="pending"),
                name="receipt_single_pending_per_order",
            )
        ]

    def __str__(self):
        return f"Reçu {self.order_id} ({self.status})"


class PaymentSettings(TimeStampedModel):
    """Settings > Payment de l'admin (singleton, pk = 1)."""

    SINGLETON_PK = 1

    id = models.PositiveSmallIntegerField(primary_key=True, default=SINGLETON_PK, editable=False)
    cod_enabled = models.BooleanField("paiement a la livraison", default=True)
    bank_transfer_enabled = models.BooleanField("paiement par recu", default=True)
    bank_name = models.CharField("banque", max_length=120, blank=True)
    ccp_account = models.CharField("compte CCP", max_length=60, blank=True)
    rib = models.CharField("RIB / numero de compte", max_length=60, blank=True)
    account_holder = models.CharField("titulaire", max_length=120, blank=True)
    receipt_validation_hours = models.PositiveSmallIntegerField(
        "delai de validation (heures)", default=24
    )
    updated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )

    class Meta:
        verbose_name = "parametres de paiement"
        verbose_name_plural = "parametres de paiement"

    def __str__(self):
        return "Parametres de paiement"

    def save(self, *args, **kwargs):
        self.pk = self.SINGLETON_PK
        super().save(*args, **kwargs)

    @classmethod
    def load(cls):
        obj, _ = cls.objects.get_or_create(pk=cls.SINGLETON_PK)
        return obj


class ConfirmationResult(models.TextChoices):
    """Resultats d'appel de la maquette « Order to be confirmed » (6 valeurs, pas d'autres)."""

    CONFIRMED = "confirmed", "Confirmée par le client"
    CANCELLED_BY_CLIENT = "cancelled_by_client", "Annulée par le client"
    UNREACHABLE = "unreachable", "Injoignable"
    WRONG_NUMBER = "wrong_number", "Mauvais numéro"
    CALLBACK_REQUESTED = "callback_requested", "Rappel demandé"
    ADDRESS_CHANGE_REQUESTED = "address_change_requested", "Changement d'adresse demandé"


class ConfirmationAttempt(models.Model):
    """Un appel de confirmation (file d'appels du back-office)."""

    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="confirmation_log")
    admin = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="confirmation_attempts",
    )
    result = models.CharField(max_length=30, choices=ConfirmationResult.choices)
    notes = models.CharField(max_length=500, blank=True)
    callback_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        verbose_name = "appel de confirmation"
        verbose_name_plural = "appels de confirmation"
        ordering = ("-created_at", "-id")

    def __str__(self):
        return f"{self.order_id} · {self.result}"


class WorkflowSettings(TimeStampedModel):
    """Settings > Workflow (singleton, pk = 1).

    Le seuil de stock critique et la depublication automatique vivent dans
    `StoreSettings` (utilises par le catalogue) ; l'API Workflow les expose ensemble.
    """

    SINGLETON_PK = 1

    id = models.PositiveSmallIntegerField(primary_key=True, default=SINGLETON_PK, editable=False)
    auto_confirmation = models.BooleanField("confirmation automatique", default=False)
    callback_delay_minutes = models.PositiveSmallIntegerField(
        "delai avant rappel (min)", default=30
    )
    max_attempts_before_cancellation = models.PositiveSmallIntegerField(
        "tentatives max avant annulation", default=3
    )
    confirmation_deadline_hours = models.PositiveSmallIntegerField(
        "delai de confirmation (h)", default=24
    )
    # 0 = desactive.
    auto_cancel_hours_without_restock = models.PositiveSmallIntegerField(
        "annulation si pas de reapprovisionnement (h)", default=48
    )
    updated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )

    class Meta:
        verbose_name = "parametres workflow"
        verbose_name_plural = "parametres workflow"

    def __str__(self):
        return "Parametres workflow"

    def save(self, *args, **kwargs):
        self.pk = self.SINGLETON_PK
        super().save(*args, **kwargs)

    @classmethod
    def load(cls):
        obj, _ = cls.objects.get_or_create(pk=cls.SINGLETON_PK)
        return obj
