"""Tests du Module 9 — profil client (`/api/users/me*`)."""
import io
from datetime import date, timedelta

import pytest
from django.core.files.storage import default_storage
from PIL import Image
from rest_framework.test import APIClient

from apps.accounts import services
from apps.accounts.models import DeviceSession, OtpCode, User, UserPreferences
from apps.addresses.models import Address
from apps.cart.models import Cart, CartItem
from apps.favorites.models import Favorite
from apps.kids.models import Child, Interest
from apps.orders.models import Order
from apps.shipping.models import Commune
from tests.test_catalog import make_product

PASSWORD = "MotDePasse123!"


@pytest.fixture(autouse=True)
def _media_tmp(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


@pytest.fixture
def user(db):
    return User.objects.create_user(
        email="client@example.com", password=PASSWORD, first_name="Sara", last_name="Ali",
        phone="0555123456", is_verified=True,
    )


@pytest.fixture
def client_of(user):
    """Client authentifie avec une vraie session d'appareil (claim `sid`)."""
    payload = services.session_for(user)
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {payload['access']}")
    client.user = user
    client.payload = payload
    return client


def _png(size=(4, 4), name="a.png"):
    buf = io.BytesIO()
    Image.new("RGB", size, "red").save(buf, format="PNG")
    buf.seek(0)
    buf.name = name
    return buf


def _order(user, status="delivered", number="LJ-0001"):
    return Order.objects.create(number=number, user=user, status=status, payment_method="cod")


def err(response):
    return response.json()["error"]


ME = "/api/users/me"
ROUTES = [
    ("get", ME), ("patch", ME), ("delete", ME),
    ("post", ME + "/avatar"), ("delete", ME + "/avatar"),
    ("post", ME + "/change-password"),
    ("get", ME + "/preferences"), ("patch", ME + "/preferences"),
    ("get", ME + "/summary"),
]


@pytest.mark.django_db
@pytest.mark.parametrize("method,path", ROUTES)
def test_routes_require_auth(api_client, method, path):
    assert getattr(api_client, method)(path).status_code == 401


# --- GET / PATCH /users/me -------------------------------------------------------


@pytest.mark.django_db
def test_get_me_exposes_birth_date_and_gender(client_of, user):
    user.birth_date = date(1990, 5, 1)
    user.gender = "female"
    user.save()
    body = client_of.get(ME).json()
    assert body["birth_date"] == "1990-05-01"
    assert body["gender"] == "female"
    assert body["email"] == "client@example.com"


@pytest.mark.django_db
def test_patch_me_nominal(client_of, user):
    r = client_of.patch(
        ME,
        {"first_name": " Lina ", "last_name": "Bey", "phone": "0666 11 22 33",
         "birth_date": "1995-02-03", "gender": "female"},
        format="json",
    )
    assert r.status_code == 200
    user.refresh_from_db()
    assert (user.first_name, user.last_name) == ("Lina", "Bey")
    assert user.phone == "0666112233"
    assert user.birth_date == date(1995, 2, 3)
    assert user.gender == "female"


@pytest.mark.django_db
def test_patch_me_partial_leaves_other_fields(client_of, user):
    assert client_of.patch(ME, {"first_name": "Nora"}, format="json").status_code == 200
    user.refresh_from_db()
    assert user.first_name == "Nora"
    assert user.last_name == "Ali"
    assert user.phone == "0555123456"


@pytest.mark.django_db
def test_patch_me_phone_null_or_blank_clears(client_of, user):
    assert client_of.patch(ME, {"phone": None}, format="json").status_code == 200
    user.refresh_from_db()
    assert user.phone is None
    user.phone = "0555123456"
    user.save()
    assert client_of.patch(ME, {"phone": ""}, format="json").status_code == 200
    user.refresh_from_db()
    assert user.phone is None


@pytest.mark.django_db
def test_patch_me_gender_blank_and_null(client_of, user):
    user.gender = "male"
    user.save()
    assert client_of.patch(ME, {"gender": ""}, format="json").status_code == 200
    user.refresh_from_db()
    assert user.gender == ""
    user.gender = "male"
    user.save()
    assert client_of.patch(ME, {"gender": None}, format="json").status_code == 200
    user.refresh_from_db()
    assert user.gender == ""


@pytest.mark.django_db
@pytest.mark.parametrize(
    "payload,field",
    [
        ({"first_name": "  "}, "first_name"),
        ({"first_name": ""}, "first_name"),
        ({"last_name": "  "}, "last_name"),
        ({"phone": "abc"}, "phone"),
        ({"gender": "other"}, "gender"),
        ({"birth_date": "pas-une-date"}, "birth_date"),
        ({"birth_date": (date.today() + timedelta(days=1)).isoformat()}, "birth_date"),
        ({"birth_date": date.today().isoformat()}, "birth_date"),
        ({"birth_date": "1800-01-01"}, "birth_date"),
    ],
)
def test_patch_me_validation_400(client_of, payload, field):
    r = client_of.patch(ME, payload, format="json")
    assert r.status_code == 400
    assert err(r)["code"] == "VALIDATION_ERROR"
    assert field in err(r)["details"]


@pytest.mark.django_db
def test_patch_me_age_boundaries(client_of):
    today = date.today()
    just_13 = today.replace(year=today.year - 13)
    almost_13 = just_13 + timedelta(days=1)
    assert client_of.patch(ME, {"birth_date": just_13.isoformat()}, format="json").status_code == 200
    assert client_of.patch(ME, {"birth_date": almost_13.isoformat()}, format="json").status_code == 400
    almost_121 = today.replace(year=today.year - 121) + timedelta(days=1)
    assert client_of.patch(ME, {"birth_date": almost_121.isoformat()}, format="json").status_code == 200
    over = today.replace(year=today.year - 121)
    assert client_of.patch(ME, {"birth_date": over.isoformat()}, format="json").status_code == 400


@pytest.mark.django_db
def test_patch_me_birth_date_null_allowed(client_of, user):
    user.birth_date = date(1990, 1, 1)
    user.save()
    assert client_of.patch(ME, {"birth_date": None}, format="json").status_code == 200
    user.refresh_from_db()
    assert user.birth_date is None


@pytest.mark.django_db
def test_patch_me_phone_taken_409_and_no_change(client_of, user):
    User.objects.create_user(email="autre@example.com", password=PASSWORD, phone="0777000000")
    r = client_of.patch(ME, {"first_name": "Zed", "phone": "0777 00 00 00"}, format="json")
    assert r.status_code == 409
    assert err(r)["code"] == "PHONE_TAKEN"
    user.refresh_from_db()
    assert user.first_name == "Sara"
    assert user.phone == "0555123456"


@pytest.mark.django_db
def test_patch_me_own_phone_is_not_taken(client_of):
    assert client_of.patch(ME, {"phone": "0555123456"}, format="json").status_code == 200


# --- avatar ------------------------------------------------------------------


@pytest.mark.django_db
def test_avatar_upload_and_delete_removes_file(client_of, user):
    r = client_of.post(ME + "/avatar", {"avatar": _png()}, format="multipart")
    assert r.status_code == 200, r.content
    url = r.json()["avatar_url"]
    assert "/avatars/" in url
    user.refresh_from_db()
    name = "avatars/" + user.avatar_url.rsplit("/avatars/", 1)[1]
    assert default_storage.exists(name)

    r = client_of.delete(ME + "/avatar")
    assert r.status_code == 200
    assert r.json()["avatar_url"] == ""
    user.refresh_from_db()
    assert user.avatar_url == ""
    assert not default_storage.exists(name)


@pytest.mark.django_db
def test_avatar_replace_deletes_previous_file(client_of, user):
    client_of.post(ME + "/avatar", {"avatar": _png()}, format="multipart")
    user.refresh_from_db()
    first = "avatars/" + user.avatar_url.rsplit("/avatars/", 1)[1]
    client_of.post(ME + "/avatar", {"avatar": _png(name="b.png")}, format="multipart")
    user.refresh_from_db()
    second = "avatars/" + user.avatar_url.rsplit("/avatars/", 1)[1]
    assert first != second
    assert not default_storage.exists(first)
    assert default_storage.exists(second)


@pytest.mark.django_db
def test_avatar_missing_file_400(client_of):
    assert client_of.post(ME + "/avatar", {}, format="multipart").status_code == 400


@pytest.mark.django_db
def test_avatar_not_an_image_400(client_of):
    fake = io.BytesIO(b"not an image")
    fake.name = "x.png"
    assert client_of.post(ME + "/avatar", {"avatar": fake}, format="multipart").status_code == 400


@pytest.mark.django_db
def test_avatar_too_large_400(client_of, settings):
    settings.MAX_IMAGE_UPLOAD_SIZE = 10
    r = client_of.post(ME + "/avatar", {"avatar": _png()}, format="multipart")
    assert r.status_code == 400
    assert "avatar" in err(r)["details"]


@pytest.mark.django_db
def test_delete_avatar_without_avatar_is_ok(client_of):
    r = client_of.delete(ME + "/avatar")
    assert r.status_code == 200
    assert r.json()["avatar_url"] == ""


@pytest.mark.django_db
def test_backoffice_save_avatar_delegates_to_accounts_service(monkeypatch):
    from apps.backoffice import services as bo

    calls = {}
    monkeypatch.setattr(
        services, "save_avatar", lambda user, image, request=None: calls.setdefault("ok", "URL")
    )
    assert bo._save_avatar(object(), object(), None) == "URL"


# --- change-password ---------------------------------------------------------


def _pwd(client, current=PASSWORD, new="NouveauMdp987!"):
    return client.post(
        ME + "/change-password", {"current_password": current, "new_password": new}, format="json"
    )


@pytest.mark.django_db
def test_change_password_nominal_keeps_current_session_revokes_others(client_of, user):
    other = services.session_for(user)
    assert DeviceSession.objects.filter(user=user, revoked_at__isnull=True).count() == 2
    r = _pwd(client_of)
    assert r.status_code == 200
    user.refresh_from_db()
    assert user.check_password("NouveauMdp987!")
    current_sid = client_of.payload["refresh"]
    active = DeviceSession.objects.filter(user=user, revoked_at__isnull=True)
    assert active.count() == 1
    # l'access token courant reste valide
    assert client_of.get(ME).status_code == 200
    # l'autre session est revoquee : son refresh est refuse
    r = APIClient().post("/api/auth/refresh", {"refresh": other["refresh"]}, format="json")
    assert r.status_code == 401
    assert current_sid


@pytest.mark.django_db
def test_change_password_wrong_current_422(client_of, user):
    r = _pwd(client_of, current="Faux12345!")
    assert r.status_code == 422
    assert err(r)["code"] == "INVALID_PASSWORD"
    user.refresh_from_db()
    assert user.check_password(PASSWORD)


@pytest.mark.django_db
def test_change_password_same_as_current_400(client_of):
    r = _pwd(client_of, new=PASSWORD)
    assert r.status_code == 400
    assert "new_password" in err(r)["details"]


@pytest.mark.django_db
@pytest.mark.parametrize("weak", ["court1!", "12345678", "password"])
def test_change_password_weak_400(client_of, weak):
    r = _pwd(client_of, new=weak)
    assert r.status_code == 400
    assert "new_password" in err(r)["details"]


@pytest.mark.django_db
def test_change_password_missing_fields_400(client_of):
    assert client_of.post(ME + "/change-password", {}, format="json").status_code == 400


# --- preferences -------------------------------------------------------------


@pytest.mark.django_db
def test_preferences_defaults_created_on_the_fly(client_of, user):
    assert not UserPreferences.objects.filter(user=user).exists()
    body = client_of.get(ME + "/preferences").json()
    assert body["language"] == "fr"
    assert body["notify_push"] is True
    assert body["notify_email"] is True
    assert body["notify_sms"] is False
    assert UserPreferences.objects.filter(user=user).count() == 1


@pytest.mark.django_db
def test_preferences_patch_partial_and_persisted(client_of, user):
    r = client_of.patch(ME + "/preferences", {"language": "en", "notify_sms": True}, format="json")
    assert r.status_code == 200
    body = client_of.get(ME + "/preferences").json()
    assert body["language"] == "en"
    assert body["notify_sms"] is True
    assert body["notify_push"] is True


@pytest.mark.django_db
def test_preferences_patch_creates_row_if_missing(client_of, user):
    client_of.patch(ME + "/preferences", {"notify_push": False}, format="json")
    assert UserPreferences.objects.get(user=user).notify_push is False


@pytest.mark.django_db
def test_preferences_invalid_language_400(client_of):
    r = client_of.patch(ME + "/preferences", {"language": "de"}, format="json")
    assert r.status_code == 400
    assert "language" in err(r)["details"]


# --- summary -----------------------------------------------------------------


@pytest.mark.django_db
def test_summary_counts_only_own_data(client_of, user):
    other = User.objects.create_user(email="o@example.com", password=PASSWORD)
    p1, p2 = make_product("A"), make_product("B")
    _order(user, number="LJ-1")
    _order(user, number="LJ-2")
    _order(other, number="LJ-3")
    Favorite.objects.create(user=user, product=p1)
    Favorite.objects.create(user=other, product=p1)
    Favorite.objects.create(user=other, product=p2)
    cart = Cart.objects.create(user=user)
    CartItem.objects.create(cart=cart, product=p1)
    CartItem.objects.create(cart=cart, product=p2)
    other_cart = Cart.objects.create(user=other)
    CartItem.objects.create(cart=other_cart, product=p1)
    assert client_of.get(ME + "/summary").json() == {"orders": 2, "cart": 2, "favorites": 1}


@pytest.mark.django_db
def test_summary_empty(client_of):
    assert client_of.get(ME + "/summary").json() == {"orders": 0, "cart": 0, "favorites": 0}


# --- delete account ----------------------------------------------------------


def _delete(client, password=PASSWORD):
    return client.delete(ME, {"password": password}, format="json")


@pytest.mark.django_db
def test_delete_wrong_password_422(client_of, user):
    r = _delete(client_of, "Faux12345!")
    assert r.status_code == 422
    assert err(r)["code"] == "INVALID_PASSWORD"
    user.refresh_from_db()
    assert user.is_active


@pytest.mark.django_db
def test_delete_missing_password_400(client_of):
    assert client_of.delete(ME, {}, format="json").status_code == 400


@pytest.mark.django_db
def test_delete_admin_422(admin_client):
    r = admin_client.delete(ME, {"password": "motdepasse123"}, format="json")
    assert r.status_code == 422
    assert err(r)["code"] == "ADMIN_ACCOUNT"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "status_", ["received", "confirmed", "preparing", "shipped", "out_for_delivery"]
)
def test_delete_blocked_by_active_order(client_of, user, status_):
    _order(user, status=status_)
    r = _delete(client_of)
    assert r.status_code == 422
    assert err(r)["code"] == "ACTIVE_ORDERS"
    user.refresh_from_db()
    assert user.is_active
    assert user.email == "client@example.com"


@pytest.mark.django_db
@pytest.mark.parametrize("status_", ["delivered", "cancelled"])
def test_delete_allowed_with_finished_orders(client_of, user, status_):
    _order(user, status=status_)
    assert _delete(client_of).status_code == 204


@pytest.mark.django_db
def test_delete_anonymizes_and_cleans(client_of, user, django_capture_on_commit_callbacks):
    commune = Commune.objects.order_by("id").first()
    Address.objects.create(
        user=user, first_name="A", last_name="B", phone="+213550123456",
        wilaya_id=commune.wilaya_id, commune=commune, postcode="16000", street="rue",
    )
    p = make_product("P")
    Favorite.objects.create(user=user, product=p)
    cart = Cart.objects.create(user=user)
    CartItem.objects.create(cart=cart, product=p)
    services.preferences_for(user)
    Child.objects.create(user=user, gender="girl", age_range="3-5")
    user.interests.add(Interest.objects.get(slug="toys-games"))
    OtpCode.objects.create(
        user=user, purpose=OtpCode.Purpose.VERIFY, code_hash="x",
        expires_at=user.created_at + timedelta(days=1),
    )
    order = _order(user, status="delivered")
    client_of.post(ME + "/avatar", {"avatar": _png()}, format="multipart")
    user.refresh_from_db()
    avatar = "avatars/" + user.avatar_url.rsplit("/avatars/", 1)[1]
    services.session_for(user)

    with django_capture_on_commit_callbacks(execute=True):
        assert _delete(client_of).status_code == 204

    user.refresh_from_db()
    assert user.email == f"deleted-{user.pk.hex}@deleted.lajouzi.invalid"
    assert user.phone is None
    assert user.first_name == user.last_name == ""
    assert user.avatar_url == ""
    assert user.is_active is False
    assert user.deleted_at is not None
    assert not user.has_usable_password()
    assert not Address.objects.filter(user=user).exists()
    assert not Favorite.objects.filter(user=user).exists()
    assert not Child.objects.filter(user=user).exists()
    assert not user.interests.exists()
    assert Interest.objects.filter(slug="toys-games").exists()
    assert not Cart.objects.filter(user=user).exists()
    assert not UserPreferences.objects.filter(user=user).exists()
    assert not OtpCode.objects.filter(user=user).exists()
    assert not DeviceSession.objects.filter(user=user, revoked_at__isnull=True).exists()
    assert Order.objects.filter(pk=order.pk, user=user).exists()
    assert not default_storage.exists(avatar)


@pytest.mark.django_db
def test_login_fails_after_deletion(client_of, user, api_client):
    assert _delete(client_of).status_code == 204
    r = api_client.post(
        "/api/auth/login", {"email": "client@example.com", "password": PASSWORD}, format="json"
    )
    assert r.status_code == 401


@pytest.mark.django_db
def test_deleted_phone_and_email_can_be_reused(client_of, user, api_client):
    assert _delete(client_of).status_code == 204
    User.objects.create_user(email="client@example.com", password=PASSWORD, phone="0555123456")
