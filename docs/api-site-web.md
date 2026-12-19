# API Wladi — guide d'intégration pour le site web

Ce document décrit les endpoints de l'API Wladi à utiliser pour vendre sur le site web.
C'est la **même API que l'application mobile** : mêmes comptes, mêmes paniers, mêmes commandes, même back-office.

- **URL de base :** `https://lajouzi.149.202.4.0.sslip.io/api`
- **Format :** JSON (UTF-8), sauf l'envoi de fichiers (multipart).
- **Testé le 2026-12-05 :** tous les endpoints de ce document ont été appelés. Les routes publiques ont été testées sur le serveur de production, le parcours connecté complet (inscription → commande → annulation) sur le même code en local.

Dans les exemples, `$API` = `https://lajouzi.149.202.4.0.sslip.io/api`.

---

## 1. Ce qui diffère de votre demande

Votre liste a été rapprochée des endpoints existants. Les principales différences :

| Votre demande | Ce qui existe | Différence |
|---|---|---|
| Connexion par SMS (`auth/otp/*`) | `auth/register` + `auth/verify-email` + `auth/login` (email + mot de passe), `auth/google` | Le code à 6 chiffres est envoyé **par email**, pas par SMS. |
| Commande sans compte (invité) | `POST orders` **avec compte** | **Un compte est obligatoire pour commander.** L'invité peut naviguer et remplir un panier local, puis se connecte au moment de payer. |
| Panier serveur invité (`POST carts`) | Panier invité **stocké chez vous** (localStorage) + `POST cart/preview` pour les prix | Le panier invité n'est pas stocké côté serveur. Une fois connecté : `cart/merge`, puis panier serveur `cart`. |
| `carts/{id}/quote` | `shipping/quote` (invité) ou `orders/preview` (connecté, totaux complets) | — |
| `shipping/wilayas` avec les prix | `geo/wilayas` + `shipping/quote?wilaya=` | Les prix s'obtiennent par wilaya. |
| `me/*` | `users/me`, `addresses`, `favorites`, `orders` | Les noms des routes changent. |
| Favoris par slug | `favorites/{product_id}` (UUID du produit) | L'identifiant est l'`id` du produit, pas son slug. |
| Avis par slug | `products/{product_id}/reviews` (UUID) | Même remarque. |
| `orders/{id}/tracking` | Inclus dans `GET orders/{id}` : `timeline`, `tracking_number`, `tracking_url` | — |
| `orders/lookup` (suivi invité) | n'existe pas | Le suivi se fait depuis le compte client. |
| En-tête `Idempotency-Key` | non géré | Il n'y a pas de risque de double commande : le panier est vidé à la création, donc un second envoi renvoie `422 EMPTY_CART`. |
| `id` et `sku` des variantes | **déjà présents** dans `GET products/{slug}` | — |

---

## 2. Règles communes

### 2.1 En-têtes

```
Content-Type: application/json
Accept: application/json
Authorization: Bearer <access>      ← seulement sur les routes marquées 🔒
```

### 2.2 Authentification (JWT)

- `access` : valable **15 minutes**, à envoyer dans `Authorization: Bearer …`.
- `refresh` : valable **30 jours**, sert à obtenir une nouvelle paire avec `POST auth/refresh`.
- **Rotation :** chaque refresh renvoie un **nouveau** `refresh` et l'ancien devient invalide (réutilisé, il renvoie `401`). Stockez toujours le dernier reçu.
- Logique conseillée : sur une réponse `401` d'une route 🔒, appelez `auth/refresh` une seule fois, puis rejouez la requête. Si le refresh échoue aussi, déconnectez l'utilisateur.
- ⚠️ **N'envoyez pas de jeton expiré ou invalide sur les routes publiques.** Le catalogue répond alors `401`. Rafraîchissez d'abord, ou n'envoyez pas l'en-tête. Un jeton **valide** sur une route publique est utile : il remplit `is_favorite` sur les produits.

### 2.3 Format des erreurs

Toutes les erreurs ont la même forme :

```json
{ "error": { "code": "VALIDATION_ERROR", "message": "Les donnees envoyees sont invalides.",
             "details": { "phone": ["Numéro algérien invalide (ex. 0550 12 34 56 ou +213 550 12 34 56)."] } } }
```

| HTTP | Signification |
|---|---|
| 400 | `VALIDATION_ERROR` : `details` donne les erreurs **par champ**, à afficher sous chaque champ du formulaire. |
| 401 | `UNAUTHENTICATED` (pas de jeton, jeton expiré) ou `INVALID_CREDENTIALS`. |
| 403 | Interdit (ex. `EMAIL_NOT_VERIFIED`, `ACCOUNT_DISABLED`). |
| 404 | `NOT_FOUND`. |
| 409 | Conflit (ex. `EMAIL_TAKEN`, commande déjà annulée). |
| 422 | Règle métier (stock, panier vide, code promo…), voir §11. |
| 429 | Trop de requêtes. |

`message` est en français et peut être affiché tel quel à l'utilisateur. Côté code, testez `code`.

### 2.4 Listes et pagination

```json
{ "data": [ … ], "meta": { "page": 1, "limit": 20, "total": 48 } }
```

Paramètres : `?page=2&limit=20` (limit max 100).

### 2.5 Montants, dates, images

- Les montants sont des **chaînes** avec 2 décimales (`"1900.00"`), en **DZD** (dinars). Ne les recalculez pas : les totaux renvoyés par l'API font foi.
- Les dates sont en ISO 8601 UTC (`"2026-12-05T08:42:58Z"`).
- Les images sont des **URLs absolues** (`image` = grande, `thumbnail` = miniature WebP).

### 2.6 CORS et limites de débit

- **CORS :** le navigateur ne peut appeler l'API que depuis un domaine autorisé. **Communiquez le domaine exact du site** (ex. `https://www.wladi.dz`, ainsi que le domaine de préproduction) pour qu'il soit ajouté. Les appels faits depuis votre serveur (SSR, backend) ne sont pas concernés.
- **Limites par adresse IP :** connexion 10/min, inscription 10/heure, codes email 10/min. Si vous faites passer les connexions par **votre** serveur, tous vos clients partagent son IP et donc cette limite. Les routes `auth/*` doivent donc être appelées **depuis le navigateur**.

---

## 3. Parcours d'achat recommandé

```
Visiteur non connecté
 1. Catalogue ................ GET products, GET products/{slug}
 2. Panier local ............. stocké chez vous : [{product_id, variant_id, quantity}]
 3. Affichage du panier ...... POST cart/preview   (prix, stock et totaux à jour)
 4. Frais de livraison ....... GET shipping/quote?wilaya=16

Au clic sur « Commander » → connexion / inscription
 5. Inscription .............. POST auth/register → code par email → POST auth/verify-email
    ou connexion ............. POST auth/login
 6. Reprise du panier local .. POST cart/merge      (puis videz le panier local)
    Reprise des favoris ...... POST favorites/merge

Connecté
 7. Adresse .................. GET addresses  (sinon POST addresses)
 8. Récapitulatif ............ POST orders/preview  (livraison + totaux exacts)
 9. Commande ................. POST orders
10. Paiement par reçu ........ POST orders/{id}/receipt   (si bank_transfer)
11. Suivi .................... GET orders, GET orders/{id}
```

Après la commande, l'équipe Wladi **appelle le client pour confirmer** (statut `received` → `confirmed`). Il n'y a pas de paiement en ligne par carte.

---

## 4. Catalogue (public)

### GET `products` — liste, recherche, filtres

```bash
curl "$API/products?category=clothing-baby&sort=price_asc&page=1&limit=20"
```

| Paramètre | Exemple | Rôle |
|---|---|---|
| `q` | `sac` | Recherche texte |
| `category` | `clothing-baby` | Slug de catégorie (inclut les sous-catégories) |
| `brand` | `kiabi,decathlon` | Slugs ou ids de marque |
| `min_price`, `max_price` | `500`, `3000` | Fourchette de prix |
| `size`, `color` | `3 mois`, `Rose` | Options de variantes (séparées par des virgules) |
| `age` | `0-2,3-5` | Tranches d'âge |
| `audience` | `girl` / `boy` / `unisex` | Public |
| `in_stock` | `true` | En stock seulement |
| `on_sale` | `true` | Produits en promotion |
| `ids` | `uuid1,uuid2` | Produits précis (ex. favoris d'un invité) |
| `sort` | `newest`, `price_asc`, `price_desc`, `popular`, `rating`, `relevance` | Tri |

Réponse (extrait) :

```json
{
  "data": [
    {
      "id": "22d8053e-1b69-4701-83ae-d13de5973cbb",
      "slug": "barboteuse-bebe-coton-bio",
      "name": "Barboteuse bébé coton bio",
      "category": { "id": 41, "name": "Bébé", "slug": "clothing-baby" },
      "brand": { "id": 24, "name": "Kiabi", "slug": "kiabi" },
      "price": "1900.00",
      "compare_at_price": "2400.00",
      "discount_percent": 21,
      "image": "https://lajouzi.149.202.4.0.sslip.io/media/products/barboteuse-bebe-coton-bio-0.jpg",
      "thumbnail": "https://lajouzi.149.202.4.0.sslip.io/media/products/thumbs/barboteuse-bebe-coton-bio-0.webp",
      "rating_avg": "4.70",
      "rating_count": 212,
      "stock_status": "in_stock",
      "is_favorite": false
    }
  ],
  "meta": { "page": 1, "limit": 20, "total": 48 }
}
```

`compare_at_price` = prix barré (`null` s'il n'y en a pas).

### GET `products/{slug}` — fiche produit

```bash
curl "$API/products/barboteuse-bebe-coton-bio"
```

Mêmes champs que la liste, plus : `description`, `sku`, `stock`, `images[]`, `attributes[]`, `sizes`, `colors`, `similar[]` et surtout **`variants`** :

```json
"variants": [
  { "id": 171, "options": { "size": "Naissance", "color": "Bleu ciel" }, "sku": "WLD-0001-01",
    "price": null, "effective_price": "1900.00", "stock": 8 },
  { "id": 172, "options": { "size": "Naissance", "color": "Rose" }, "sku": "WLD-0001-02",
    "price": null, "effective_price": "1900.00", "stock": 8 }
]
```

- `effective_price` est le prix à afficher pour la variante (`price` reste `null` si la variante a le prix du produit).
- Gardez `id` (UUID du produit) et `variants[].id` : ce sont eux qui servent pour le panier, les favoris et les avis.
- Produit inexistant ou non publié : `404`.

### Autres routes utiles

| Route | Rôle |
|---|---|
| `GET categories` | Arbre des catégories (`children`) |
| `GET categories/{slug}/products` | Produits d'une catégorie (mêmes filtres que `products`) |
| `GET products/filters?category=` | Valeurs disponibles pour les filtres (tailles, couleurs, marques, prix…) |
| `GET brands` | Marques |
| `GET search?q=sac` | Suggestions pour la barre de recherche (`products`, `categories`) |
| `GET home` | Bannières et sections de la page d'accueil |
| `GET promotions` | Promotions en cours |

---

## 5. Compte client

### POST `auth/register` — inscription

```bash
curl -X POST "$API/auth/register" -H "Content-Type: application/json" -d '{
  "email": "amina@example.com", "password": "MotDePasse!2026",
  "first_name": "Amina", "last_name": "Benali", "phone": "0555123456"
}'
```

`201` :

```json
{ "user": { "id": "42cfd48d-…", "email": "amina@example.com", "is_verified": false, … },
  "message": "Compte créé. Un code de vérification a été envoyé par email." }
```

- Mot de passe : 8 caractères minimum, pas trop courant ni trop proche du nom ou de l'email (sinon `400` avec `details.password`).
- Erreurs : `409 EMAIL_TAKEN`, `409 PHONE_TAKEN`.
- Le client reçoit un **code à 6 chiffres par email**, valable 10 minutes.

### POST `auth/verify-email` — valider le code (connecte directement)

```json
{ "email": "amina@example.com", "code": "546627" }
```

`200` : même réponse que `auth/login` (le client est connecté). Code faux ou expiré : `422 INVALID_CODE`.
Pour renvoyer un code : `POST auth/resend-code` `{ "email": "…" }` (`429 OTP_COOLDOWN` si c'est trop tôt).

### POST `auth/login` — connexion

```json
{ "email": "amina@example.com", "password": "MotDePasse!2026" }
```

`200` :

```json
{
  "access": "eyJhbGciOi…",
  "refresh": "eyJhbGciOi…",
  "user": { "id": "42cfd48d-…", "email": "amina@example.com", "phone": "0555123456",
            "first_name": "Amina", "last_name": "Benali", "is_verified": true, … }
}
```

Erreurs : `401 INVALID_CREDENTIALS`, `403 EMAIL_NOT_VERIFIED` (un nouveau code est envoyé : affichez l'écran de saisie du code), `403 ACCOUNT_DISABLED`.

### POST `auth/refresh` — nouveau jeton

```json
{ "refresh": "eyJhbGciOi…" }   →   { "access": "…", "refresh": "…" }
```

Remplacez **les deux** jetons. Refresh invalide, expiré ou déjà utilisé : `401`.

### POST `auth/logout` — déconnexion

```json
{ "refresh": "eyJhbGciOi…" }   →   204
```

Révoque la session. Pas besoin d'en-tête `Authorization`.

### Mot de passe oublié

1. `POST auth/forgot-password` `{ "email" }` : envoie un code (répond toujours 200).
2. `POST auth/check-reset-code` `{ "email", "code" }` : `{ "valid": true }` (facultatif, pour vérifier avant d'afficher le formulaire).
3. `POST auth/reset-password` `{ "email", "code", "password" }`, puis connexion avec `auth/login`.

### POST `auth/google` — connexion Google (facultatif)

```json
{ "id_token": "<jeton d'identité Firebase>" }   →   même réponse que auth/login
```

Ce jeton nécessite le SDK Firebase Authentication (web) configuré sur le projet Firebase de Wladi. La configuration web vous sera transmise sur demande, et votre domaine doit être ajouté aux domaines autorisés de Firebase.

### 🔒 `users/me` — profil

| Méthode | Corps | Réponse |
|---|---|---|
| `GET` | — | profil |
| `PATCH` | `{ "first_name", "last_name", "phone", "birth_date": "2015-04-02", "gender" }` (tous facultatifs) | profil mis à jour |
| `DELETE` | `{ "password": "…" }` | `204` : compte supprimé (anonymisé) |

```json
{ "id": "42cfd48d-…", "email": "amina@example.com", "phone": "0555123456", "first_name": "Amina",
  "last_name": "Benali", "avatar_url": "", "birth_date": null, "gender": "", "is_verified": true,
  "has_password": true, "role": "customer", "created_at": "2026-12-05T08:42:56Z" }
```

---

## 6. Livraison (public)

La livraison est assurée par Yalidine, selon deux modes : `home` (à domicile) ou `stopdesk` (retrait au bureau).

### GET `geo/wilayas`

```json
{ "data": [ { "code": 16, "name": "Alger", "name_ar": "الجزائر", "is_delivered": true }, … ] }
```

58 wilayas. `?delivered=true` ne garde que les wilayas livrées.

### GET `geo/communes?wilaya=16`

```json
{ "data": [ { "id": 556, "name": "Alger Centre", "name_ar": "الجزائر الوسطى", "wilaya": 16 }, … ] }
```

`&q=bab` filtre par nom (pour un champ avec autocomplétion).

### GET `shipping/quote?wilaya=16&subtotal=2500` — prix et délai

Sans `mode`, l'API renvoie les deux modes :

```json
{
  "wilaya": { "code": 16, "name": "Alger", "name_ar": "الجزائر" },
  "subtotal": "2500.00",
  "free_delivery_from": null,
  "currency": "DZD",
  "options": [
    { "mode": "home", "label": "Livraison à domicile", "fee": "600.00", "base_fee": "600.00",
      "is_free": false, "delivery_days": "2-4" },
    { "mode": "stopdesk", "label": "Retrait en bureau (stop-desk)", "fee": "400.00", "base_fee": "400.00",
      "is_free": false, "delivery_days": "2-3" }
  ]
}
```

- Avec `&mode=home`, la réponse contient directement `mode`, `fee` et `delivery_days`, sans le tableau `options`.
- `subtotal` (montant du panier) sert à appliquer la livraison gratuite (`free_delivery_from`).
- Wilaya non livrée : `422 WILAYA_NOT_DELIVERED`.

### GET `shipping/stopdesks?wilaya=16` — bureaux de retrait

```json
{ "data": [ { "id": "…", "name": "…", "address": "…", "commune": "…" } ],
  "meta": { "page": 1, "limit": 0, "total": 0, "available": false } }
```

> **État actuel :** la liste est vide (`available: false`) tant que le compte Yalidine n'est pas connecté dans le back-office. Le mode `stopdesk` reste utilisable : envoyez `delivery_mode: "stopdesk"` sans `stopdesk`, et le bureau sera précisé lors de l'appel de confirmation.

### GET `shipping/info`

Tarifs et délais nationaux par défaut, pour l'encart « Livraison » de la fiche produit.

---

## 7. 🔒 Adresses

| Méthode | Route | Rôle |
|---|---|---|
| `GET` | `addresses` | Liste (adresse par défaut en premier) |
| `POST` | `addresses` | Créer (`201`) |
| `GET` · `PATCH` · `DELETE` | `addresses/{id}` | Lire, modifier (champs partiels), supprimer (`204`) |
| `POST` | `addresses/{id}/default` | Définir par défaut |

Corps de création :

```json
{ "first_name": "Amina", "last_name": "Benali", "phone": "0555 12 34 56",
  "wilaya": 16, "commune": 556, "postcode": "16000",
  "street": "12 rue Didouche Mourad", "is_default": true }
```

Réponse :

```json
{ "id": "1eab7579-…", "first_name": "Amina", "last_name": "Benali", "full_name": "Amina Benali",
  "phone": "+213555123456", "country": "DZ",
  "wilaya": { "code": 16, "name": "Alger", "name_ar": "الجزائر" },
  "commune": { "id": 556, "name": "Alger Centre", "name_ar": "الجزائر الوسطى" },
  "postcode": "16000", "street": "12 rue Didouche Mourad",
  "is_default": true, "is_deliverable": true, … }
```

Règles :
- Le téléphone doit être un numéro algérien (`05…`, `06…`, `07…`, fixe `02…`-`04…`, ou `+213…`). Il est renvoyé au format `+213…`.
- Le code postal comporte 5 chiffres.
- La commune doit appartenir à la wilaya choisie.
- 20 adresses maximum par compte (`ADDRESS_LIMIT_REACHED`).

---

## 8. Panier

### 8.1 Invité : `POST cart/preview` (public)

Le panier invité est stocké **chez vous** (localStorage) sous cette forme :

```json
{ "items": [ { "product_id": "22d8053e-1b69-4701-83ae-d13de5973cbb", "variant_id": 171, "quantity": 2 } ] }
```

Envoyez-le à `POST cart/preview` pour obtenir les prix, le stock et les totaux à jour, sans rien enregistrer :

```json
{
  "items": [
    {
      "id": null,
      "product": { "id": "22d8053e-…", "slug": "barboteuse-bebe-coton-bio", "name": "Barboteuse bébé coton bio",
                   "brand": "Kiabi", "thumbnail": "https://…/thumbs/barboteuse-bebe-coton-bio-0.webp",
                   "compare_at_price": "2400.00" },
      "variant_id": 171,
      "options": { "size": "Naissance", "color": "Bleu ciel" },
      "quantity": 2,
      "selected": true,
      "unit_price": "1900.00",
      "line_total": "3800.00",
      "price_changed": false,
      "previous_price": null,
      "status": "available",
      "available_stock": 8,
      "max_quantity": 8,
      "is_backorder": false
    }
  ],
  "summary": { "count": 1, "quantity": 2, "selected_count": 1, "subtotal": "3800.00", "savings": "1000.00",
               "discount": "0.00", "total": "3800.00", "coupon": null, "currency": "DZD",
               "max_qty_per_order": 10, "has_issues": false, "can_checkout": true }
}
```

- `status` de ligne : `available`, `insufficient_stock` (réduire à `max_quantity`), `out_of_stock` ou `unavailable` (produit retiré).
- `summary.total` ne comprend **pas** la livraison.
- Produit sans variantes : omettez `variant_id`. 100 lignes maximum.

### 8.2 Connexion : `POST cart/merge` 🔒

Juste après la connexion, envoyez le panier local (même corps que `cart/preview`). Il est fusionné avec le panier du compte (les quantités s'additionnent). La réponse est le panier serveur. **Videz ensuite le panier local.**

### 8.3 Panier serveur (connecté) 🔒

Toutes ces routes renvoient le panier complet (`{ items, summary }`, même format qu'en 8.1, avec `id` rempli sur chaque ligne).

| Méthode | Route | Corps | Rôle |
|---|---|---|---|
| `GET` | `cart` | — | Lire le panier |
| `POST` | `cart/items` | `{ "product_id", "variant_id", "quantity": 1 }` | Ajouter (`201`, s'additionne si la ligne existe déjà) |
| `PATCH` | `cart/items/{item_id}` | `{ "quantity": 3 }` et/ou `{ "selected": false }` | Modifier |
| `DELETE` | `cart/items/{item_id}` | — | Retirer une ligne |
| `DELETE` | `cart` | — | Vider (`204`) |
| `POST` | `cart/coupon` | `{ "code": "RENTREE10" }` | Appliquer un code promo |
| `DELETE` | `cart/coupon` | — | Retirer le code promo |

- Quantité maximale par article : 10 (`422 MAX_QUANTITY_EXCEEDED`). Au-delà du stock : `422 INSUFFICIENT_STOCK` / `OUT_OF_STOCK`.
- Code promo refusé : `422 INVALID_COUPON`, `COUPON_EXPIRED`, `COUPON_NOT_STARTED`, `COUPON_MIN_ORDER_NOT_REACHED`, `COUPON_USAGE_LIMIT_REACHED` ou `COUPON_ALREADY_USED`.
- `price_changed: true` + `previous_price` : le prix a changé depuis l'ajout au panier. Signalez-le au client ; c'est le nouveau prix qui s'applique.
- Seules les lignes `selected: true` sont commandées.

---

## 9. 🔒 Favoris

| Méthode | Route | Réponse |
|---|---|---|
| `GET` | `favorites` | Liste paginée de produits (même format que `GET products`) |
| `GET` | `favorites/ids` | `{ "product_ids": ["22d8053e-…"] }` (pour colorer les cœurs) |
| `POST` | `favorites/{product_id}` | `201` si ajouté, `200` s'il l'était déjà : `{ "product_id", "is_favorite": true }` |
| `DELETE` | `favorites/{product_id}` | `204` |
| `POST` | `favorites/merge` | Corps `{ "product_ids": [ … ] }` : reprend les favoris de l'invité, renvoie `{ "product_ids" }` |

Pour un invité, gardez les UUID en local et affichez-les avec `GET products?ids=uuid1,uuid2`.

---

## 10. Commande

### GET `payment-methods` (public)

```json
{
  "methods": [
    { "code": "cod", "label": "Paiement à la livraison", "description": "Payez cash en espèces à la réception", "enabled": true },
    { "code": "bank_transfer", "label": "Paiement par reçu", "description": "BaridiMob · CCP · Virement bancaire", "enabled": true }
  ],
  "bank_details": { "bank_name": "…", "ccp_account": "…", "rib": "…", "account_holder": "…" },
  "receipt_validation_hours": 24
}
```

N'affichez que les moyens `enabled: true`. Avec `bank_transfer`, le client paie par BaridiMob, CCP ou virement en utilisant `bank_details`, puis envoie une photo du reçu.

### 🔒 POST `orders/preview` — récapitulatif avant validation

```json
{ "address_id": "1eab7579-…", "delivery_mode": "home", "payment_method": "cod", "coupon_code": "" }
```

`delivery_mode` vaut `home` ou `stopdesk`. Avec un bureau choisi : `"stopdesk": { "id": "…", "name": "…" }`. `payment_method` et `coupon_code` sont facultatifs.

Réponse (extrait) :

```json
{
  "items": [ … lignes du panier … ],
  "address": { … },
  "delivery": { "mode": "home", "label": "Livraison à domicile", "fee": "600.00", "is_free": false,
                "delivery_days": "2-4", "stopdesk": null },
  "summary": { "item_count": 1, "subtotal": "3500.00", "shipping_fee": "600.00", "tax": "0.00",
               "discount": "0.00", "coupon_code": "", "coupon": null, "total": "4100.00", "currency": "DZD" },
  "payment": { … même contenu que GET payment-methods … }
}
```

### 🔒 POST `orders` — passer la commande

```bash
curl -X POST "$API/orders" -H "Authorization: Bearer $ACCESS" -H "Content-Type: application/json" -d '{
  "address_id": "1eab7579-…", "delivery_mode": "home", "payment_method": "cod",
  "coupon_code": "", "notes": "Sonner deux fois"
}'
```

| Champ | Obligatoire | Valeurs |
|---|---|---|
| `address_id` | oui | id d'une adresse du client |
| `payment_method` | oui | `cod` ou `bank_transfer` |
| `delivery_mode` | non (défaut `home`) | `home` ou `stopdesk` |
| `stopdesk` | non | `{ "id", "name" }` (voir §6) |
| `coupon_code` | non | code promo |
| `notes` | non | 500 caractères max |
| `item_ids` | non | ids de lignes du panier à commander (défaut : lignes `selected`) |

`201` renvoie la commande complète (même format que `GET orders/{id}`, ci-dessous). Les articles commandés sont retirés du panier.

Erreurs fréquentes :
- `422 EMPTY_CART` : panier vide, ou commande déjà passée (double clic).
- `422 CART_NOT_ORDERABLE` : stock insuffisant. `details.items` liste les lignes en cause.
- `422 PAYMENT_METHOD_DISABLED`, `422 WILAYA_NOT_DELIVERED`, code promo invalide.
- `404` : adresse inconnue.

### 🔒 GET `orders/{id}` — détail et suivi

```json
{
  "id": "6f5bab82-3215-451d-b871-c2eea58038b5",
  "number": "CMD-2026-000056",
  "status": "received",
  "status_label": "Commande reçue",
  "payment_method": "cod",
  "payment_status": "pending",
  "subtotal": "3500.00", "shipping_fee": "600.00", "discount": "0.00", "tax": "0.00",
  "total": "4100.00", "currency": "DZD",
  "items": [
    { "id": 89, "product_id": "03c050f0-…", "product_slug": "polo-classique-pique", "name": "Polo classique piqué",
      "image": "https://…", "sku": "WLD-0001-01", "options": { "size": "XS", "color": "Noir" },
      "quantity": 1, "unit_price": "3500.00", "line_total": "3500.00" }
  ],
  "shipping": { "first_name": "Amina", "last_name": "Benali", "phone": "+213555123456",
                "wilaya": { "code": 16, "name": "Alger" }, "commune": { "id": 556, "name": "Alger Centre" },
                "street": "12 rue Didouche Mourad", "mode": "home", "delivery_days": "2-4", "stopdesk": null },
  "delivery_service": "yalidine",
  "tracking_number": "",
  "tracking_url": null,
  "timeline": [
    { "status": "received", "label": "Commande reçue", "at": "2026-12-05T08:42:58Z", "done": true },
    { "status": "confirmed", "label": "Confirmée par téléphone", "at": null, "done": false },
    { "status": "preparing", "label": "En préparation", "at": null, "done": false },
    { "status": "shipped", "label": "Expédiée", "at": null, "done": false },
    { "status": "out_for_delivery", "label": "En cours de livraison", "at": null, "done": false },
    { "status": "delivered", "label": "Livrée", "at": null, "done": false }
  ],
  "awaiting_call": true,
  "can_cancel": true,
  "can_submit_receipt": false,
  "bank_details": null,
  "receipt": null,
  "can_review": false
}
```

- **Statuts :** `received` → `confirmed` → `preparing` → `shipped` → `out_for_delivery` → `delivered`, ou `cancelled`.
- **Paiement (`payment_status`) :** `pending`, `receipt_submitted`, `approved`, `rejected`, `paid`.
- **Suivi colis :** `tracking_number` et `tracking_url` (lien de suivi Yalidine) sont remplis à l'expédition. `timeline` donne la frise des étapes avec leur date.
- `awaiting_call: true` : afficher « Nous allons vous appeler pour confirmer votre commande ».
- Commande d'un autre client ou inexistante : `404`.

### 🔒 GET `orders` — historique

```bash
curl "$API/orders?tab=in_progress&page=1" -H "Authorization: Bearer $ACCESS"
```

`tab` : `in_progress`, `completed` ou `cancelled` (facultatif).

```json
{
  "data": [ { "id": "6f5bab82-…", "number": "CMD-2026-000056", "status": "received", "status_label": "Commande reçue",
              "total": "4100.00", "currency": "DZD", "item_count": 1, "thumbnail": "https://…",
              "item_names": ["Polo classique piqué"], "tracking_number": "", "created_at": "2026-12-05T08:42:58Z" } ],
  "meta": { "page": 1, "limit": 20, "total": 1, "counts": { "in_progress": 1, "completed": 0, "cancelled": 0 } }
}
```

### 🔒 POST `orders/{id}/receipt` — envoyer le reçu de paiement

Uniquement pour une commande `bank_transfer` dont `can_submit_receipt` vaut `true`. Envoi en multipart, champ `file` :

```bash
curl -X POST "$API/orders/$ORDER_ID/receipt" -H "Authorization: Bearer $ACCESS" -F "file=@recu.jpg"
```

- Formats acceptés : **JPG, PNG, WebP ou PDF**, 5 Mo maximum (le type est vérifié sur le contenu du fichier).
- `201` renvoie la commande, avec `payment_status: "receipt_submitted"` et `receipt.status: "pending"`.
- Le reçu est vérifié par l'équipe sous `receipt_validation_hours` heures. S'il est refusé, `payment_status` passe à `rejected`, `receipt.rejection_reason` indique pourquoi, et le client peut en renvoyer un.
- Erreurs : `409 RECEIPT_ALREADY_SUBMITTED` (un reçu attend déjà d'être validé), `422 RECEIPT_NOT_ALLOWED` (commande payable à la livraison, annulée ou livrée), `422 PAYMENT_ALREADY_VALIDATED`, `400` (format ou taille, dans `details.file`).

### 🔒 POST `orders/{id}/cancel` — annuler

Possible tant que la commande est `received` ou `confirmed` (`can_cancel: true`).

```json
{ "reason": "changed_mind", "note": "" }
```

`reason` vaut `changed_mind`, `ordered_by_mistake`, `found_cheaper`, `delivery_too_long`, `change_order` ou `other` (avec `other`, `note` est obligatoire).
`200` renvoie la commande avec `status: "cancelled"`. Erreurs : `422 ORDER_NOT_CANCELLABLE` (déjà en préparation), `409 INVALID_TRANSITION` (déjà annulée).

---

## 11. Avis produits

### GET `products/{product_id}/reviews` (public)

`?sort=newest|oldest|rating_desc|rating_asc&rating=5&with_photos=true&page=1&limit=10`

```json
{
  "data": [ { "id": 12, "rating": 5, "title": "Parfait", "comment": "Reçue en 2 jours.", "images": [],
              "author_name": "Amina B.", "verified_purchase": true, "created_at": "2026-12-01T10:00:00Z" } ],
  "meta": { "page": 1, "limit": 10, "total": 37,
            "summary": { "average": 4.6, "count": 37, "distribution": { "1": 0, "2": 1, "3": 2, "4": 8, "5": 26 } },
            "mine": null, "can_review": false }
}
```

Quand l'appel se fait connecté, `meta.can_review` indique si le client peut laisser un avis, et `meta.mine` contient son avis s'il en a déjà publié un.

### 🔒 POST `products/{product_id}/reviews`

```json
{ "rating": 5, "title": "Parfait", "comment": "Reçue en 2 jours." }
```

- Pour joindre des photos, envoyez en multipart avec le champ `images` (4 maximum, 2 Mo chacune).
- Réservé aux clients dont la commande contenant ce produit est **livrée**. Sinon : `422 NOT_PURCHASED`.
- L'avis est **modéré** : il renvoie `status: "pending"` et n'apparaît publiquement qu'après validation.
- Un avis se modifie avec `PATCH reviews/{id}` et se supprime avec `DELETE reviews/{id}`.

---

## 12. Codes d'erreur métier à gérer

| Code | Où | Que faire |
|---|---|---|
| `EMAIL_TAKEN`, `PHONE_TAKEN` | inscription | Proposer de se connecter |
| `EMAIL_NOT_VERIFIED` | connexion | Afficher la saisie du code (un code vient d'être envoyé) |
| `INVALID_CODE`, `OTP_COOLDOWN` | code email | Code faux / patienter avant de renvoyer |
| `INVALID_CREDENTIALS` | connexion | Email ou mot de passe faux |
| `MAX_QUANTITY_EXCEEDED` | panier | Limiter à `details.max_quantity` |
| `INSUFFICIENT_STOCK`, `OUT_OF_STOCK` | panier / commande | Ajuster la quantité (`details.available`) |
| `INVALID_VARIANT`, `PRODUCT_UNAVAILABLE` | panier | Variante ou produit indisponible |
| `INVALID_COUPON`, `COUPON_*` | code promo | Afficher `message` |
| `EMPTY_CART` | commande | Panier vide / commande déjà passée |
| `CART_NOT_ORDERABLE` | commande | Recharger le panier (`details.items`) |
| `CART_CHANGED` | commande avec `item_ids` | Recharger le panier |
| `WILAYA_NOT_DELIVERED` | livraison | Wilaya non desservie |
| `PAYMENT_METHOD_DISABLED` | commande | Recharger `payment-methods` |
| `RECEIPT_ALREADY_SUBMITTED`, `RECEIPT_NOT_ALLOWED` | reçu | Voir §10 |
| `ORDER_NOT_CANCELLABLE` | annulation | Trop tard pour annuler |
| `NOT_PURCHASED` | avis | Avis possible après livraison |
| `ADDRESS_LIMIT_REACHED` | adresses | 20 adresses maximum |

---

## 13. Récapitulatif des routes

| Méthode | Route | Auth |
|---|---|---|
| GET | `products`, `products/{slug}`, `products/filters`, `categories`, `categories/{slug}/products`, `brands`, `search`, `home`, `promotions` | public |
| POST | `auth/register`, `auth/verify-email`, `auth/resend-code`, `auth/login`, `auth/google`, `auth/refresh`, `auth/logout` | public |
| POST | `auth/forgot-password`, `auth/check-reset-code`, `auth/reset-password` | public |
| GET · PATCH · DELETE | `users/me` | 🔒 |
| GET | `geo/wilayas`, `geo/communes`, `shipping/quote`, `shipping/stopdesks`, `shipping/info`, `payment-methods` | public |
| GET · POST | `addresses` | 🔒 |
| GET · PATCH · DELETE | `addresses/{id}` | 🔒 |
| POST | `addresses/{id}/default` | 🔒 |
| POST | `cart/preview` | public |
| GET · DELETE | `cart` | 🔒 |
| POST | `cart/items`, `cart/merge` | 🔒 |
| PATCH · DELETE | `cart/items/{id}` | 🔒 |
| POST · DELETE | `cart/coupon` | 🔒 |
| GET | `favorites`, `favorites/ids` | 🔒 |
| POST · DELETE | `favorites/{product_id}` | 🔒 |
| POST | `favorites/merge` | 🔒 |
| POST | `orders/preview` | 🔒 |
| GET · POST | `orders` | 🔒 |
| GET | `orders/{id}` | 🔒 |
| POST | `orders/{id}/receipt`, `orders/{id}/cancel` | 🔒 |
| GET | `products/{product_id}/reviews` | public |
| POST | `products/{product_id}/reviews` | 🔒 |
| PATCH · DELETE | `reviews/{id}` | 🔒 |

Contrôle de disponibilité : `GET health` → `{ "status": "ok", "db": "up" }`.

Pour toute question ou pour faire ajouter votre domaine au CORS, contactez l'équipe Wladi.
