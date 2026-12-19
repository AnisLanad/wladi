# PROGRESS.md — Wladi (ex-Ecomm Lajouzi)

> Source de vérité sur l'avancement. Un module passe à ✅ **uniquement** quand front + back sont faits **et** que les tests écrits par le sous-agent `test-writer` passent (voir CLAUDE.md).

**Légende :** ⬜ Non commencé · 🟡 En cours · ✅ Terminé

## ⚠️ État des sources (à lire avant de commencer)

- **🆕 Rebranding Wladi (2026-11-11)** : l'app s'appelle désormais **Wladi** (« mes enfants » en darija), boutique pour les parents (enfants de 0 à 18 ans). Nouvelle source Figma : [Wladi](https://www.figma.com/design/JX8ljdkQyaDYjTf4fydNZI/Ecomm-lajouzi?node-id=11-1357), clé `JX8ljdkQyaDYjTf4fydNZI`, **mêmes node IDs** que l'ancien fichier ci-dessous (qui n'est plus la référence). Changements : palette (bleu `#3585EB`, gris chauds, verts adoucis, nouvelle échelle `pink`), police Nunito Sans (+ Tajawal pour l'arabe), logo « WLADI » / icône / « ولادي » (`164:6948`, `170:6688`, `170:6690`), boutons pilule bleus, accents roses. **Nouveaux écrans** (ligne `171:6687` → `174:6973`) : splash `171:6687`, onboarding 4 slides `171:6715` `171:6768` `171:6822` `171:6878`, inscription étape 1 `173:6746`, code SMS étape 2 `173:6850`, enfants étape 3 `173:6905`, centres d'intérêt étape 4 `173:6990`, notifications `174:6871`, localisation `174:6922`, « You're all set » `174:6973` ; nouveaux composants `Page indicator` `170:6712`, `OTP cell` `170:6719`, `Top bar` `170:6720`. Voir « Hors plan — Rebranding Wladi » et Module 14.
- **Figma** ([Ecomm-lajouzi](https://www.figma.com/design/8aUmR9muRDvkkdrwrtHbfh/Ecomm-lajouzi?node-id=3-3214), clé `8aUmR9muRDvkkdrwrtHbfh`) : **4 pages** — `Colors + Typography` (3:3214, tokens + collections de variables `Colors-layer-01` / `Colors-layer-02` + styles de texte `Phone/*` et `Desktop/*`), **`screens`** (11:1357 : 18 écrans mobile, 17 écrans admin, ~30 component sets), `icons` (15:18396 : 175 icônes) et `components` (vide). ⚠️ `get_metadata` sans `nodeId` ne liste **que la première page** : pour énumérer les pages / écrans, utiliser `use_figma` avec `figma.root.children` (voir CLAUDE.md). Le découpage ci-dessous a été **confronté aux écrans le 2026-09-28** (écrans 20–26 en HD, 27–34 via `app-images/`, 35–37 non encore relus).
- **Carte des écrans Figma (page `screens`)** — mobile 440×1000 « iPhone 16 & 17 Pro Max - N » : 20 Accueil `15:18239` · 21 Catégories `15:20661` · 22 Détail produit `15:21095` · 23 Recherche (suggestions) `15:22128` · 24 Résultats `15:23064` · 25 Filtres `15:23388` · 26 Favoris `15:23762` · 27 Panier `15:24314` · 28 Adresse de livraison `15:24755` · 29 Livraison & paiement `15:25157` · 30 Récap commande `16:25617` · 31 Commande passée `18:25942` · 32 Suivi commande `18:26166` · 33 Login (bottom-sheet) `19:27166` · 34 Profil `19:27801` · 35 `60:4990` · 36 `112:7558` · 37 `112:8708` (35–37 = écrans récents, à identifier : probablement feedback / reçu / annulation). Admin 1440×1024 : Dashboard `19:28700` · Orders liste `19:29164` · Validations `26:15152` · Catalogue liste `27:7653` · Produit Information `27:8388` · Media `28:9032` · Attributes `28:9387` · Variants `28:9686` · Confirmations `29:9997` · Confirmation détail `29:10656` · Order détail `30:11283` · Settings General `30:12413` · Delivery `30:13317` · Payment `30:13828` · Workflow `30:14253` · Integrations `30:14510` · Notifications push `31:15196` · Profile `31:15379` · Templates `31:16534`.
- **To-do du designer (sticky `112:6376` sur la page `screens`)** — APP : feedback section, onboarding, order passed, redo sorting pop-up, receipt, cancel order + pop-up « why » + confirmation, notifications. ADMIN : add new category / sub-category, filter, sort type, edit colors, brands, logo, delivery services, make integrations more detailed (separate delivery from others). → intégré dans les modules ci-dessous (marqué « to-do Figma »).
- **Maquettes d'écrans** : captures dans `app-images/` (accueil, catégories, recherche, filtres, détail produit, login, favoris, panier, adresse, livraison & paiement, confirmation, suivi, profil). Bottom nav : Home · Category · Search · Cart · Profile ; devise DZD ; livraison Yalidine ; paiement à la livraison / reçu CCP.
- **Maquettes admin** : captures dans `admin-app-images/` (Dashboard, Orders liste/détail, Validations des reçus, Catalogue liste/création produit 4 onglets, Confirmations file d'appels, Settings General/Delivery/Payment/Workflow/Integrations, Notifications push/templates, My profile). Le **back-office est une application web indépendante Next.js orientée PC** dans `admin/`, qui consomme la même API Django sous `/api/admin/*`. Ces écrans sont aussi dans le Figma (à confronter dès que le quota MCP le permet).
- **Cahier des charges (cdc)** : aucun fichier cdc n'est présent dans le repo. Les sections « Notes / contraintes du cdc » contiennent les contraintes déduites du Figma et du code existant, plus des `À COMPLÉTER` à remplir dès que le cdc est disponible.
- **Modèle utilisateur** : `AUTH_USER_MODEL = accounts.User` (UUID, login par email) depuis le Module 1 ; la base de dev a été réinitialisée le 2026-09-28 (`migrate` + `seed_dev`).
- **Stack réelle** : Flutter (`ecomm/`) + Python 3.12 / Django 5.2 / Django REST Framework / PostgreSQL 17 (`backend/`, `docker-compose.yml`) + Next.js / TypeScript (`admin/`, à créer au Module 2). Migration depuis Node/Express effectuée le 2026-09-28.
- **Restructuration du 2026-09-28** : les modules 2+ ont été renumérotés pour intégrer l'app admin (nouveau Module 2 « Socle Admin ») ; l'ancien Module 12 « Back-office » est dissous dans les sections « Admin (Next.js) » de chaque module et dans le Module 13 « Dashboard ».

## Vue d'ensemble

| # | Module | Dépend de | Statut |
|---|--------|-----------|--------|
| 0 | Socle technique & Design System | — | ✅ |
| 1 | Authentification & Compte | 0 | ✅ |
| 2 | Socle Admin (Next.js, desktop) | 1 | ✅ |
| 3 | Catalogue (catégories, produits, recherche) + admin catalogue | 2 | ✅ |
| 4 | Favoris | 1, 3 | ✅ |
| 5 | Panier | 1, 3 | ✅ |
| 6 | Adresses & Livraison (Yalidine, settings Delivery) | 1, 2 | ✅ |
| 7 | Commande & Paiement (checkout, validation des reçus, admin Orders) | 5, 6 | ✅ |
| 8 | Confirmation téléphonique, Stock & Suivi des commandes | 7 | ✅ |
| 9 | Profil & Paramètres (mobile) + Paramètres boutique (admin) | 1, 2 | ✅ |
| 10 | Notifications (push, transactionnelles, campagnes) | 8, 9 | ✅ |
| 11 | Avis & Notes produits | 3, 8 | ✅ |
| 12 | Promotions & Codes promo | 5, 7 | ✅ |
| 13 | Dashboard admin & Reporting | 3, 7, 8, 10 | ✅ |
| 14 | Onboarding Wladi & profils enfants (inscription par étapes, enfants, centres d'intérêt) | 1, 3, 9, 10 | ✅ |
| 15 | Essayage virtuel IA (tenue du panier sur un mannequin, OpenRouter) | 3, 5, 9, 14 | ✅ |
| 16 | Recherche par image (icône appareil photo de la barre de recherche, OpenRouter) | 2, 3 | ✅ |

---

## Module 0 — Socle technique & Design System
**Statut :** ✅ Terminé (tests `test-writer` : back 32 ✔, front 117 ✔)

### Back-end
- [x] Projet Django `config/` + application partagée `apps/core/` ; chaque module métier sera une app `apps/<module>/` (`models`, `serializers`, `services`, `views`, `urls`, `admin`)
- [x] Migrations Django (`apps/<module>/migrations/`, `manage.py makemigrations` / `migrate`)
- [x] Gestion d'erreurs globale : `apps/core/exceptions.py` (format `{ error: { code, message, details } }`, `BusinessError` 422, `ConflictError` 409) + logging console
- [x] Validation des entrées par serializers DRF (400 `VALIDATION_ERROR` avec `details`)
- [x] Config d'environnement (`.env` : `DJANGO_SECRET_KEY`, `DJANGO_DEBUG`, `DJANGO_ALLOWED_HOSTS`, `DATABASE_URL`, `DATABASE_URL_TEST`, `JWT_*`, `CORS_ORIGIN`)
- [x] Pagination standard `apps/core/pagination.py` (`?page=&limit=` → `{ data, meta: { page, limit, total } }`)
- [x] Setup tests : `pytest` + `pytest-django`, `pytest.ini`, `tests/conftest.py` (fixtures `api_client`, `auth_client`), base de test dédiée
- [x] `docker-compose.yml` : services `db` et `backend` (gunicorn), healthchecks, volumes ; migrations + collectstatic au démarrage via `entrypoint.sh`
- [x] Endpoint `GET /api/health` (statut API + base)
- [x] Back-office Django admin : personnalisation de base (titre, langue FR) et enregistrement des modèles au fil des modules
- [x] Seed de données de dev via une commande `manage.py seed_dev` (idempotente, admin + client ; catégories/produits ajoutés au Module 3)
- [x] Seed de démonstration **utilisable en prod** : `manage.py seed_demo [--purge]` (2026-09-30) — catalogue, visuels, clients, commandes, reçus, avis, favoris et panier fidèles aux écrans Figma (`apps/core/demo/`, visuels exportés du Figma dans `apps/core/demo/assets/`) ; idempotent, ne supprime rien sans `--purge`

### Front-end
- [x] Nettoyer `lib/main.dart` (supprimer le compteur démo), créer `lib/app.dart`
- [x] Arborescence feature-first : `lib/core/`, `lib/features/<feature>/{data,domain,presentation}`, `lib/shared/`
- [x] Dépendances : `flutter_riverpod`, `go_router`, `dio`, `flutter_secure_storage`, `shared_preferences`, `freezed` + `json_serializable`, police Outfit en assets locaux (`assets/fonts/`, à la place de `google_fonts`), `cached_network_image`, `intl`, `flutter_localizations`
- [x] Thème depuis les tokens Figma : `core/theme/app_colors.dart` (primitives + sémantiques), `core/theme/app_typography.dart` (échelle Outfit), `core/theme/app_theme.dart` (`ThemeData` light)
- [x] Composants partagés (`shared/widgets/`) : `AppButton` (primary / secondary / tertiary, états default / hover / pressed / disabled), `AppTextField` (default / focus / error / disabled), `AppAlert` (success / warning / error), `AppCard`, `AppDivider`, `Loader`, `EmptyState`, `ErrorState`
- [x] Client HTTP `core/network/api_client.dart` (dio, base URL par env, interceptors auth + refresh + erreurs)
- [x] Gestion d'erreurs unifiée (`Failure` sealed class) + mapping erreurs API → messages UI
- [x] Navigation `go_router` : routes nommées, `StatefulShellRoute` avec bottom nav des maquettes (Home, Category, Search, Cart, Profile), redirections auth (splash pendant restauration, routes protégées → login)
- [x] Splash screen (restauration de session) — pas d'onboarding dans les maquettes
- [x] Config d'env (`--dart-define-from-file=env/dev.json|env/prod.json` : `APP_ENV`, `API_BASE_URL`)
- [x] Setup tests : `flutter_test`, `mocktail`, structure `test/features/<feature>/`, helpers `test/helpers/`
- [x] Logo « Ecom » (mot-symbole « ecom » en trait fin + monogramme « e » pour l'icône, Figma `Ecom — Logo` `DfwsGc9DoAk2Spkow8TuXs`) : widget partagé `AppLogo` (SVG `assets/icons/logo.svg` / `logo_mark.svg`) sur le splash et l'en-tête du catalogue ; icône d'app Android (adaptive + legacy), iOS et web ; splash natif Android / iOS

### Notes / contraintes du cdc
- Figma : **toujours utiliser les tokens sémantiques**, ne jamais consommer les primitives directement dans les widgets (règle explicite de la page « Colors + Typography »). Convention `[category]/[component]/[property]/[state]` (ex. `text/primary`, `button/primary/bg/hover`, `input/border/error`).
- Figma : famille **Outfit**, letter-spacing **-2 %** partout. Échelle Phone : Display 1 = 64, Display 2 = 48, Display 3 = 40, Header 1 = 28, Header 2 = 24, Header 3 = 18, Body 1 = 14, Body 2 = 12, Captions = 10 (bold / medium / regular). Échelles Tablet et Website existent aussi (Display 1 jusqu'à 128 px) → prévoir une typographie responsive.
- Figma : tokens principaux → `text/primary=grey-900`, `text/secondary=grey-500`, `text/tertiary=grey-400`, `text/light=grey-200`, `text/inverse=grey-50`, `text/disabled=grey-300`, `text/main=blue-500`, `text/success=green-700`, `text/warning=yellow-500`, `text/error=red-500` ; `bg/primary=grey-50`, `bg/secondary=grey-100`, `bg/tertiary=grey-200`, `bg/inverse=grey-900` ; alertes `success/warning/error` = `{green,yellow,red}-50` (bg) et `-600` (border/icon/text). Couleur de marque : `blue-500 #2aa4e7`.
- Tester le contraste pour l'accessibilité (règle Figma).
- Primitives recalées le 2026-09-28 sur la collection `Colors-layer-01` (valeurs exactes dans `app_colors.dart`) ; tokens `border/*`, `icon/*`, `input/state/*`, `bg/{success,warning,error}`, `disabled/*`, `nav/bg|border` ajoutés.
- ⚠️ Écart Figma variables ↔ écrans : la collection `Colors-layer-02` définit `button/primary/bg = blue-500` (texte `grey-800`) et `button/secondary` en bleu clair, mais **tous les écrans (mobile et admin) utilisent des boutons primaires noirs** (`grey-900`, texte blanc). Le code suit les écrans. `text/inverse` et `text/light` sont inversés entre la doc et les variables (`grey-200` / `grey-50`). À trancher avec le designer ; ne pas changer sans décision.
- ⚠️ Écart typographie : la frame `Typography_Phone` documente Body 1 = 14 / Body 2 = 12 / Captions = 10, mais les **styles de texte** `Phone/Body/B1` = 16, `B2` = 14, `label` = 10 (et « regular » = graisse *Light* 300). `app_typography.dart` suit la frame de doc (14/12/10). À trancher ; les écrans semblent utiliser les styles (16/14). Desktop (admin) : Display 128/96/72, Headline 48/36/24, Body 18/16, label 12.
- `À COMPLÉTER` : plateformes cibles (Android / iOS / web ?), langues (FR / AR ? RTL ?), devise (DZD ?).

---

## Module 1 — Authentification & Compte
**Statut :** ✅ Terminé (connexion Google ajoutée le 2026-10-01 : back 1225 ✔ dont 57 Google, mobile 1197 ✔ dont 31 Google ; tests `test-writer` d'origine : back 78 ✔ dont 46 auth, front 206 ✔) — connexion Apple reportée, voir ci-dessous

### Back-end
- [x] Migration `users` (id uuid, email unique, phone unique nullable, password_hash, first_name, last_name, avatar_url, is_verified, role `customer|admin`, created_at, updated_at)
- [x] Migration `refresh_tokens` (token hash, user_id, expires_at, revoked_at) et `otp_codes` (user_id, code hash, purpose `verify|reset`, expires_at, consumed_at) — refresh tokens suivis par `token_blacklist` de simplejwt (`OutstandingToken` / `BlacklistedToken`)
- [x] `POST /api/auth/register` (validation email / mot de passe ≥ 8 car., hash bcrypt/argon2, 409 si email existant)
- [x] `POST /api/auth/login` → `{ accessToken (15 min), refreshToken (30 j), user }`
- [x] `POST /api/auth/refresh` (rotation du refresh token, révocation de l'ancien)
- [x] `POST /api/auth/logout` (révocation refresh token)
- [x] `POST /api/auth/forgot-password` → envoi code OTP / lien (réponse 200 même si email inconnu)
- [x] `POST /api/auth/check-reset-code` (vérifie le code OTP avant l'écran « Nouveau mot de passe », sans le consommer)
- [x] `POST /api/auth/reset-password` (code OTP valide + nouveau mot de passe)
- [x] `POST /api/auth/verify-email` + `POST /api/auth/resend-code` (rate-limit)
- [x] `GET /api/auth/me` (protégé)
- [x] Middleware `requireAuth` (JWT Bearer) et `requireRole('admin')` — `IsAuthenticated` par défaut + `IsAdmin` (champ `role`)
- [x] Rate limiting sur login / forgot-password / resend-code
- [x] Service d'envoi d'email (abstraction + implémentation console en dev)
- [x] `POST /api/auth/google` (2026-10-01) : connexion / inscription avec Google via Firebase Authentication — vérification du jeton d'identité Firebase (RS256, certificats Google mis en cache), modèle `SocialAccount` (migration `accounts.0004`), rattachement au compte existant de même email, `has_password` dans `UserSerializer` ; changement de mot de passe / suppression de compte sans mot de passe actuel pour un compte créé avec Google

### Front-end
- [x] Feature `auth` : entités `User`, `AuthTokens`, repository, datasource distant, stockage sécurisé des tokens
- [x] `AuthNotifier` (Riverpod) : états `unknown / unauthenticated / authenticated`, restauration de session au démarrage
- [x] Écran Connexion (email + mot de passe, afficher/masquer, erreurs inline, lien mot de passe oublié, lien inscription)
- [x] Écran Inscription (nom, prénom, email, téléphone, mot de passe, confirmation, CGU)
- [x] Écran Vérification (saisie code OTP à 4–6 chiffres, renvoyer le code avec compte à rebours)
- [x] Écrans Mot de passe oublié → Code → Nouveau mot de passe → Succès
- [x] Intercepteur dio : ajout du Bearer, refresh automatique sur 401, déconnexion si refresh échoue
- [x] Redirection go_router : routes protégées → login ; login réussi → destination initiale
- [x] Mode invité (navigation catalogue sans compte, incitation à se connecter au panier/favoris)
- [x] Connexion avec **Google** (2026-10-01, Android / iOS / web) : séparateur « ou » + bouton « Continuer avec Google » de la maquette login (Figma `19:27612` / `19:27619`), `SocialSignIn` (Firebase Auth : `google_sign_in` natif sur Android / iOS, `signInWithPopup` sur le web), `AuthRepository.signInWithGoogle`, écrans « Définir un mot de passe » / suppression de compte adaptés aux comptes sans mot de passe
- [ ] ⏸ Connexion avec **Apple** — bouton présent sur la maquette login, reportée sur décision du client (2026-10-01). Ne bloque pas le module.

### Notes / contraintes du cdc
- Mot de passe : règles de complexité `À COMPLÉTER`.
- Vérification par email ou SMS ? `À COMPLÉTER`.
- Connexion sociale : **Google fait** (2026-10-01), Apple reportée, Facebook non prévu.
- **Connexion Google (2026-10-01)** : projet Firebase `laajouzi-c3faa`, fournisseur Google activé par `firebase deploy --only auth` (bloc `auth` de `ecomm/firebase.json`), empreintes SHA-1 / SHA-256 du keystore **debug** enregistrées sur l'app Android (**à refaire avec le keystore de release avant publication**), `google-services.json` / `GoogleService-Info.plist` retéléchargés, schéma d'URL `REVERSED_CLIENT_ID` dans `ios/Runner/Info.plist`. L'app n'utilise Firebase que pour prouver l'identité : le jeton Firebase est échangé contre la session JWT de l'API, puis la session Firebase / Google est fermée. Back : `FIREBASE_PROJECT_ID` (vide = 503 `SOCIAL_AUTH_UNAVAILABLE` ; défini en dev dans `docker-compose.yml` et en prod dans `/srv/lajouzi/.env`, **déployé sur le VPS le 2026-10-01**), `FIREBASE_AUTH_TIMEOUT` ; erreurs 401 `INVALID_SOCIAL_TOKEN`, 422 `SOCIAL_EMAIL_UNVERIFIED`, 403 `ACCOUNT_DISABLED`. Un compte existant **non vérifié** rattaché à Google perd son mot de passe et ses sessions (anti pré-détournement). Nouvelles dépendances : `firebase_auth`, `google_sign_in`, `flutter_svg` (logo Google du Figma, `assets/icons/google.svg`) ; `PyJWT` épinglé (déjà installé par simplejwt). Vérifié : builds web / APK debug / iOS simulateur, ouverture de la fenêtre Google sur le web ; **connexion réelle de bout en bout et sélecteur natif Android / iOS non essayés** (compte Google nécessaire). Bouton affiché sur l'écran de connexion uniquement, en pleine largeur tant qu'Apple n'est pas fait. `ecomm/env/prod.json` pointe désormais sur l'API de prod (`https://lajouzi.149.202.4.0.sslip.io`). **Web app déployée sur Vercel le 2026-10-01** : `https://ecom-webapp-delta.vercel.app` (projet `ecom-webapp`, `ecomm/vercel.json` ; build local `vercel build --prod` puis `vercel deploy --prebuilt --prod`, Flutter n'étant pas disponible sur les serveurs de build Vercel). Domaine ajouté aux domaines autorisés de Firebase Auth (`authorizedRedirectUris` de `ecomm/firebase.json`) ; `SHARE_BASE_URL` de `env/prod.json` pointe sur la web app (lien « Partager » d'un produit). Côté VPS (fait le 2026-10-01) : `CORS_ORIGIN=https://ecom-webapp-delta.vercel.app` dans `/srv/lajouzi/.env` et en-tête CORS des images `/media/` (`deploy/nginx/site.conf.template`), déployés par `./deploy/deploy.sh` ; vérifié en ligne (accueil, catalogue, fiche produit, recherche, panier invité, fenêtre Google). Le pare-feu du VPS refuse SSH (« Connection refused ») après plusieurs connexions en quelques secondes : attendre ~1 min avant de relancer `deploy.sh`. Parcours web testés de bout en bout en local le 2026-10-01 (invité, compte, commande, reçu, avis, profil, mot de passe oublié, suppression de compte) ; correctifs : fermeture d'un écran ouvert par son URL (`_closeOr` dans `app_router.dart`, formulaire d'adresse), rejeu des envois multipart après rafraîchissement du jeton (`AuthInterceptor`), suppression de compte sans appel push refusé (`PushController.unregister(remote: false)`). Mobile : 1199 tests ✔.
- Conserver la session entre deux lancements de l'app (refresh token en secure storage).
- Choix faits en l'absence de cdc : vérification **par email** (code OTP à 6 chiffres, valable 10 min, 5 tentatives, renvoi toutes les 60 s) ; un compte non vérifié ne peut pas se connecter (403 `EMAIL_NOT_VERIFIED` → écran de vérification) ; mots de passe = validateurs Django (8 caractères min., refus des mots de passe courants, entièrement numériques ou trop proches du nom / de l'email) ; téléphone facultatif à l'inscription.
- Login affiché en plein écran (la maquette le montre en bottom-sheet sur l'accueil) ; liens CGU / confidentialité à brancher au Module 9.

---

## Module 2 — Socle Admin (Next.js, desktop)
**Statut :** ✅ Terminé (tests `test-writer` : back 144 ✔ dont 66 back-office, admin vitest 133 ✔, e2e Playwright login 3 ✔) — relevé Figma HD des composants reporté (quota MCP), voir ci-dessous

> Application **indépendante** dans `admin/` (Next.js App Router, TypeScript, orientée PC ≥ 1280 px). Elle consomme la même API Django via `/api/admin/*`. Ce module pose le squelette ; les écrans métier sont répartis dans les modules suivants (section « Admin »).

### Back-end
- [x] `POST /api/admin/auth/login` (email + mot de passe, refuse `role != admin` avec 403 `ADMIN_ONLY`) — réutilise simplejwt ; `refresh` / `logout` / `me` communs au Module 1
- [x] Permission `IsAdmin` appliquée par défaut à tout `apps/*/admin_views.py` monté sous `/api/admin/`
- [x] Modèle `StoreSettings` (singleton) : `store_name`, `contact_email`, `contact_phone`, `timezone` (défaut `Africa/Algiers`), `currency` (défaut `DZD`), `default_language` (`fr|en`) + `GET/PATCH /api/admin/settings/general`
- [x] Modèle `AuditLog` (admin, action, cible, payload diff, created_at) + helper `log_admin_action()` utilisé par tous les modules suivants
- [x] `GET /api/admin/notifications` (cloche : alertes non lues de l'admin) — alimenté par les modules 3, 7, 8
- [x] Export CSV générique (`?export=csv` sur les listes admin, respecte filtres et tri) dans `apps/core/export.py`
- [x] Sessions actives : `GET /api/admin/sessions`, `DELETE /api/admin/sessions/<id>` (révocation d'un refresh token via `OutstandingToken`)
- [x] Modèle `accounts.DeviceSession` (appareil, IP, dernière activité, jti courant) créé à chaque login ; claim `sid` dans les jetons (conservé à la rotation) pour marquer la session « Current » ; `POST /api/auth/refresh` refuse une session révoquée (401 `SESSION_REVOKED`)
- [x] Contrôle système `core.E001` : `manage.py check` échoue si une route `/api/admin/*` n'exige pas `IsAdmin` (classes de base `apps/core/admin_api.py`, `admin_public` pour le login)
- [x] `GET /api/admin/audit-logs` (recherche `?q=`, tri `?sort=`, filtres, `?export=csv`) — convention globale DRF `SEARCH_PARAM=q`, `ORDERING_PARAM=sort`
- [x] Cloche : `POST /api/admin/notifications/<id>/read`, `POST /api/admin/notifications/read-all`, `meta.unread` ; helper `notify_admins(kind, …)` qui respecte les préférences de chaque admin
- [x] Profil admin : `GET/PATCH/DELETE /api/admin/profile` (avatar en multipart ; suppression = désactivation, refusée pour le dernier admin → 422 `LAST_ADMIN`), `POST /api/admin/profile/password` (révoque les autres sessions), `GET/PATCH /api/admin/profile/preferences` (New orders, Pending receipts, Stock alerts, Weekly reports)
- [x] Upload d'images (logo boutique, avatar) : `pillow`, `MAX_IMAGE_UPLOAD_SIZE` (2 Mo), médias servis par Django en dev ; `seed_dev` crée les paramètres boutique et 3 alertes de démo

### Admin (Next.js)
- [x] Init `admin/` : Next.js 15 (App Router) + TypeScript strict + Tailwind + shadcn/ui, ESLint, Prettier, `.env.example` (`NEXT_PUBLIC_API_BASE_URL`)
- [x] Design system web : tokens Figma dans `tailwind.config.ts` / `globals.css` (mêmes primitives + sémantiques que le mobile, styles de texte **`Desktop/*`** Outfit), thème clair uniquement
- [x] Composants alignés sur les component sets Figma de la page `screens` : `Dashboard_SideBar`, `Dashboard_NavBar`, `Dashboard_Menu`, `Stats cards`, `Orders_dashboard`, `Validation_dashboard`, `Product_dashboard`, `Product_row`, `orderStatus` (12 variantes), `ProductStatus`, `Call_confirmation_dashboard`, `Switch`, `checkbox`, `next_previous` (pagination), `Input fields`, `Button`, `Notification card` — relever chaque set avec `get_design_context` avant de coder — génériques faits d'après les captures (`Sidebar`, `Header`, `KpiCard`, `StatusBadge`, `Switch`, `Checkbox`, `Pagination`, `Input`/`FormField`, `Button`, `NotificationCard`) ; les lignes métier (`Orders_dashboard`, `Validation_dashboard`, `Product_row`, `Call_confirmation_dashboard`, variantes `orderStatus` / `ProductStatus`) sont à composer dans leurs modules (3, 7, 8) sur `DataTable` + `StatusBadge`
- [ ] ⏸ Relever les component sets admin avec `get_design_context` (quota MCP Figma Starter épuisé le 2026-09-28 : composants faits d'après `admin-app-images/`) et corriger les écarts — ne bloque pas le module
- [x] Proxy BFF `app/api/proxy/[...path]` (Bearer depuis cookie httpOnly, refresh transparent dédupliqué, limité à `/api/admin/*`) + route handlers `/api/auth/login|logout` ; `middleware.ts` protège tout sauf `/login`
- [x] Page « Journal d'activité » `/activity` (menu avatar) : DataTable sur `GET /api/admin/audit-logs` avec recherche, tri, filtre par action et export CSV — sert de liste de référence pour les modules suivants
- [x] Cloche de notifications (popover : non lues, « Tout marquer comme lu », rafraîchissement 60 s) et menu avatar (profil, journal, langue FR/EN, déconnexion)
- [x] Pages provisoires « Bientôt disponible » pour Dashboard, Catalogue, Orders, Confirmations, Validations, Help et les onglets Settings Delivery / Payment / Workflow / Integrations (liens de la sidebar non cassés)
- [x] Layout global : sidebar fixe (Logo ; Dashboard, Catalogue, Orders, Confirmations, Validations ; Help, Settings en bas), header (titre + fil d'Ariane, cloche notifications, avatar + menu Profil / Déconnexion)
- [x] Auth admin : page `/login`, stockage des tokens (cookie httpOnly via route handler ou mémoire + refresh), `middleware.ts` qui redirige vers `/login` si non authentifié, refresh automatique sur 401
- [x] Client API `lib/api.ts` (fetch typé, gestion `{ error: { code, message, details } }`) + TanStack Query (`QueryClientProvider`)
- [x] Composants partagés : `DataTable` (colonnes typées, case à cocher multi-sélection, tri, pagination `1 2 3 … 13`, état vide / chargement), `SearchInput`, `SortMenu`, `FilterSheet`, `ExportButton`, `StatusBadge` (tokens alert), `KpiCard` (valeur, unité DZD, delta % vs période précédente), `Tabs` avec compteurs `(34)`, `ConfirmDialog`, `Toast`
- [x] Formulaires : `react-hook-form` + `zod`, mapping des `details` d'erreur API vers les champs
- [x] Page Settings › General (informations boutique, **logo de la boutique** (upload, to-do Figma), langue de l'interface FR/EN, bloc « About »)
- [x] Page Mon profil : informations personnelles (avatar, nom, email, téléphone), changement de mot de passe, préférences de notification admin (New orders, Pending receipts, Stock alerts, Weekly reports), sécurité (2FA — **toggle UI seulement, backend reporté**, sessions actives avec « Revoke »), bloc Account (rôle, création, dernière connexion, « Delete this account »)
- [x] i18n FR / EN de l'interface admin (`next-intl` ou équivalent, FR par défaut)
- [x] Setup tests : `vitest` + `@testing-library/react` (composants, hooks) ; `playwright` pour 2–3 parcours critiques (login, création produit, confirmation commande) — config + msw + `renderWithProviders` + parcours **login** (3 scénarios ✔) ; parcours « création produit » et « confirmation commande » à écrire aux Modules 3 et 8
- [x] Logo « Ecom » : composant `AppLogo` / `LogoMark` (`components/shared/app-logo.tsx`) sur `/login` et en repli de `StoreLogo` (sidebar) tant qu'aucun logo boutique n'est téléversé ; favicon (`app/icon.svg`, `favicon.ico`, `apple-icon.png`)

### Notes / contraintes du cdc
- Maquettes : `admin-app-images/` (Dashboard home, Orders 4/15, Validations 7, Catalogue 8–12, Confirmations 13–14, Settings 16–20, Notifications 21/23, Profile 22). Le Figma contient aussi ces écrans (quota MCP Starter atteint le 2026-09-28 : recharger `get_metadata` sur la page admin quand le quota est rétabli et confronter).
- L'admin est **desktop only** : pas de responsive mobile requis, mais pas de casse en dessous de 1280 px (scroll horizontal des tables acceptable).
- Interface en **anglais** sur les maquettes avec des libellés FR mélangés (« Informations client », « Commande reçue ») : l'admin est bilingue FR/EN, FR par défaut.
- Un seul rôle `admin` pour l'instant (« Super Admin » sur la maquette) ; rôles fins `À COMPLÉTER`.

---

## Module 3 — Catalogue (catégories, produits, recherche)
**Statut :** ✅ Terminé (tests `test-writer` : back 242 ✔ dont 98 catalogue, mobile 326 ✔ dont 120 catalogue, admin vitest 214 ✔ dont 81 catalogue, e2e Playwright 4 ✔ dont « création produit ») — recherche par image reportée (phase 2), voir ci-dessous

### Back-end
- [x] Modèles `Category` (parent, name, slug, image, position, is_active ; 2 niveaux minimum : « Men's Clothing » → « Jeans, T-shirts, Pants… »), `Product` (category, brand, name, slug, description, price, compare_at_price, sku, stock, status `draft|published|archived`, allow_backorder, backorder_lead_time, planned_launch_at, video_url, rating_avg, rating_count, **sold_count**, fit, season), `ProductImage` (product, image, position), `ProductAttribute` (product, name, value — ex. Écran, Processeur, RAM, Stockage, Batterie, Charge), `ProductVariant` (product, options jsonb `{size, color}`, sku, price, stock, sold_count), `Brand` (name, logo), `Color` (name, hex — référentiel éditable, to-do Figma)
- [x] Statut de stock dérivé : `in_stock | out_of_stock | backorder` (stock = 0 et `allow_backorder`) ; `is_low_stock` selon `critical_stock_threshold` des paramètres (champ ajouté à `StoreSettings`, défaut 5 ; édition au Module 8) ; stock produit = somme des variantes (`services.sync_stock`, point d'entrée des mouvements de stock)
- [x] `GET /api/categories` (arbre 2 niveaux avec images), `GET /api/categories/<slug>/products` ; entrées virtuelles « Brands » et « New in » de la sidebar Catégories (`GET /api/brands`, `?sort=newest`)
- [x] `GET /api/products` (uniquement `published` ; pagination ; filtres `category`, `brand`, `min_price`, `max_price`, `size`, `color`, `fit`, `season`, `min_rating`, `in_stock` ; tri `newest|price_asc|price_desc|popular|rating` ; réponse avec `total` pour « 3403 results found » et `sold_count`, `rating_avg`, `rating_count`, `discount_percent`, `is_favorite`)
- [x] `GET /api/products/filters?category=` → facettes disponibles (marques, tailles, couleurs, fit, saison, bornes de prix) pour le tiroir Filtres
- [x] ~~⏸ Recherche par image (« Search by image », icône caméra dans la barre de recherche) : `POST /api/search/image` — phase 2~~ → réalisée au **Module 16** (2026-12-19)
- [x] `GET /api/products/<slug>` (détail + images + attributs + variantes + produits similaires)
- [x] `GET /api/search?q=` (suggestions produits + catégories) ; recherche full-text Postgres (config `simple`, index GIN) aussi disponible sur `GET /api/products?q=` (tri `relevance`)
- [x] `GET /api/home?tab=all|women|men|electronics|jewelry` (bannières, catégories mises en avant (10 icônes), « New products », « Daily deals », « Best sellers », « Discover » paginé) + modèle `Banner` (image, titre, sous-titre, lien) et `PromoStrip` (bandeau texte « Back to school discount, up to 50% off »)
- [x] Stockage médias : `MEDIA_ROOT` en dev, S3-compatible en prod (`django-storages[s3]` activé si `AWS_STORAGE_BUCKET_NAME`) ; validation PNG / JPG / WebP ≤ 5 Mo (`MAX_PRODUCT_IMAGE_SIZE`) ; miniatures WebP 400 px
- [x] Index Postgres sur `products(category_id, price, status)` et index GIN full-text
- [x] Étendre `manage.py seed_dev` avec marques, catégories, produits (dont un `out_of_stock`, un `draft`, un `backorder`), images et bannières
- [x] **Admin API** : `GET /api/admin/products` (tous statuts ; onglets `all|published|out_of_stock|drafts` avec compteurs ; recherche, tri, filtre, export CSV), `POST /api/admin/products`, `GET/PATCH/DELETE /api/admin/products/<id>`, `POST /api/admin/products/<id>/publish` (vérifie la complétion : titre, catégorie, description, image principale, variantes, stock), `POST /api/admin/products/<id>/images` (multipart, ordre), `DELETE …/images/<id>`, CRUD `/api/admin/products/<id>/attributes` et `/variants`, CRUD `/api/admin/categories`, `/api/admin/brands`, `/api/admin/colors`, `/api/admin/banners`, `/api/admin/promo-strips` ; `POST /api/admin/products/bulk` (publish / archive / draft / delete), `POST …/unpublish`, `…/archive`, `POST …/images/reorder`
- [x] Champ `completion` (% + liste des éléments manquants) calculé côté serveur et renvoyé dans le détail admin
- [x] Publication planifiée : `planned_launch_at` + tâche périodique qui publie à l'échéance (`POST …/publish` avec date future → `is_scheduled` ; commande `publish_scheduled_products` lancée chaque minute par le service `scheduler` de docker-compose)
- [x] Alerte admin « X products out of stock » (cloche + dashboard) déclenchée quand un produit passe à stock 0

### Front-end (mobile)
- [x] Feature `catalog` : entités `Category`, `Product`, `ProductVariant`, `ProductAttribute`, `Banner`, repository + cache mémoire
- [x] Écran Accueil (Figma 20) : header (cœur → Favoris, Logo, cloche → Notifications), barre de recherche avec icône caméra, onglets All / Women's / Men's / Electronics / Jewelry & Accessories, carrousel bannières avec indicateurs, grille « Categories » (10 icônes rondes + View All), sections « New products », « Daily deals », « Best sellers » (2 colonnes, View All) et « Discover » (flux infini), pull-to-refresh
- [x] Écran Catégories (Figma 21) : bandeau promo texte, sidebar gauche (Men's Clothing, Brands, New in, Jewelry, Accessories, Shoes…), grille droite des sous-catégories avec image + libellé
- [x] Écran Liste / Résultats (Figma 24) : barre de recherche éditable, « N results found », boutons « Filter (n) » (compteur de filtres actifs) et « Sort by » (pop-up de tri, to-do Figma « redo sorting pop up »), grille 2 colonnes, scroll infini, skeleton loading
- [x] `ProductCard` (component set `Product Card`) : image, badge « -10% », cœur favori, bouton « + » (ajout rapide au panier, Module 5), catégorie, nom, « +620 solds | 4.5 ★ (234) », prix DZD (bleu si promo) + prix barré
- [x] Tiroir latéral Filtres (Figma 25, component set `Filters`) : « Clear All » ; Basics (Category, Price range = slider double + champs min/max, Availability, Brand) ; Specifications (Sizes XS–XXL, Colors swatches, Fit, Season) ; Rating and Reviews (étoiles) ; bouton « Apply filters » ; sections dépliables
- [x] Écran Recherche (Figma 23) : champ avec retour + caméra, liste « Discover more » (miniature, nom, catégorie), suggestions clavier, bouton « Search by image », historique local, état vide
- [x] Écran Détail produit (Figma 22) : image principale + bande de miniatures, retour / partage / cœur, fil « Men clothing / Polos », badge « Available », nom, note « 4.5/5 (435 reviews) », prix + « -10% off » + prix barré, sélecteur Size (chips XS–XXL), Color (pastilles), encart livraison « Livraison Yalidine — Domicile 600 DA · Bureau 400 DA · 2-4 jours ouvrés / Paiement à la livraison disponible » (depuis `GET /api/shipping/info`, Module 6), Description, tableau « Details » (attributs), accordéons « Return and refund policy » / « Safety and privacy » (pages de contenu, Module 9), « Avis clients (93) » (Module 11), « Related products », « You may also like », barre sticky : stepper quantité + « Add to cart » ; état « Précommande, délai X j » si backorder
- [x] États : chargement, vide, erreur avec retry, hors-ligne

### Admin (Next.js)
- [x] Page Catalogue (liste) : recherche, Sort, Filter, Export, bouton « Create a product » ; onglets All / Published (n) / Out of stock (n) / Drafts (n) ; `DataTable` colonnes Product (miniature, nom, SKU), Category, QTY, Date, Price, Status, Action (éditer, supprimer avec confirmation) ; sélection multiple + actions groupées (publier, archiver, supprimer)
- [x] Page Création / Édition produit : fil d'Ariane `Catalogue > Create a product`, onglets **Information** (titre*, marque, catégorie*, description, toggle « Allow backorder / preorder » + délai), **Media** (drag & drop multi-images PNG/JPG/WebP ≤ 5 Mo, réordonnancement, image principale), **Attributes** (caractéristiques par catégorie, ex. Electronics : Power, Dimensions, Weight, Capacity ; « Add other attributes »), **Variants & Stock** (table variantes : options, SKU, prix, stock, vendus ; ajout / suppression)
- [x] Panneau latéral **Publication** : date de lancement planifiée, « Register as Draft », « Publish » (désactivé tant que la complétion < 100 %) ; panneau **Completion** (checklist Title, Category, Description, Main image, Variants, Stock + %)
- [x] Sauvegarde brouillon automatique entre onglets (état local + `PATCH` à la sortie d'onglet)
- [x] Pages Catégories / sous-catégories (arbre, image, ordre — to-do Figma « add new category/sub-category »), Marques (nom + logo), Couleurs (référentiel nom + hex, to-do Figma « edit colors »), Bannières et bandeaux promo (CRUD en `DataTable` + dialog)
- [x] Liste catalogue : filtres et types de tri à détailler (to-do Figma « filter, sort type ») : par catégorie, statut, stock, marque ; tri nom / prix / date / quantité
- [x] Écran Marques (`/category/brands`, entrée « Marques » de la sidebar Catégories) et écrans provisoires Favoris / Notifications (Modules 4 et 10) pour les icônes du header

### Notes / contraintes du cdc
- Devise **DZD** : mobile `3500.00 DZD` (suffixe petit, bleu si prix promo), admin `4500.00 DZD`, encart livraison `600 DA` → formatter unique `formatPrice()` ; garder `DZD` comme forme par défaut.
- Contenu du Figma : catégories mode (Clothing, Jeans, T-shirts…), électronique, skincare, jewelry, home, bags, shoes, toys, furniture → catalogue **multi-catégories**, attributs libres par produit.
- Statuts produit : `draft` (Register as Draft), `published`, `archived` ; « Out of stock » est un état dérivé du stock, pas un statut.
- Précommande (backorder) : le produit reste commandable sans stock, délai « TBD » sur la maquette → champ `backorder_lead_time` optionnel.
- Arbre de catégories : 2 niveaux visibles sur l'écran Catégories (parent → sous-catégories avec image) ; profondeur > 2 `À COMPLÉTER`. Attributs : libres (clé / valeur) par produit, gabarits par catégorie `À COMPLÉTER`.
- Choix faits (2026-09-29) : onglets de l'accueil = catégories racines actives (`tab` = slug) ; flux « Discover » = `GET /api/products?category=<tab>&sort=popular` ; « Daily deals » = produits remisés ; `is_favorite` toujours `false` jusqu'au Module 4 ; « Publish » avec `planned_launch_at` futur → brouillon `is_scheduled`, publié par le `scheduler` ; complétion = titre, catégorie, description, image principale, ≥ 1 variante, stock > 0 ou précommande ; suppression d'un produit = suppression définitive (à revoir au Module 7 : archiver si le produit a des commandes).
- Placeholders mobile en attente d'autres modules : encart livraison statique (Module 6), politiques retour / confidentialité (Module 9), avis (Module 11), cœur (Module 4), « + » / « Ajouter au panier » (Module 5) ; bannière avec URL externe non ouverte (pas de `url_launcher`) ; partage = copie du lien (`SHARE_BASE_URL`).
- Admin : onglet « Archived » ajouté à la liste ; prix, prix barré, SKU, coupe, saison et délai de précommande regroupés dans l'onglet Information ; relevé Figma HD non fait (quota MCP épuisé), écrans faits d'après `admin-app-images/`.

---

## Module 4 — Favoris
**Statut :** ✅ Terminé (tests `test-writer` : back 278 ✔ dont 36 favoris, mobile 379 ✔ dont 53 favoris, admin vitest 214 ✔ — aucun écran admin dans ce module)

### Back-end
- [x] Modèle `Favorite` (user, product, created_at ; unique user+product)
- [x] `GET /api/favorites` (produits paginés), `POST /api/favorites/<product_id>`, `DELETE /api/favorites/<product_id>` (idempotents)
- [x] `GET /api/products` : champ `is_favorite` quand l'utilisateur est connecté (aussi sur `/api/home`, `/api/search`, `/api/products/<slug>` et les produits similaires)
- [x] `POST /api/favorites/merge` (`{product_ids: [...]}`) : fusion des favoris accumulés en mode invité à la connexion
- [x] Filtre `GET /api/products?ids=<uuid,uuid>` : affichage des favoris locaux d'un invité

### Front-end (mobile)
- [x] Feature `favorites` : repository (compte / invité), `FavoritesNotifier` (set d'ids en mémoire + sync serveur, mise à jour optimiste + rollback)
- [x] Écran Favoris (Figma 26 `15:23762`) : retour + titre centré, grille 2 colonnes, scroll infini, pull-to-refresh, squelettes, erreur avec retry, état vide « Aucun favori »
- [x] Bouton cœur sur `ProductCard` (catalogue, accueil, recherche, favoris) et sur le détail produit
- [x] Invité : favoris en local (`shared_preferences`) puis fusion avec le compte à la connexion (`POST /api/favorites/merge`) + bandeau d'incitation à la connexion

### Admin (Next.js)
- Aucun écran. (Optionnel : compteur « favoris » par produit dans la liste catalogue — **non fait**, reporté au Module 13 si besoin.)

### Notes / contraintes du cdc
- Choix faits (2026-09-29, session autonome) :
  - Favoris limités aux produits **publiés** : un produit dépublié / archivé disparaît de la liste sans erreur, et `POST /api/favorites/<id>` sur un produit non publié répond 404.
  - `POST` / `DELETE` idempotents : 201 à la création, 200 si déjà en favori, 204 systématique au retrait (le mobile met à jour de façon optimiste et peut rejouer un appel).
  - Deux endpoints ajoutés au plan initial : `GET /api/favorites/ids` (état local du mobile, sans pagination) et `POST /api/favorites/merge` (fusion des favoris invité, max 200 ids, ids inconnus ignorés).
  - Filtre `GET /api/products?ids=` ajouté au catalogue pour afficher les favoris locaux d'un invité ; les identifiants invalides sont ignorés (liste vide plutôt que 400).
  - Le cœur suit `favoriteIdsProvider` dès qu'il est chargé, sinon le champ `is_favorite` renvoyé par l'API (évite un cœur vide au premier rendu).
  - **Exception d'architecture assumée** : `catalog/presentation` importe `favorites/presentation/{providers,favorite_actions}` et `favorites/data` importe `auth/presentation/providers` (statut de session). Aucun widget n'est partagé entre features ; seul l'état applicatif l'est. À revoir si un jour les providers de session sont remontés dans `core/`.
  - L'écran Favoris reste **hors** de la bottom nav (route plein écran `/favorites` ouverte depuis le cœur de l'en-tête), alors que la maquette Figma 26 affiche la barre de navigation. Choix hérité du Module 3 ; à trancher avec le designer.
- Relevé Figma HD fait sur l'écran 26 (`15:23762`) : cartes 205 px, grille 2 colonnes, gap 6 px, titre « Favourites » centré (Headline H2 regular 24), chevron retour à gauche. Pas de swipe-to-delete dans la maquette : le retrait se fait par le cœur (la tâche « swipe/suppression » du plan a donc été implémentée via le cœur uniquement).
- Corrections de la session de clôture (2026-09-29) : `FavoritesLocalStorage.read()` renvoyait une liste `const` → plantage au premier ajout d'un invité (corrigé, test de régression) ; la grille Favoris est rechargée après la fusion invité → compte ; `?ids=` vide accepté (`allow_blank`) et renvoie une liste vide.

---

## Module 5 — Panier
**Statut :** ✅ Terminé (tests `test-writer` : back 335 ✔ dont 57 panier, mobile 474 ✔ dont 97 panier, admin vitest 214 ✔ — aucun écran admin dans ce module) — bouton « Filter » de la maquette non implémenté, voir ci-dessous

### Back-end
- [x] Modèles `Cart` (user unique, updated_at), `CartItem` (cart, product, variant, quantity, unit_price snapshot)
- [x] `GET /api/cart` (items + sous-total + remises + total), `POST /api/cart/items` (product + variant `{size, color}` + quantité ; ajout rapide depuis le « + » des cartes avec variante par défaut), `PATCH /api/cart/items/<id>` (quantité, `selected`), `DELETE /api/cart/items/<id>`, `DELETE /api/cart`
- [x] Sélection partielle : champ `selected` par item ; le total et le checkout ne portent que sur les items cochés (« Checkout(1) » sur la maquette) ; `POST /api/orders` reçoit `item_ids` (côté commande : Module 7)
- [x] `PATCH /api/cart` (`{selected}` : bouton « All » de la maquette, tout cocher / décocher) — ajouté d'après Figma 27
- [x] `POST /api/cart/preview` (public) : évalue le panier local d'un invité (prix, stock, statuts, totaux serveur) sans le stocker — ajouté pour que l'invité voie les mêmes prix / blocages que le connecté
- [x] `GET /api/cart/recommendations` (« You might also like » sous le panier)
- [x] Règles : quantité ≥ 1, ≤ stock disponible (sauf `allow_backorder`), ≤ `max_qty_per_order` ; prix recalculés côté serveur à chaque lecture ; produit non publié → item marqué `unavailable`
- [x] Fusion du panier invité (`POST /api/cart/merge` avec la liste locale) à la connexion

### Front-end (mobile)
- [x] Feature `cart` : entités `Cart`, `CartItem`, repository local (invité) + distant
- [x] `CartNotifier` : ajout / retrait / quantité avec mise à jour optimiste, badge compteur sur la bottom nav
- [x] Écran Panier (Figma 27, component set `cart cards`) : titre « Cart (n) », bandeau invité « Login to synchronize your shopping cart · Login », items avec **case à cocher**, image, nom, Size / Color, prix, stepper quantité, icône corbeille ; section « You might also like » ; barre sticky : total des items cochés + bouton « Checkout (n) » ; état vide
- [x] Le code promo se saisit à l'étape Récap commande (Module 7), pas dans le panier (aucun champ promo dans l'écran Panier ; `summary.discount` = 0 en attendant le Module 12)
- [x] Bottom-sheet « Ajouté au panier » (confirmation + « Voir le panier »)
- [x] Articles indisponibles / stock insuffisant : mise en évidence et blocage du checkout
- [x] Branchement du « + » des cartes produit (ajout rapide, variante par défaut) et du bouton « Ajouter au panier » du détail produit (variante choisie + quantité) ; badge du nombre de lignes sur l'onglet Panier

### Admin (Next.js)
- Aucun écran.

### Notes / contraintes du cdc
- Quantité max par article `À COMPLÉTER` → en attendant : champ `StoreSettings.max_qty_per_order` (défaut **10**, par ligne de panier), édition prévue dans Settings (Module 9).
- Panier persistant côté serveur pour les connectés, local pour les invités.
- Choix faits (2026-09-29, session autonome) :
  - Contrat unique : toutes les routes du panier renvoient `{items: [...], summary: {count, quantity, selected_count, subtotal, savings, discount, total, currency, max_qty_per_order, has_issues, can_checkout}}` ; `DELETE /api/cart/items/<id>` renvoie aussi le panier (200) pour éviter un aller-retour, `DELETE /api/cart` répond 204.
  - Statut de ligne calculé à chaque lecture : `available | unavailable` (produit non publié) `| out_of_stock | insufficient_stock` (quantité > stock ou > max par article) ; `subtotal` / `total` = lignes **cochées et disponibles** ; `can_checkout` faux dès qu'une ligne cochée n'est pas commandable. `savings` = économie sur les prix barrés (information), `discount` réservé aux codes promo (Module 12).
  - Prix : l'instantané `unit_price` est mis à jour à la lecture ; `price_changed` + `previous_price` signalent un changement de prix une fois (affiché « Prix mis à jour » sur la ligne).
  - Erreurs 422 avec codes `PRODUCT_UNAVAILABLE`, `OUT_OF_STOCK`, `INSUFFICIENT_STOCK` (`details.available`), `MAX_QUANTITY_EXCEEDED` (`details.max_quantity`), `INVALID_VARIANT` ; `ApiError` accepte désormais un `details` optionnel. Produit inconnu / non publié à l'ajout → 404 (comme les favoris). Diminuer une quantité reste toujours possible (résorber une ligne en excès).
  - Ajout sans variante (« + » des cartes) : variante par défaut = première en stock, sinon première. Même ligne (produit + variante) → quantités cumulées. Fusion invité : quantités additionnées puis **plafonnées** (stock, max par article), produits inconnus / non publiés / en rupture ignorés (max 100 lignes).
  - Recommandations : meilleures ventes des catégories (et catégories sœurs) du panier, complétées par les meilleures ventes du catalogue, sans les produits déjà au panier ; publique (`?product_ids=`), connecté sans paramètre → panier serveur.
  - Mobile : le panier invité est stocké en `shared_preferences` (`cart.guest_items`) et évalué par `POST /api/cart/preview` ; les produits disparus sont purgés du stockage local. Les écritures du `CartNotifier` sont sérialisées (file d'attente) ; quantité / sélection / retrait / « Tout » optimistes avec rollback, ajout optimiste seulement si la ligne existe déjà.
  - « Commander (n) » : invité → écran de connexion (retour au panier) ; connecté → message « bientôt » jusqu'au Module 7.
  - Tests non couverts (signalés par `test-writer`) : badge du panier dans `MainShell` (nécessite un `StatefulNavigationShell`) ; `QuantityStepper.compact` testé seulement via `CartLineCard`.
  - **Exception d'architecture** (même que Module 4) : `catalog/presentation` importe `cart/presentation/cart_actions.dart` (« + » et « Ajouter au panier ») et `cart/data` importe `auth/presentation/providers` ; à l'inverse, les cartes « Vous aimerez aussi » du panier sont injectées par le routeur (`productCardBuilder`) pour que `cart` n'importe pas la présentation du catalogue.
- Relevé Figma HD fait sur l'écran 27 (`15:24314`) : titre « Cart(2) » centré 24 regular, bandeau invité `bg/main/subtle`, bouton pilule « All », cartes 120×142 coins 8, case ronde 20 px `text/main`, stepper `NumberButton` coins 8 bordure `text/secondary`, corbeille rouge, section « You might also like » en grille 2 colonnes (gap 6), barre basse total 18 bold + bouton noir « Checkout(1) ». Écarts assumés : libellés en français (« Panier (n) », « Tout », « Commander (n) ») ; le bouton **« Filter »** de la maquette n'a pas été implémenté (usage non spécifié pour un panier — à préciser avec le designer) ; la maquette n'affiche pas la bottom nav alors que le Panier est un onglet (conservée) ; typographie Light 300 du Figma rendue en Regular (pas de graisse Light dans `AppTypography`).

---

## Module 6 — Adresses & Livraison
**Statut :** ✅ Terminé (tests `test-writer` : back 472 ✔ dont 137 adresses / livraison, mobile 624 ✔ dont 150 adresses, admin vitest 297 ✔ dont 83 livraison / intégrations) — webhook Yalidine et création de colis branchés au Module 7/8, voir ci-dessous

### Back-end
- [x] Modèle `Address` (user, first_name, last_name, phone, country `DZ` fixe, wilaya, postcode, district (commune), street, is_default) — champs exacts du formulaire Figma 28
- [x] CRUD `GET/POST /api/addresses`, `PATCH/DELETE /api/addresses/<id>`, `POST /api/addresses/<id>/default`
- [x] Référentiel des 58 wilayas + communes (fixture) : `GET /api/geo/wilayas`, `GET /api/geo/communes?wilaya=`
- [x] Paramètres de livraison (`DeliverySettings`, singleton) : `home_delivery_fee`, `stopdesk_fee`, `free_delivery_from` (seuil, nullable), `home_delivery_days`, `stopdesk_delivery_days`, `excluded_wilayas` (liste) ; possibilité de surcharge tarifaire par wilaya (`WilayaDeliveryRate`)
- [x] `GET /api/shipping/quote?wilaya=&mode=home|stopdesk&subtotal=` → tarif, délai, ou 422 `WILAYA_NOT_DELIVERED` ; `GET /api/shipping/info` (public, sans wilaya : tarifs de base et délais pour l'encart du détail produit)
- [x] Modèle `DeliveryService` (nom, logo, actif, mode d'intégration `api|manual`) — Yalidine par défaut, autres transporteurs possibles (to-do Figma « delivery services »)
- [x] Intégration **Yalidine** (`apps/shipping/yalidine.py`) : stockage sécurisé de la clé API (`IntegrationSettings`), test de connexion, liste des stop-desks par wilaya, création de colis, récupération du numéro de suivi et du statut (webhook ou polling), statistiques du mois (envoyés / livrés / retournés)
- [x] `GET/PATCH /api/admin/settings/delivery`, `GET/PATCH /api/admin/settings/integrations/yalidine`, `POST …/yalidine/test`, `DELETE …/yalidine` (déconnexion)
- [x] `GET /api/shipping/stopdesks?wilaya=` (public, bureaux Yalidine en cache 1 h, liste vide si non connecté) et `GET /api/admin/geo/wilayas` (sélecteur de l'admin, le proxy Next.js n'expose que `admin/*`) — ajoutés pour le choix du stop-desk et les chips de l'admin

### Front-end (mobile)
- [x] Feature `addresses` : entités, repository, `AddressesNotifier`
- [x] Écran Mes adresses (liste, badge « Par défaut », modifier / supprimer)
- [x] Écran Adresse de livraison (Figma 28) : Country/Region (Algeria, verrouillé), Contact information (First name*, Last name*, Phone +213), Address (Wilaya* select, Postcode*, District* select dépendant, Street*), toggle « Set as default address », bouton « Continue » ; wilaya exclue → message
- [x] Étape « Delivery & Payement » (Figma 29) : cartes radio « Livraison à domicile — 2-4 jours ouvrés · Livraison Yalidine — 600 DA » / « Retrait en bureau Yalidine — 2-3 jours ouvrés · Récupérez en stopdesk — 400 DA », note « Livraison estimée basée sur la wilaya de destination. Suivi en temps réel via l'application Yalidine. » ; choix du stop-desk si retrait
- [x] Parcours « Commander » du panier (connecté) → étape livraison si une adresse existe, sinon formulaire d'adresse (Figma 28) ; adresse modifiable depuis l'étape livraison (liste en mode sélection) ; `DeliverySelection` (adresse, mode, stop-desk) conservée pour le Module 7 — ajouté pour rendre les écrans 28 / 29 accessibles
- [x] Entrée « Mes adresses » dans l'onglet Profil ; encart livraison du détail produit branché sur `GET /api/shipping/info` (placeholder du Module 3)

### Admin (Next.js)
- [x] Page Settings › **Delivery** : Delivery rates (Home delivery DA, Pickup at Stopdesk DA, Free delivery from DA), délais (Home / Stopdesk, en jours), « Wilayas excluded from delivery » (chips ajout / suppression), bloc « Return of the tariffs » (dernière mise à jour, par qui), bouton Save
- [x] Page Settings › **Integrations** › section **Delivery** séparée des autres intégrations (to-do Figma) : carte par transporteur (Yalidine Express : API key masquée, Connect / Disconnect, statut, stats du mois Shipments / Delivered / Returned ; autres transporteurs à venir)

### Notes / contraintes du cdc
- Livraison **Yalidine** (domicile ou stop-desk) confirmée par les maquettes mobile et admin.
- Tarifs par défaut, franco de port et délais `À COMPLÉTER` (saisis dans l'admin, pas en dur).
- Tarif unique national vs tarif par wilaya `À COMPLÉTER` (le modèle prévoit les deux).
- Choix faits (2026-09-29, session autonome) :
  - Apps Django `apps/shipping` (référentiel, tarifs, transporteurs, intégrations, client Yalidine) et `apps/addresses` (carnet). Référentiel : **58 wilayas / 1541 communes** chargées par la migration `shipping.0002` depuis `apps/shipping/data/algeria.json` (jeu public othmanus/algeria-cities, noms FR + AR ; pas de codes postaux → saisis par le client, 5 chiffres, préfixe non contrôlé). ⚠️ À confirmer : découpage à 58 wilayas (une réforme récente pourrait en ajouter).
  - Valeurs par défaut (modifiables dans l'admin) : domicile **600 DA / 2-4 j**, stop-desk **400 DA / 2-3 j** (textes du Figma mobile 29 ; l'écran admin 17 affiche « 1-2 » pour le stop-desk), livraison offerte désactivée. Délais stockés en texte « 2-4 » (format de la maquette admin), validés (min ≥ 1, max ≥ min).
  - Tarif par wilaya : modèle `WilayaDeliveryRate` (frais / délais surchargés, champ vide = national) pris en compte par le devis, éditable **dans le Django admin uniquement** (pas d'écran dans les maquettes).
  - Wilayas exclues : masquées du sélecteur mobile (« will not appear at customer checkout »), refusées en 422 `WILAYA_NOT_DELIVERED` à la création / au changement de wilaya d'une adresse et au devis ; une adresse déjà enregistrée dont la wilaya devient exclue est signalée (`is_deliverable=false`, badge « Wilaya non livrée ») et ne peut pas être choisie pour une commande.
  - Carnet : 20 adresses max (422 `ADDRESS_LIMIT_REACHED`), une seule par défaut (contrainte DB), la première devient défaut, suppression / retrait du défaut → promotion de la plus récente. Téléphone normalisé `+213XXXXXXXXX` (fixe 2-4, mobile 5-7).
  - Yalidine : l'API exige **deux** identifiants (`X-API-ID` + `X-API-TOKEN`) alors que la maquette Integrations n'a qu'un champ « API key » → deux champs dans l'admin. Secrets chiffrés au repos (Fernet, nouvelle dépendance **`cryptography`** — indispensable pour ne pas stocker la clé en clair ; clé `INTEGRATIONS_ENCRYPTION_KEY` ou dérivée de `DJANGO_SECRET_KEY`), jamais renvoyés (jeton masqué). Client HTTP en bibliothèque standard (`urllib`, pas de `requests`). Stats du mois (cache 10 min) = colis créés ce mois / statut « Livré » / statuts de retour (`Retourné au vendeur`, `Retour reçu`, `Retour vers vendeur`) — libellés de statuts à vérifier sur un compte Yalidine réel. Stop-desks = `centers` Yalidine (cache 1 h) ; sans connexion Yalidine, le mobile indique que le bureau sera confirmé à l'appel.
  - **Reporté** : `create_parcel()` et `parcel_status()` existent dans `yalidine.py` mais leur branchement (bouton « Ship » de la commande, webhook / polling du statut via le conteneur `scheduler`) dépend du modèle `Order` → Module 7 (`/ship`) et Module 8 (suivi). Aucun test contre l'API Yalidine réelle (transport simulé).
  - Mobile : parcours « Commander » (connecté) → étape livraison si une adresse existe, sinon formulaire 28 ; l'étape 29 affiche en plus l'adresse choisie avec « Changer d'adresse » (écart assumé : la maquette ne montre pas l'adresse, nécessaire pour savoir quelle wilaya est tarifée). Seule la partie **livraison** de l'écran 29 est livrée ; « Payment methods » et la suite du parcours sont au Module 7 (« Continuer » affiche « bientôt »). Le choix est conservé dans `deliverySelectionProvider` pour le Module 7. Libellés en français (« Livraison & paiement », « Coordonnées »…), titres de section en Header 3 (18) au lieu de 16 medium (pas de style 16 dans `AppTypography`).
  - Widgets partagés : `RadioCard` (component « RadioCard » du Figma 29, réutilisable pour le paiement), `AppTextField` étendu (`readOnly`, `onTap`, `prefixText` toujours visible « DZ +213 | »). Correctif hors module : débordement de la ligne « Avis clients (n) » du détail produit (titre rendu flexible).
  - **Exception d'architecture** (même logique que les Modules 4-5) : `catalog/presentation` (encart livraison) lit `shippingInfoProvider` de `addresses/data`.
  - Admin : écran Integrations = section « Livraison » (carte Yalidine : identifiants, Tester, Déconnecter avec confirmation, stats du mois) séparée de « Autres intégrations » (FCM / SMS : encart d'attente → Module 10). Bloc « Resume of the tariffs » : tarifs, délais, franco, nombre de wilayas exclues, dernière mise à jour + auteur. Nouvel endpoint `GET /api/admin/geo/wilayas`.
  - Infra : le conteneur `backend` a été reconstruit (`docker compose up -d --build backend`) — l'image précédente datait d'avant les Modules 4-5 ; le conteneur `scheduler` n'a pas été reconstruit (à faire au prochain `docker compose up --build`).
- Relevé Figma fait en HD (`get_design_context`) sur les écrans 28 (`15:24755`), 29 (`15:25157`), Settings Delivery (`30:13317`) et Integrations (`30:14510`) : rien à re-vérifier.

---

## Module 7 — Commande & Paiement (checkout, validation des reçus)
**Statut :** ✅ Terminé (tests `test-writer` : back 598 ✔ dont 126 commandes / paiement, mobile 748 ✔ dont 124 checkout, admin vitest 414 ✔ dont 117 commandes / validations / paiement) — suivi détaillé et liste « Mes achats » au Module 8, codes promo au Module 12

### Back-end
- [x] Modèles `Order` (number `CMD-YYYY-NNNNNN`, user, status, subtotal, discount, shipping_fee, total, currency, payment_method `cod|bank_transfer`, payment_status `pending|receipt_submitted|approved|rejected|paid`, shipping snapshot jsonb (adresse, wilaya, commune, mode `home|stopdesk`, stop-desk), delivery_service `yalidine`, tracking_number, notes, created_at), `OrderItem` (product snapshot, variant, quantity, unit_price), `OrderStatusHistory` (status, note, changed_by, created_at), `PaymentReceipt` (order, file, submitted_at, validated_by, validated_at, rejection_reason)
- [x] Machine à états : `received → confirmed → preparing → shipped → out_for_delivery → delivered` ; `cancelled` possible depuis `received|confirmed|preparing` ; transitions validées dans `services.py`, chaque changement journalisé dans `OrderStatusHistory`
- [x] `POST /api/orders/preview`, `POST /api/orders` (transaction : vérif stock / backorder, décrément stock, vidage panier, snapshot prix + adresse + tarif livraison, code promo)
- [x] Paiement à la livraison (COD) : `payment_status=pending` jusqu'à `delivered` → `paid`
- [x] Paiement par reçu (BaridiMob · CCP · Virement bancaire) : `POST /api/orders/<id>/receipt` (upload image / PDF ≤ 5 Mo, une soumission active à la fois) → `payment_status=receipt_submitted` ; blocage de la préparation tant que non `approved` ; délai affiché « validation manuelle sous 24h ouvrées » = `receipt_validation_hours`
- [x] Champs `tax` (ligne « Tax » du récap, 0 par défaut) et `discount_label` (« Discount (Back to school) ») sur `Order`
- [x] Paramètres de paiement (`PaymentSettings`, singleton) : `cod_enabled`, `bank_transfer_enabled`, coordonnées affichées au client (banque, **compte CCP**, RIB, titulaire), `receipt_validation_hours` ; `GET/PATCH /api/admin/settings/payment` ; `GET /api/payment-methods` (public, pour le checkout)
- [x] `POST /api/orders/<id>/cancel` (client, autorisé uniquement en `received|confirmed`, **motif obligatoire** parmi une liste + texte libre — to-do Figma « cancel order + pop up of why »)
- [x] **Admin API commandes** : `GET /api/admin/orders` (onglets `all|to_confirm|confirmed|delivered|cancelled` avec compteurs, recherche n° / client / téléphone, filtres wilaya / paiement / dates, tri, export CSV), `GET /api/admin/orders/<id>` (client, historique, timeline), `POST /api/admin/orders/<id>/confirm`, `/cancel` (motif), `/status` (transition explicite), `/ship` (crée le colis Yalidine, enregistre le tracking), `GET /api/admin/orders/<id>/receipt.pdf` (export reçu / bon de commande)
- [x] **Admin API validations** : `GET /api/admin/receipts` (onglets `all|to_confirm|confirmed|rejected` + compteurs), `POST /api/admin/receipts/<id>/approve`, `POST /api/admin/receipts/<id>/reject` (motif obligatoire, notifie le client)
- [x] Alertes admin : « X receipts pending » (dashboard + cloche), délai de validation dépassé (`receipt_validation_hours`)
- [x] Email / notification de confirmation de commande et de résultat de validation du reçu
- [x] `GET /api/orders/<id>` (détail client : lignes, instantané livraison, reçu, coordonnées de virement, timeline) et `GET /api/orders/<id>/receipt/file` / `GET /api/admin/receipts/<id>/file` (reçus jamais servis en public) — ajoutés pour les écrans 31 / reçu et la visionneuse admin

### Front-end (mobile)
- [x] Feature `checkout` : `CheckoutNotifier` (items sélectionnés, adresse, mode de livraison, paiement, code promo, récap) ; parcours en 4 écrans : Adresse (28) → Livraison & paiement (29) → Récap (30) → Commande passée (31)
- [x] Écran Delivery & Payement (Figma 29) : modes de livraison (Module 6) + « Payment methods » : carte « Paiement à la livraison — Payez cash en espèces à la réception » / carte « Paiement par reçu — BaridiMob · CCP · Virement bancaire » avec bloc « Informations de virement » (Compte CCP, RIB, « Votre commande sera validée manuellement après vérification du reçu de paiement », « Téléchargez votre reçu à l'étape suivante ») ; « Continue »
- [x] Écran Order confirmation / récap (Figma 30) : Shipping address (sélection + « Add new shipping address »), Items list (éditable), Coupons (champ + « Apply »), Order summary (Total amount, Shipping fee, Tax, Discount (nom), Grand Total), Livraison & paiement (Mode, Paiement), accordéons Return and refund policy / Safety and privacy, bouton « Confirm order »
- [x] Écran « Commande passée ! » (Figma 31) : numéro `CMD-…`, encart « Validation du paiement — Téléchargez votre reçu de paiement pour que votre commande soit traitée. Validation manuelle sous 24h ouvrées » + bouton d'upload du reçu (si paiement par reçu), « What happens next ? » (1. Notre équipe confirme par appel, 2. Préparation et emballage (1-2 j), 3. Expédition Yalidine, 4. Livraison), boutons « Track my order » / « Continue the purchases »
- [x] Écran Envoi du reçu : prise de photo / import (image ou PDF), aperçu, envoi, états `en attente de validation / approuvé / rejeté (motif) + renvoyer` (to-do Figma « receipt »)
- [x] Pop-up Annuler la commande : motif (liste + texte), confirmation, retour visuel (to-do Figma)
- [x] Gestion des erreurs métier (stock épuisé pendant le checkout, wilaya non livrée, méthode de paiement désactivée)

### Admin (Next.js)
- [x] Page **Orders** (liste) : recherche, Sort, Filter, Export ; onglets All / To be confirmed / Confirmed / Delivered / Canceled ; `DataTable` colonnes Order ID (lien), Client (nom + téléphone), Wilaya, Date, Payment, Status, Total, chevron ; sélection multiple
- [x] Page **Order detail** `#CR000123` : fil d'Ariane, bouton « Export receipt » ; carte Informations client (nom, téléphone, wilaya, paiement) ; carte Détails commande (n°, date, adresse, delivery service, mode livraison, total) ; table produits (produit, prix unitaire, qté, total) ; panneau **Status** (« Confirm the order », « Cancel the order » avec motif) ; panneau **Progression** (timeline Commande reçue → Confirmée par téléphone → En préparation → Expédiée via Yalidine → En cours de livraison → Livrée, horodatée, étapes futures grisées « En attente »)
- [x] Page **Validations** : onglets All / To be confirmed / Confirmed / Rejected ; `DataTable` colonnes Order ID, Client, Wilaya, Date, Total, Receipt (« See receipt » → visionneuse image / PDF), Action (Reject / Approve) ; rejet inline avec champ « Reason of rejection » + Cancel / Confirm ; approbation en un clic avec toast
- [x] Page Settings › **Payment** : toggles « Cash on delivery (COD) » et « Payment by bank receipt / transfer » (descriptions), bloc « Bank details (displayed to the customer) » (banque, RIB, titulaire), « Receipt validation time (hours) », bloc « About client – payment » (aperçu de ce que voit le client), Save

### Notes / contraintes du cdc
- Paiements confirmés par les maquettes : **COD** et **reçu de virement / CCP** validé manuellement par l'admin. Pas de paiement en ligne (CIB / Edahabia) pour l'instant → `À COMPLÉTER` si prévu.
- Banque affichée sur la maquette : « CPA – Crédit Populaire d'Algérie » (exemple, saisi dans l'admin).
- Numéro de commande : mobile `CMD-2024-001856`, admin liste `#CR000123`, admin détail `CMD-2024-001851` → un seul format `CMD-YYYY-NNNNNN` partout.
- Le récap mobile affiche une ligne « Tax » (0.00) : conserver le champ, TVA `À COMPLÉTER`.
- Montant minimum de commande, délai d'annulation client `À COMPLÉTER`.
- Choix faits (2026-09-29, session autonome) :
  - App Django unique `apps/orders` (commandes, historique, reçus, `PaymentSettings`). Numéro `CMD-YYYY-NNNNNN` via un compteur annuel verrouillé (`OrderSequence`). Instantanés figés à la création : prix, nom / image / options produit (`OrderItem.product` en `SET_NULL` : un produit peut être supprimé sans casser l'historique — la question « archiver si commandes » du Module 3 est ainsi réglée), adresse + mode + délai + stop-desk dans `Order.shipping` (JSON) avec colonnes dérivées `wilaya_code`, `customer_name`, `customer_phone` pour filtrer / trier.
  - Checkout = lignes **cochées** du panier (ou `item_ids`), adresse du carnet (`address_id`), mode, stop-desk (`{id, name}` transmis par le mobile, non revalidé auprès de Yalidine), moyen de paiement. Tout est recalculé côté serveur ; erreurs 422 `EMPTY_CART`, `CART_CHANGED`, `CART_NOT_ORDERABLE` (`details.items`), `OUT_OF_STOCK` / `INSUFFICIENT_STOCK` / `PRODUCT_UNAVAILABLE` (verrou `select_for_update` au moment de la création), `WILAYA_NOT_DELIVERED`, `PAYMENT_METHOD_DISABLED`. Les lignes commandées sont retirées du panier.
  - Stock : décrément à la création via `catalog.services.sync_stock` (alerte rupture existante) ; en précommande le stock ne descend jamais sous 0 (`OrderItem.stock_deducted` = quantité réellement retirée, restituée à l'annulation, `is_backorder` signalé). `sold_count` incrémenté / décrémenté.
  - Machine à états dans `services.py` : `received → confirmed → preparing → shipped → (out_for_delivery →) delivered` ; annulation client en `received|confirmed` (motifs : changed_mind, ordered_by_mistake, found_cheaper, delivery_too_long, change_order, other + texte obligatoire si « other »), annulation admin jusqu'à `preparing` (motif libre obligatoire). Un reçu en attente d'une commande annulée est rejeté automatiquement (« Commande annulée. »).
  - Paiement : COD `pending → paid` à la livraison ; reçu `pending → receipt_submitted → approved | rejected` (renvoi possible après rejet, une seule soumission en attente — contrainte DB), `approved → paid` à la livraison ; `confirmed → preparing` refusé (422 `PAYMENT_NOT_VALIDATED`) tant que le reçu n'est pas approuvé. Fichier contrôlé par signature (JPG / PNG / WebP / PDF, 5 Mo), stocké sous un nom aléatoire et **jamais servi en public** (`GET /api/orders/<id>/receipt/file`, `GET /api/admin/receipts/<id>/file`).
  - Code promo : `coupon_code` accepté par l'aperçu / la création mais toujours refusé (422 `INVALID_COUPON`) jusqu'au Module 12 ; `discount` / `discount_label` / `tax` (0) sont en place.
  - `/ship` : sans numéro saisi, crée le colis via `YalidineClient.create_parcel` (montant à encaisser = total en COD, 0 si reçu approuvé ; wilaya d'expédition = nouvelle variable `YALIDINE_FROM_WILAYA`, défaut « Alger ») ; Yalidine non connecté → 422 `INTEGRATION_NOT_CONFIGURED` et l'admin saisit le numéro de suivi manuellement. Payload à valider sur un compte Yalidine réel.
  - Bon de commande `receipt.pdf` généré par un mini-générateur PDF maison (`apps/orders/pdf.py`, Helvetica / WinAnsi) — pas de dépendance `reportlab`.
  - Alertes : cloche « Nouvelle commande » et « X reçu(s) en attente » à chaque envoi ; commande `check_payment_receipts` (ajoutée à la boucle du conteneur `scheduler`) : alerte unique par reçu dépassant `receipt_validation_hours`. ⚠️ La maquette Settings › Payment indique « If not validated within this time, the order is automatically canceled » : **non implémenté** (le plan prévoyait une alerte) — à trancher avec le client. Encart « X reçus en attente » ajouté sur le dashboard (en attendant le Module 13).
  - Emails (console en dev) : confirmation de commande, reçu approuvé / refusé. Push : Module 10.
  - Mobile : feature `checkout` (domain / data / presentation). La section « Moyens de paiement » est injectée dans l'écran 29 du Module 6 par le routeur (`DeliveryScreen.paymentSection`) ; l'encart « Informations de virement » n'apparaît que si le paiement par reçu est choisi (la maquette l'affiche toujours). Le récap (30) reçoit la livraison sous forme de `CheckoutRequest` construit par le routeur (pas d'import de `addresses/presentation`). « Commande passée » (31) : retour arrière → accueil ; bouton « Suivre ma commande » = message « bientôt » (écran de suivi au Module 8) ; lien « Annuler la commande » (pop-up motif + confirmation). Écran reçu : photo (`image_picker`, JPEG 80 %), galerie, PDF (`file_picker`), aperçu, statut du dernier reçu. `GET /api/orders/<id>` est livré dès ce module (liste « Mes achats » : Module 8).
  - Nouvelles dépendances mobile : **`image_picker`** (photo du reçu) et **`file_picker`** (import PDF) — indispensables à la tâche « Envoi du reçu » ; permissions iOS caméra / photothèque ajoutées à `Info.plist`.
  - Admin : pages Orders (liste, filtres wilaya / paiement / période, export CSV), détail (actions selon `actions` renvoyées par l'API : confirmer, passer en préparation, expédier avec n° de suivi facultatif, en cours de livraison, livrée, annuler avec motif ; panneau paiement ; timeline), Validations (visionneuse image / PDF, rejet inline avec motif, approbation en un clic), Settings › Payment. Tokens `button-success-*` ajoutés à `globals.css` (bouton « Approve »). Libellés en français par défaut (EN disponible).
  - Écarts Figma assumés : libellés FR ; numéro affiché `#CMD-…` au lieu de `#CR000123` ; « Delivery & Payement » → « Livraison & paiement » ; typographie Light 300 rendue en Regular (mobile). Les écrans Figma 35 / 36 / 37 ont été identifiés : 35 = splash « Logo », 36 = écran vide, 37 = pop-up de tri sur les résultats (aucune maquette reçu / annulation → écrans conçus avec les composants existants, **à faire valider par le designer**).
  - Tests : le `test-writer` a relevé 2 bugs du récapitulatif mobile (lecture de `ref` au démontage, débordement de la ligne « Paiement »), corrigés avant validation.
  - Infra : conteneurs `backend` et `scheduler` reconstruits (`docker compose up -d --build backend scheduler`).

---

## Module 8 — Confirmation téléphonique, Stock & Suivi des commandes
**Statut :** ✅ Terminé (tests `test-writer` : back 699 ✔ dont 101 confirmations / suivi / stock, mobile 817 ✔ dont 69 orders, admin vitest 530 ✔ dont 116 confirmations / workflow / alertes stock) — push de suivi au Module 10, avis au Module 11

### Back-end
- [x] Modèle `ConfirmationAttempt` (order, admin, result `confirmed|cancelled_by_client|unreachable|wrong_number|callback_requested|address_change_requested`, notes, callback_at, created_at) ; compteur `confirmation_attempts` et `next_callback_at` sur `Order`
- [x] Paramètres workflow (`WorkflowSettings`, singleton) : `auto_confirmation` (bypass de l'appel), `callback_delay_minutes` (Figma « Delay before callback (min) », remplace `callback_attempts_before_alert`), `max_attempts_before_cancellation`, `confirmation_deadline_hours`, `critical_stock_threshold`, `auto_cancel_hours_without_restock`, `auto_unpublish_out_of_stock` (Figma, remplace `auto_replenishment_alert`) ; `GET/PATCH /api/admin/settings/workflow`
- [x] **File d'appels** : `GET /api/admin/confirmations` (onglets / compteurs Waiting, Confirmed, Cancelled, Reminders (callbacks dus) ; « treated this session »), `GET /api/admin/confirmations/next` (prochaine commande à traiter, verrouillage optimiste pour éviter deux admins sur la même), `POST /api/admin/confirmations/<order_id>/result` (enregistre le résultat, applique la transition : confirmé → `confirmed`, annulé → `cancelled`, injoignable → incrément + rappel, adresse → mise à jour du snapshot), `GET /api/admin/confirmations/<order_id>` (fiche + historique client : nb commandes, livrées, annulées)
- [x] Tâche périodique : dépassement du délai de confirmation → alerte « X orders to confirm – deadline exceeded » ; `max_attempts` atteint → annulation automatique ; `auto_cancel_hours_without_restock` → annulation des commandes bloquées par rupture
- [x] Suivi client : `GET /api/orders` (paginé, filtre statut), `GET /api/orders/<id>` (détail + timeline + tracking Yalidine), `POST /api/orders/<id>/reorder`
- [x] Synchronisation statut Yalidine → `shipped / out_for_delivery / delivered` (webhook ou polling) + historique

### Front-end (mobile)
- [x] Feature `orders` : entités `Order`, `OrderItem`, `OrderStatus`, `StatusHistory`, repository
- [x] Écran « My purchases » (entrée du profil) : onglets En cours / Terminées / Annulées, cartes avec statut coloré via tokens alert (component set `orderStatus`)
- [x] Écran Order tracking (Figma 32) : en-tête (Numéro de commande `CMD-…`, badge statut « Expédiée »), ligne Yalidine « YAL-2024-88412 · Ouvrir Yalidine → » (deep-link / URL de suivi), « Progression » (timeline 6 étapes horodatées, futures grisées « En attente »), Items list (image, nom, size / color, quantité, prix), Shipping address ; boutons « Annuler » (si autorisé, avec motif), « Commander à nouveau », « Laisser un avis » (Module 11)
- [x] Bannière « Nous allons vous appeler pour confirmer » tant que `received` ; « Rappel demandé le … » si callback
- [x] Rafraîchissement du statut (pull-to-refresh ; push : Module 10)

### Admin (Next.js)
- [x] Page **Confirmations** : 4 `KpiCard` (Waiting, Confirmed, Cancelled, Reminders), recherche / Sort / Filter, bouton « Launch the call queue », onglets avec compteurs, indicateur « Treated this session (n) », `DataTable` colonnes Order ID, Client, Phone number (cliquable `tel:`), Wilaya, Total, Status, Action « Call »
- [x] Page **Order to be confirmed** (mode file d'appels) : en-tête client (nom, montant, date), bloc adresse (wilaya, commune, adresse, date), carte « Client history » (Orders / Delivered / Canceled), panneau **Call result** (radios : Confirmed by the client, Cancelled by the client, Unreachable, Wrong number, Callback requested + date/heure, Address change requested + formulaire), Notes (optional), bouton « Save and move to next » (charge la commande suivante de la file)
- [x] Page Settings › **Workflow** : bloc Telephone confirmation (toggle « Automatic confirmation », « Delay before callback (min) », « Max attempts before cancellation », + « Délai de confirmation (h) »), bloc Stock management (« Global stock alert threshold », « Auto-cancellation if no restock (h) », toggle « Automatic unpublishing if completely out of stock »), Save
- [x] Alertes stock dans la cloche + dashboard (« 2 products out of stock : Nespresso Vertuo, Dior Sauvage »)

### Notes / contraintes du cdc
- Le flux métier central est la **confirmation téléphonique** avant préparation (statut « Confirmée par téléphone » sur la timeline). L'auto-confirmation est un simple toggle admin.
- Résultats d'appel : les 6 valeurs de la maquette, pas d'autres.
- Nombre de tentatives, délais d'alerte et d'annulation : valeurs par défaut `À COMPLÉTER` (saisies dans Settings › Workflow).
- Choix faits (2026-09-29, session autonome) :
  - Relevé Figma HD (`get_design_context`) fait sur Confirmations (`29:9997`), fiche d'appel (`29:10656`), Settings › Workflow (`30:14253`) et Suivi commande (`18:26166`) : rien à re-vérifier. Aucune maquette pour « Mes achats » (liste) → écran conçu avec les composants existants (chips d'onglets, `AppCard`, pastille `orderStatus`), **à faire valider par le designer**.
  - Settings › Workflow suit la maquette (et non le plan initial) : « Delay before callback (min) » remplace « Calls before callback alert », « Automatic unpublishing if completely out of stock » remplace « Automatic replenishment alert ». Ajout d'un champ « Délai de confirmation (h) » (absent de la maquette, nécessaire à l'alerte « délai dépassé »). La colonne de droite de la maquette (copie de l'aperçu Paiement) est remplacée par un encart « Résumé ». Valeurs par défaut (cdc `À COMPLÉTER`) : rappel 30 min, 3 tentatives, délai 24 h, seuil 5, annulation rupture 48 h, dépublication désactivée, confirmation auto désactivée.
  - `WorkflowSettings` (singleton, `apps/orders`) porte la confirmation téléphonique et le délai d'annulation rupture ; `critical_stock_threshold` et `auto_unpublish_out_of_stock` restent dans `StoreSettings` (lus par le catalogue). `GET/PATCH /api/admin/settings/workflow` expose les deux à plat.
  - File d'appels (`apps/orders/services.py`) : onglets `waiting` (reçue, sans rappel), `reminders` (reçue, rappel planifié), `confirmed` (statut au-delà de `received`), `cancelled`, `all`. `GET /confirmations/next` sert d'abord les rappels échus puis les nouvelles commandes (plus anciennes d'abord), avec verrou souple de 10 min par admin (`confirmation_locked_by/at`, `select_for_update(skip_locked)`) ; `?exclude=` pour « Passer ». Verrouillage optimiste : la fiche renvoie `version` (= `updated_at`), un résultat envoyé avec une version périmée → 409 `CONFIRMATION_CONFLICT` ; commande ouverte par un autre admin → 409 `CONFIRMATION_LOCKED` ; commande plus en `received` → 409 `ORDER_NOT_PENDING`. `DELETE /confirmations/<id>` libère le verrou.
  - Résultats d'appel : `confirmed` → `confirmed` ; `cancelled_by_client` → annulation (motif `client_phone`) ; `unreachable` **et** `wrong_number` → tentative comptée + rappel après `callback_delay_minutes`, annulation automatique (motif `unreachable`) quand `max_attempts_before_cancellation` est atteint ; `callback_requested` → rappel à la date choisie (future, obligatoire), sans compter de tentative ; `address_change_requested` → instantané d'adresse mis à jour (wilaya / commune validées, frais de livraison et total recalculés, stop-desk abandonné si la wilaya change) puis confirmation par défaut (case « Confirmer avec la nouvelle adresse »). « Treated this session » = appels enregistrés par l'admin depuis minuit.
  - Tâches périodiques (boucle du conteneur `scheduler`) : `check_confirmations` (alerte cloche unique par commande au-delà de `confirmation_deadline_hours`, annulation des injoignables, annulation des précommandes non couvertes par le stock après `auto_cancel_hours_without_restock`) et `sync_yalidine` (polling `parcel_status` au plus toutes les `YALIDINE_SYNC_MINUTES` = 30 min ; « Sorti en livraison » / « En livraison » → `out_for_delivery`, « Livré » → `delivered` ; dernier statut transporteur conservé dans `carrier_status`). Pas de webhook Yalidine (signature non documentée) ; **libellés de statuts Yalidine à valider sur un compte réel**. Nouveau type de notification admin `confirmation` (préférence « nouvelles commandes »).
  - Confirmation automatique : si activée, la commande passe en `confirmed` dès sa création (historique « Confirmation automatique »).
  - Stock : alerte cloche au franchissement du seuil critique (en plus de la rupture existante) ; dépublication automatique (produit → brouillon) si activée et sans précommande, journalisée `product.auto_unpublish` ; `GET /api/admin/stock-alerts` alimente les bandeaux du dashboard (ruptures / stocks critiques avec noms). Nouvel endpoint `GET /api/admin/geo/communes` (formulaire de changement d'adresse).
  - Suivi client : `GET /api/orders?tab=in_progress|completed|cancelled` (+ `meta.counts`), `GET /api/orders/<id>` enrichi (`tracking_url`, `carrier_status`, `awaiting_call`, `callback_at` (si le client a demandé un rappel), `can_reorder`, `can_review`), `POST /api/orders/<id>/reorder` (articles disponibles remis au panier, quantités plafonnées ; 422 `NOTHING_TO_REORDER` sinon). Lien « Ouvrir Yalidine » : `YALIDINE_TRACKING_URL` (défaut `https://yalidine.com/suivre-un-colis/?tracking={tracking}`, **URL à valider**).
  - Mobile : feature `orders` (domain / data / presentation) ; « Mes achats » accessible depuis le Profil (en attendant l'écran Profil complet du Module 9) ; « Suivre ma commande » de l'écran 31 ouvre le suivi ; annulation depuis le suivi = pop-up motif de la feature `checkout` injectée par le routeur ; « Laisser un avis » = message « bientôt » (Module 11) ; « Commander à nouveau » ouvre le panier.
  - Nouvelle dépendance mobile : **`url_launcher`** (ouvrir la page de suivi Yalidine, tâche « Ouvrir Yalidine → »).
  - Infra : conteneurs `backend` et `scheduler` reconstruits.

---

## Module 9 — Profil & Paramètres (mobile) et Paramètres boutique (admin)
**Statut :** ✅ Terminé (tests `test-writer` : back 808 ✔ dont 109 profil / contenus / support, mobile 916 ✔ dont 104 profil / onboarding, admin vitest 585 ✔ dont 55 aide / pages / support) — 2FA admin et langue EN de l'app reportées, voir ci-dessous

### Back-end
- [x] `PATCH /api/users/me` (nom, prénom, téléphone, date de naissance, genre), `POST /api/users/me/avatar`, `POST /api/users/me/change-password`, `DELETE /api/users/me` (anonymisation)
- [x] `GET/PATCH /api/users/me/preferences` (langue, notifications push / email / SMS)
- [x] Modèle `Page` (slug, title, body FR/EN) + `GET /api/content/<slug>` (CGU, confidentialité, FAQ, à propos) ; CRUD `/api/admin/pages`
- [x] `POST /api/support/contact` + modèle `SupportTicket` ; `GET /api/admin/support` (liste, statut)
- [x] Admin : `PATCH /api/admin/me` (profil admin, avatar), `POST /api/admin/me/change-password`, `GET/PATCH /api/admin/me/notification-preferences` (new_orders, pending_receipts, stock_alerts, weekly_reports) — **déjà livrés au Module 2** sous `/api/admin/profile`, `/api/admin/profile/password`, `/api/admin/profile/preferences` (pas de doublon `/me`)
- [x] `DELETE /api/admin/me` refusé s'il s'agit du dernier admin (422 `LAST_ADMIN`) — livré au Module 2 (`DELETE /api/admin/profile`)
- [x] `GET /api/users/me/summary` (compteurs Orders / Cart / Favourites de l'écran Profil, Figma 34)

### Front-end (mobile)
- [x] Feature `profile` : écran Profil (Figma 34) : avatar + nom + téléphone, 3 compteurs (Orders / Cart / Favourites), menu : Edit profile, Favourites, My purchases, Notifications, Settings ; Déconnexion et Mes adresses dans Settings
- [x] Onboarding (première ouverture, écrans à venir — to-do Figma) : 2–3 slides + « Skip », flag local `onboarding_done`
- [x] Écran Modifier le profil (formulaire + photo)
- [x] Écran Changer le mot de passe
- [x] Écran Paramètres (langue, notifications, version de l'app)
- [x] Écrans Aide / FAQ / Nous contacter / Mentions légales (contenu depuis l'API) ; pages `return-refund-policy`, `safety-privacy`, `privacy-policy`, `terms` référencées par le détail produit, le récap commande et le login
- [x] Suppression de compte avec confirmation
- [x] Déconnexion (révocation refresh token + purge stockage local)

### Admin (Next.js)
- [x] Page **My profile** : brancher les sections du Module 2 sur l'API (informations personnelles, mot de passe, préférences de notification, sessions actives, suppression du compte avec confirmation) — déjà branchée au Module 2 (`features/profile/hooks.ts`), vérifiée
- [x] Page **Help** (lien vers la documentation / contact support) et pages de contenu (CRUD `Page` pour CGU, FAQ, etc.)
- [x] Page Support : liste des messages de contact clients (statut ouvert / traité)

### Notes / contraintes du cdc
- Langues et RTL `À COMPLÉTER` (l'admin est FR/EN ; le mobile FR pour l'instant).
- Thème sombre : le Figma ne définit **que le thème clair** ; ne pas implémenter le dark mode sans tokens dédiés.
- 2FA admin : présent sur la maquette Profile (toggle), implémentation TOTP `À COMPLÉTER` (reportée, hors périmètre tant que non confirmé).
- Choix faits (2026-09-29, session autonome) :
  - Figma : écran Profil (`19:27801`) relevé en HD via `get_design_context` (carte identité + 3 compteurs + menu 5 entrées). Le titre de la maquette (« Order confirmation ») est une erreur de copie → « Profil ». Aucune maquette pour Modifier le profil, Mot de passe, Paramètres, Aide, Nous contacter, pages de contenu ni onboarding (to-do Figma) : écrans composés avec les widgets existants (`AppTextField`, `SelectableChip`, cartes « meu-items » reproduites dans `profile_menu.dart`), **à faire valider par le designer**. Admin Help / Pages / Support : pas de maquette non plus (structure calquée sur Catalogue : sous-onglets + `DataTable`).
  - Endpoints admin du profil (`/api/admin/me*` du plan) : **non dupliqués**, ceux du Module 2 (`/api/admin/profile`, `/profile/password`, `/profile/preferences`, `DELETE /profile` → `LAST_ADMIN`) couvrent le besoin et sont déjà branchés dans l'admin.
  - `User` : nouveaux champs `birth_date`, `gender` (`male|female|""`), `deleted_at` ; modèle `UserPreferences` (langue `fr|en`, push / email / SMS ; défauts FR, oui, oui, non). La langue est celle **des communications** (emails / notifications du Module 10) : l'interface mobile reste en français tant que la traduction n'est pas décidée (cdc).
  - Suppression de compte client = **anonymisation** (les commandes sont en `PROTECT` et restent pour la compta / les stats) : email `deleted-<id>@deleted.lajouzi.invalid`, téléphone / noms / avatar / date de naissance effacés, compte désactivé, mot de passe inutilisable ; adresses, favoris, panier, préférences, OTP supprimés ; sessions révoquées. Mot de passe exigé ; refusée pour un admin (`ADMIN_ACCOUNT`) et tant qu'une commande est en cours (`ACTIVE_ORDERS`). Les instantanés nom / téléphone des commandes passées sont conservés (**durée de conservation à valider juridiquement**).
  - Changement de mot de passe client : révoque les autres sessions (comme côté admin).
  - Nouvel endpoint `GET /api/users/me/summary` pour les compteurs du Profil ; dans l'app, panier et favoris viennent de l'état local (à jour sans appel), commandes de l'API.
  - Nouvelle app `apps/content` : `Page` (slug, titre / corps FR + EN, publiée, ordre, `is_system`) et `SupportTicket` (sujet `order|payment|delivery|product|account|other`, n° de commande, statut `open|resolved`, note interne). Migration de données : 7 pages système (`faq`, `about`, `terms`, `privacy-policy`, `return-refund-policy`, `safety-privacy`, `legal-notice`) au **contenu provisoire à rédiger** dans l'admin ; leur slug est figé et elles ne sont pas supprimables (422 `SYSTEM_PAGE`), seulement dépubliables. Corps en texte brut (paragraphes séparés par une ligne vide), pas de Markdown / HTML.
  - `POST /api/support/contact` ouvert aux invités (nom + email requis) mais l'écran mobile est réservé aux connectés (`/contact` protégée) ; limité à 10 / h / IP (`THROTTLE_SUPPORT_CONTACT`) ; alerte cloche `system` pour les admins avec lien `/help/support?ticket=<id>`. Aucune réponse email automatique au client (l'admin répond via le lien `mailto:`) — à revoir au Module 10.
  - Mobile : « Mes adresses » et « Se déconnecter » déplacés du Profil vers Paramètres (maquette) ; déconnexion et suppression purgent aussi l'historique de recherche local. Liens « Lire la politique complète » (détail produit, récapitulatif commande) et « Lire les CGU / Politique de confidentialité » (inscription) via `shared/widgets/content_page_link.dart` → route `/pages/:slug`. Version de l'app : `--dart-define=APP_VERSION` (défaut 1.0.0), sans dépendance `package_info_plus`.
  - Onboarding : feature `onboarding` dédiée (flag local `onboarding_done`, redirection du routeur avant toute route, destination conservée dans `from`) ; 3 slides provisoires (icônes + textes), **à remplacer par les écrans Figma** quand ils existeront.
  - Aucune nouvelle dépendance (Flutter, Python ou npm).
  - Infra : conteneurs `backend` et `scheduler` reconstruits (migrations `accounts.0003`, `content.0001–0002` appliquées) ; `seed_dev` ajoute 2 messages de support de démo.

---

## Module 10 — Notifications (push, transactionnelles, campagnes)
**Statut :** ✅ Terminé (intégration SMTP ajoutée le 2026-09-30 : back 1168 ✔ dont 44 SMTP, admin vitest 996 ✔ dont les tests SMTP ; tests `test-writer` : back 916 ✔ dont 108 notifications / campagnes / intégrations, mobile 996 ✔ dont 80 notifications / push, admin vitest 698 ✔ dont 113 push / modèles / intégrations FCM-SMS) — projet Firebase, APNs et essais sur appareil réel à faire par l'humain, voir ci-dessous

### Back-end
- [x] Modèles `DeviceToken` (user, token, platform, updated_at), `Notification` (user, title, body, type, data jsonb, read_at, created_at)
- [x] `POST /api/devices`, `DELETE /api/devices/<token>`
- [x] `GET /api/notifications`, `POST /api/notifications/<id>/read`, `POST /api/notifications/read-all`, `GET /api/notifications/unread-count`
- [x] Intégration **Firebase Cloud Messaging** (clé serveur stockée dans `IntegrationSettings`, test de connexion) ; fournisseur **SMS** optionnel (abstraction + adaptateur choisi parmi les options de la maquette, `À COMPLÉTER`)
- [x] Intégration **Email (SMTP)** administrable (hôte, port, chiffrement, identifiants, expéditeur ; chiffrée dans `IntegrationSettings`, test de connexion + email de test) : utilisée par tous les emails transactionnels (codes OTP, commandes), repli sur `EMAIL_BACKEND` si non connectée
- [x] Modèle `NotificationTemplate` (trigger = statut de commande ou événement : `received, confirmed, preparing, shipped, out_for_delivery, delivered, cancelled, receipt_approved, receipt_rejected`, canal `push|sms|email`, message FR/EN avec variables `{order_id}`, `{client_name}`, `{tracking_number}`, is_active) ; envoi automatique sur transition de statut (Module 8) en respectant les préférences utilisateur
- [x] Modèle `PushCampaign` (title ≤ 50, body ≤ 120, audience `all|by_wilaya|by_category_interest|active_30d|inactive_30d` + paramètres, language, scheduled_at, sent_at, recipients_count, status `draft|scheduled|sent`) ; `GET/POST /api/admin/campaigns`, `POST /api/admin/campaigns/<id>/send`, `GET /api/admin/campaigns/<id>/preview-count` ; tâche périodique pour les envois planifiés
- [x] CRUD `/api/admin/notification-templates` (+ toggle actif)

### Front-end (mobile)
- [x] Intégration `firebase_messaging` (permissions iOS, canal Android, foreground / background / terminated)
- [x] Deep-links depuis une notification (commande, produit, promo) via go_router
- [x] Écran Notifications (component set `Notification card` ; accès par la cloche de l'accueil et le menu Profil — écran à venir, to-do Figma) : liste, non lues en surbrillance, marquer tout comme lu, état vide
- [x] Badge non lues sur l'icône

### Admin (Next.js)
- [x] Page **Notifications › Push notifications** : Target audience (radios All users / By region / By category interest / Active users (30 d) / Inactive (30 d) + sélecteur secondaire), Message content (Title 0/50, Body 0/120 avec compteurs), Interface language, Send now / Schedule send + date-heure ; panneau **Preview** (rendu de la notification) et **Send summary** (Recipients, Segment, Sent) ; bouton « Send notification » avec confirmation
- [x] Page **Notifications › Transactional templates** : `DataTable` colonnes Status (badge), Message (aperçu tronqué), Active (toggle), Action (éditer) ; dialog d'édition (message FR/EN, variables disponibles, canal)
- [x] Page Settings › **Integrations** : cartes Firebase Cloud Messaging (server key, Connect / Disconnect, statut) et SMS provider (optional) (choix du fournisseur, identifiants)
- [x] Carte **Email (SMTP)** entre Firebase et SMS dans Settings › Integrations (formulaire de connexion, Tester = email de test à l'admin connecté, Déconnecter) — ajoutée : les codes de vérification n'étaient jamais envoyés (backend console)
- [x] Cloche admin : liste des alertes (commandes à confirmer, reçus en attente, ruptures), marquer comme lu
- [x] Carte « Campagnes récentes » sous le formulaire push (statut, destinataires / push remis, annulation d'un envoi programmé) et entrée « Notifications » dans la sidebar — ajoutées : la maquette n'offre ni suivi des envois ni accès à la page

### Notes / contraintes du cdc
- Canaux confirmés par les maquettes : push (FCM) et SMS optionnel ; email transactionnel `À COMPLÉTER`.
- Fournisseur SMS `À COMPLÉTER` (la maquette liste plusieurs options).
- Choix faits (2026-09-29, session autonome) :
  - Figma : Push notifications (`31:15196`) et Transactional templates (`31:16534`) relevés en HD via `get_design_context` ; Settings › Integrations (`30:14510`) déjà relevé au Module 6. **Aucune maquette** pour l'écran Notifications mobile ni pour le component set mobile « Notification card » (non relevé, quota préservé) : écran composé avec les widgets existants (`NotificationCard` : icône du type, titre, message, date relative, fond `bgMainSubtle` + pastille si non lue), **à faire valider par le designer / re-vérifier sur Figma**.
  - Écarts assumés avec le plan, alignés sur la maquette : titre ≤ **65** et message ≤ **178** caractères (compteurs « 0/65 », « 0/178 » ; le plan disait 50 / 120) ; audience « **New (< 30d)** » ajoutée (`new_30d`), « Inactifs (30 j) » conservé. La carte « Interface Language » de la maquette ne contient que l'envoi : elle devient « Langue et envoi » (langue Toutes / FR / EN = filtre sur la langue de communication du client, puis Envoyer maintenant / Programmer + date-heure). Aperçu : fond `bg/inverse`, carré `bg/main` (couleurs de la maquette non tokenisées) ; « Souk · maintenant » → « <nom de la boutique> · maintenant ». La sidebar des maquettes n'a pas d'entrée Notifications : ajoutée (icône cloche) après Validations.
  - Nouvelle app `apps/notifications` : `DeviceToken` (jeton unique, réattribué si un autre compte se connecte sur l'appareil), `Notification` (boîte de réception, `data` = cible du deep-link `{type: order|product|category|promo, …}`), `NotificationTemplate` (unique `trigger` + `channel`, titre / message FR + EN, variables `{order_id}` (= numéro `CMD-…`), `{client_name}`, `{tracking_number}`, `{total}`, `{reason}` ; variable inconnue → 400), `PushCampaign` (`draft|scheduled|sent|cancelled`, `recipients_count`, `pushed_count`). Migration de données : 9 modèles **push** actifs (un par événement), textes FR / EN **provisoires à relire**. SMS : aucun modèle par défaut (à créer dans l'admin).
  - Canaux des modèles : **push et SMS** uniquement. Les emails transactionnels du Module 7 (commande reçue, reçu validé / refusé) restent codés en dur ; un canal email administrable est `À COMPLÉTER` (cdc) — évite les doublons d'email.
  - Envoi transactionnel : `apps.orders.services` appelle `notifications.services.on_order_event()` (après commit) à chaque transition (`change_status`, y compris synchro Yalidine et confirmation automatique), annulation, reçu approuvé / refusé et création (`received`). La notification est **toujours** ajoutée à la boîte de réception de l'app ; le push n'est envoyé que si `notify_push` (défaut oui) et le SMS si `notify_sms` (défaut non) + fournisseur connecté + téléphone. Langue = `UserPreferences.language` (message EN vide → FR). Une erreur d'envoi ne casse jamais le flux de commande (journalisée).
  - **FCM** : l'API « legacy » (clé serveur) de la maquette est fermée par Google ; intégration **HTTP v1** avec le JSON d'un **compte de service** (collé ou importé dans Settings › Integrations), jeton OAuth2 obtenu par un JWT RS256 signé avec `cryptography` (déjà dépendance) — aucune nouvelle dépendance Python. Secret chiffré dans `shipping.IntegrationSettings` (nouveaux fournisseurs `fcm`, `sms`, migration `shipping.0003`), test = obtention d'un jeton OAuth. Jetons d'appareil `UNREGISTERED` / `INVALID_ARGUMENT` supprimés automatiquement. Envoi des campagnes **synchrone** (à déporter dans une file au-delà de quelques milliers d'appareils). Nouvelles variables `.env` : `FCM_TIMEOUT`, `FCM_ANDROID_CHANNEL_ID` (`lajouzi_default`), `SMS_TIMEOUT`.
  - **SMS** : abstraction `SmsProvider` + adaptateur **Twilio** (API REST publique). Les opérateurs algériens (Mobilis…) n'ont pas d'API publique documentée : adaptateur `À COMPLÉTER` quand le client aura un contrat. Aucun appel réel testé (transport simulé).
  - Campagnes : audience = clients actifs, non supprimés, `notify_push` ≠ faux ; `by_wilaya` = wilaya d'une adresse **ou** d'une commande ; `by_category_interest` = favori ou commande dans la catégorie (sous-catégories incluses ; l'admin ne propose que les catégories racines) ; actifs 30 j = connexion ou session vue dans les 30 j ; nouveaux = inscrits depuis 30 j. Estimation en direct `GET /api/admin/campaigns/audience-count`. « Envoyer maintenant » = création + `POST …/send` ; « Programmer » = `scheduled`, envoyée par la commande `send_scheduled_campaigns` (ajoutée à la boucle du conteneur `scheduler`), annulable. Sans FCM connecté, l'envoi crée seulement les notifications in-app (avertissement dans l'admin).
  - Endpoints : `POST /api/devices`, `DELETE /api/devices/<token>`, `GET /api/notifications` (`meta.unread`), `POST /api/notifications/<id>/read`, `POST /api/notifications/read-all`, `GET /api/notifications/unread-count` ; admin `GET/POST /api/admin/campaigns`, `GET/PATCH/DELETE /api/admin/campaigns/<id>`, `POST …/send`, `POST …/cancel`, `GET …/preview-count`, `GET /api/admin/campaigns/audience-count`, CRUD `/api/admin/notification-templates` (+ `meta.variables`), `GET/PATCH/DELETE /api/admin/settings/integrations/{fcm,sms}` + `POST …/test`. La suppression de compte (Module 9) efface aussi appareils et notifications.
  - Mobile : nouvelles dépendances **`firebase_core`** et **`firebase_messaging`** (indispensables au push). Options Firebase passées par `--dart-define` (`FIREBASE_API_KEY`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_ANDROID_APP_ID`, `FIREBASE_IOS_APP_ID`, vides dans `env/*.json`) : sans elles le push est désactivé et l'app fonctionne (boîte de réception seule) — pas de `google-services.json`. `PushService` (interface) + `FirebasePushService` ; `PushController` enregistre le jeton à la connexion / au renouvellement, le retire avant la déconnexion (et `deleteToken()` si la session expire), rafraîchit badge et liste au premier plan (bannière « Voir »), ouvre le deep-link au tap (arrière-plan / lancement). Canal Android `lajouzi_default` créé dans `MainActivity.kt` et déclaré canal FCM par défaut. **iOS : cible minimale relevée à 15.0** (exigence Firebase), `UIBackgroundModes/remote-notification` ajouté ; reste à faire par l'humain : capacité *Push Notifications* + clé APNs dans Firebase, `pod install`, création du projet Firebase (apps Android / iOS). **Non testé sur appareil réel.**
  - **SMTP** (2026-09-30) : les codes de vérification d'inscription n'arrivaient pas (backend `console` en dev **et** en prod). Nouveau fournisseur `smtp` dans `IntegrationSettings` (migration `shipping.0004`), module `apps/notifications/smtp.py` (backend SMTP de Django, aucune dépendance ajoutée), `GET/PATCH/DELETE /api/admin/settings/integrations/smtp` + `POST …/test` (ouvre une session authentifiée puis envoie un email de test à l'admin connecté). `apps.core.emails.send_email` utilise ce serveur s'il est connecté, sinon `EMAIL_BACKEND`. Nouvelle variable `.env` : `SMTP_TIMEOUT`. Carte « Email (SMTP) » entre Firebase et SMS. Fournisseur retenu par le client : Brevo (`smtp-relay.brevo.com:587`, STARTTLS) — l'adresse d'expédition doit être validée dans Brevo.
  - `/notifications` est désormais une route protégée. Deep-links : commande → suivi (Figma 32), produit → détail, catégorie → onglet Catégories, promo → accueil. **Exception d'architecture** (comme aux Modules 4-6) : `catalog/presentation` (cloche de l'en-tête) lit `unreadNotificationsProvider` de `notifications/data` ; pastille via le nouveau widget partagé `BadgedIcon`.

---

## Module 11 — Avis & Notes produits
**Statut :** ✅ Terminé (tests `test-writer` : back 986 ✔ dont 70 avis, mobile 1109 ✔ dont 113 avis / suivi, admin vitest 757 ✔ dont 59 modération) — modération par défaut à confirmer (cdc), écrans hors maquette à faire valider, voir ci-dessous

### Back-end
- [x] Modèle `Review` (product, user, order, rating 1–5, title, comment, images jsonb, status `pending|approved|rejected`, created_at ; unique user+product)
- [x] `GET /api/products/<id>/reviews` (paginé, tri, répartition des notes), `POST /api/products/<id>/reviews` (seulement si commande livrée contenant le produit), `PATCH/DELETE /api/reviews/<id>` (propriétaire)
- [x] Recalcul de `rating_avg` / `rating_count` sur `Product`
- [x] Admin : `GET /api/admin/reviews` (filtre statut), `POST /api/admin/reviews/<id>/approve|reject`
- [x] Admin : `GET/DELETE /api/admin/reviews/<id>` (détail pour le lien de la cloche, suppression d'un avis abusif) + alerte cloche à chaque avis à modérer — ajouté : nécessaire à la modération
- [x] `GET /api/orders/<id>` : `review_status` / `can_review` par article livré (écran de suivi) — ajouté : le choix de l'article à noter en dépend

### Front-end (mobile)
- [x] Section « Avis clients (n) » sur le détail produit (Figma 22) : étoiles + moyenne « 4.5/5 », cartes avis (nom abrégé « Amira K. », date, étoiles, commentaire), « View All » ; « Feedback section » complète à venir (to-do Figma)
- [x] Écran Tous les avis (filtre par note, pagination)
- [x] Écran Rédiger un avis (étoiles, titre, commentaire, photos) depuis le détail de commande livrée
- [x] Composant `RatingStars` (lecture / saisie)
- [x] Suivi de commande (Figma 32) : « Laisser un avis » ouvre l'avis du produit (ou le choix de l'article si plusieurs, avec l'état de chaque avis) ; « Donner mon avis » / « Modifier mon avis » et état de modération sur le détail produit — ajouté

### Admin (Next.js)
- [x] Page Avis (modération) : `DataTable` produit, client, note, extrait, statut, actions Approve / Reject — **pas de maquette**, à dessiner dans le style des Validations

### Notes / contraintes du cdc
- Avis soumis à modération ? `À COMPLÉTER` (par défaut : oui).
- Choix faits (2026-09-29, session autonome) :
  - Figma : section « Avis clients » de l'écran 22 (`15:21792`) relevée via `use_figma` (cartes : fond blanc, bordure `grey-200`, rayon 8, padding 12 ; nom 14 medium + date 14 light `grey-400` ; étoiles 18 ; commentaire 14 light `grey-500` sur 2 lignes ; « View All » bleu). Les écrans 35–37 ne sont **pas** des écrans d'avis (35–36 vides, 37 = variante des résultats). **Aucune maquette** pour « Tous les avis », « Rédiger un avis », la feuille de choix d'article ni la page admin Avis (« Feedback section » = to-do Figma) : composés avec les widgets existants, **à faire valider par le designer**.
  - Nouvelle app `apps/reviews` : `Review` (produit, client, commande `SET_NULL`, note 1–5 avec contrainte, titre ≤ 120, commentaire ≤ 2000, `images` = chemins `reviews/…` en JSON, statut, motif de refus, `moderated_by/at` ; unique client + produit). Migration `reviews.0001`.
  - Droit de noter : client connecté ayant une commande **livrée** contenant le produit (422 `NOT_PURCHASED`), un avis par produit (409 `ALREADY_REVIEWED`, modifiable / supprimable). `order_id` facultatif (sinon dernière commande livrée) → « Achat vérifié ».
  - Modération : avis `pending` à la création **et à chaque modification** (sort alors de la moyenne) ; `REVIEWS_AUTO_APPROVE=true` (`.env`) publie directement si le cdc l'exclut. Alerte cloche `system` « Nouvel avis à modérer » → `/reviews?tab=pending&review=<id>`. Refus avec **motif facultatif** (visible par le client dans l'app), bascule approuvé ↔ refusé possible (422 `ALREADY_MODERATED` si même état), suppression admin ; actions journalisées `review.approve|reject|delete`. Pas de notification push au client à la modération (hors plan, à décider).
  - `rating_avg` / `rating_count` recalculés depuis les seuls avis approuvés (arrondi 2 décimales). Les notes **fictives du seed catalogue** restent sur les produits sans avis ; `seed_dev` crée 4 clients de démo (`*@demo.lajouzi.dev`, sans mot de passe) et 24 avis sur les 6 premiers produits (1 en attente) dont la note est recalculée.
  - Photos : 4 max (`REVIEW_MAX_IMAGES`), 2 Mo chacune (`MAX_IMAGE_UPLOAD_SIZE`), publiques dans `media/reviews/` ; en modification, de nouvelles photos **remplacent** les anciennes (`remove_images` pour les retirer). Nouvelles variables `.env` : `REVIEWS_AUTO_APPROVE`, `REVIEW_MAX_IMAGES`.
  - Compte supprimé (Module 9) : les avis sont **conservés** (moyenne), auteur affiché « Client » (nom effacé par l'anonymisation) — à valider juridiquement avec le reste de la conservation.
  - Endpoints : `GET/POST /api/products/<uuid>/reviews` (`?sort=newest|oldest|rating_desc|rating_asc&rating=&with_photos=` ; `meta.summary` {average, count, distribution}, `meta.mine`, `meta.can_review`), `GET/PATCH/DELETE /api/reviews/<id>` (propriétaire), admin `GET /api/admin/reviews` (`?tab=&q=&rating=&product=&sort=&export=csv`, `meta.counts`), `GET/DELETE /api/admin/reviews/<id>`, `POST …/approve`, `POST …/reject {reason?}`. `GET /api/orders/<id>` (livrée) : `review_status` / `can_review` par article.
  - Refacto : la base des listes admin à onglets (`?tab=` + `meta.counts`) est déplacée dans `apps/core/admin_api.py` (`TabbedListAPIView`) ; `apps/orders/admin_views.py` l'utilise via un alias (comportement inchangé).
  - Mobile : nouvelle feature `reviews` (domain / data / presentation). La section avis du détail produit est **injectée par le routeur** (`ProductDetailScreen.reviews`) pour respecter la règle « pas d'import de `presentation/` entre features » ; idem pour « Laisser un avis » du suivi (`OrderTrackingScreen.onWriteReview`). Routes `/product-reviews/:id` (publique) et `/reviews/write/:productId` (protégée). L'écran « Rédiger un avis » sert aussi à modifier / supprimer (avis existant lu dans `meta.mine`). `ApiClient.multipart` ajouté (plusieurs fichiers par champ). `RatingStars` existant réutilisé (saisie via `onChanged`). Aucune nouvelle dépendance (`image_picker` déjà présent, `pickMultiImage`).
  - Admin : page **Avis** (entrée sidebar après Validations, icône étoile) : `DataTable` Produit / Client / Note / Avis (extrait + nb de photos, ouvre le détail) / Date / Statut / Action (Approuver, Refuser + motif facultatif), onglets avec compteurs, recherche, tri, filtre de note, export CSV ; dialogue de détail (texte, photos, commande, suppression confirmée). Traductions FR / EN.
  - Bugs corrigés après les tests : relance infinie de « charger plus » après une erreur et erreur de pagination non effacée après un nouvel essai (liste « Tous les avis »). Le même motif de pagination existe dans `NotificationsListNotifier` / `notifications_screen.dart` (Module 10) : **non modifié** (hors périmètre), à vérifier.
  - Infra : conteneurs `backend` et `scheduler` reconstruits, migration `reviews.0001` appliquée, `seed_dev` relancé.

---

## Module 12 — Promotions & Codes promo
**Statut :** ✅ Terminé (tests `test-writer` : back 1053 ✔ dont 67 promotions, mobile 1161 ✔ dont ~66 codes promo / offres, admin vitest 876 ✔ dont 119 promotions) — cumul des codes à confirmer (cdc), écrans hors maquette à faire valider, voir ci-dessous

### Back-end
- [x] Modèles `Coupon` (code unique, **name** affiché « Discount (Back to school) », type `percent|fixed|free_shipping`, value, min_order_amount, max_uses, max_uses_per_user, starts_at, ends_at, is_active), `CouponRedemption` (coupon, user, order)
- [x] `POST /api/cart/coupon`, `DELETE /api/cart/coupon` ; prise en compte dans `POST /api/orders/preview` et `POST /api/orders` (revalidation)
- [x] Promotions produit (`compare_at_price`, dates) et `GET /api/promotions`
- [x] Admin : CRUD `/api/admin/coupons` (+ statistiques d'utilisation), `/api/admin/promotions`

### Front-end (mobile)
- [x] Champ « Coupons » + bouton « Apply » sur l'écran Récap commande (Figma 30) (états : appliqué, invalide, expiré, seuil non atteint)
- [x] Affichage de la remise dans les récapitulatifs
- [x] Sections « Daily deals » de l'accueil, bannières (« Summer sale 30% OFF on selected items ») et bandeau texte (« Back to school discount, up to 50% off ») pilotés par l'admin + badge « -X % » sur `ProductCard` et « -10% off » sur le détail
- [x] Écran Offres / Promotions

### Admin (Next.js)
- [x] Page Codes promo : `DataTable` (code, type, valeur, période, utilisations / max, actif), dialog création / édition — **pas de maquette**
- [x] Page Promotions produit (sélection de produits, prix barré, période)

### Notes / contraintes du cdc
- Cumul des codes promo ? `À COMPLÉTER` (par défaut : **un seul code par commande**, cumulable avec les prix barrés / promotions produit).
- Choix faits (2026-09-29, session autonome) :
  - Figma : **non consulté** (quota préservé) — le champ « Coupons » du Récap (Figma 30) existait depuis le Module 7 ; **aucune maquette** pour l'écran « Offres », les états du code promo, ni les pages admin Codes promo / Promotions produit : composés avec les widgets existants, **à faire valider par le designer**. Contrôle visuel de l'admin non fait (navigateur Playwright occupé) : à vérifier à l'œil.
  - Nouvelle app `apps/promotions` : `Coupon` (code unique stocké en majuscules, saisie insensible à la casse ; `name` = libellé « Remise (Back to school) » ; `percent|fixed|free_shipping` ; `max_discount` (plafond des %), `min_order_amount`, `max_uses`, `max_uses_per_user` (1 par défaut), période facultative, `is_active`, `is_public` = affiché dans l'écran Offres), `CouponRedemption` (coupon, client, commande 1-1, montant), `Promotion` + `PromotionProduct` (instantané des prix). Migrations `promotions.0001` et `cart.0002` (`Cart.coupon`).
  - Validité d'un code : 422 `INVALID_COUPON` (inconnu / désactivé), `COUPON_NOT_STARTED`, `COUPON_EXPIRED`, `COUPON_MIN_ORDER_NOT_REACHED` (`details.min_order_amount`, `details.missing`), `COUPON_USAGE_LIMIT_REACHED`, `COUPON_ALREADY_USED`. Seuil = sous-total des articles (hors livraison). Remise : % du sous-total (plafonnable), montant fixe (≤ sous-total) ou **livraison offerte = remise égale aux frais de livraison** (recalculée si l'adresse change à la confirmation téléphonique). Une commande **annulée libère** son utilisation (non comptée).
  - Panier : `POST/DELETE /api/cart/coupon` ; `summary.coupon` `{code, name, type, value, free_shipping, discount, valid, error}` revalidé à chaque lecture (un code devenu invalide reste attaché avec son erreur et une remise nulle). Checkout : `coupon_code` saisi (422 si invalide), sinon le code du panier (ignoré à l'aperçu s'il est devenu invalide, 422 à la création). Création : utilisation enregistrée sous verrou (limites revalidées), code retiré du panier. `summary.coupon` ajouté à l'aperçu.
  - **Le mobile garde le flux du Module 7** (`coupon_code` envoyé à l'aperçu / à la création, état dans `CheckoutNotifier`) et n'utilise pas `/api/cart/coupon` (API disponible pour d'autres clients) ; l'état « appliqué » est lu dans l'aperçu serveur.
  - Promotions produit : pendant la période, prix produit (et variantes à prix propre) remisé, ancien prix → `compare_at_price` (on garde un prix barré plus haut s'il existait) ; restauration à la fin **sauf si l'admin a modifié le prix entre-temps**. Application immédiate à la création / modification / suppression, puis commande `apply_promotions` (ajoutée au service `scheduler`). Un produit ne peut pas être dans deux promotions actives qui se chevauchent (422 `PROMOTION_OVERLAP`) ; remise fixe ≥ prix → 422 `PROMOTION_EXCEEDS_PRICE`. Les « Offres du jour » de l'accueil, le badge « -X% » et le « -X% off » du détail sont donc alimentés sans autre changement.
  - Endpoints : `GET /api/promotions` (public : promotions en cours + 10 produits d'aperçu, `coupons` publics) ; `GET /api/products?on_sale=true` et `?promotion=<id>` ; admin `GET/POST /api/admin/coupons` (`?tab=all|active|scheduled|expired|inactive&q=&type=&sort=&export=csv`, `meta.counts`), `GET/PATCH/DELETE /api/admin/coupons/<id>` (GET : `stats` + 10 dernières utilisations ; code utilisé non supprimable ni renommable → 422 `COUPON_USED` ; code existant → 409 `COUPON_CODE_TAKEN`), `GET /api/admin/coupons/<id>/redemptions` (paginé), `GET/POST /api/admin/promotions`, `GET/PATCH/DELETE /api/admin/promotions/<id>`. Actions journalisées `coupon.*`, `promotion.*`.
  - Seed : codes `BACK2SCHOOL` (10 % dès 3000, public), `BIENVENUE500` (500 DZD dès 5000, public), `LIVRAISON` (livraison offerte, privé) ; promotion « Summer sale » -30 % sur 4 produits pendant 30 jours.
  - Mobile : états du champ code promo (messages par code d'erreur, seuil avec montant manquant formaté ; `BusinessFailure.details` ajouté au mapping d'erreurs) ; code appliqué = nom + remise ou « Livraison offerte » ; code devenu invalide à la validation → retiré + message ; aperçu en erreur de code → alerte « Retirer le code ». Suivi de commande : « Remise (libellé) ». Nouvelle feature `promotions` : écran **Offres** (`/offers`, public) avec codes publics (« Copier ») et promotions en cours (carrousel injecté par le routeur, « Voir tout » → Résultats `?promotion=<id>`). Accès : menu Profil « Offres et codes promo » (**hors maquette**), liens de bannière / bandeau `offers` et `promotion:<id>` (bandeau des Catégories désormais cliquable), notifications `promo` → Offres (au lieu de l'accueil). « Voir tout » des Offres du jour → `on_sale=true`. `ProductQuery` : `onSale`, `promotion`.
  - Admin : entrée sidebar **Promotions** (après Avis) avec onglets Codes promo (`/promotions`) / Promotions produit (`/promotions/products`) ; `DataTable` + onglets à compteurs, recherche, tri, filtre de type, export CSV ; dialogues de création / édition (zod + erreurs API mappées), statistiques d'un code, sélecteur de produits avec aperçu des prix remisés. Traductions FR / EN.
  - Aucune nouvelle dépendance.

---

## Module 13 — Dashboard admin & Reporting
**Statut :** ✅ Terminé (tests `test-writer` : back 1121 ✔ dont 68 dashboard / stats / rapport hebdo / clients, mobile 1161 ✔ — aucun écran mobile dans ce module, admin vitest 974 ✔ dont 98 dashboard / clients / journal d'audit) — définitions des KPIs et contenu du rapport hebdomadaire à confirmer (cdc), écrans hors maquette à faire valider, voir ci-dessous

> Dernier module car il agrège les données des modules 3, 7, 8 et 10.

### Back-end
- [x] `GET /api/admin/dashboard` : KPIs `revenue` (période + delta % vs semaine précédente), `orders_today` (+ delta vs hier), `confirmation_rate` (confirmées / reçues, delta), `total_transactions` (montant, delta) ; `recent_orders` (6 dernières : n°, client + téléphone, wilaya, statut, total, mode de livraison) ; `pending_alerts` (orders_to_confirm avec deadline dépassée, receipts_pending, products_out_of_stock avec noms)
- [x] `GET /api/admin/stats?from=&to=` (CA par jour, commandes par statut, meilleures ventes, nouveaux clients, taux d'annulation, ventes par wilaya)
- [x] Rapport hebdomadaire (« Weekly reports » des préférences admin) : tâche périodique qui envoie un email récapitulatif aux admins abonnés
- [x] `GET /api/admin/audit-log` (paginé, filtres admin / action / période) — existant `/api/admin/audit-logs` (Module 2) complété : `?domain=`, `?date_from=&date_to=`, `GET /api/admin/audit-logs/filters`
- [x] `GET /api/admin/users` (clients : liste, recherche, historique de commandes), `POST /api/admin/users/<id>/deactivate`

### Front-end (mobile)
- Aucun écran.

### Admin (Next.js)
- [x] Page **Dashboard (Overview)** : salutation « Hello User ! check out what's happening », 4 `KpiCard` (Revenue en surbrillance bleue avec icône, Orders today, Confirmation rate, Total Transactions ; delta vert « ↗ 3.6 % From last week / yesterday »), carte **Recent orders** (table Order ID, Client, Wilaya, Status, Total, Delivery + lien « View all » → Orders), carte **Pending alerts** (lignes cliquables : « 8 orders to confirm – Deadline exceeded · Action required » → Confirmations, « 3 receipts pending – Manual validation required » → Validations, « 2 products out of stock – noms » → Catalogue filtré)
- [x] Sélecteur de période (semaine / mois / personnalisé) pour les KPIs ; graphique CA par jour (optionnel, hors maquette)
- [x] Page Clients (liste, fiche client avec historique de commandes, désactivation) — **pas de maquette**
- [x] Page Journal d'audit — **pas de maquette**

### Notes / contraintes du cdc
- Toutes les valeurs de la maquette sont des placeholders (`12.000`, `12345.00 DZD`) : les périodes de comparaison sont « from last week » (revenue, confirmation rate, transactions) et « from yesterday » (orders today).
- Contenu du rapport hebdomadaire `À COMPLÉTER`.
- Choix faits (2026-09-29, session autonome) :
  - Figma : **non consulté** (quota préservé) — Dashboard fait d'après la capture HD `admin-app-images/image copy 6.png` (« Dahsboard home ») ; **à re-vérifier sur Figma** (node `19:28700`, component sets `Stats cards` / `Orders_dashboard`). Aucune maquette pour le sélecteur de période, le graphique, les pages Clients et le filtre avancé du journal : **à faire valider par le designer**.
  - Nouvelle app `apps/dashboard` (services, `admin_views`, migration `dashboard.0001` : modèle `WeeklyReport`). Les jours / périodes sont calculés dans le **fuseau de la boutique** (`StoreSettings.timezone`, défaut `Africa/Algiers`), commandes rattachées à leur **date de création**.
  - Définitions des KPIs (à confirmer, cdc) : **CA** = total des commandes non annulées **livrées ou au reçu approuvé / payées** (argent acquis) ; **Transactions** = total + nombre de toutes les commandes non annulées ; **taux de confirmation** = commandes confirmées par téléphone (`confirmed_at`, même annulées ensuite) / commandes reçues, delta en **points** ; **commandes du jour** comparées à **toute la journée d'hier**. Delta `null` (masqué) quand la période précédente vaut 0.
  - `GET /api/admin/dashboard?period=week|month|custom&from=&to=` : `week` / `month` = 7 / 30 derniers jours glissants (aujourd'hui inclus) comparés à la même fenêtre décalée ; `custom` = jours inclus, comparés aux N jours précédents ; 400 si `from`/`to` manquent, inversés ou > 366 jours. `recent_orders` = 6 dernières (+ `delivery_mode_label`). `pending_alerts` : `orders_to_confirm` (`count`, `overdue` au-delà de `confirmation_deadline_hours`), `receipts_pending` (`count`, `overdue` au-delà de `receipt_validation_hours`), `products_out_of_stock` (5 noms), **`products_low_stock`** (ajout hors maquette).
  - `GET /api/admin/stats?from=&to=` (défaut : 30 derniers jours, max 366) : `totals` (CA, transactions, commandes, livrées, annulées, panier moyen), `revenue_by_day` (tous les jours, `revenue` / `transactions` / `orders`), `orders_by_status`, `top_products` (10, par quantité, hors annulées), `new_customers`, `confirmation_rate`, `cancellation_rate`, `sales_by_wilaya`.
  - Rapport hebdomadaire : commande `send_weekly_report` (ajoutée à la boucle du service `scheduler`), semaine complète précédente (lundi → dimanche), envoyée **à partir du lundi 8 h** (fuseau boutique), une seule fois (`WeeklyReport.week_start` unique ; `--force`, `--week YYYY-MM-DD`). Email texte (CA + delta, transactions, panier moyen, taux de confirmation / annulation, livrées / annulées, nouveaux clients, top 5 produits, top 5 wilayas, éléments à traiter) aux admins actifs dont « Weekly reports » est activé + alerte cloche `weekly_report` qui ouvre le dashboard sur la semaine. Contenu à valider (cdc).
  - Journal d'audit : l'endpoint existant `/api/admin/audit-logs` (Module 2, nom au pluriel conservé) gagne `?domain=` (préfixe d'action), `?date_from=&date_to=` et `GET /api/admin/audit-logs/filters` (actions, domaines, admins présents). Page `/activity` (menu avatar) : filtres administrateur / domaine / action / période, libellés FR / EN des actions des modules 3–13.
  - Clients : `GET /api/admin/users` (`?tab=all|active|inactive&q=&sort=&export=csv`, `meta.counts`, agrégats `orders_count`, `total_spent` (hors annulées), `last_order_at` ; recherche nom / email / téléphone du compte ou des commandes), `GET /api/admin/users/<id>` (statistiques, adresses, sessions actives), `GET /api/admin/users/<id>/orders` (paginé), `POST /api/admin/users/<id>/deactivate` (`reason` facultatif ; sessions révoquées) et **`POST /api/admin/users/<id>/activate`** (ajout). Seuls les comptes clients (pas les admins, 404) ; compte supprimé par le client → 422 `ACCOUNT_DELETED`. Actions journalisées `customer.deactivate` / `customer.activate`. Connexion d'un compte désactivé (bon mot de passe) → 403 **`ACCOUNT_DISABLED`** au lieu de `INVALID_CREDENTIALS` (le mobile affiche le message serveur).
  - Admin : Dashboard (période dans l'URL `?period=&from=&to=`, rafraîchi toutes les 60 s ; bannières « reçus en attente » / « alertes stock » du Module 7/8 remplacées par la carte « Alertes en attente » ; colonne « Delivery » = mode de livraison, la maquette affichant « On delivery » sans définition) ; graphique « CA par jour » en barres (série CA encaissé / Transactions, infobulle, tableau pour lecteurs d'écran, sans dépendance) ; entrée sidebar **Clients** (après Promotions) avec liste `DataTable` et fiche client (désactivation avec motif, réactivation). `DataTable` : prop `tableClassName` (lever `min-w-4xl` dans une carte étroite) ; `KpiCard` : prop `deltaUnit`.
  - Aucune nouvelle dépendance.

## Hors plan — Performance & exploitation (2026-09-30)

Optimisations sans changement de logique métier (audit : aucun N+1, tous les endpoints < 20 ms côté serveur ; la lenteur ressentie venait des coupures de déploiement et du réseau).

- [x] Prod : deux instances gunicorn (`backend` :8010, `backend-b` :8011) derrière l'upstream nginx, bascule `proxy_next_upstream`, redémarrage en cascade (`lajouzi update` / `lajouzi restart`) → 0 coupure mesurée (174 requêtes, 174 × 200 pendant un restart complet).
- [x] Migrations + collectstatic sortis de l'entrypoint en prod (`MIGRATE_ON_START=0`, exécutés une fois par `lajouzi update`) : démarrage d'une instance ≈ 2 s au lieu de ≈ 8 s.
- [x] Keep-alive aligné nginx (60 s) < gunicorn (75 s) ; 2 workers × 8 threads par instance ; `DB_CONN_MAX_AGE=300` ; Postgres `max_connections=100`, requêtes > 250 ms journalisées ; durée de chaque requête dans le journal gunicorn.
- [x] Scheduler : commande `run_scheduler` (un seul processus Django en boucle) au lieu de 7 `manage.py` par minute (tests `tests/test_core_scheduler.py`).
- [x] Mobile : `RetryInterceptor` (GET/HEAD rejoués sur timeout, coupure réseau, 502/503/504 ; jamais les POST) + décodage des images à la taille affichée (`AppNetworkImage.memCacheWidth`) ; tests `test/core/network/retry_interceptor_test.dart`.

## Hors plan — Rebranding Wladi (2026-11-11)

Demande du client : l'app devient **Wladi** (parents qui équipent leurs enfants) ; couleurs, logo et quelques éléments d'UI changent (Figma `JX8ljdkQyaDYjTf4fydNZI`). Fait hors de l'ordre des modules, sans nouvelle règle métier.

- [x] Mobile — tokens `app_colors.dart` (nouvelles primitives, échelle `pink`, tokens d'accent `textAccent` / `bgAccent` / `bgAccentSubtle` / `bgAccentMuted` / `borderAccent`) ; boutons primaires pilule `blue-500` (hover 600 / pressed 700, désactivé `grey-200` + texte blanc), secondaires contour `grey-200` + texte `grey-700` ; `iconPrimary = grey-700` ; nav : actif rose, fond blanc
- [x] Mobile — police **Nunito Sans** (Light 300 / Regular / Medium / Bold / Black 900, assets locaux, licence OFL) à la place d'Outfit ; `body1` / `body2` en Light (styles `Phone/Body/*/regular`) ; style `onboardingTitle` (Black 40)
- [x] Mobile — accents roses des écrans : prix promo (`PriceText`), onglet actif de l'accueil, catégorie sélectionnée, bandeau invité du panier, étape courante / ligne du suivi de commande, curseur de prix des filtres
- [x] Mobile — logo : `AppLogo` (mot-symbole « WLADI », icône `markOnly`, version arabe `arabic`), bleu par défaut ; splash Flutter (`171:6687` : fond bleu, icône + mot-symbole blancs) ; icônes d'app Android (adaptive + legacy), iOS, web (+ maskable, favicon) ; splash natif Android (≤ 11 et 12+) / iOS sur fond bleu ; nom affiché « Wladi » (Android, iOS, web, `MaterialApp.title`, manifest)
- [x] Mobile — onboarding d'intro refait d'après le Figma (`171:6715` → `171:6878`) : 4 slides avec illustration (`assets/images/onboarding_family.webp`, exportée du Figma), indicateur de page, titres Black 40, « Passer », bouton « Suivant → / Commencer → »
- [x] Admin — tokens `globals.css` (mêmes primitives ; `--primary` = `blue-500` ; tokens `text-highlight`, `bg-highlight(-subtle)`, `border-highlight`, `text-link`, `bg-chrome`), sidebar et header sur fond `bg/main/default` (`blue-50`), élément actif `blue-100`, carte « Revenue » rose, valeurs des KPI et montants (dashboard, commandes, détail) en rose
- [x] Admin — police Nunito Sans + Tajawal (`next/font`), logo `AppLogo` / `LogoMark` (tracés Wladi, `currentColor`, variante arabe), repli de `StoreLogo` = logo Wladi, page de connexion, favicon / `icon.svg` / `apple-icon.png`, titre « Wladi Admin » (FR / EN / AR)
- [x] Back — nom de boutique par défaut « Wladi » (migration `backoffice.0006`, renomme aussi une boutique encore nommée « Ecom » / « Lajouzi »), objets d'emails OTP, signature des emails de commande, en-têtes du Django admin, `DEFAULT_FROM_EMAIL` (`.env.example`, `deploy/.env.example`), seeds de dev / démo
- [x] Tests existants mis à jour (police, nom, onboarding 4 slides, splash, logos) : mobile 1210 ✔, admin vitest 1008 ✔ (lint + typecheck OK), back 1224 / 1225 ✔ — le seul échec (`test_audit_log_filters_endpoint`, tri des emails) dépend de la collation du Postgres jetable utilisé pour l'occasion (`en_US`), la base du projet (port 5433, occupé par un autre projet) n'ayant pas pu être démarrée
- [x] Prod (2026-11-11) : sauvegarde `backups/db-20261111-144116.dump` + médias, `./deploy/deploy.sh` (migrations `catalog.0002`, `kids.0001-0002`, `backoffice.0006` → boutique « Wladi »), `DEFAULT_FROM_EMAIL=Wladi <…>` dans `/srv/lajouzi/.env` et expéditeur de l'intégration SMTP (Brevo) renommé « Wladi », `lajouzi restart`
- [ ] Publier sur Vercel la web app (`cd ecomm && vercel deploy --prebuilt --prod`, build local prêt) (l'admin est finalement hébergé sur le VPS, ligne suivante), redéployer le back pour le libellé « Tout » (`./deploy/deploy.sh`) — bloqués par les permissions de la session, à lancer par l'humain ; republier les apps sur les stores
- [x] Admin Next.js hébergé sur le VPS (décision du 2026-12-19, à la place de Vercel) : sortie `standalone` + `admin/Dockerfile`, image linux/amd64 construite sur le poste de travail et envoyée par `deploy.sh` si elle a changé (un build sur le VPS le sature), service `admin` de `deploy/docker-compose.yml` (127.0.0.1:8030, un échec ne bloque jamais le back), site nginx `admin.lajouzi.149.202.4.0.sslip.io` + certificat Let's Encrypt (limites de débit sur l'IP réelle du client), appels serveur → API par le nginx local (127.0.0.1, exempté des limites par IP). Vérifié en ligne : `https://admin.lajouzi.149.202.4.0.sslip.io` (page de connexion, redirections, refus d'un mauvais mot de passe par l'API, images optimisées, IP réelle transmise) ; connexion avec un vrai compte admin à faire par le propriétaire. Admin 1151 tests ✔
- [x] Back déployé en prod (2026-12-19) : modules 15 et 16 (migrations `catalog.0003`, `imagesearch.0001`, `tryon.0001`), service `tryon-worker`, clé OpenRouter dans `/srv/lajouzi/.env`, photos du catalogue indexées, `GET /api/search/image/config` → `enabled: true` ; sauvegarde préalable `db-20261219-153130.dump`
- [x] Guides `docs/Guide_utilisation_admin.pdf` (41 p.), `Guide_utilisation_app_mobile.pdf` (27 p., nouveau `docs/guide-mobile-src/capture.mjs`), `Guide_integrations.pdf` (6 p.) refaits : marque, couleurs et police Wladi, catalogue enfants, écrans du Module 14 ; logos dans `docs/brand/wladi-*` (relance des captures : étapes manuelles décrites dans les scripts)
- [x] Correctifs après relecture des guides : accueil rechargé à la connexion / déconnexion (`app.dart`, section « Pour vos enfants »), onglet « All » → « Tout » (API)
- [ ] Bugs repérés pendant les captures, non corrigés : ouverture directe d'une URL profonde sur la web app (ex. `/favorites`) ramène à l'accueil ; à 360 px, codes promo (« Offres ») et numéros de commande (« Mes achats ») passent à la ligne ; onglet « En attente -(5) » des Confirmations admin (tiret parasite)
- [x] Contenu : catalogue de démo **enfants** (`apps/core/demo/data.py` : 11 catégories racines, 48 produits publiés avec tranches d'âge / public, marques enfant, photos Openverse CC0 / PDM / CC BY créditées dans `assets/CREDITS.md`) et `seed_dev` ; `seed_demo --purge` réécrit (ne supprime que les comptes `@demo.app` et les données de démo, archive les produits présents dans de vraies commandes ; tests `tests/test_core_seed_demo.py`). **Prod** : `seed_demo --purge` + `seed_demo` exécutés (43 produits adultes supprimés dont 4 archivés car commandés par de vrais clients, 129 objets clients de démo, 185 objets commandes de démo), bannière manuelle « promotion airpods » supprimée

## Module 14 — Onboarding Wladi & profils enfants
**Statut :** ✅ Terminé (2026-11-11 ; tests `test-writer` : back 1295 ✔ dont 54 `test_kids.py` — seul échec connu sans rapport `test_audit_log_filters_endpoint`, collation —, mobile 1283 ✔, admin vitest 1022 ✔) — écrans Figma Wladi `173:6746` → `174:6973`

### Back-end
- [x] App `apps/kids` : modèle `Child` (user, prénom facultatif, genre `boy|girl`, tranche d'âge `0-2|3-5|6-9|10-13|14-18`, ordre ; 10 max) + `GET/POST/PUT /api/children`, `PATCH/DELETE /api/children/<id>` (PUT = remplacement de la liste, étape 3)
- [x] Centres d'intérêt : modèle `Interest` (FR / EN / AR, couleur `pink|blue|green|yellow`, `category_slug` = catégorie racine du catalogue), 10 créés par la migration `kids.0002` (Vêtements, École, Sport, Jouets & jeux, Arts & loisirs créatifs, Musique, Livres, Puériculture, High-tech, Plein air) ; `GET /api/interests` (public), `GET/PUT /api/users/me/interests`
- [x] Inscription : téléphone **obligatoire** (`RegisterSerializer`) ; vérification par **code email** conservée (décision client du 2026-11-11, pas de SMS)
- [x] Produits : `age_ranges` (vide = tous âges) et `audience` (`unisex|boy|girl`) — migration `catalog.0002`, détail public / admin, écriture admin ; filtres `GET /api/products?age=&audience=` ; facette `age_ranges` ; tri des tailles enfant (« 3 mois », « 2 ans »…)
- [x] Accueil personnalisé : `for_you` dans `GET /api/home` (onglet « Tout », parent connecté) d'après tranches d'âge / genres des enfants et catégories des centres d'intérêt
- [x] Suppression de compte : enfants supprimés, centres d'intérêt vidés ; fiche client admin (`GET /api/admin/users/<id>`) : `children`, `interests`

### Front-end (mobile)
- [x] Parcours en 4 étapes (« Étape n sur 4 ») : inscription (téléphone obligatoire) → code email → « Pour qui achetons-nous ? » (fiches enfant, genre, tranches d'âge en puces roses, « Ajouter un enfant ») → « Qu'est-ce qui leur plaît ? » (puces multicolores) ; « Passer » sur les étapes facultatives ; « Commencer » de l'onboarding mène à l'inscription ; feature `lib/features/kids/`, routes `/setup/*` (destination `from` conservée)
- [x] Écran d'autorisation des notifications (`PushController.enable()`)
- [x] Écran « Où devons-nous livrer ? » : ajout de l'adresse via le formulaire du Module 6 — **écart Figma** : pas de géolocalisation (« Use my location »), faute de conversion fiable position → wilaya / commune
- [x] Écran final « Tout est prêt ! » puis destination / accueil ; section « Pour vos enfants » sur l'accueil
- [x] Profil : « Mes enfants » et « Centres d'intérêt » (modifiables à tout moment) ; filtre « Âge » dans le tiroir de filtres

### Admin (Next.js)
- [x] Fiche produit (onglet Information) : tranches d'âge (boutons bascule) et public (Mixte / Garçon / Fille)
- [x] Fiche client : enfants et centres d'intérêt (noms localisés FR / EN / AR)
- [ ] ⏸ Filtre par âge de la liste Catalogue et audience de campagne push par tranche d'âge / centre d'intérêt — reportés (non demandés par les écrans), ne bloquent pas le module

### Notes / contraintes du cdc
- Les textes du Figma sont en anglais : à traduire en FR (comme le reste de l'app) ; l'arabe (Tajawal, variantes `language=arabic` du composant `Button`) n'est pas encore proposé sur mobile.

## Module 15 — Essayage virtuel IA (tenue du panier sur un mannequin)
**Statut :** ✅ Terminé (2026-12-19 ; tests `test-writer` : back 1480 ✔ dont 175 `test_tryon.py` / `test_tryon_catalog.py`, mobile 1364 ✔ dont 81 essayage, admin vitest 1087 ✔ dont 65 essayage ; signalement des images IA ajouté le même jour : back +69 / suite 1703, mobile +37 / suite 1484, admin +37 / suite 1188, parcours app → admin → retrait vérifié sur émulateur et base isolée ; back (migration `tryon.0002`) et admin déployés en prod le 2026-12-19) — demande client hors cdc, **aucun écran Figma** (écrans « hors maquette » construits avec le design system, à faire valider)

### Back-end
- [x] Catalogue : type de vêtement essayable `TryOnSlot` (`top | bottom | full_body | outerwear | shoes`) ; `Category.tryon_mode` et `Product.tryon_mode` (`auto` | `none` | type forcé) ; en `auto`, type déduit à la lecture (`apps/catalog/tryon.py`, sans migration de données) : 1er mot significatif du nom du produit, sinon mots-clés du slug / nom de la catégorie (hérités du parent) ; `Product.tryon_image` (photo de référence, défaut = photo principale ; sans photo = non essayable) ; type effectif exposé dans le détail produit, les lignes du panier et l'admin (+ type suggéré)
- [x] App `apps/tryon` : `TryOnSettings` (singleton : `enabled`, `daily_user_limit`, `daily_budget_usd`), `TryOnResult` (cache partagé entre clients, clé = SHA-256 photos + types + mannequin + modèle + version du prompt ; statut `pending | processing | succeeded | failed`, coût réel, latence, modèle utilisé), `TryOnRequest` (journal par client : quota, hit de cache)
- [x] Client OpenRouter (`POST /api/v1/images`, `input_references`, urllib + transport injectable comme Yalidine) : erreurs réessayables (réseau, 408 / 429 / 5xx / 524 / 529) vs définitives (400 refus, 401 clé, 402 crédit), coût lu dans `usage.cost`
- [x] Pipeline : photos de référence redimensionnées (≤ 1024 px, JPEG) + mannequin de la tranche d'âge (5 mannequins vitrine sans visage générés une fois, `apps/tryon/static/tryon/mannequins/`) → **FLUX 3.1 Image** (qualité `low`, 1K, 3:4) puis repli **Muse Image 2** (autre fournisseur) ; résultat ré-encodé en WebP dans le stockage par défaut ; prompt versionné
- [x] `GET /api/tryon/config` (public : activé, mannequins, max 4 articles, quota restant et mannequin par défaut d'après les enfants du parent connecté), `POST /api/tryon` (connecté : 200 si déjà en cache, 202 sinon ; 1 à 4 produits publiés essayables, un seul article par type, robe ⟂ haut / bas), `GET /api/tryon/<id>` (demandeurs uniquement)
- [x] Garde-fous de coût : quota quotidien par client (réglable dans l'admin, hits de cache et échecs non décomptés), plafond de dépense quotidien (journée de la boutique), interrupteur global, throttle DRF `tryon`, ligne `pending` à clé unique avant l'appel (double tap / course = un seul paiement), alertes admin (crédit épuisé, clé invalide, plafond atteint)
- [x] Worker `manage.py run_tryon_worker` (file en base `SELECT … FOR UPDATE SKIP LOCKED`, N générations en parallèle, reprise des jobs bloqués, arrêt propre, attente progressive 1 → 30 s et une seule trace complète si la base est injoignable) + service `tryon-worker` dans `docker-compose.yml` (dev) et `deploy/docker-compose.yml` (prod)
- [x] Admin API : `GET/PATCH /api/admin/tryon/settings` (journal d'audit), `GET /api/admin/tryon/stats` (générations / hits / échecs / coût du jour et 30 j, crédit OpenRouter restant, derniers rendus) ; champs essayage dans les serializers admin produit / catégorie
- [x] Signalement d'une image (règle Google Play « AI-Generated Content ») : `TryOnReport` (motif, commentaire facultatif, un signalement par client et par image), `POST /api/tryon/<id>/report` (demandeurs uniquement, throttle `tryon_report`), champ `reported` dans le rendu, alerte de la cloche admin
- [x] Modération : `GET /api/admin/tryon/reports` (onglets, recherche, export CSV) et `PATCH /api/admin/tryon/reports/<id>` (garder / retirer l'image, journal d'audit) ; image retirée = fichier supprimé, plus servie à personne, nouveau rendu possible sous une autre URL ; un rendu relancé (retiré ou échoué) n'est décompté qu'une fois du quota

### Front-end (mobile)
- [x] Feature `tryon` (`data/` mapping JSON manuel + repository comme `kids`, `domain/` entités freezed + règles de composition `TryOnSelection`, `presentation/` écran + `TryOnController` Riverpod) ; route nommée plein écran `/try-on` (session requise)
- [x] Panier : bouton « Essayer sur un mannequin » dès qu'un article essayable est présent et que la fonction est activée (invité → connexion) ; articles candidats composés par le routeur depuis le panier (pas d'import de la présentation du panier)
- [x] Écran Essayage : aperçu 3:4 (mannequin nu, puis rendu zoomable), choix de la taille du mannequin (0–2 … 14–18 ans), sélection des articles (remplacement automatique d'un article du même type, robe ⟂ haut / bas, 4 max), bouton « Voir le rendu », attente animée + sondage `GET /api/tryon/<id>` avec délai maximal, quota restant, erreurs (quota, service coupé, refus)
- [x] Bouton « Signaler » sur l'image générée : feuille de motif + commentaire facultatif, confirmation, état « Signalé », sans quitter l'app

### Admin (Next.js)
- [x] Paramètres › **Essayage IA** : activer / désactiver, quota quotidien par client, plafond de dépense quotidien ; statistiques (générations, taux de cache, coût du jour / 30 j, crédit OpenRouter restant) et derniers rendus
- [x] Paramètres › Essayage IA : section « Images signalées » (onglets à traiter / traitées, image, motif, client, examen en grand puis garder ou retirer l'image) ; traductions FR / EN / AR
- [x] Fiche produit : bloc « Essayage virtuel » (Auto / Désactivé / type forcé, photo de référence) ; dialogue catégorie : type de vêtement essayable ; traductions FR / EN / AR

### Notes / contraintes du cdc
- Choix validés par le client (2026-12-19) : mannequin vitrine **sans visage** (pas d'enfant photoréaliste) ; produits essayables **automatiquement par catégorie** avec réglage admin ; accès **depuis le panier** ; quota quotidien par client **réglable dans l'admin** et interrupteur global admin. Accès réservé aux comptes connectés et plafond de dépense quotidien (défaut 1 $) ajoutés comme garde-fous — `À CONFIRMER`.
- Choix du modèle (banc d'essai du 2026-12-19, 34 appels réels, ≈ 1,13 $ dépensés, photos du catalogue de démo dont des photos d'ambiance avec des enfants) : **FLUX 3.1 Image `low` 1K ≈ 0,011 $ / rendu, 6–9 s**, le plus fidèle (imprimés, poches, côtes, étiquette, 4 vêtements dont chaussures) ; Muse Image 2 (0,010 $, Meta) en repli ; écartés : Nano Banana 3 / 2.1 / 2 Lite (0,035–0,05 $, imprimé agrandi, mannequin rétréci, 3 appels bloqués 240 s), Seedream 5.0 Flash (imprimés mélangés), FLUX 3 Klein (couleur décalée, artefact), GPT Image 2.6 Flare (**refus du filtre de sécurité** sur une photo d'enfants, 0,035–0,047 $). Le qualité `high` de FLUX 3.1 (0,0225 $) n'apporte rien de visible.
- Un appel abandonné après délai dépassé est **quand même facturé** par OpenRouter (constaté sur les 3 appels Nano Banana bloqués, ≈ 0,14 $) : le worker compte alors le coût estimé dans le plafond du jour.
- La couleur de la variante choisie n'est pas appliquée (les photos ne sont pas liées aux variantes) : le rendu suit la photo de référence ; un avertissement « aperçu généré par IA » est affiché.
- Données envoyées à OpenRouter : uniquement les photos produits et le mannequin (aucune donnée personnelle).


## Module 16 — Recherche par image (icône appareil photo de la barre de recherche)
**Statut :** ✅ Terminé (2026-12-19 ; tests : back +154 / suite 1634, mobile +83 / suite 1447, admin +64 / suite 1151 ; parcours réel app → API vérifié sur base isolée) — demande client (tâche « phase 2 » du Module 2), **aucun écran Figma** dédié (icône et bouton « Search by image » présents sur les écrans 20 / 23 ; écran de résultats « hors maquette » construit avec le design system, à faire valider)

### Back-end
- [x] App `apps/imagesearch` : `ImageSearchSettings` (singleton : `enabled`, `daily_user_limit`, `daily_search_limit`), `ProductImageEmbedding` (vecteur float32 normalisé par image produit et par modèle, fichier source pour réindexer si l'image change, essais / erreur), `ImageSearchLog` (journal par recherche : statut, nb de résultats, meilleur score, coût, latence, hit de cache ; **aucune photo conservée**)
- [x] Client embeddings OpenRouter (`POST /api/v1/embeddings`, images en data URI, lots, routage `data_collection: deny`) : erreurs réessayables vs définitives comme `apps/tryon`
- [x] Indexation : commande `index_product_images` lancée chaque minute par le `scheduler` (images des produits **publiés** sans vecteur à jour, lots de 16, modèle principal + modèle de repli, 3 essais max par image, verrou anti-doublon, alertes admin crédit / clé, purge des journaux > 90 j) ; `--all` pour l'indexation initiale
- [x] Recherche : photo validée (≤ 8 Mo, JPEG / PNG / WebP), orientation EXIF appliquée, réduite à 512 px et **métadonnées supprimées** avant envoi ; vecteur mis en cache 10 min (même photo = gratuit) ; similarité cosinus numpy sur une matrice en mémoire (reconstruite quand l'index change), score produit = meilleure de ses photos, seuil absolu + marge sous le meilleur score calibrés par modèle, second palier « articles les plus proches » (annoncés comme tels) sous le seuil, produits publiés uniquement ; repli sur le second modèle si le premier est indisponible (8 s max par appel pour tenir sous le délai de 20 s de l'app ; modèle en panne relégué en second pendant 60 s ; indexation par lots avec un délai de 45 s)
- [x] `GET /api/search/image/config` (public : activé, taille max, quota restant du client connecté), `POST /api/search/image` (connecté ; `{data, meta: {total, match, category, quota}}` ; 400 photo invalide, 429 quota, 503 désactivé / plafond / service indisponible) ; throttle DRF `image_search` ; l'ancien stub 501 du catalogue est retiré
- [x] Garde-fous : quota quotidien par client et plafond quotidien global de recherches (réglables dans l'admin, hits de cache non décomptés), interrupteur global, alerte admin quand le plafond est atteint
- [x] Admin API : `GET/PATCH /api/admin/image-search/settings` (journal d'audit ; coût moyen observé d'une recherche, pour la dépense maximale affichée), `GET /api/admin/image-search/stats` (recherches / clients / sans résultat / échecs / coût du jour et 30 j, état de l'index par modèle), `POST /api/admin/image-search/reindex` (échecs seulement, ou tout le catalogue : vecteurs marqués périmés mais toujours servis pendant la reconstruction ; journal d'audit)

### Front-end (mobile)
- [x] Sélection de photo partagée : `core/media/photo_picker.dart` (appareil photo / galerie, photo réduite à 1280 px, JPEG 85 %) + `shared/widgets/photo_source_sheet.dart`
- [x] Feature `catalog` (propriétaire de la barre de recherche) : config + recherche dans le repository, entités freezed, `ImageSearchController` Riverpod (réponse d'une recherche remplacée ou d'un écran quitté ignorée) ; route nommée plein écran `/image-search` (session requise : invité → connexion ; hors de `/search`, branche publique du shell)
- [x] Écran Recherche par image : choix de la photo (appareil photo / galerie), aperçu, attente, grille « Articles ressemblants », lien « Voir plus dans <catégorie> », bandeau « Aucun article identique » quand seuls des articles proches sont trouvés, quota restant, états vide / erreur (quota, service coupé, photo illisible, accès photos refusé, hors ligne) ; textes de permission iOS caméra / photos rendus génériques (reçu de paiement + recherche) ; icône caméra et bouton « Rechercher par image » branchés sur les écrans Accueil, Catégorie, Résultats et Recherche, **masqués** si la fonction est désactivée

### Admin (Next.js)
- [x] Paramètres › **Recherche par image** : activer / désactiver, quota quotidien par client, plafond quotidien de recherches (dépense maximale estimée) ; état du service (clé, modèles, dernière indexation, recherches facturées du jour) ; état de l'index par modèle (barre de progression, indexées / en attente / en échec, « Réessayer les échecs », « Tout réindexer » avec confirmation) ; statistiques (recherches, clients, sans résultat, coût du jour / 30 j) ; traductions FR / EN / AR

### Notes / contraintes du cdc
- Choix validés par le client (2026-12-19) : photo envoyée à OpenRouter (réduite, sans métadonnées, jamais stockée, fournisseurs sans collecte de données) ; **comptes connectés uniquement** ; réglages complets dans l'admin.
- Choix du modèle (banc d'essai du 2026-12-19, catalogue de démo enfants : 88 photos produits, 48 photos « téléphone » simulées, 12 photos hors catalogue d'articles vendus, 11 photos sans rapport ; ≈ 0,075 $ dépensés) : **Cohere embed-5-fast** (≈ 0,0001 $ / image, 0,6–1,3 s) : bonne catégorie pour 90 % des photos du catalogue et 92 % des photos hors catalogue, séparation photos pertinentes / sans rapport AUC 0,99 ; repli **Voyage Multimodal 3.5** (autre fournisseur, AUC 0,95) ; écartés : Cohere embed-5-pro (catégorie 85 %, 1,5× le prix), Gemini Embedding 2 (80 %, AUC 0,86), Amazon Titan Image (AUC 0,74 : ne sait pas dire « rien de ressemblant »), Nemotron 3.5 Embed 1B (25 %). Seuil Cohere 0,40 + marge 0,15 : aucune photo sans rapport ne renvoie de résultat.
- Coût : indexation ≈ 0,0001 $ par image et par modèle (une seule fois par image), recherche ≈ 0,0001 $ ; 10 000 recherches ≈ 1 $.


## Publication Google Play (hors modules, 2026-11-11)
**Statut :** 🟡 En cours — projet prêt, étapes Play Console à faire par le propriétaire du compte (guide : `docs/play-store/README.md`)

- [x] Identifiant Android `com.wladi.app` (remplace `com.example.ecomm`, refusé par Play) : `namespace` / `applicationId`, `MainActivity` déplacée ; iOS inchangé (`com.example.ecomm`, à traiter avant l'App Store)
- [x] Signature release : keystore d'upload `~/keystores/wladi-upload.jks` + `ecomm/android/key.properties` (hors git) ; repli sur la clé debug si le fichier est absent
- [x] Permission `INTERNET` dans le manifeste principal (elle n'existait que dans les manifestes debug / profile)
- [x] Firebase : app Android « Wladi Android » (`1:142238723779:android:88d9eeb1c481cce71cfc76`), SHA-1 / SHA-256 des clés d'upload et debug, `google-services.json`, `firebase_options.dart` et `firebase.json` mis à jour (l'ancienne app `com.example.ecomm` est conservée)
- [x] Bundle `app-release.aab` (1.0.0+1, cible API 36, API de prod) construit, signature vérifiée, APK release essayé sur émulateur (onboarding, accueil, fiche produit, catégories, connexion) ; `flutter analyze` vierge, 1283 tests ✔
- [x] Dossier `docs/play-store/` : icône 512, image de présentation 1024 × 500, 4 captures 1080 × 1920, textes de la fiche, réponses « Contenu de l'application » et « Sécurité des données », projets de politique de confidentialité et de page de suppression de compte
- [x] Back — page système `account-deletion` « Suppression du compte » (FR / EN, modifiable dans l'admin › Aide › Pages de contenu comme les autres pages système, non supprimable) + première rédaction FR / EN de la politique de confidentialité, posée uniquement si la page contient encore le texte provisoire (migration `content.0003`) ; éditeur « Wladi », contact `ma_tabti@esi.dz`
- [x] Mobile — Paramètres › Aide et informations › « Suppression du compte » (`ContentSlugs.accountDeletion` → `/pages/account-deletion`, URL publique déclarée à Google Play)
- [x] Tests `test-writer` (2026-11-11) : `tests/test_content.py` 53 ✔ (4 nouveaux : page publique FR / EN, politique réécrite, règles de page système, migration sans écrasement) ; mobile `test/features/profile` 92 ✔ ; bundle reconstruit
- [x] Web app redéployée sur Vercel (2026-11-11, `vercel build --prod` + `vercel deploy --prebuilt --prod`) : lien « Suppression du compte » en ligne
- [x] Back en prod : migration `content.0003` appliquée (constaté le 2026-11-11 : `GET /api/content/account-deletion` → 200, politique de confidentialité FR / EN en ligne)
- [x] CGU / CGV standard FR / EN (page `terms`) : migration `content.0004`, posée uniquement si la page contient encore le texte provisoire ; textes dans `docs/play-store/cgu.fr.txt` / `terms.en.txt` ; modifiables dans l'admin
- [x] Back déployé en prod (2026-11-11, `./deploy/deploy.sh`) : CGU en ligne (article « Droit applicable » retiré à la demande du client) ; compte de test pour l'examinateur Google Play créé en prod (`ma_tabti+googleplay@esi.dz`, client vérifié, adresse par défaut à Alger Centre ; mot de passe remis au client, non consigné ici)
- [x] CGU : renvoi à la page « Politique de retour et de remboursement » retiré (migration `content.0005`, page encore vide)
- [x] Bundle de production `wladi-1.0.1-2.aab` (1.0.1+2, 2026-12-11, accès production Play obtenu) : `version:` de `pubspec.yaml` incrémentée, `--dart-define=APP_VERSION=1.0.1`, signature d'upload vérifiée (`jar verified`, SHA-1 `0F:47…6F:E8`), manifeste `versionCode=2` / cible API 36 / API de prod ; `flutter analyze` vierge, 1283 tests ✔. Envoi dans Production › Créer une release à faire par le propriétaire du compte
- [ ] Bundle `wladi-1.0.2-4.aab` (1.0.2+4, 2026-12-19 : essayage virtuel avec bouton « Signaler », recherche par image ; remplace `wladi-1.0.2-3.aab`, qui n'a pas ce bouton) construit et signature d'upload vérifiée (`jar verified`, SHA-1 `0F:47…6F:E8`) ; back et admin déployés (endpoints de signalement en ligne) ; reste : publier la politique de confidentialité (photos analysées par OpenRouter, signalements), l'envoi dans la Play Console et le formulaire « Sécurité des données »
- [ ] Pages encore provisoires : `return-refund-policy` et `safety-privacy` (ouvertes depuis la fiche produit et le récapitulatif de commande), `faq`, `about`, `legal-notice`
- [ ] Remplacer le catalogue de démonstration par les vrais produits
- [ ] Play Console : créer l'app, fiche, formulaires, test interne, puis ajouter à Firebase les SHA de la **clé de signature Play** (connexion Google), test fermé 12 testeurs / 14 jours si compte personnel, production
- [x] `firebase deploy --only auth --project laajouzi-c3faa` (2026-11-11) : nom « Wladi » envoyé pour l'écran de consentement Google (affichage non vérifié)
