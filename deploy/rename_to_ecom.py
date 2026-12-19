import re
from django.contrib.auth import get_user_model
from django.db import transaction
from apps.backoffice.models import StoreSettings
from apps.orders.models import PaymentSettings
U = get_user_model()
pat = re.compile(r"@(demo\.lajouzi\.app|demo\.lajouzi\.dev|lajouzi\.dev|lajouzi\.app)$")
with transaction.atomic():
    for u in U.objects.filter(email__iregex=r"@(demo\.)?lajouzi\.(dev|app)$"):
        new = pat.sub("@demo.app", u.email.lower())
        if U.objects.filter(email=new).exclude(pk=u.pk).exists():
            print("SKIP (existe deja)", u.email, "->", new); continue
        print(u.email, "->", new); u.email = new
        if u.last_name == "Lajouzi": u.last_name = "Ecom"
        u.save(update_fields=["email", "last_name"])
    s = StoreSettings.load()
    if s.store_name == "Lajouzi": s.store_name = "Ecom"
    if s.contact_email and pat.search(s.contact_email): s.contact_email = pat.sub("@demo.app", s.contact_email)
    s.save(); print("store:", s.store_name, s.contact_email)
    p = PaymentSettings.load()
    if p.account_holder == "SARL Lajouzi": p.account_holder = "SARL Ecom"; p.save()
    print("payment:", p.account_holder)
