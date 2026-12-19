"""Page systeme « Suppression du compte » (exigee par Google Play) et premiere
redaction de la politique de confidentialite.

La politique n'est ecrite que si elle contient encore le texte provisoire de la
migration 0002 : un contenu deja redige dans le back-office n'est jamais ecrase.
"""
from django.db import migrations

PLACEHOLDER_FR = "Contenu à rédiger depuis le back-office (Aide › Pages de contenu)."
PLACEHOLDER_EN = "Content to be written from the back-office (Help › Content pages)."

ACCOUNT_DELETION_SLUG = "account-deletion"

ACCOUNT_DELETION_FR = """Vous pouvez supprimer votre compte Wladi et les données qui y sont liées à tout moment.

Depuis l'application ou le site

1. Connectez-vous à votre compte dans l'application Wladi ou sur le site.

2. Ouvrez Profil, puis Paramètres.

3. Touchez « Supprimer mon compte » et confirmez.

La suppression est immédiate et définitive.

Par email

Si vous n'avez plus accès à votre compte, écrivez à ma_tabti@esi.dz depuis l'adresse email du compte, avec pour objet « Suppression de compte ». Nous traitons la demande sous 30 jours.

Données supprimées

Votre nom, email, téléphone, mot de passe, adresses de livraison, profils enfants, centres d'intérêt, favoris, panier, sessions et identifiants de notification.

Données conservées

Les informations de commande et de facturation nécessaires à nos obligations comptables et légales sont conservées pendant la durée imposée par la loi, puis effacées. Elles ne sont plus rattachées à un compte."""

ACCOUNT_DELETION_EN = """You can delete your Wladi account and the data linked to it at any time.

From the app or the website

1. Sign in to your account in the Wladi app or on the website.

2. Open Profile, then Settings.

3. Tap "Delete my account" and confirm.

Deletion is immediate and permanent.

By email

If you can no longer access your account, write to ma_tabti@esi.dz from the account's email address, with the subject "Account deletion". We process the request within 30 days.

Data deleted

Your name, email, phone number, password, delivery addresses, child profiles, interests, favourites, cart, sessions and notification identifiers.

Data kept

The order and billing information required by our accounting and legal obligations is kept for the period required by law, then erased. It is no longer linked to an account."""

PRIVACY_FR = """Dernière mise à jour : 11 novembre 2026

Wladi est une application d'achat en ligne destinée aux parents, qui y commandent vêtements, fournitures scolaires, jouets et équipements de sport pour leurs enfants de 0 à 18 ans. Elle est éditée par Wladi. La présente politique explique quelles données nous collectons, pourquoi, et comment exercer vos droits.

À qui s'adresse l'application

Wladi s'adresse aux adultes (parents et tuteurs). Elle n'est pas destinée à être utilisée par des enfants et nous ne collectons sciemment aucune donnée directement auprès d'un enfant. Les comptes sont créés par des adultes.

Données que nous collectons

Compte : nom, adresse email, numéro de téléphone, mot de passe (stocké sous forme hachée, jamais lisible) et, si vous choisissez « Continuer avec Google », l'identifiant et l'email de votre compte Google.

Profils enfants (facultatif) : pour personnaliser les suggestions, vous pouvez indiquer pour chaque enfant un prénom (facultatif), un genre et une tranche d'âge, ainsi que vos centres d'intérêt. Nous ne demandons ni date de naissance, ni photo, ni aucune autre information sur l'enfant.

Livraison : adresses de livraison (wilaya, commune, adresse, nom et téléphone du destinataire).

Commandes : produits commandés, montants, mode de paiement, historique et suivi des commandes, avis que vous publiez.

Paiement : si vous payez par virement, la photo ou le fichier du reçu que vous envoyez. Nous ne collectons aucun numéro de carte bancaire.

Photos : uniquement celles que vous choisissez d'envoyer (reçu de paiement, photo jointe à une demande). L'application n'accède pas à votre galerie sans action de votre part.

Appareil : un identifiant de notification (jeton Firebase Cloud Messaging) si vous acceptez les notifications, et la liste de vos sessions actives (type d'appareil, date de connexion).

Messages : le contenu des demandes que vous envoyez au service client.

Nous ne collectons pas votre position géographique, vos contacts, ni de données publicitaires. L'application ne contient aucune publicité.

Pourquoi nous utilisons ces données

Créer et sécuriser votre compte ; préparer, livrer et suivre vos commandes ; vous appeler pour confirmer une commande ; vérifier un paiement par virement ; vous envoyer les notifications liées à vos commandes et, si vous l'acceptez, des offres ; personnaliser les produits proposés selon l'âge de vos enfants ; répondre à vos demandes ; prévenir la fraude.

Avec qui elles sont partagées

Nous ne vendons aucune donnée. Elles sont transmises uniquement à nos prestataires, pour les besoins du service : le transporteur (nom, téléphone et adresse du destinataire, pour livrer le colis), Google Firebase (connexion avec Google et envoi des notifications) et notre hébergeur. Elles peuvent être communiquées aux autorités si la loi l'exige.

Sécurité

Les échanges entre l'application et nos serveurs sont chiffrés (HTTPS). Les mots de passe sont hachés et les jetons de connexion sont conservés dans le stockage sécurisé de votre appareil.

Durée de conservation

Vos données sont conservées tant que votre compte existe. Après suppression du compte, vos données personnelles sont effacées ; les informations de commande nécessaires à nos obligations comptables et légales sont conservées pendant la durée imposée par la loi, sans lien avec votre compte.

Vos droits

Vous pouvez consulter et modifier vos informations, vos adresses et les profils de vos enfants à tout moment dans l'application (Profil). Vous pouvez désactiver les notifications dans Profil › Paramètres ou dans les réglages de votre téléphone. Conformément à la loi algérienne n° 18-07 relative à la protection des données à caractère personnel, vous disposez d'un droit d'accès, de rectification, d'opposition et de suppression.

Suppression du compte

Vous pouvez supprimer votre compte et les données associées à tout moment : dans l'application, Profil › Paramètres › Supprimer mon compte ; ou en écrivant à ma_tabti@esi.dz. La marche à suivre détaillée est décrite sur la page « Suppression du compte » : https://ecom-webapp-delta.vercel.app/#/pages/account-deletion

Modifications

Cette politique peut évoluer. Toute modification importante vous sera signalée dans l'application.

Contact

Pour toute question : ma_tabti@esi.dz"""

PRIVACY_EN = """Last updated: 11 November 2026

Wladi is an online shopping app for parents, who use it to order clothing, school supplies, toys and sports equipment for their children aged 0 to 18. It is published by Wladi. This policy explains what data we collect, why, and how you can exercise your rights.

Who the app is for

Wladi is intended for adults (parents and guardians). It is not designed to be used by children and we do not knowingly collect any data directly from a child. Accounts are created by adults.

Data we collect

Account: name, email address, phone number, password (stored hashed, never readable) and, if you choose "Continue with Google", the identifier and email of your Google account.

Child profiles (optional): to personalise suggestions, you may enter for each child a first name (optional), a gender and an age range, as well as your interests. We do not ask for a date of birth, a photo or any other information about the child.

Delivery: delivery addresses (wilaya, commune, address, recipient name and phone number).

Orders: products ordered, amounts, payment method, order history and tracking, reviews you post.

Payment: if you pay by bank transfer, the photo or file of the receipt you send. We do not collect any bank card number.

Photos: only those you choose to send (payment receipt, photo attached to a request). The app does not access your gallery without an action on your part.

Device: a notification identifier (Firebase Cloud Messaging token) if you accept notifications, and the list of your active sessions (device type, sign-in date).

Messages: the content of the requests you send to customer support.

We do not collect your location, your contacts or any advertising data. The app contains no advertising.

Why we use this data

To create and secure your account; to prepare, deliver and track your orders; to call you to confirm an order; to verify a bank transfer payment; to send you notifications about your orders and, if you agree, offers; to personalise the products shown according to your children's ages; to answer your requests; to prevent fraud.

Who it is shared with

We do not sell any data. It is passed only to our service providers, as needed to run the service: the carrier (recipient name, phone number and address, to deliver the parcel), Google Firebase (Google sign-in and notification delivery) and our hosting provider. It may be disclosed to the authorities where required by law.

Security

Communication between the app and our servers is encrypted (HTTPS). Passwords are hashed and sign-in tokens are kept in your device's secure storage.

Retention

Your data is kept for as long as your account exists. After the account is deleted, your personal data is erased; the order information required by our accounting and legal obligations is kept for the period required by law, with no link to your account.

Your rights

You can view and edit your details, your addresses and your children's profiles at any time in the app (Profile). You can turn off notifications in Profile › Settings or in your phone's settings. Under Algerian Law No. 18-07 on the protection of personal data, you have the right to access, rectify, object to the processing of and delete your data.

Account deletion

You can delete your account and the associated data at any time: in the app, Profile › Settings › Delete my account; or by writing to ma_tabti@esi.dz. The detailed procedure is described on the "Account deletion" page: https://ecom-webapp-delta.vercel.app/#/pages/account-deletion

Changes

This policy may change. You will be notified in the app of any significant change.

Contact

For any question: ma_tabti@esi.dz"""


def forwards(apps, schema_editor):
    Page = apps.get_model("content", "Page")
    Page.objects.update_or_create(
        slug=ACCOUNT_DELETION_SLUG,
        defaults={"is_system": True, "position": 7},
        create_defaults={
            "title_fr": "Suppression du compte",
            "title_en": "Account deletion",
            "body_fr": ACCOUNT_DELETION_FR,
            "body_en": ACCOUNT_DELETION_EN,
            "is_system": True,
            "is_published": True,
            "position": 7,
        },
    )
    Page.objects.filter(slug="privacy-policy", body_fr=PLACEHOLDER_FR).update(body_fr=PRIVACY_FR)
    Page.objects.filter(slug="privacy-policy", body_en=PLACEHOLDER_EN).update(body_en=PRIVACY_EN)


class Migration(migrations.Migration):
    dependencies = [("content", "0002_system_pages")]

    operations = [migrations.RunPython(forwards, migrations.RunPython.noop)]
