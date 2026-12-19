"""Configuration Django du backend Lajouzi."""
from datetime import timedelta
from pathlib import Path
from urllib.parse import urlparse

from dotenv import load_dotenv
import os

BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")


def env_bool(name, default=False):
    return os.getenv(name, str(default)).strip().lower() in {"1", "true", "yes", "on"}


def env_list(name, default=""):
    return [item.strip() for item in os.getenv(name, default).split(",") if item.strip()]


SECRET_KEY = os.getenv("DJANGO_SECRET_KEY", "dev-insecure-change-me")
DEBUG = env_bool("DJANGO_DEBUG", True)
ALLOWED_HOSTS = env_list("DJANGO_ALLOWED_HOSTS", "localhost,127.0.0.1,10.0.2.2")

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "django.contrib.postgres",
    # Tiers
    "rest_framework",
    "corsheaders",
    "django_filters",
    "rest_framework_simplejwt.token_blacklist",
    # Applications projet
    "apps.core",
    "apps.accounts",
    "apps.backoffice",
    "apps.catalog",
    "apps.favorites",
    "apps.cart",
    "apps.shipping",
    "apps.addresses",
    "apps.orders",
    "apps.content",
    "apps.notifications",
    "apps.reviews",
    "apps.promotions",
    "apps.dashboard",
    "apps.kids",
    "apps.tryon",
    "apps.imagesearch",
]

AUTH_USER_MODEL = "accounts.User"

MIDDLEWARE = [
    "corsheaders.middleware.CorsMiddleware",
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"
WSGI_APPLICATION = "config.wsgi.application"
ASGI_APPLICATION = "config.asgi.application"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]


def database_from_url(url):
    parsed = urlparse(url)
    return {
        "ENGINE": "django.db.backends.postgresql",
        "NAME": parsed.path.lstrip("/"),
        "USER": parsed.username or "",
        "PASSWORD": parsed.password or "",
        "HOST": parsed.hostname or "",
        "PORT": str(parsed.port or ""),
    }


DATABASES = {
    "default": database_from_url(
        os.getenv("DATABASE_URL", "postgres://ecomm:ecomm@localhost:5433/ecomm")
    )
}
# Connexions persistantes en prod (DB_CONN_MAX_AGE en secondes, 0 = une connexion par requete).
_conn_max_age = int(os.getenv("DB_CONN_MAX_AGE", "0"))
if _conn_max_age:
    DATABASES["default"]["CONN_MAX_AGE"] = _conn_max_age
    DATABASES["default"]["CONN_HEALTH_CHECKS"] = True

# Cache partage entre les workers gunicorn (throttling DRF, jetons FCM, tarifs Yalidine).
# CACHE_URL vide = cache memoire local par process (dev / tests).
_cache_url = os.getenv("CACHE_URL", "")
if _cache_url:
    CACHES = {
        "default": {
            "BACKEND": "django.core.cache.backends.redis.RedisCache",
            "LOCATION": _cache_url,
            "KEY_PREFIX": "lajouzi",
        }
    }

# Base dediee aux tests (cf. DATABASE_URL_TEST dans .env)
_test_url = os.getenv("DATABASE_URL_TEST")
if _test_url:
    DATABASES["default"]["TEST"] = {"NAME": database_from_url(_test_url)["NAME"]}

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator",
     "OPTIONS": {"min_length": 8}},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

LANGUAGE_CODE = "fr-fr"
TIME_ZONE = "UTC"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
STATIC_ROOT = BASE_DIR / "staticfiles"
MEDIA_URL = "media/"
MEDIA_ROOT = BASE_DIR / "media"
# Taille max. des images envoyees (logo boutique, avatars), en octets.
MAX_IMAGE_UPLOAD_SIZE = int(os.getenv("MAX_IMAGE_UPLOAD_SIZE", str(2 * 1024 * 1024)))

# Avis produits (Module 11) : moderation par defaut (cdc a confirmer), photos par avis.
REVIEWS_AUTO_APPROVE = os.getenv("REVIEWS_AUTO_APPROVE", "false").lower() in ("1", "true", "yes")
REVIEW_MAX_IMAGES = int(os.getenv("REVIEW_MAX_IMAGES", "4"))
# Images du catalogue (produits, categories, marques, bannieres) : PNG / JPG / WebP.
MAX_PRODUCT_IMAGE_SIZE = int(os.getenv("MAX_PRODUCT_IMAGE_SIZE", str(5 * 1024 * 1024)))
# Uploads multipart : les images catalogue depassent la limite Django par defaut (2,5 Mo).
DATA_UPLOAD_MAX_MEMORY_SIZE = MAX_PRODUCT_IMAGE_SIZE * 2

# Cle Fernet (base64 url-safe, 32 octets) des secrets d'integration (Yalidine...) ;
# vide = derivee de SECRET_KEY. Generer : python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
INTEGRATIONS_ENCRYPTION_KEY = os.getenv("INTEGRATIONS_ENCRYPTION_KEY", "")
# API Yalidine (https://yalidine.app/app/dev/docs/api/) ; timeout des appels en secondes.
YALIDINE_API_URL = os.getenv("YALIDINE_API_URL", "https://api.yalidine.app/v1/")
YALIDINE_TIMEOUT = float(os.getenv("YALIDINE_TIMEOUT", "10"))
# Wilaya d'expedition des colis Yalidine (champ `from_wilaya_name`, Module 7).
YALIDINE_FROM_WILAYA = os.getenv("YALIDINE_FROM_WILAYA", "Alger")
# Page publique de suivi d'un colis ({tracking} = numero), lien « Ouvrir Yalidine » (Module 8).
YALIDINE_TRACKING_URL = os.getenv(
    "YALIDINE_TRACKING_URL", "https://yalidine.com/suivre-un-colis/?tracking={tracking}"
)
# Intervalle minimal (min) entre deux synchronisations du statut d'un colis (polling).
YALIDINE_SYNC_MINUTES = int(os.getenv("YALIDINE_SYNC_MINUTES", "30"))

# Notifications (Module 10) : FCM HTTP v1 et fournisseur SMS optionnel.
FCM_TIMEOUT = float(os.getenv("FCM_TIMEOUT", "10"))
# Canal Android cree par l'app (MainActivity) pour les notifications push.
FCM_ANDROID_CHANNEL_ID = os.getenv("FCM_ANDROID_CHANNEL_ID", "lajouzi_default")
SMS_TIMEOUT = float(os.getenv("SMS_TIMEOUT", "10"))
# Serveur SMTP saisi dans Settings › Integrations (prioritaire sur EMAIL_BACKEND).
SMTP_TIMEOUT = float(os.getenv("SMTP_TIMEOUT", "10"))

# Connexion Google (Firebase Authentication) : projet dont les jetons sont acceptes.
# Vide = connexion Google desactivee.
FIREBASE_PROJECT_ID = os.getenv("FIREBASE_PROJECT_ID", "")
FIREBASE_AUTH_TIMEOUT = float(os.getenv("FIREBASE_AUTH_TIMEOUT", "10"))

# Essayage virtuel IA (Module 15) via OpenRouter. Cle vide = fonctionnalite indisponible.
# Modeles choisis par le banc d'essai du 2026-12-19 (cf. PROGRESS.md, Module 15).
OPENROUTER_API_KEY = os.getenv("OPENROUTER_API_KEY", "")
OPENROUTER_API_URL = os.getenv("OPENROUTER_API_URL", "https://openrouter.ai/api/v1/")
TRYON_MODEL = os.getenv("TRYON_MODEL", "black-forest-labs/flux-3-1-image")
TRYON_FALLBACK_MODEL = os.getenv("TRYON_FALLBACK_MODEL", "meta/muse-image-2")
# Delai max. d'un appel (secondes) ; FLUX repond en 6-9 s, un fournisseur peut bloquer.
TRYON_TIMEOUT = float(os.getenv("TRYON_TIMEOUT", "60"))
# Cout estime d'un rendu (USD) : reservation du plafond quotidien avant facturation.
TRYON_ESTIMATED_COST_USD = float(os.getenv("TRYON_ESTIMATED_COST_USD", "0.012"))
TRYON_WORKER_CONCURRENCY = int(os.getenv("TRYON_WORKER_CONCURRENCY", "2"))
TRYON_WORKER_POLL_SECONDS = float(os.getenv("TRYON_WORKER_POLL_SECONDS", "1"))
# Rendus non reutilises depuis N jours : supprimes (fichier + ligne).
TRYON_RETENTION_DAYS = int(os.getenv("TRYON_RETENTION_DAYS", "90"))

# Recherche par image (Module 16) : embeddings OpenRouter (meme cle). Modeles choisis par le
# banc d'essai du 2026-12-19 (cf. PROGRESS.md, Module 16) ; repli vide = desactive.
IMAGE_SEARCH_MODEL = os.getenv("IMAGE_SEARCH_MODEL", "cohere/embed-5-fast")
IMAGE_SEARCH_FALLBACK_MODEL = os.getenv("IMAGE_SEARCH_FALLBACK_MODEL",
                                        "mongodb/voyage-multimodal-3.5")
# Delai max. d'un appel (secondes) ; une photo est vectorisee en ~1 s.
# Par appel ; principal + repli doivent tenir sous le delai de l'app mobile (20 s).
IMAGE_SEARCH_TIMEOUT = float(os.getenv("IMAGE_SEARCH_TIMEOUT", "8"))
# Taille max. de la photo envoyee par le client (octets) ; l'app la reduit avant envoi.
IMAGE_SEARCH_MAX_UPLOAD_SIZE = int(os.getenv("IMAGE_SEARCH_MAX_UPLOAD_SIZE", str(8 * 1024 * 1024)))
# Photos produits vectorisees par appel lors de l'indexation.
IMAGE_SEARCH_INDEX_BATCH = int(os.getenv("IMAGE_SEARCH_INDEX_BATCH", "16"))
# Journal des recherches conserve N jours (statistiques).
IMAGE_SEARCH_RETENTION_DAYS = int(os.getenv("IMAGE_SEARCH_RETENTION_DAYS", "90"))

# Medias : disque local (MEDIA_ROOT) en dev ; stockage S3-compatible en prod des que
# AWS_STORAGE_BUCKET_NAME est defini (AWS S3, Scaleway, MinIO, Cloudflare R2...).
STORAGES = {
    "default": {"BACKEND": "django.core.files.storage.FileSystemStorage"},
    "staticfiles": {"BACKEND": "django.contrib.staticfiles.storage.StaticFilesStorage"},
}
if os.getenv("AWS_STORAGE_BUCKET_NAME"):
    STORAGES["default"] = {
        "BACKEND": "storages.backends.s3.S3Storage",
        "OPTIONS": {
            "bucket_name": os.getenv("AWS_STORAGE_BUCKET_NAME"),
            "endpoint_url": os.getenv("AWS_S3_ENDPOINT_URL") or None,
            "region_name": os.getenv("AWS_S3_REGION_NAME") or None,
            "custom_domain": os.getenv("AWS_S3_CUSTOM_DOMAIN") or None,
            "querystring_auth": False,
            "file_overwrite": False,
        },
    }

DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": (
        "rest_framework_simplejwt.authentication.JWTAuthentication",
    ),
    "DEFAULT_PERMISSION_CLASSES": ("rest_framework.permissions.IsAuthenticated",),
    "DEFAULT_PAGINATION_CLASS": "apps.core.pagination.StandardPagination",
    "PAGE_SIZE": 20,
    "DEFAULT_FILTER_BACKENDS": (
        "django_filters.rest_framework.DjangoFilterBackend",
        "rest_framework.filters.OrderingFilter",
        "rest_framework.filters.SearchFilter",
    ),
    # Conventions d'URL partagees par les listes (admin Next.js) : ?q=&sort=
    "SEARCH_PARAM": "q",
    "ORDERING_PARAM": "sort",
    "EXCEPTION_HANDLER": "apps.core.exceptions.api_exception_handler",
    # Limites par IP des routes d'auth (cf. apps/accounts/throttles.py).
    "DEFAULT_THROTTLE_RATES": {
        "auth_login": os.getenv("THROTTLE_AUTH_LOGIN", "10/min"),
        "auth_register": os.getenv("THROTTLE_AUTH_REGISTER", "10/hour"),
        "auth_otp": os.getenv("THROTTLE_AUTH_OTP", "10/min"),
        "support_contact": os.getenv("THROTTLE_SUPPORT_CONTACT", "10/hour"),
        "tryon": os.getenv("THROTTLE_TRYON", "20/min"),
        "tryon_report": os.getenv("THROTTLE_TRYON_REPORT", "20/hour"),
        "image_search": os.getenv("THROTTLE_IMAGE_SEARCH", "10/min"),
    },
}

SIMPLE_JWT = {
    "ACCESS_TOKEN_LIFETIME": timedelta(
        minutes=int(os.getenv("JWT_ACCESS_LIFETIME_MINUTES", "15"))
    ),
    "REFRESH_TOKEN_LIFETIME": timedelta(
        days=int(os.getenv("JWT_REFRESH_LIFETIME_DAYS", "30"))
    ),
    "ROTATE_REFRESH_TOKENS": True,
    "BLACKLIST_AFTER_ROTATION": True,
    "AUTH_HEADER_TYPES": ("Bearer",),
    "SIGNING_KEY": os.getenv("JWT_SECRET", SECRET_KEY),
}

# Emails : console en dev, SMTP en prod (EMAIL_HOST, EMAIL_PORT, ...).
EMAIL_BACKEND = os.getenv("EMAIL_BACKEND", "django.core.mail.backends.console.EmailBackend")
EMAIL_HOST = os.getenv("EMAIL_HOST", "localhost")
EMAIL_PORT = int(os.getenv("EMAIL_PORT", "587"))
EMAIL_HOST_USER = os.getenv("EMAIL_HOST_USER", "")
EMAIL_HOST_PASSWORD = os.getenv("EMAIL_HOST_PASSWORD", "")
EMAIL_USE_TLS = env_bool("EMAIL_USE_TLS", True)
DEFAULT_FROM_EMAIL = os.getenv("DEFAULT_FROM_EMAIL", "Wladi <no-reply@demo.app>")

CORS_ALLOWED_ORIGINS = env_list("CORS_ORIGIN", "http://localhost:3000")
CORS_ALLOW_ALL_ORIGINS = DEBUG
# Origines (scheme + hote) acceptees par la protection CSRF derriere le reverse proxy (Django admin).
CSRF_TRUSTED_ORIGINS = env_list("CSRF_TRUSTED_ORIGINS")

LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {"simple": {"format": "[{levelname}] {asctime} {name} {message}", "style": "{"}},
    "handlers": {"console": {"class": "logging.StreamHandler", "formatter": "simple"}},
    "root": {"handlers": ["console"], "level": "INFO"},
}

if not DEBUG:
    SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
    SESSION_COOKIE_SECURE = True
    CSRF_COOKIE_SECURE = True
