"""Utilisateurs et codes a usage unique (OTP).

Les refresh tokens sont suivis par `rest_framework_simplejwt.token_blacklist`
(tables `OutstandingToken` / `BlacklistedToken`) : rotation + revocation.
"""
from django.contrib.auth.base_user import AbstractBaseUser, BaseUserManager
from django.contrib.auth.models import PermissionsMixin
from django.db import models
from django.utils import timezone

from apps.core.models import TimeStampedModel, UUIDModel


class UserManager(BaseUserManager):
    use_in_migrations = True

    def _create_user(self, email, password, **extra):
        if not email:
            raise ValueError("L'email est obligatoire.")
        user = self.model(email=self.normalize_email(email).lower(), **extra)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_user(self, email, password=None, **extra):
        extra.setdefault("is_staff", False)
        extra.setdefault("is_superuser", False)
        return self._create_user(email, password, **extra)

    def create_superuser(self, email, password=None, **extra):
        extra.update(is_staff=True, is_superuser=True, is_verified=True, role=User.Role.ADMIN)
        return self._create_user(email, password, **extra)


class User(UUIDModel, TimeStampedModel, AbstractBaseUser, PermissionsMixin):
    class Role(models.TextChoices):
        CUSTOMER = "customer", "Client"
        ADMIN = "admin", "Administrateur"

    class Gender(models.TextChoices):
        MALE = "male", "Homme"
        FEMALE = "female", "Femme"

    email = models.EmailField("email", unique=True)
    phone = models.CharField("telephone", max_length=20, unique=True, null=True, blank=True)
    first_name = models.CharField("prenom", max_length=100, blank=True)
    last_name = models.CharField("nom", max_length=100, blank=True)
    avatar_url = models.URLField("avatar", max_length=500, blank=True)
    birth_date = models.DateField("date de naissance", null=True, blank=True)
    gender = models.CharField("genre", max_length=10, choices=Gender.choices, blank=True)
    # Renseigne a la suppression du compte par le client (donnees anonymisees).
    deleted_at = models.DateTimeField("supprime le", null=True, blank=True)
    is_verified = models.BooleanField("email verifie", default=False)
    role = models.CharField(max_length=20, choices=Role.choices, default=Role.CUSTOMER)
    is_active = models.BooleanField("actif", default=True)
    is_staff = models.BooleanField("acces admin", default=False)

    objects = UserManager()

    USERNAME_FIELD = "email"
    EMAIL_FIELD = "email"
    REQUIRED_FIELDS = []

    class Meta:
        verbose_name = "utilisateur"
        ordering = ("-created_at",)

    def __str__(self):
        return self.email

    @property
    def full_name(self):
        return f"{self.first_name} {self.last_name}".strip()


class OtpCode(models.Model):
    """Code a 6 chiffres envoye par email, stocke hache (HMAC)."""

    class Purpose(models.TextChoices):
        VERIFY = "verify", "Verification email"
        RESET = "reset", "Reinitialisation mot de passe"

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="otp_codes")
    code_hash = models.CharField(max_length=64)
    purpose = models.CharField(max_length=10, choices=Purpose.choices)
    attempts = models.PositiveSmallIntegerField(default=0)
    expires_at = models.DateTimeField()
    consumed_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "code OTP"
        indexes = [models.Index(fields=("user", "purpose", "-created_at"))]

    @property
    def is_expired(self):
        return timezone.now() >= self.expires_at


class DeviceSession(UUIDModel):
    """Session de connexion d'un appareil (une par login).

    Son id est porte par le claim `sid` des jetons : il survit a la rotation
    du refresh token, ce qui permet d'identifier la session courante et de la
    revoquer (blacklist du refresh token en cours, `current_jti`).
    """

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="device_sessions")
    user_agent = models.CharField(max_length=300, blank=True)
    ip_address = models.GenericIPAddressField(null=True, blank=True)
    current_jti = models.CharField(max_length=255)
    expires_at = models.DateTimeField()
    last_seen_at = models.DateTimeField(default=timezone.now)
    revoked_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "session"
        ordering = ("-last_seen_at",)
        indexes = [models.Index(fields=("user", "revoked_at"))]

    def __str__(self):
        return f"{self.user} · {self.user_agent[:60] or 'appareil inconnu'}"

    @property
    def is_active(self):
        return self.revoked_at is None and timezone.now() < self.expires_at


class SocialAccount(models.Model):
    """Identite externe (Google...) rattachee a un compte, via Firebase Authentication.

    `uid` est l'identifiant du compte chez le fournisseur : il reste stable si
    l'utilisateur change d'adresse email.
    """

    class Provider(models.TextChoices):
        GOOGLE = "google", "Google"

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="social_accounts")
    provider = models.CharField(max_length=20, choices=Provider.choices)
    uid = models.CharField(max_length=255)
    email = models.EmailField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    last_login_at = models.DateTimeField(default=timezone.now)

    class Meta:
        verbose_name = "compte social"
        verbose_name_plural = "comptes sociaux"
        constraints = [
            models.UniqueConstraint(fields=("provider", "uid"), name="uniq_social_provider_uid"),
        ]

    def __str__(self):
        return f"{self.get_provider_display()} · {self.email or self.uid}"


class UserPreferences(models.Model):
    """Preferences du client (ecran Parametres de l'app mobile)."""

    class Language(models.TextChoices):
        FR = "fr", "Français"
        EN = "en", "English"

    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name="preferences")
    language = models.CharField(max_length=2, choices=Language.choices, default=Language.FR)
    notify_push = models.BooleanField("notifications push", default=True)
    notify_email = models.BooleanField("notifications email", default=True)
    notify_sms = models.BooleanField("notifications SMS", default=False)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = "preferences client"
        verbose_name_plural = "preferences client"

    def __str__(self):
        return f"Préférences de {self.user}"
