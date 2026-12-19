# Publication de Wladi sur Google Play

Tout ce qu'il faut pour créer la fiche et envoyer l'app. Les étapes du § 4 se font dans la Play Console (compte Google du développeur) : elles ne peuvent pas être automatisées depuis le repo.

## 1. Identité de l'app

| Élément | Valeur |
|---|---|
| Nom | Wladi |
| Identifiant (package) | `com.wladi.app` — **définitif** après la première publication |
| Version | 1.0.1 (versionCode 2) — ligne `version:` de `ecomm/pubspec.yaml` |
| SDK | min 24 (Android 7.0), cible 36 |
| App Firebase | `1:142238723779:android:88d9eeb1c481cce71cfc76` (projet `laajouzi-c3faa`) |

## 2. Clé de signature (à sauvegarder)

- Keystore d'upload : `~/keystores/wladi-upload.jks`, alias `wladi-upload`.
- Mots de passe : `ecomm/android/key.properties` (hors git).
- **Copier ces deux fichiers dans un gestionnaire de mots de passe / une sauvegarde.** Sans eux, impossible d'envoyer une mise à jour (il faudrait demander une réinitialisation de la clé d'upload au support Google).
- Empreintes de la clé d'upload :
  - SHA-1 `0F:47:CB:FF:F3:CB:F7:07:78:C3:F3:B9:0B:75:E1:83:F3:C9:6F:E8`
  - SHA-256 `D1:AF:97:83:33:2D:86:5B:93:1C:8A:53:F3:2E:18:78:4C:A5:7C:03:76:49:B6:C7:C1:64:AC:6B:74:65:33:FD`

Sans `key.properties`, le build release retombe sur la clé debug (pratique en local, refusé par Play).

## 3. Construire le bundle

```bash
cd ecomm
flutter build appbundle --release --dart-define-from-file=env/prod.json --dart-define=APP_VERSION=1.0.1
# → build/app/outputs/bundle/release/app-release.aab
```

Pour chaque mise à jour : incrémenter le numéro après le `+` dans `pubspec.yaml` (`1.0.2+3`, …) et reporter le nom de version dans `APP_VERSION` (version affichée dans Paramètres). Play refuse deux fois le même versionCode.

## 4. Étapes dans la Play Console

1. **Créer l'app** : nom « Wladi », langue par défaut Français (France), type Application, Gratuite.
2. **Fiche Play Store** (Croissance › Présence sur le Play Store › Fiche principale) : textes du § 5, `assets/icon-512.png`, `assets/feature-graphic-1024x500.png`, les 8 images de `assets/phone/`.
3. **Contenu de l'application** (Règles › Contenu de l'application) : réponses du § 6.
4. **Test interne** : Tests › Tests internes › Créer une release › importer `app-release.aab`. Accepter « Signature d'application Play ».
5. **Après ce premier envoi — obligatoire pour « Continuer avec Google »** : Play re-signe l'app avec sa propre clé. Copier les empreintes SHA-1 et SHA-256 de la **clé de signature d'application** (Configuration › Signature d'application) et les ajouter à Firebase :
   ```bash
   firebase apps:android:sha:create 1:142238723779:android:88d9eeb1c481cce71cfc76 <SHA> --project laajouzi-c3faa
   ```
   Pas besoin de reconstruire l'app. Sans cela, la connexion Google échoue pour les apps installées depuis le Play Store.
6. Installer depuis le lien de test interne et vérifier : inscription, connexion Google, commande, notification.
7. **Compte personnel créé après le 13/11/2023** : Google impose un **test fermé avec au moins 12 testeurs pendant 14 jours** avant de pouvoir demander l'accès à la production. Les comptes « Organisation » en sont dispensés.
8. **Production** : Production › Créer une release › reprendre le bundle › pays (Algérie) › envoyer en examen (quelques heures à 7 jours).

## 5. Textes de la fiche

**Nom de l'app** (30 car. max) : `Wladi`

**Description courte** (80 car. max) :
`Vêtements, école, jouets et sport pour vos enfants de 0 à 18 ans.`

**Description complète** :

```
Wladi, c'est la boutique en ligne des parents : tout ce qu'il faut pour habiller et équiper vos enfants, de la naissance à 18 ans, livré partout en Algérie.

UN SEUL ENDROIT POUR TOUT
• Vêtements et chaussures, du bébé à l'adolescent
• Fournitures scolaires, cartables et livres
• Jouets, jeux et loisirs créatifs
• Sport, plein air et puériculture

PENSÉ POUR LES PARENTS
• Indiquez l'âge de vos enfants : Wladi vous propose les produits qui leur correspondent
• Filtrez par âge, taille, couleur, marque et prix
• Enregistrez vos favoris et retrouvez votre panier sur tous vos appareils

COMMANDER EN TOUTE SIMPLICITÉ
• Paiement à la livraison ou par virement
• Livraison à domicile ou au bureau du transporteur, dans les 58 wilayas
• Suivi de commande en temps réel et notifications à chaque étape
• Codes promo et offres toute l'année

Vous pouvez parcourir tout le catalogue sans compte ; la connexion n'est demandée qu'au moment de commander.

Une question ? Notre équipe vous répond depuis la rubrique Aide de l'application.
```

**Catégorie** : Shopping. **Tags** : Achats en ligne, Vêtements. **Coordonnées** : email de contact obligatoire (public).

## 6. Formulaires « Contenu de l'application »

| Formulaire | Réponse |
|---|---|
| Règles de confidentialité | `https://ecom-webapp-delta.vercel.app/#/pages/privacy-policy` (texte posé par la migration `content.0003`) |
| Accès à l'application | « Tout ou partie des fonctionnalités sont limitées » → fournir un **compte de test** (email + mot de passe d'un compte client vérifié en prod). Préciser : « Le catalogue est accessible sans compte ; le compte sert à commander. » |
| Annonces | Non, l'app ne contient pas d'annonces |
| Classification du contenu | Catégorie « Référence, actualités ou éducatif » / achats ; aucune violence, sexualité, drogue, jeu d'argent ; les utilisateurs peuvent publier des **avis** (contenu utilisateur modéré par l'admin) ; achats de biens physiques |
| Public cible | **18 ans et plus uniquement.** Ne pas cocher de tranche d'âge enfant : l'app vend des articles pour enfants mais s'adresse aux parents. Cocher une tranche < 13 ans soumet l'app au programme Familles (contraintes lourdes). À la question « l'app peut-elle attirer involontairement des enfants ? » : Non |
| Applications d'actualités | Non |
| Sécurité des données | Voir § 7 |
| Identifiant publicitaire | Non (l'app n'utilise pas l'identifiant publicitaire) |
| Applis gouvernementales / financières / santé | Non |

Suppression de compte (dans le formulaire Sécurité des données) : `https://ecom-webapp-delta.vercel.app/#/pages/account-deletion` (page système `account-deletion`, créée par la migration `content.0003`).

## 7. Sécurité des données

- L'app collecte-t-elle ou partage-t-elle des données ? **Oui**
- Données chiffrées en transit ? **Oui**
- Les utilisateurs peuvent-ils demander la suppression ? **Oui** (URL ci-dessus)

Données **collectées** (aucune n'est « partagée » au sens de Google : transporteur et Firebase sont des prestataires) :

| Type | Détail | Obligatoire | Finalité |
|---|---|---|---|
| Nom | Nom du compte, destinataire | Oui | Fonctionnement de l'app, gestion du compte |
| Adresse email | Compte | Oui | Gestion du compte, communications |
| Numéro de téléphone | Compte, livraison | Oui | Fonctionnement de l'app (confirmation de commande) |
| Adresse | Livraison | Oui | Fonctionnement de l'app |
| ID utilisateur | Compte, identifiant Google | Oui | Gestion du compte |
| Autres infos (personnelles) | Genre et tranche d'âge des enfants, prénom facultatif | Facultatif | Personnalisation |
| Historique des achats | Commandes | Oui | Fonctionnement de l'app |
| Photos | Reçu de virement | Facultatif | Fonctionnement de l'app |
| Fichiers et documents | Reçu en PDF | Facultatif | Fonctionnement de l'app |
| Autres contenus générés par l'utilisateur | Avis, messages au support | Facultatif | Fonctionnement de l'app |
| Appareil ou autres ID | Jeton de notification FCM | Facultatif | Fonctionnement de l'app (notifications) |

Non collecté : position, contacts, informations financières (pas de carte bancaire), santé, historique web, journaux de plantage / diagnostics.

## 8. Avant d'envoyer en production

- [ ] Déployer le back (`./deploy/deploy.sh`) pour appliquer la migration `content.0003` (politique de confidentialité + page `account-deletion`) ; rédiger les CGU.
- [ ] Remplacer le catalogue de démonstration par de vrais produits (Google refuse les apps « de test » ou au contenu factice).
- [ ] Créer le compte de test pour l'examinateur.
- [ ] Ajouter les SHA de la clé de signature Play à Firebase (§ 4.5).
- [ ] Sauvegarder le keystore et `key.properties`.
- [ ] Conseillé : un nom de domaine propre pour l'API et le site (aujourd'hui `sslip.io` / `vercel.app`).

## 9. Fichiers de ce dossier

- `icon-512.png` : icône de la fiche (512 × 512).
- **`assets/` (version actuelle, 2026-11-11)** : `assets/feature-graphic-1024x500.png` (image de présentation, fond généré par l'IA Figma), `assets/phone/01…08-*.png` (8 captures téléphone 1080 × 1920, 9:16, à importer dans cet ordre), `assets/icon-512.png` ; `assets/sources/` : images IA Figma brutes, captures émulateur brutes et script de composition `compose.py` (Pillow).
- `feature-graphic-1024x500.png` : ancienne image de présentation (remplacée par `assets/`).
- `listing/store-0*.png` : 4 captures 1080 × 1920 (Play refuse un ratio supérieur à 2:1, donc pas les captures brutes).
- `raw-screenshots/` : captures brutes de l'émulateur (1080 × 2400).
- `politique-confidentialite.fr.txt` / `privacy-policy.en.txt`, `suppression-compte.fr.txt` / `account-deletion.en.txt` : textes FR / EN des deux pages (déjà posés par la migration `content.0003`, modifiables dans l'admin › Aide › Pages de contenu).
