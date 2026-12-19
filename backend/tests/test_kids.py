"""Tests du Module 14 — profils enfants, centres d'interet, accueil personnalise, filtres Wladi."""
import pytest
from rest_framework.test import APIClient

from apps.catalog.models import Product
from apps.catalog.services import sort_sizes
from apps.kids import services
from apps.kids.models import Child, Interest
from tests.test_catalog import make_category, make_product

CHILDREN = "/api/children"
INTERESTS = "/api/interests"
MY_INTERESTS = "/api/users/me/interests"
SLUGS = {
    "clothing", "school", "sports", "toys-games", "arts-crafts",
    "music", "books", "baby-care", "tech-gadgets", "outdoor",
}


@pytest.fixture(autouse=True)
def _media_tmp(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


@pytest.fixture
def other_client(db, django_user_model):
    from rest_framework_simplejwt.tokens import RefreshToken

    user = django_user_model.objects.create_user(
        email="autre@example.com", password="motdepasse123", is_verified=True
    )
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    client.user = user
    return client


def child(first_name="Lina", gender="girl", age_range="3-5"):
    return {"first_name": first_name, "gender": gender, "age_range": age_range}


# --- GET /api/interests ----------------------------------------------------------


@pytest.mark.django_db
def test_interests_public_list_seeded(api_client):
    r = api_client.get(INTERESTS)
    assert r.status_code == 200
    data = r.json()["data"]
    assert {i["slug"] for i in data} == SLUGS
    assert set(data[0]) == {"id", "slug", "name", "name_en", "name_ar", "tone"}
    assert {i["tone"] for i in data} <= {"pink", "blue", "green", "yellow"}


@pytest.mark.django_db
def test_interests_hides_inactive(api_client):
    Interest.objects.filter(slug="music").update(is_active=False)
    slugs = {i["slug"] for i in api_client.get(INTERESTS).json()["data"]}
    assert "music" not in slugs and len(slugs) == 9


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,url", [
        ("get", CHILDREN), ("post", CHILDREN), ("put", CHILDREN),
        ("patch", CHILDREN + "/3f0f1d1e-7b7a-4c53-9c58-1f0e5f1f9a11"),
        ("delete", CHILDREN + "/3f0f1d1e-7b7a-4c53-9c58-1f0e5f1f9a11"),
        ("get", MY_INTERESTS), ("put", MY_INTERESTS),
    ],
)
def test_protected_routes_401(api_client, method, url):
    assert getattr(api_client, method)(url, {}, format="json").status_code == 401


# --- children ----------------------------------------------------------------------


@pytest.mark.django_db
def test_children_empty_list(auth_client):
    r = auth_client.get(CHILDREN)
    assert r.status_code == 200 and r.json() == {"data": []}


@pytest.mark.django_db
def test_child_create_nominal_and_position(auth_client):
    r1 = auth_client.post(CHILDREN, child(), format="json")
    r2 = auth_client.post(CHILDREN, child("Adam", "boy", "6-9"), format="json")
    assert r1.status_code == r2.status_code == 201
    assert r1.json()["position"] == 0 and r2.json()["position"] == 1
    listed = auth_client.get(CHILDREN).json()["data"]
    assert [c["first_name"] for c in listed] == ["Lina", "Adam"]
    assert Child.objects.filter(user=auth_client.user).count() == 2


@pytest.mark.django_db
def test_child_first_name_optional_and_trimmed(auth_client):
    r = auth_client.post(CHILDREN, {"gender": "boy", "age_range": "0-2"}, format="json")
    assert r.status_code == 201 and r.json()["first_name"] == ""
    r = auth_client.post(CHILDREN, child("  Sami  "), format="json")
    assert r.json()["first_name"] == "Sami"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "payload,field", [
        ({"age_range": "3-5"}, "gender"),
        ({"gender": "boy"}, "age_range"),
        ({"gender": "other", "age_range": "3-5"}, "gender"),
        ({"gender": "boy", "age_range": "19-25"}, "age_range"),
        ({"gender": "boy", "age_range": "3-5", "first_name": "x" * 61}, "first_name"),
    ],
)
def test_child_create_validation_400(auth_client, payload, field):
    r = auth_client.post(CHILDREN, payload, format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert field in r.json()["error"]["details"]
    assert Child.objects.count() == 0


@pytest.mark.django_db
@pytest.mark.parametrize("age", ["0-2", "3-5", "6-9", "10-13", "14-18"])
def test_child_all_age_ranges_accepted(auth_client, age):
    assert auth_client.post(CHILDREN, child(age_range=age), format="json").status_code == 201


@pytest.mark.django_db
def test_child_create_11th_is_422(auth_client):
    for i in range(10):
        assert auth_client.post(CHILDREN, child(f"E{i}"), format="json").status_code == 201
    r = auth_client.post(CHILDREN, child("Onze"), format="json")
    assert r.status_code == 422
    assert r.json()["error"]["code"] == "TOO_MANY_CHILDREN"
    assert Child.objects.filter(user=auth_client.user).count() == 10


@pytest.mark.django_db
def test_children_list_is_scoped_to_user(auth_client, other_client):
    other_client.post(CHILDREN, child("Autre"), format="json")
    assert auth_client.get(CHILDREN).json()["data"] == []


@pytest.mark.django_db
def test_children_put_replaces_list_in_order(auth_client):
    auth_client.post(CHILDREN, child("Ancien"), format="json")
    r = auth_client.put(
        CHILDREN, {"children": [child("A", "boy", "0-2"), child("B", "girl", "14-18")]},
        format="json",
    )
    assert r.status_code == 200
    data = r.json()["data"]
    assert [(c["first_name"], c["position"]) for c in data] == [("A", 0), ("B", 1)]
    assert list(Child.objects.filter(user=auth_client.user).values_list("first_name", flat=True)) == ["A", "B"]


@pytest.mark.django_db
def test_children_put_empty_clears(auth_client):
    auth_client.post(CHILDREN, child(), format="json")
    r = auth_client.put(CHILDREN, {"children": []}, format="json")
    assert r.status_code == 200 and r.json()["data"] == []
    assert not Child.objects.exists()


@pytest.mark.django_db
def test_children_put_does_not_touch_other_users(auth_client, other_client):
    other_client.post(CHILDREN, child("Autre"), format="json")
    auth_client.put(CHILDREN, {"children": [child()]}, format="json")
    assert Child.objects.filter(user=other_client.user).count() == 1


@pytest.mark.django_db
def test_children_put_more_than_10_is_400_and_keeps_existing(auth_client):
    auth_client.post(CHILDREN, child("Garde"), format="json")
    r = auth_client.put(CHILDREN, {"children": [child(f"E{i}") for i in range(11)]}, format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert list(Child.objects.values_list("first_name", flat=True)) == ["Garde"]


@pytest.mark.django_db
def test_children_put_10_ok(auth_client):
    r = auth_client.put(CHILDREN, {"children": [child(f"E{i}") for i in range(10)]}, format="json")
    assert r.status_code == 200 and len(r.json()["data"]) == 10


@pytest.mark.django_db
def test_children_put_invalid_item_rolls_back_nothing_changed(auth_client):
    auth_client.post(CHILDREN, child("Garde"), format="json")
    r = auth_client.put(
        CHILDREN, {"children": [child("Ok"), {"gender": "boy", "age_range": "zz"}]}, format="json"
    )
    assert r.status_code == 400
    assert list(Child.objects.values_list("first_name", flat=True)) == ["Garde"]


@pytest.mark.django_db
def test_children_put_missing_key_400(auth_client):
    assert auth_client.put(CHILDREN, {}, format="json").status_code == 400


@pytest.mark.django_db
def test_replace_children_service_rolls_back_on_failure(auth_client):
    auth_client.post(CHILDREN, child("Garde"), format="json")
    with pytest.raises(Exception):
        services.replace_children(
            auth_client.user, [child("Ok"), {"gender": "boy", "age_range": "3-5", "bogus": 1}]
        )
    assert list(Child.objects.values_list("first_name", flat=True)) == ["Garde"]


@pytest.mark.django_db
def test_child_patch_nominal(auth_client):
    cid = auth_client.post(CHILDREN, child(), format="json").json()["id"]
    r = auth_client.patch(f"{CHILDREN}/{cid}", {"age_range": "6-9"}, format="json")
    assert r.status_code == 200
    assert r.json()["age_range"] == "6-9" and r.json()["first_name"] == "Lina"
    assert Child.objects.get(pk=cid).age_range == "6-9"


@pytest.mark.django_db
def test_child_patch_invalid_400(auth_client):
    cid = auth_client.post(CHILDREN, child(), format="json").json()["id"]
    r = auth_client.patch(f"{CHILDREN}/{cid}", {"gender": "x"}, format="json")
    assert r.status_code == 400 and "gender" in r.json()["error"]["details"]


@pytest.mark.django_db
def test_child_patch_and_delete_of_another_user_404(auth_client, other_client):
    cid = other_client.post(CHILDREN, child(), format="json").json()["id"]
    assert auth_client.patch(f"{CHILDREN}/{cid}", {"age_range": "6-9"}, format="json").status_code == 404
    assert auth_client.delete(f"{CHILDREN}/{cid}").status_code == 404
    assert Child.objects.get(pk=cid).age_range == "3-5"


@pytest.mark.django_db
def test_child_unknown_id_404(auth_client):
    unknown = "3f0f1d1e-7b7a-4c53-9c58-1f0e5f1f9a11"
    assert auth_client.patch(f"{CHILDREN}/{unknown}", {}, format="json").status_code == 404
    assert auth_client.delete(f"{CHILDREN}/{unknown}").status_code == 404


@pytest.mark.django_db
def test_child_delete_204(auth_client):
    cid = auth_client.post(CHILDREN, child(), format="json").json()["id"]
    assert auth_client.delete(f"{CHILDREN}/{cid}").status_code == 204
    assert not Child.objects.exists()


@pytest.mark.django_db
def test_child_delete_frees_slot_for_creation(auth_client):
    ids = [auth_client.post(CHILDREN, child(f"E{i}"), format="json").json()["id"] for i in range(10)]
    auth_client.delete(f"{CHILDREN}/{ids[0]}")
    assert auth_client.post(CHILDREN, child("Neuf"), format="json").status_code == 201


# --- my interests ------------------------------------------------------------------


@pytest.mark.django_db
def test_my_interests_empty_then_set(auth_client):
    assert auth_client.get(MY_INTERESTS).json() == {"data": []}
    r = auth_client.put(MY_INTERESTS, {"interests": ["music", "books"]}, format="json")
    assert r.status_code == 200
    assert {i["slug"] for i in r.json()["data"]} == {"music", "books"}
    assert {i["slug"] for i in auth_client.get(MY_INTERESTS).json()["data"]} == {"music", "books"}


@pytest.mark.django_db
def test_my_interests_put_replaces(auth_client):
    auth_client.put(MY_INTERESTS, {"interests": ["music", "books"]}, format="json")
    auth_client.put(MY_INTERESTS, {"interests": ["sports"]}, format="json")
    assert [i.slug for i in auth_client.user.interests.all()] == ["sports"]
    auth_client.put(MY_INTERESTS, {"interests": []}, format="json")
    assert not auth_client.user.interests.exists()


@pytest.mark.django_db
def test_my_interests_duplicates_ignored(auth_client):
    r = auth_client.put(MY_INTERESTS, {"interests": ["music", "music", "books"]}, format="json")
    assert r.status_code == 200 and len(r.json()["data"]) == 2


@pytest.mark.django_db
def test_my_interests_unknown_slug_400_and_nothing_changed(auth_client):
    auth_client.put(MY_INTERESTS, {"interests": ["music"]}, format="json")
    r = auth_client.put(MY_INTERESTS, {"interests": ["books", "nope"]}, format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert "interests" in r.json()["error"]["details"]
    assert [i.slug for i in auth_client.user.interests.all()] == ["music"]


@pytest.mark.django_db
def test_my_interests_inactive_slug_is_unknown(auth_client):
    Interest.objects.filter(slug="music").update(is_active=False)
    r = auth_client.put(MY_INTERESTS, {"interests": ["music"]}, format="json")
    assert r.status_code == 400


@pytest.mark.django_db
def test_my_interests_missing_or_bad_type_400(auth_client):
    assert auth_client.put(MY_INTERESTS, {}, format="json").status_code == 400
    assert auth_client.put(MY_INTERESTS, {"interests": "music"}, format="json").status_code == 400


@pytest.mark.django_db
def test_my_interests_scoped_to_user(auth_client, other_client):
    other_client.put(MY_INTERESTS, {"interests": ["music"]}, format="json")
    assert auth_client.get(MY_INTERESTS).json() == {"data": []}


# --- recommended products / home `for_you` -------------------------------------------


def _names(response):
    return {p["name"] for p in response.json()["for_you"]}


@pytest.mark.django_db
def test_home_for_you_null_for_guest(api_client):
    make_product("P")
    assert api_client.get("/api/home").json()["for_you"] is None


@pytest.mark.django_db
def test_home_for_you_null_for_empty_profile(auth_client):
    make_product("P")
    assert auth_client.get("/api/home").json()["for_you"] is None
    assert services.recommended_products(auth_client.user) is None


@pytest.mark.django_db
def test_home_for_you_null_when_no_product_matches(auth_client):
    auth_client.post(CHILDREN, child(age_range="14-18", gender="boy"), format="json")
    make_product("Bebe", age_ranges=["0-2"])
    assert auth_client.get("/api/home").json()["for_you"] is None


@pytest.mark.django_db
def test_home_for_you_age_and_audience(auth_client):
    auth_client.post(CHILDREN, child(gender="girl", age_range="3-5"), format="json")
    make_product("Match", age_ranges=["3-5", "6-9"], audience="girl")
    make_product("TousAges", age_ranges=[], audience="unisex")
    make_product("Mixte", age_ranges=["3-5"], audience="unisex")
    make_product("MauvaisAge", age_ranges=["10-13"], audience="girl")
    make_product("Garcon", age_ranges=["3-5"], audience="boy")
    make_product("Brouillon", age_ranges=["3-5"], status=Product.Status.DRAFT)
    assert _names(auth_client.get("/api/home")) == {"Match", "TousAges", "Mixte"}


@pytest.mark.django_db
def test_home_for_you_multiple_children_union(auth_client):
    auth_client.put(
        CHILDREN,
        {"children": [child("A", "girl", "0-2"), child("B", "boy", "10-13")]}, format="json",
    )
    make_product("Fille bebe", age_ranges=["0-2"], audience="girl")
    make_product("Garcon ado", age_ranges=["10-13"], audience="boy")
    make_product("Garcon bebe", age_ranges=["0-2"], audience="boy")  # genre OK (B) + age OK (A)
    make_product("Fille 6-9", age_ranges=["6-9"], audience="girl")
    assert _names(auth_client.get("/api/home")) == {"Fille bebe", "Garcon ado", "Garcon bebe"}


@pytest.mark.django_db
def test_home_for_you_interest_only_includes_subcategories(auth_client):
    toys = make_category("Toys")
    sub = make_category("Puzzles", parent=toys)
    other = make_category("Shoes")
    Interest.objects.filter(slug="toys-games").update(category_slug=toys.slug)
    auth_client.put(MY_INTERESTS, {"interests": ["toys-games"]}, format="json")
    make_product("Lego", category=toys)
    make_product("Puzzle", category=sub)
    make_product("Basket", category=other)
    make_product("Sans cat")
    assert _names(auth_client.get("/api/home")) == {"Lego", "Puzzle"}


@pytest.mark.django_db
def test_home_for_you_interest_without_category_link_is_ignored(auth_client):
    Interest.objects.filter(slug="music").update(category_slug="")
    auth_client.put(MY_INTERESTS, {"interests": ["music"]}, format="json")
    make_product("P")
    assert auth_client.get("/api/home").json()["for_you"] is None


@pytest.mark.django_db
def test_home_for_you_combines_children_and_interests(auth_client):
    toys = make_category("Toys")
    shoes = make_category("Shoes")
    Interest.objects.filter(slug="toys-games").update(category_slug=toys.slug)
    auth_client.put(MY_INTERESTS, {"interests": ["toys-games"]}, format="json")
    auth_client.post(CHILDREN, child(gender="boy", age_range="6-9"), format="json")
    make_product("Jouet 6-9", category=toys, age_ranges=["6-9"], audience="boy")
    make_product("Jouet bebe", category=toys, age_ranges=["0-2"])
    make_product("Chaussure 6-9", category=shoes, age_ranges=["6-9"])
    assert _names(auth_client.get("/api/home")) == {"Jouet 6-9"}


@pytest.mark.django_db
def test_home_for_you_limit_10_ordered_by_popularity(auth_client):
    auth_client.post(CHILDREN, child(), format="json")
    for i in range(12):
        make_product(f"P{i}", sold_count=i)
    data = auth_client.get("/api/home").json()["for_you"]
    assert len(data) == 10
    assert data[0]["name"] == "P11" and "P0" not in {p["name"] for p in data}


@pytest.mark.django_db
def test_home_for_you_only_on_all_tab(auth_client):
    cat = make_category("Men's")
    auth_client.post(CHILDREN, child(), format="json")
    make_product("P", category=cat)
    assert auth_client.get("/api/home").json()["for_you"] is not None
    assert auth_client.get("/api/home?tab=all").json()["for_you"] is not None
    assert auth_client.get(f"/api/home?tab={cat.slug}").json()["for_you"] is None


# --- catalogue : filtres age / public / tailles -----------------------------------------


def _list(client, query):
    r = client.get(f"/api/products?{query}")
    assert r.status_code == 200, r.content
    return {p["name"] for p in r.json()["data"]}


@pytest.fixture
def wladi_products(db):
    make_product("Bebe", age_ranges=["0-2"], audience="unisex")
    make_product("Fille 6-9", age_ranges=["6-9"], audience="girl")
    make_product("Garcon 6-13", age_ranges=["6-9", "10-13"], audience="boy")
    make_product("Tous ages", age_ranges=[], audience="unisex")


@pytest.mark.django_db
def test_filter_age_single_includes_all_ages(api_client, wladi_products):
    assert _list(api_client, "age=6-9") == {"Fille 6-9", "Garcon 6-13", "Tous ages"}


@pytest.mark.django_db
def test_filter_age_multiple_overlap(api_client, wladi_products):
    assert _list(api_client, "age=0-2,10-13") == {"Bebe", "Garcon 6-13", "Tous ages"}


@pytest.mark.django_db
def test_filter_age_unknown_value_is_ignored(api_client, wladi_products):
    assert len(_list(api_client, "age=99-100")) == 4
    assert _list(api_client, "age=99-100,0-2") == {"Bebe", "Tous ages"}


@pytest.mark.django_db
def test_filter_audience_girl_includes_unisex(api_client, wladi_products):
    assert _list(api_client, "audience=girl") == {"Bebe", "Fille 6-9", "Tous ages"}


@pytest.mark.django_db
def test_filter_audience_unisex_does_not_filter(api_client, wladi_products):
    assert len(_list(api_client, "audience=unisex")) == 4


@pytest.mark.django_db
def test_filter_audience_invalid_400(api_client, wladi_products):
    assert api_client.get("/api/products?audience=alien").status_code == 400


@pytest.mark.django_db
def test_filter_age_and_audience_combined(api_client, wladi_products):
    assert _list(api_client, "age=6-9&audience=boy") == {"Garcon 6-13", "Tous ages"}


@pytest.mark.django_db
def test_filters_facet_age_ranges_ordered_and_without_all_ages(api_client):
    make_product("A", age_ranges=["10-13", "0-2"])
    make_product("B", age_ranges=["6-9"])
    make_product("C", age_ranges=[])
    make_product("Brouillon", age_ranges=["14-18"], status=Product.Status.DRAFT)
    r = api_client.get("/api/products/filters")
    assert r.json()["age_ranges"] == ["0-2", "6-9", "10-13"]


@pytest.mark.django_db
def test_product_detail_exposes_age_ranges_and_audience(api_client):
    p = make_product("Robe", age_ranges=["3-5"], audience="girl")
    body = api_client.get(f"/api/products/{p.slug}").json()
    assert body["age_ranges"] == ["3-5"] and body["audience"] == "girl"


def test_sort_sizes_kids():
    sizes = ["10 ans", "2 ans", "18 mois", "3 mois", "XS", "M"]
    assert sort_sizes(sizes) == ["XS", "M", "3 mois", "18 mois", "2 ans", "10 ans"]
    assert sort_sizes(["6 ans", "12 mois", "1 an", "36"]) == ["12 mois", "1 an", "6 ans", "36"]


# --- admin : ecriture age_ranges / audience ---------------------------------------------


@pytest.mark.django_db
def test_admin_create_and_update_age_ranges_audience(admin_client):
    r = admin_client.post("/api/admin/products", {"name": "Robe Wladi"}, format="json")
    assert r.status_code == 201
    pid = r.json()["id"]
    assert r.json()["age_ranges"] == [] and r.json()["audience"] == "unisex"
    r = admin_client.patch(
        f"/api/admin/products/{pid}",
        {"age_ranges": ["10-13", "0-2", "10-13"], "audience": "girl"}, format="json",
    )
    assert r.status_code == 200, r.content
    assert r.json()["age_ranges"] == ["0-2", "10-13"] and r.json()["audience"] == "girl"
    p = Product.objects.get(pk=pid)
    assert p.age_ranges == ["0-2", "10-13"] and p.audience == "girl"
    assert admin_client.get(f"/api/admin/products/{pid}").json()["age_ranges"] == ["0-2", "10-13"]


@pytest.mark.django_db
def test_admin_age_ranges_audience_validation(admin_client):
    pid = admin_client.post("/api/admin/products", {"name": "X"}, format="json").json()["id"]
    r = admin_client.patch(f"/api/admin/products/{pid}", {"age_ranges": ["3-5", "bad"]}, format="json")
    assert r.status_code == 400 and "age_ranges" in r.json()["error"]["details"]
    r = admin_client.patch(f"/api/admin/products/{pid}", {"audience": "alien"}, format="json")
    assert r.status_code == 400 and "audience" in r.json()["error"]["details"]
    assert Product.objects.get(pk=pid).age_ranges == []


@pytest.mark.django_db
def test_admin_age_ranges_can_be_cleared(admin_client):
    pid = admin_client.post("/api/admin/products", {"name": "X"}, format="json").json()["id"]
    admin_client.patch(f"/api/admin/products/{pid}", {"age_ranges": ["3-5"]}, format="json")
    r = admin_client.patch(f"/api/admin/products/{pid}", {"age_ranges": []}, format="json")
    assert r.status_code == 200 and r.json()["age_ranges"] == []
