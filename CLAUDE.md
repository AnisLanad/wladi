# CLAUDE.md — Wladi (ex-Ecomm Lajouzi)

Instructions de travail pour toute session de développement sur ce projet.

## 1. Le projet en 30 secondes

Application e-commerce mobile **Wladi** (« mes enfants » en darija) : les parents y achètent vêtements, fournitures scolaires, jouets et équipements de sport pour leurs enfants de 0 à 18 ans. Nom de code historique du repo : Lajouzi / Ecom (identifiants techniques conservés : projet Firebase `laajouzi-c3faa`, canal FCM `lajouzi_default`, `/srv/lajouzi`…).

| Partie | Dossier | Stack |
|--------|---------|-------|
| App mobile | `ecomm/` | Flutter (Dart SDK ^3.11), architecture **feature-first** |
| API | `backend/` | Python 3.12, Django 5.2 + Django REST Framework, PostgreSQL 17 |
| Back-office admin | `admin/` | Next.js (App Router) + TypeScript + Tailwind + shadcn/ui, **application web indépendante orientée PC** (≥ 1280 px), consomme `/api/admin/*` |
| Infra locale | `docker-compose.yml` | Postgres sur `localhost:5433`, API sur `localhost:3000` |
| Design | [Figma Wladi](https://www.figma.com/design/JX8ljdkQyaDYjTf4fydNZI/Ecomm-lajouzi?node-id=11-1357) (clé `JX8ljdkQyaDYjTf4fydNZI`) | Pages `Colors + Typography` (3:3214), `screens` (11:1357 : écrans mobile + admin + onboarding + component sets), `icons` (15:18396) ; mêmes node IDs que l'ancien fichier `8aUmR9muRDvkkdrwrtHbfh` (obsolète depuis le 2026-11-11) ; captures de secours (ancienne charte) dans `app-images/` et `admin-app-images/` ; carte des node IDs en tête de `PROGRESS.md` |

Le back est **Django / DRF** : ne pas introduire de code Node/Express côté API. Le seul code Node/TypeScript du repo est l'app admin Next.js dans `admin/`. Si un changement de stack est décidé, mettre ce fichier à jour d'abord.

Trois « fronts » consomment la même API : l'app mobile Flutter (client), l'app admin Next.js (back-office) et le Django admin (dépannage uniquement, pas un livrable). Dans `PROGRESS.md`, chaque module a jusqu'à trois sections : **Back-end**, **Front-end (mobile)** et **Admin (Next.js)**.

pour le figma utilise : https://www.figma.com/design/JX8ljdkQyaDYjTf4fydNZI/Ecomm-lajouzi?node-id=11-1357 (fichier Wladi ; l'ancien fichier `8aUmR9muRDvkkdrwrtHbfh` n'est plus la référence)
## 2. Règle n°1 : suivre PROGRESS.md

- `PROGRESS.md` est la **source de vérité** de l'avancement. On développe **module par module, dans l'ordre**, et **on ne commence pas un module tant que le précédent n'est pas ✅** (sauf instruction contraire dans le prompt, voir §4).
- Au début de chaque session : lire `PROGRESS.md`, identifier le premier module non ✅, reprendre à la première tâche non cochée.
- Cocher chaque tâche `- [x]` **au moment où elle est réellement terminée** (code écrit, compilé, fonctionnel), pas à l'avance. Passer le statut du module à 🟡 dès la première tâche entamée.
- Si un écran Figma ou une exigence du cdc révèle une tâche manquante : **l'ajouter** dans le bon module de `PROGRESS.md` avant de la coder. Ne jamais coder quelque chose qui n'est pas dans le plan sans l'y inscrire.
- Ne pas réécrire `PROGRESS.md` en bloc. Modifications chirurgicales uniquement (cocher, ajouter une ligne, changer un statut).

## 3. Règle n°2 : tests obligatoires via le sous-agent `test-writer`

Après **chaque couple fonctionnel front + back terminé** (fin d'un module, ou fin d'une sous-fonctionnalité complète comme « inscription », « ajout au panier » ou « validation d'un reçu ») — « front » désigne le mobile Flutter **et/ou** l'admin Next.js selon les sections du module :

1. Lancer le sous-agent **`test-writer`** (défini dans `.claude/agents/test-writer.md`, modèle **Sonnet 5**) avec le tool `Agent`, `subagent_type: "test-writer"`.
2. Lui indiquer précisément : le module / la fonctionnalité, les fichiers back, mobile et admin concernés, les endpoints et les règles métier à couvrir.
3. Le sous-agent **écrit ET exécute** les tests (`pytest` côté back, `flutter test` côté mobile, `npm test` côté admin) et rapporte les résultats.
4. Si des tests échouent à cause d'un bug du code : corriger le code, puis relancer les tests (par soi-même ou via le sous-agent).
5. **Un module ne passe à ✅ dans `PROGRESS.md` que lorsque ses tests sont écrits et passent.** Sans exception.

Ne pas passer au module suivant avant l'étape 5.

## 4. Exceptions autorisées par le prompt

Si le prompt de la session le mentionne **explicitement** (ex. « sans suivre PROGRESS.md », « pas de tests pour cette fois », « ne lance pas le sous-agent »), on peut :

- ne pas suivre l'ordre de `PROGRESS.md` (fix ponctuel, exploration, refacto, prototype) ;
- ne pas exécuter le sous-agent `test-writer`.

Dans ce cas : ne **pas** cocher ✅ un module dont les tests n'ont pas été faits, et noter dans la réponse finale ce qui a été fait hors plan pour que ce soit reporté ensuite dans `PROGRESS.md`.

## 5. Conventions Flutter (`ecomm/`)

### Arborescence feature-first

```
lib/
  main.dart                 # bootstrap uniquement (ProviderScope, runApp)
  app.dart                  # MaterialApp.router + thème
  core/
    theme/                  # app_colors.dart, app_typography.dart, app_theme.dart
    network/                # api_client.dart (dio), interceptors, api_exception.dart
    router/                 # app_router.dart (go_router), route names
    storage/                # secure storage, shared prefs wrappers
    errors/                 # Failure (sealed), mapping
    utils/                  # formatters (prix, dates), validators
  shared/
    widgets/                # AppButton, AppTextField, AppAlert, ProductCard, ...
  features/
    <feature>/
      data/                 # models (json), datasources (remote/local), repository impl
      domain/               # entities, repository interface, use cases (si utiles)
      presentation/         # screens/, widgets/, providers/ (Riverpod)
```

- Une feature par module de `PROGRESS.md` : `auth`, `catalog`, `favorites`, `cart`, `addresses`, `checkout`, `orders`, `profile`, `notifications`, `reviews`, `promotions`, `kids`, `tryon`.
- Une feature n'importe **jamais** la `presentation/` d'une autre feature. Le partage passe par `domain/` (entités, interfaces) ou par `shared/`.

### Stack et choix imposés

- **State management :** `flutter_riverpod` (Notifier / AsyncNotifier, code-gen `riverpod_generator` autorisé). Pas de `setState` pour de l'état métier, pas de BLoC / GetX / Provider.
- **Navigation :** `go_router` avec routes nommées centralisées dans `core/router/`. Pas de `Navigator.push` direct.
- **HTTP :** `dio` via `ApiClient` unique. Les datasources ne construisent jamais leur propre client.
- **Modèles :** `freezed` + `json_serializable`. Entités immuables. Lancer `dart run build_runner build -d` après modification.
- **Stockage :** tokens → `flutter_secure_storage` ; préférences → `shared_preferences`.
- **Images :** `cached_network_image`. **Police :** Nunito Sans en assets locaux (`assets/fonts/`).
- **Lint :** `flutter_lints` (déjà configuré). `flutter analyze` doit être vierge avant de cocher une tâche.

### Design system (source : page Figma « Colors + Typography »)

- **Toujours utiliser les tokens sémantiques**, jamais les primitives ni des `Color(0x...)` en dur dans les widgets. Convention Figma : `[category]/[component]/[property]/[state]` → en Dart `AppColors.textPrimary`, `AppColors.buttonPrimaryBgHover`, `AppColors.inputBorderError`.
- Primitives (`core/theme/app_colors.dart`, section privée) : échelles `blue`, `pink`, `yellow`, `green`, `red`, `grey` de 50 à 900. Couleur de marque `blue-500 = #3585EB` ; accent `pink-500 = #FD72A1` ; gris chauds (`grey-50 = #FDFDFC`, `grey-900 = #292638`).
- Accent rose (tokens `textAccent` / `bgAccent*` / `borderAccent` sur mobile, `text-highlight` / `bg-highlight*` / `border-highlight` sur l'admin) : prix promo, onglet actif de la bottom nav, onglet actif de l'accueil, catégorie sélectionnée, étape courante du suivi, bandeau « Se connecter » du panier, valeurs des KPI et montants admin, carte « Revenue ». Le bleu reste la couleur d'action (boutons pilule `blue-500`, liens, focus).
- Sémantiques principaux : `text/primary=grey-900`, `text/secondary=grey-500`, `text/tertiary=grey-400`, `text/disabled=grey-300`, `text/inverse=grey-50`, `text/main=blue-500`, `text/success=green-700`, `text/warning=yellow-500`, `text/error=red-500` ; `bg/primary=grey-50`, `bg/secondary=grey-100`, `bg/tertiary=grey-200`, `bg/inverse=grey-900` ; alertes `{success,warning,error}` → bg `-50`, border/icon/text `-600`.
- Typographie : famille **Nunito Sans** (arabe : **Tajawal**), letter-spacing **-2 %**. Échelle Phone : Display 1/2/3 = 64/48/40, Header 1/2/3 = 28/24/18, Body 1/2 = 14/12, Captions = 10 ; graisses bold / medium / **light** (le « regular » du corps de texte est Nunito Sans Light dans le Figma) / regular (légendes) ; Black 900 pour les titres d'onboarding. Exposer via `AppTypography` et `Theme.of(context).textTheme`.
- Logo : mot-symbole « WLADI », icône seule et version arabe « ولادي » (composants Figma `Logo` 164:6948, `icon` 170:6688, `Arabic` 170:6690) → `AppLogo` (mobile, `assets/icons/logo*.svg`) et `components/shared/app-logo.tsx` (admin). Splash et icônes d'app : fond `blue-500`, icône blanche.
- Thème clair uniquement (pas de tokens dark dans le Figma).
- Avant de coder un écran : charger le skill `figma-design-to-code` puis `get_design_context` sur le node de l'écran (IDs dans `PROGRESS.md`), et implémenter avec les composants `shared/widgets/` existants plutôt que du code généré brut. Les component sets de la page `screens` (`Button`, `Input fields`, `Nav_bar`, `Product Card`, `Filters`, `cart cards`, `orderStatus`, `Notification card`, `Stats cards`, `Dashboard_*`…) sont la référence des widgets partagés.
- Pièges MCP Figma : (1) `get_metadata` **sans** `nodeId` ne liste que la première page → pour énumérer pages / écrans, charger le skill `figma-use` et exécuter `use_figma` avec `figma.root.children` puis `setCurrentPageAsync` ; (2) le plan **Starter** limite le nombre d'appels par période (≈ 15–20) — grouper les requêtes, préférer un `use_figma` qui extrait textes / variables en une fois à N `get_screenshot`, et télécharger les screenshots avec `curl` dès réception (URLs éphémères) ; (3) les variables `Colors-layer-02` ont un « Mode 2 » incohérent : n'utiliser que « Mode 1 ».
- Écarts connus entre variables Figma et écrans (Body 14/12 dans la doc vs styles de texte 16/14 ; texte des boutons secondaires `grey-500` dans le composant vs `blue-600` dans les variables) : **le code suit les écrans / composants** ; ne pas changer sans décision du designer (détails dans `PROGRESS.md`, Module 0). Depuis le rebranding Wladi (2026-11-11), les boutons primaires sont bleus (`blue-500`) sur les écrans comme dans les variables.

### Tests Flutter

- `test/features/<feature>/` miroir de `lib/`. Unit tests pour notifiers, repositories, mappers ; widget tests pour les écrans clés (`flutter_test` + `mocktail`).
- Commande : `cd ecomm && flutter test`.

## 6. Conventions Admin Next.js (`admin/`)

### Arborescence

```
admin/
  app/
    (auth)/login/page.tsx        # hors layout admin
    (admin)/layout.tsx           # sidebar + header, protégé
    (admin)/dashboard/page.tsx
    (admin)/catalogue/...        # page.tsx (liste), new/page.tsx, [id]/page.tsx
    (admin)/orders/...
    (admin)/confirmations/...
    (admin)/validations/...
    (admin)/notifications/...
    (admin)/settings/{general,delivery,payment,workflow,integrations}/page.tsx
    (admin)/profile/page.tsx
  components/
    ui/                          # shadcn/ui généré (ne pas éditer à la main sauf thème)
    layout/                      # Sidebar, Header, Breadcrumb, NotificationBell, UserMenu
    data-table/                  # DataTable, colonnes typées, pagination, sélection
    shared/                      # KpiCard, StatusBadge, ExportButton, ConfirmDialog, ...
  features/<module>/             # composants, hooks (useOrders, useProduct...), schémas zod, types API
  lib/                           # api.ts (client fetch typé), auth.ts, format.ts (prix DZD, dates), i18n
  middleware.ts                  # redirection vers /login si non authentifié
  messages/{fr,en}.json          # traductions
  tests/                         # vitest + testing-library ; e2e/ pour playwright
```

### Règles

- Next.js **App Router**, TypeScript `strict`, pas de `any`. Server Components par défaut ; `"use client"` uniquement pour l'interactivité (formulaires, tables, toggles).
- **Données :** TanStack Query pour tout appel API (clés de cache par module, invalidation après mutation). Pas de `fetch` direct dans les composants.
- **Formulaires :** `react-hook-form` + `zod` ; les `details` des erreurs `400 VALIDATION_ERROR` de l'API sont mappés sur les champs.
- **UI :** Tailwind v4 + shadcn/ui, thème clair uniquement, tokens du design system dans `app/globals.css` (`@theme`, pas de `tailwind.config.ts` en v4 ; mêmes noms sémantiques que le mobile : `text-primary`, `bg-secondary`, `bg-alert-success-bg`, … ; `bg/primary` s'écrit `bg-page` car `bg-primary` reste la couleur d'action shadcn). Police Nunito Sans (Tajawal pour l'arabe, via `next/font`), échelle typographique **Desktop** du Figma (`text-headline-3`, `text-body-2`, `text-label`…). Aucune couleur / taille en dur. Toute nouvelle taille de texte doit aussi être déclarée dans `lib/utils.ts` (`extendTailwindMerge`).
- **Desktop only :** conçu pour ≥ 1280 px ; pas de version mobile, mais rien ne doit casser (tables avec scroll horizontal).
- **Auth :** même JWT que le mobile, mais `POST /api/admin/auth/login` refuse les non-admins. Tokens en cookies httpOnly posés par les route handlers `app/api/auth/*` ; le navigateur appelle l'API uniquement via le proxy `app/api/proxy/[...path]` (`api.get("admin/…")` dans `lib/api.ts`), qui ajoute le Bearer et rafraîchit les jetons. `middleware.ts` protège tout sauf `/login`.
- **Tables :** un seul composant `DataTable` pour toutes les listes (catalogue, orders, validations, confirmations, templates). Pagination, tri, recherche et filtres passent par l'URL (`?page=&sort=&q=`) pour être partageables.
- **i18n :** FR par défaut, EN disponible (`next-intl`). Aucune chaîne en dur dans les composants.
- Maquettes de référence : `admin-app-images/` (et la page admin du Figma). Respecter la structure sidebar / header / cartes des captures.

### Tests admin

- `vitest` + `@testing-library/react` pour composants, hooks et schémas zod (API mockée avec `msw`) ; `playwright` pour les parcours critiques (login, création produit, confirmation d'une commande, validation d'un reçu).
- Commandes : `cd admin && npm test` (unit) et `cd admin && npm run test:e2e` (e2e, API de dev démarrée).

## 7. Conventions back-end (`backend/`)

### Arborescence

```
manage.py                   # commandes Django
config/
  settings.py               # configuration unique (lit .env), REST_FRAMEWORK, SIMPLE_JWT, CORS
  urls.py                   # routeur racine, monte chaque app sous /api/
  wsgi.py / asgi.py         # points d'entrée serveur
apps/
  core/                     # briques partagées : exceptions.py, pagination.py, permissions.py, models.py (TimeStampedModel, UUIDModel)
  <module>/
    models.py               # modèles ORM
    serializers.py          # validation des entrées + sérialisation des sorties
    services.py             # logique métier, transactions (@transaction.atomic)
    views.py                # ViewSets / APIViews : parse requête → service → réponse
    urls.py                 # routes de l'app
    admin.py                # exposition back-office
    migrations/             # migrations générées (jamais modifiées après merge)
tests/
  test_<module>.py          # pytest + pytest-django + APIClient
```

### Règles

- Python 3.12, Django 5.2, DRF. ORM Django par défaut ; si du SQL brut est indispensable, le paramétrer (`cursor.execute(sql, [params])`), **jamais** de concaténation de chaînes.
- Toute entrée (body, params, query) est validée par un **serializer DRF** avant d'atteindre un service. Erreur de validation → `400` avec `{ error: { code: 'VALIDATION_ERROR', message, details } }` (produit automatiquement par `apps.core.exceptions.api_exception_handler`).
- Format d'erreur unique : `{ error: { code, message, details? } }`. Codes HTTP : 400 validation, 401 non authentifié, 403 interdit, 404 introuvable, 409 conflit, 422 règle métier, 500 inattendu (jamais de stack trace en prod).
- Réponses de liste : `{ data: [...], meta: { page, limit, total } }`.
- Auth : JWT Bearer via `djangorestframework-simplejwt` (access 15 min, refresh 30 j avec rotation + blacklist). Permissions `IsAuthenticated` (défaut global) et `apps.core.permissions.IsAdmin` / `IsOwner`.
- Mots de passe hashés par Django (`set_password` / hashers PBKDF2 ou Argon2). Jamais de secrets en dur : tout passe par `.env` (modèle dans `.env.example`, à tenir à jour).
- Les opérations multi-tables (création de commande, fusion de panier) sont dans une **transaction** (`@transaction.atomic`).
- Montants stockés en `DecimalField(max_digits=12, decimal_places=2)` (ou entiers en centimes, choisir une fois et s'y tenir), jamais en `FloatField`.
- Routes préfixées `/api/`. Nommage REST au pluriel (`/api/products/<id>`). Pagination standard via `apps.core.pagination.StandardPagination`.
- Endpoints du back-office : `apps/<module>/admin_views.py` + `admin_urls.py` (montés sous `/api/admin/` dans `config/urls.py`), en héritant des classes de `apps/core/admin_api.py` (`IsAdmin` par défaut ; `manage.py check` échoue sinon, contrôle `core.E001`). Listes admin : `AdminListAPIView` (`?q=` recherche, `?sort=` tri, `?export=csv` avec `export_fields`). Toute action admin qui modifie des données appelle `apps.backoffice.services.log_admin_action()` ; les alertes de la cloche passent par `notify_admins()`.

### Tests back

- `pytest` + `pytest-django` + `APIClient` contre une base Postgres de test (`DATABASE_URL_TEST`), migrations appliquées automatiquement, chaque test dans une transaction annulée (`@pytest.mark.django_db`).
- Commande : `cd backend && .venv/bin/python -m pytest`.

## 8. Commandes utiles

```bash
# Infra
docker compose up -d db          # Postgres seul (port 5433)
docker compose up --build        # Postgres + API

# Back (venv : cd backend && uv venv --python 3.12 .venv)
cd backend && uv pip install --python .venv/bin/python -r requirements-dev.txt
cd backend && .venv/bin/python manage.py runserver 0.0.0.0:3000   # API en dev sur :3000
cd backend && .venv/bin/python manage.py makemigrations
cd backend && .venv/bin/python manage.py migrate
cd backend && .venv/bin/python manage.py createsuperuser          # accès /admin
cd backend && .venv/bin/python -m pytest

# Front
cd ecomm && flutter pub get
cd ecomm && dart run build_runner build -d
cd ecomm && flutter analyze
cd ecomm && flutter test
cd ecomm && flutter run --dart-define=API_BASE_URL=http://localhost:3000

# Admin (Next.js)
cd admin && npm install
cd admin && npm run dev            # http://localhost:3001 (NEXT_PUBLIC_API_BASE_URL=http://localhost:3000)
cd admin && npm run lint && npm run typecheck
cd admin && npm test
cd admin && npm run test:e2e
```

Sur émulateur Android, l'API locale est joignable via `http://10.0.2.2:3000`.

Déploiement du back sur le VPS (Docker + nginx + TLS, scripts `deploy/`) : voir `deploy/README.md` (`./deploy/deploy.sh` pousse le code du back et l'image de l'admin Next.js, construite en local avec Docker ; `lajouzi <cmd>` sur l'hôte). Admin en prod : `https://admin.lajouzi.149.202.4.0.sslip.io`.

## 9. Définition de « terminé » pour une tâche

Une tâche de `PROGRESS.md` peut être cochée quand :

1. le code est écrit et respecte les conventions ci-dessus ;
2. `flutter analyze` (mobile), `npm run lint && npm run typecheck` (admin) ou `python manage.py check` + le démarrage de l'API (back) ne produit aucune erreur ;
3. la fonctionnalité a été vérifiée manuellement ou par un test ;
4. `PROGRESS.md` est mis à jour dans le même commit / la même réponse.

Un **module** est ✅ quand toutes ses tâches sont cochées **et** que le sous-agent `test-writer` a écrit des tests qui passent (§3).

## 10. Ce qu'il ne faut pas faire

- Ne pas ajouter de dépendance Flutter, Python ou npm sans la justifier en une ligne dans la réponse (et la figer dans `requirements.txt` / `requirements-dev.txt` / `package.json`).
- Ne pas mettre de logique métier dans l'admin Next.js : toute règle (transitions de statut, calculs de totaux, validations) vit dans `services.py` côté Django ; l'admin affiche et appelle.
- Ne pas modifier une migration déjà appliquée : en créer une nouvelle.
- Ne pas contourner le design system avec des couleurs / tailles en dur.
- Ne pas laisser de `print` / `console.log` de debug (utiliser `logging` côté Python).
- Ne pas cocher ✅ sans tests (sauf exception explicite du prompt, §4, et alors ne pas cocher du tout).
