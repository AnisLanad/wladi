"""Premiere redaction des CGU (page systeme `terms`), FR et EN.

Comme pour la politique de confidentialite (0003), le texte n'est pose que si
la page contient encore le texte provisoire de la migration 0002 : un contenu
deja redige dans le back-office n'est jamais ecrase.
"""
from django.db import migrations

PLACEHOLDER_FR = "Contenu à rédiger depuis le back-office (Aide › Pages de contenu)."
PLACEHOLDER_EN = "Content to be written from the back-office (Help › Content pages)."

TERMS_FR = """Dernière mise à jour : 11 novembre 2026

Les présentes conditions générales d'utilisation et de vente (les « Conditions ») régissent l'utilisation de l'application et du site Wladi, édités par Wladi, ainsi que les commandes qui y sont passées. En créant un compte ou en passant commande, vous acceptez ces Conditions.

1. Objet

Wladi est une boutique en ligne qui propose aux parents des vêtements, fournitures scolaires, jouets et équipements de sport pour les enfants de 0 à 18 ans, livrés en Algérie.

2. Accès et compte

Le catalogue peut être consulté sans compte. Un compte est nécessaire pour commander. Vous devez être majeur et juridiquement capable pour créer un compte et passer commande.

Vous vous engagez à fournir des informations exactes (nom, email, téléphone, adresse) et à les tenir à jour. Vous êtes responsable de la confidentialité de votre mot de passe et de toute activité effectuée depuis votre compte. Prévenez-nous sans délai en cas d'utilisation non autorisée.

3. Produits et prix

Les produits sont décrits et photographiés avec le plus grand soin ; de légères différences, notamment de couleur, peuvent exister selon l'écran utilisé. Les offres sont valables dans la limite des stocks disponibles.

Les prix sont indiqués en dinars algériens (DZD), toutes taxes comprises, hors frais de livraison. Les frais de livraison sont indiqués avant la validation de la commande. Nous pouvons modifier les prix à tout moment ; le prix applicable est celui affiché au moment où vous validez la commande. En cas d'erreur manifeste de prix, nous pouvons annuler la commande et vous en informer.

4. Commande

La commande est enregistrée lorsque vous la validez dans l'application. Nous pouvons vous appeler au numéro indiqué pour la confirmer. La vente est conclue à la confirmation de la commande.

Nous pouvons refuser ou annuler une commande, notamment si un produit est indisponible, si les informations fournies sont incorrectes ou injoignables, en cas de soupçon de fraude ou de commandes anormales. Vous en êtes alors informé et toute somme déjà versée vous est remboursée.

Vous pouvez annuler votre commande depuis l'application tant qu'elle n'a pas été expédiée.

5. Paiement

Selon les options proposées au moment de la commande, vous pouvez payer à la livraison, en espèces, ou par virement en envoyant le reçu depuis l'application. Pour un paiement par virement, la commande est traitée après vérification du reçu. Les codes promo sont soumis à leurs conditions propres (durée, montant minimum, usage unique) et ne sont ni cumulables ni convertibles en argent, sauf mention contraire.

6. Livraison

La livraison est assurée par un transporteur partenaire, à domicile ou au bureau du transporteur, dans les wilayas desservies. Les délais affichés sont donnés à titre indicatif et peuvent varier, notamment en période de forte activité ou en cas de force majeure.

Vous devez être joignable et présent à l'adresse indiquée. Vérifiez votre colis à la réception. Une commande refusée ou non retirée sans motif légitime peut entraîner la facturation des frais de livraison et la limitation de votre accès au paiement à la livraison.

7. Retours, échanges et remboursements

Si un article est défectueux, endommagé ou ne correspond pas à votre commande, contactez-nous dès que possible après réception depuis la rubrique Aide ou à ma_tabti@esi.dz, en indiquant votre numéro de commande. Après vérification, nous procédons à l'échange ou au remboursement, conformément à la législation algérienne sur la protection du consommateur.

Les conditions détaillées (délais, état des articles, frais de retour) figurent dans la page « Politique de retour et de remboursement » de l'application.

8. Avis et contenus publiés

Vous pouvez publier des avis sur les produits. Vos avis doivent être sincères, porter sur le produit et ne contenir ni propos injurieux, diffamatoires, discriminatoires ou illicites, ni publicité, ni données personnelles de tiers. Nous pouvons modérer, refuser ou supprimer tout avis qui ne respecte pas ces règles. Vous nous autorisez à afficher vos avis dans l'application et sur le site.

9. Utilisation de l'application

Vous vous engagez à ne pas utiliser Wladi à des fins frauduleuses ou illicites, à ne pas passer de fausses commandes, à ne pas perturber le fonctionnement du service ni tenter d'y accéder sans autorisation, et à ne pas en extraire ou réutiliser le contenu à des fins commerciales. En cas de manquement, nous pouvons suspendre ou supprimer votre compte.

10. Propriété intellectuelle

La marque Wladi, le logo, les textes, images et éléments de l'application sont protégés. Toute reproduction ou utilisation sans autorisation écrite est interdite. Les marques des produits vendus appartiennent à leurs titulaires respectifs.

11. Données personnelles

Vos données sont traitées conformément à notre Politique de confidentialité, accessible dans l'application. Vous pouvez supprimer votre compte à tout moment depuis Profil › Paramètres.

12. Responsabilité

Nous mettons tout en œuvre pour assurer le bon fonctionnement du service, sans garantir qu'il sera disponible sans interruption ni erreur. Dans les limites permises par la loi, notre responsabilité ne peut être engagée pour les dommages indirects, ni pour un retard ou une inexécution dus à un cas de force majeure, au transporteur ou à des informations inexactes que vous auriez fournies. Rien dans ces Conditions ne limite les droits que la loi vous accorde en tant que consommateur.

13. Modification des Conditions

Nous pouvons modifier ces Conditions. La version applicable à une commande est celle en vigueur au moment où elle est passée. Les modifications importantes vous sont signalées dans l'application.

14. Contact

Pour toute question : ma_tabti@esi.dz, ou la rubrique Aide › Nous contacter de l'application."""

TERMS_EN = """Last updated: 11 November 2026

These terms of use and sale (the "Terms") govern the use of the Wladi app and website, published by Wladi, and the orders placed through them. By creating an account or placing an order, you accept these Terms.

1. Purpose

Wladi is an online store offering parents clothing, school supplies, toys and sports equipment for children aged 0 to 18, delivered in Algeria.

2. Access and account

The catalogue can be browsed without an account. An account is required to place an order. You must be of legal age and have legal capacity to create an account and place an order.

You agree to provide accurate information (name, email, phone number, address) and to keep it up to date. You are responsible for keeping your password confidential and for all activity carried out from your account. Tell us without delay of any unauthorised use.

3. Products and prices

Products are described and photographed with the greatest care; slight differences, particularly in colour, may exist depending on the screen used. Offers are valid while stocks last.

Prices are shown in Algerian dinars (DZD), all taxes included, excluding delivery costs. Delivery costs are shown before you confirm the order. We may change prices at any time; the applicable price is the one displayed when you confirm the order. In the event of an obvious pricing error, we may cancel the order and inform you.

4. Orders

The order is recorded when you confirm it in the app. We may call you on the number provided to confirm it. The sale is concluded when the order is confirmed.

We may refuse or cancel an order, in particular if a product is unavailable, if the information provided is incorrect or we cannot reach you, or in the event of suspected fraud or abnormal orders. You will be informed and any amount already paid will be refunded.

You can cancel your order from the app as long as it has not been shipped.

5. Payment

Depending on the options offered at the time of the order, you can pay on delivery, in cash, or by bank transfer by sending the receipt from the app. For payment by bank transfer, the order is processed once the receipt has been verified. Promo codes are subject to their own conditions (validity period, minimum amount, single use) and cannot be combined or exchanged for cash, unless stated otherwise.

6. Delivery

Delivery is carried out by a partner carrier, to your home or to the carrier's office, in the wilayas served. The delivery times shown are indicative and may vary, in particular during busy periods or in the event of force majeure.

You must be reachable and present at the address provided. Check your parcel on receipt. An order refused or not collected without a legitimate reason may result in delivery costs being charged and in your access to payment on delivery being restricted.

7. Returns, exchanges and refunds

If an item is defective, damaged or does not match your order, contact us as soon as possible after receipt from the Help section or at ma_tabti@esi.dz, giving your order number. After verification, we will exchange or refund the item, in accordance with Algerian consumer protection law.

The detailed conditions (time limits, condition of items, return costs) are set out in the "Return & refund policy" page of the app.

8. Reviews and published content

You can post product reviews. Your reviews must be honest, relate to the product and contain no insulting, defamatory, discriminatory or unlawful statements, no advertising and no personal data of third parties. We may moderate, refuse or remove any review that does not comply with these rules. You authorise us to display your reviews in the app and on the website.

9. Use of the app

You agree not to use Wladi for fraudulent or unlawful purposes, not to place fake orders, not to disrupt the service or attempt to access it without authorisation, and not to extract or reuse its content for commercial purposes. In the event of a breach, we may suspend or delete your account.

10. Intellectual property

The Wladi brand, logo, texts, images and elements of the app are protected. Any reproduction or use without written permission is prohibited. The brands of the products sold belong to their respective owners.

11. Personal data

Your data is processed in accordance with our Privacy policy, available in the app. You can delete your account at any time from Profile › Settings.

12. Liability

We do our best to keep the service running properly, without guaranteeing that it will be available without interruption or error. To the extent permitted by law, we cannot be held liable for indirect damage, or for a delay or failure caused by force majeure, by the carrier or by inaccurate information you provided. Nothing in these Terms limits the rights the law grants you as a consumer.

13. Changes to the Terms

We may change these Terms. The version applicable to an order is the one in force when it is placed. You will be notified in the app of any significant change.

14. Contact

For any question: ma_tabti@esi.dz, or the Help › Contact us section of the app."""


def forwards(apps, schema_editor):
    Page = apps.get_model("content", "Page")
    Page.objects.filter(slug="terms", body_fr=PLACEHOLDER_FR).update(body_fr=TERMS_FR)
    Page.objects.filter(slug="terms", body_en=PLACEHOLDER_EN).update(body_en=TERMS_EN)


class Migration(migrations.Migration):
    dependencies = [("content", "0003_account_deletion_page")]

    operations = [migrations.RunPython(forwards, migrations.RunPython.noop)]
