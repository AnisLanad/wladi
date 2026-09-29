"""Modeles push par defaut (un par evenement), modifiables dans l'admin."""
from django.db import migrations

TEMPLATES = (
    ("received", "Commande reçue", "Order received",
     "Votre commande {order_id} a bien été reçue. Notre équipe vous contactera bientôt pour la confirmer.",
     "Your order {order_id} has been received. Our team will call you soon to confirm it."),
    ("confirmed", "Commande confirmée", "Order confirmed",
     "Bonne nouvelle {client_name} : votre commande {order_id} est confirmée.",
     "Good news {client_name}: your order {order_id} is confirmed."),
    ("preparing", "Commande en préparation", "Order being prepared",
     "Votre commande {order_id} est en cours de préparation.",
     "Your order {order_id} is being prepared."),
    ("shipped", "Commande expédiée", "Order shipped",
     "Votre commande {order_id} a été expédiée via Yalidine (suivi : {tracking_number}).",
     "Your order {order_id} has been shipped with Yalidine (tracking: {tracking_number})."),
    ("out_for_delivery", "En cours de livraison", "Out for delivery",
     "Votre commande {order_id} est en cours de livraison : le livreur Yalidine vous contactera.",
     "Your order {order_id} is out for delivery: the Yalidine courier will contact you."),
    ("delivered", "Commande livrée", "Order delivered",
     "Votre commande {order_id} a été livrée. Merci pour votre confiance !",
     "Your order {order_id} has been delivered. Thank you for your trust!"),
    ("cancelled", "Commande annulée", "Order cancelled",
     "Votre commande {order_id} a été annulée : {reason}.",
     "Your order {order_id} has been cancelled: {reason}."),
    ("receipt_approved", "Paiement validé", "Payment approved",
     "Votre reçu de paiement pour la commande {order_id} a été validé.",
     "Your payment receipt for order {order_id} has been approved."),
    ("receipt_rejected", "Reçu refusé", "Receipt rejected",
     "Votre reçu pour la commande {order_id} a été refusé : {reason}. Envoyez-en un nouveau depuis l'application.",
     "Your receipt for order {order_id} was rejected: {reason}. Please upload a new one from the app."),
)


def create_templates(apps, schema_editor):
    Template = apps.get_model("notifications", "NotificationTemplate")
    for trigger, title_fr, title_en, message_fr, message_en in TEMPLATES:
        Template.objects.get_or_create(
            trigger=trigger, channel="push",
            defaults={
                "title_fr": title_fr, "title_en": title_en,
                "message_fr": message_fr, "message_en": message_en, "is_active": True,
            },
        )


class Migration(migrations.Migration):
    dependencies = [("notifications", "0001_initial")]

    operations = [migrations.RunPython(create_templates, migrations.RunPython.noop)]
