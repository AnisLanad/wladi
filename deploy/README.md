# Déploiement de l'API et de l'admin Lajouzi / Wladi (VPS)

Ce dossier contient **tout** ce qu'il faut pour installer, exploiter et déplacer l'API Django et l'admin Next.js.
Il est copié tel quel dans `/srv/lajouzi` sur le serveur ; le code du back est copié dans `/srv/lajouzi/backend`.

| Élément | Valeur actuelle |
|---------|-----------------|
| Serveur | `vps9nk3q1.oct-xpd1.xyz` (IP `149.202.4.0`, Ubuntu 24.04, 3 vCPU / 6 Go) |
| URL de l'API | `https://lajouzi.149.202.4.0.sslip.io` (santé : `/api/health`, Django admin : `/admin/`) |
| URL de l'admin (Next.js) | `https://admin.lajouzi.149.202.4.0.sslip.io` (`ADMIN_SERVER_NAME`, port local `ADMIN_PORT=8030`) |
| Dossier sur l'hôte | `/srv/lajouzi` |
| Accès SSH | `ssh -i ~/.ssh/id_ed25519_lajouzi root@vps9nk3q1.oct-xpd1.xyz` (clé uniquement, pas de mot de passe) |
| Identifiants admin | sur l'hôte : `/srv/lajouzi/.admin-credentials` |

> `*.sslip.io` est un DNS public gratuit : `lajouzi.149.202.4.0.sslip.io` pointe automatiquement vers `149.202.4.0`.
> Pratique tant qu'il n'y a pas de vrai domaine ; pour la prod, voir « Changer de domaine ».

## 1. Architecture

```
Internet ──443/TLS──▶ nginx (hôte, /etc/nginx/sites-enabled/zz-lajouzi)
                        │  /static/ et /media/  → lus directement sur le disque (/srv/lajouzi/static, /media)
                        │  /api/, /admin/       → limite de débit par IP, puis proxy (répartition + bascule)
                        ▼
              127.0.0.1:8010  et  127.0.0.1:8011   (seuls ports exposés par la pile, uniquement en local)
                        │
   ┌────────────────────┴───────────────── réseau Docker « lajouzi_internal » (privé) ─────┐
   │  backend    gunicorn 2 workers × 8 threads, utilisateur non-root, image lajouzi-backend:prod │
   │  backend-b  instance identique : redémarrage en cascade = aucune coupure lors des déploiements │
   │  scheduler  même image, un seul processus Django (`run_scheduler`) qui boucle toutes les 60 s │
   │  tryon-worker même image, génère les rendus d'essayage IA (OpenRouter) en file d'attente     │
   │  db         Postgres 17 (données : /srv/lajouzi/data/postgres)                                │
   │  redis      cache partagé (throttling DRF, jetons FCM, tarifs Yalidine)                      │
   └───────────────────────────────────────────────────────────────────────────────────────────────┘
```

Arborescence sur l'hôte :

```
/srv/lajouzi/
  backend/            code Django (rsync depuis le repo, sans .venv / media / tests)
  docker-compose.yml  la pile (db, redis, backend, scheduler, tryon-worker, admin)
  .env                secrets et réglages (généré à l'installation, jamais versionné, chmod 600)
  .admin-credentials  email / mot de passe du super-admin créé à l'installation
  nginx/              site.conf.template → site.conf, admin.conf.template → admin.conf (rendus), proxy.conf
  bin/                lajouzi (CLI), install.sh, backup.sh, restore.sh, lib.sh
  data/postgres/      base de données           ┐
  media/              fichiers envoyés          │ à copier pour migrer
  static/             collectstatic (nginx)     │ (static se régénère tout seul)
  backups/            dumps quotidiens (03h30)  │
  secrets/            fichiers sensibles montés en lecture seule dans le conteneur (ex. compte FCM)  ┘
```

Liens hors du dossier (recréés par `install.sh`) : `/etc/nginx/sites-enabled/zz-lajouzi` → `nginx/site.conf`,
`/usr/local/bin/lajouzi` → `bin/lajouzi`, `/etc/cron.d/lajouzi-backup`, `/etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh`,
certificat dans `/etc/letsencrypt/live/<SERVER_NAME>/`.

### Admin Next.js

```
Navigateur ──443/TLS──▶ nginx (zz-lajouzi-admin) ──▶ 127.0.0.1:8030  admin (Next.js standalone, image lajouzi-admin:prod)
                                                          │ appels serveur vers https://<SERVER_NAME>, résolu en 127.0.0.1
                                                          ▼
                                                     nginx (site de l'API) ──▶ backend / backend-b
```

- **Image construite sur le poste de travail**, pas sur le VPS : `npm ci` + `next build` satureraient cette machine partagée. `deploy.sh`
  la construit en linux/amd64 et l'envoie (`docker save` → `docker load`), seulement si le code de `admin/` ou l'URL de l'API a changé
  (étiquette `lajouzi.admin.hash`). Docker doit donc tourner sur le Mac ; sinon l'admin est laissé tel quel et le backend est déployé quand même.
- L'URL de l'API est figée dans l'image au build (`NEXT_PUBLIC_API_BASE_URL`) : changer de domaine = relancer `deploy.sh`.
- Le conteneur utilise le réseau de l'hôte mais n'écoute que sur `127.0.0.1`. Ses appels à l'API arrivent sur nginx depuis `127.0.0.1`,
  exempté des limites par IP ; chaque utilisateur de l'admin est limité sur son IP réelle par `nginx/admin.conf`.
- Un problème d'admin (image, certificat, démarrage) n'interrompt jamais la mise à jour du backend : il est signalé dans la sortie.
- Aucun secret dans l'image ni dans le conteneur ; `CORS_ORIGIN` n'a pas à contenir l'admin (le navigateur n'appelle jamais l'API directement).

### Cohabitation avec les autres applications de l'hôte

Le VPS héberge aussi (constaté le 2026-12-19) la pile Docker « yalivri » (`/srv/yalivri`, ports locaux `8020` / `8021`) et les apps pm2
de « zidny » (`3000`, `3001`, `4001`, site nginx `zidny`). L'ancienne API « rigelny » (port `8000`) n'y est plus.
Vérifier les ports pris avec `ss -ltn` avant d'en choisir un.
Rien de tout cela n'est modifié. Règles pour que ça reste vrai :

- Lajouzi n'écoute que sur `127.0.0.1:8010` / `8011` (`BACKEND_PORT`, `BACKEND_PORT_B`) et `127.0.0.1:8030` (`ADMIN_PORT`), dans son propre projet compose (`lajouzi-*`). Les ports `8020` / `8021` sont pris par yalivri.
- Le VPS est vite saturé par les constructions d'images : `lajouzi update` ne construit l'image du backend qu'une fois (les 4 services la partagent).
- Les zones nginx sont préfixées `lajouzi_` (l'espace de noms est partagé entre sites) et le site s'appelle `zz-lajouzi`
  pour passer **après** les sites existants : le serveur nginx « par défaut » de l'hôte reste celui qui l'était.
- fail2ban et ufw existants sont réutilisés (les jails nginx lisent déjà `/var/log/nginx/*error.log`, donc `lajouzi.error.log` est couvert).

## 2. Sécurité mise en place

- TLS Let's Encrypt (ECDSA), TLS 1.2/1.3 seulement, HSTS, HTTP → HTTPS, en-têtes `X-Frame-Options`, `nosniff`, `Referrer-Policy`, `Permissions-Policy`.
- Limitation de débit nginx par IP : 30 req/s sur `/api/`, 5 req/s sur les routes d'authentification, 40 connexions max ; en plus du throttling DRF (10 logins / min, partagé entre workers grâce à Redis).
- Postgres et Redis **injoignables depuis l'extérieur** (pas de port publié) ; gunicorn seulement sur le loopback.
- Conteneurs : utilisateur non-root (`lajouzi`, uid 1500), `cap_drop: ALL`, `no-new-privileges`, `/tmp` en tmpfs, limites mémoire, logs plafonnés.
- Secrets aléatoires générés à l'installation (`DJANGO_SECRET_KEY`, mot de passe Postgres, clé Fernet des intégrations) ; `.env` en `chmod 600`.
- `DEBUG=false`, `ALLOWED_HOSTS` restreint au domaine, `CSRF_TRUSTED_ORIGINS`, cookies `Secure`, `X-Forwarded-Proto` honoré.
- SSH root par clé uniquement (`PasswordAuthentication no`), ufw (22 limité, 80, 443), fail2ban (sshd + nginx).
- Sauvegarde Postgres chaque nuit à 03h30 dans `backups/` (14 jours conservés).

## 3. Performance

- nginx sert `/static/` et `/media/` directement (cache navigateur 30 j / 7 j, `open_file_cache`), gzip sur le JSON, HTTP/2, keepalive vers gunicorn.
- **Deux instances gunicorn** (`backend` :8010, `backend-b` :8011) derrière l'upstream nginx : la charge est répartie et, si l'une ne répond pas (redémarrage), la requête est rejouée sur l'autre (`proxy_next_upstream`, GET uniquement pour les méthodes non idempotentes déjà envoyées). `lajouzi update` / `lajouzi restart` redémarrent les instances **l'une après l'autre** : plus aucune coupure lors d'un déploiement.
- Migrations et `collectstatic` sont exécutés **une seule fois** par `lajouzi update` (conteneur éphémère) et non plus au démarrage de chaque instance (`MIGRATE_ON_START=0`) : une instance sert dès ~2 s après son lancement.
- gunicorn `gthread` 2 workers × 8 threads par instance, `--preload`, recyclage toutes les ~2000 requêtes, `--keep-alive 75` (> `keepalive_timeout 60s` de l'upstream nginx : nginx ne réutilise jamais une connexion déjà fermée par gunicorn). Journal d'accès avec la durée de chaque requête en ms (`lajouzi logs backend`). Réglable via `GUNICORN_WORKERS` / `GUNICORN_THREADS` dans `.env` puis `lajouzi restart`.
- Connexions Postgres persistantes (`DB_CONN_MAX_AGE=300`) et Postgres 17 paramétré pour ~1 Go (`shared_buffers=384MB`, `effective_cache_size=1GB`, `random_page_cost=1.1` pour SSD, `max_connections=100`, requêtes > 250 ms journalisées dans `lajouzi logs db`).
- Scheduler : un seul processus Django (`manage.py run_scheduler`) au lieu de 7 démarrages de `manage.py` par minute (≈ 20 % d'un cœur économisé en continu).
- Redis (128 Mo, `allkeys-lru`) comme cache Django partagé entre les workers.
- Image Docker multi-étapes (389 Mo, sans compilateur), `.dockerignore` strict.

## 4. Déployer une mise à jour du code

Depuis le Mac, à la racine du repo :

```bash
./deploy/deploy.sh              # rsync backend/ + deploy/, image de l'admin si elle a changé, puis install.sh (idempotent) sur l'hôte
./deploy/deploy.sh --dry-run    # voir ce qui serait copié
```

Ce que fait `deploy.sh` : copie du code, puis `lajouzi update` sur l'hôte : reconstruction de l'image, `migrate` + `collectstatic`
dans un conteneur éphémère, redémarrage en cascade de `backend-b` puis `backend` (attente de `/api/health` entre les deux, l'API
reste disponible), mise à jour du scheduler, puis de l'admin (coupure de 1 à 2 s de l'admin seul), nettoyage des vieilles images. Les données (`data/`, `media/`, `.env`) ne sont jamais touchées.
La cible est décrite dans `deploy/deploy.env` (hôte, clé SSH, domaine) : **aucun secret** dedans.

## 5. Commandes utiles sur l'hôte (`lajouzi …`)

```bash
lajouzi status                 # conteneurs + réponse de /api/health des deux instances
lajouzi health                 # test en HTTPS via le domaine public
lajouzi logs                   # tous les logs en direct (ou : lajouzi logs backend | backend-b | scheduler | tryon-worker | admin | db | redis)
lajouzi update                 # reconstruire l'image, migrer, redémarrer en cascade (après un rsync manuel du code)
lajouzi restart [service]      # sans argument : cascade sans coupure ; avec : redémarre ce service (scheduler, redis…)
lajouzi stop / lajouzi start
lajouzi manage <args>          # ex. lajouzi manage migrate, lajouzi manage showmigrations
lajouzi manage seed_demo       # jeu de donnees de demo (catalogue Figma, clients, commandes) ; idempotent, --purge pour repartir de zero
lajouzi shell                  # shell Django
lajouzi dbshell                # psql
lajouzi create-admin email@x   # créer / réinitialiser un super-admin (mot de passe généré, écrit dans .admin-credentials)
lajouzi backup [--media]       # dump Postgres (+ archive media) dans backups/
lajouzi restore backups/db-….dump   # ÉCRASE la base avec ce dump
lajouzi nginx                  # regénérer la config nginx depuis .env et recharger
lajouzi install                # relancer l'installation complète (idempotente)
lajouzi env                    # voir la config sans les secrets
```

Autres commandes du système :

```bash
nginx -t && systemctl reload nginx      # tester / recharger nginx
tail -f /var/log/nginx/lajouzi.access.log /var/log/nginx/lajouzi.error.log
certbot certificates                    # état des certificats (renouvellement automatique par certbot.timer)
certbot renew --dry-run                 # simuler un renouvellement
ufw status ; fail2ban-client status nginx-limit-req
docker stats --no-stream                # consommation CPU / RAM des conteneurs
nano /srv/lajouzi/.env && lajouzi restart   # changer un réglage
```

## 6. Migrer vers un nouveau VPS

Objectif : tout est dans `/srv/lajouzi` + un certificat. Procédure (prévoir 15 min, coupure ≈ la durée de la copie finale).

1. **Nouveau serveur** : Ubuntu 22.04/24.04 ou Debian 12, accès SSH root par clé
   (`ssh-copy-id -i ~/.ssh/id_ed25519_lajouzi.pub root@NOUVEAU`). Rien d'autre à installer : `install.sh` pose Docker, nginx, certbot, fail2ban, ufw.
2. **DNS** : faire pointer le domaine vers la nouvelle IP (avec sslip.io, le nom change : `lajouzi.<NOUVELLE-IP>.sslip.io`).
3. **Sur l'ancien serveur** : geler et sauvegarder.
   ```bash
   lajouzi backup --media          # dump frais + archive media
   lajouzi stop                    # plus d'écritures
   ```
4. **Copier les données** (depuis le Mac, ou de serveur à serveur) :
   ```bash
   ssh root@ANCIEN "tar -C /srv/lajouzi -czf - .env data media secrets backups" | ssh root@NOUVEAU "mkdir -p /srv/lajouzi && tar -C /srv/lajouzi -xzf -"
   ```
   Alternative sans copier `data/` (plus lent au démarrage, mais indépendant de la version Postgres) : copier seulement `.env`, `media/`, `secrets/` et le dernier `backups/db-*.dump`, puis `lajouzi restore` à l'étape 6.
5. **Pointer le repo vers le nouveau serveur** : dans `deploy/deploy.env`, changer `DEPLOY_HOST` (et `SERVER_NAME` si le domaine change).
   Si le domaine change, corriger aussi sur le nouveau serveur `/srv/lajouzi/.env` : `SERVER_NAME`, `DJANGO_ALLOWED_HOSTS`, `CSRF_TRUSTED_ORIGINS`.
6. **Déployer** : `./deploy/deploy.sh` → installe l'hôte, obtient le certificat, démarre la pile sur les données copiées.
   Si vous avez choisi l'alternative « dump » : `ssh root@NOUVEAU lajouzi restore /srv/lajouzi/backups/db-XXXX.dump`.
7. **Vérifier** : `curl https://<domaine>/api/health`, connexion admin, une image de `/media/`.
8. Mettre à jour `README.md` (tableau du haut) et éteindre l'ancien serveur.

Le `.env` étant copié, tous les secrets (clé Django, clé Fernet des intégrations, JWT) restent identiques : les jetons des utilisateurs et les clés API chiffrées en base restent valides.

## 7. Changer de domaine (passer de sslip.io à un vrai domaine)

1. Créer un enregistrement DNS `A` (ex. `api.lajouzi.dz → 149.202.4.0`) et attendre la propagation.
2. Sur l'hôte, dans `/srv/lajouzi/.env` : `SERVER_NAME=api.lajouzi.dz`, `DJANGO_ALLOWED_HOSTS=api.lajouzi.dz,127.0.0.1,localhost`, `CSRF_TRUSTED_ORIGINS=https://api.lajouzi.dz`.
3. `lajouzi install` (obtient le nouveau certificat, regénère nginx, redémarre le backend).
4. Dans le repo : `SERVER_NAME` (et `ADMIN_SERVER_NAME` si l'admin change aussi de domaine) dans `deploy/deploy.env`, `API_BASE_URL` de l'app mobile, puis `./deploy/deploy.sh` (reconstruit l'admin avec la nouvelle URL).

## 8. Avant la vraie mise en production

- [ ] Vrai domaine (§7) plutôt que sslip.io.
- [ ] Emails : connecter le serveur SMTP dans l'admin (Paramètres › Intégrations › Email (SMTP)) ; sans cela les emails (codes de vérification…) sont seulement écrits dans les logs du backend.
- [ ] Copier régulièrement `backups/` hors du serveur (ex. `rsync` vers le Mac ou un stockage S3 ; `AWS_*` dans `.env` permet aussi de mettre les médias sur S3).
- [ ] Compte de service FCM (push) : déposer le JSON dans `secrets/` et le référencer dans l'admin.
- [ ] Changer le mot de passe root du VPS (il a circulé en clair) — il ne sert pas au SSH, mais reste valable en console.

## 9. Dépannage

| Symptôme | Où regarder |
|----------|-------------|
| 502 depuis nginx | `lajouzi status` (les deux instances), `lajouzi logs backend` / `backend-b` (les deux tombées en même temps ?) |
| 502 sur l'admin | `lajouzi status`, `lajouzi logs admin` ; image absente → relancer `./deploy/deploy.sh` depuis le Mac (Docker démarré) |
| 503 sur `/api/` | limite de débit nginx atteinte (`lajouzi.error.log`) ; 429 = throttling DRF |
| 400 « DisallowedHost » | `DJANGO_ALLOWED_HOSTS` dans `.env` ne contient pas le domaine → corriger puis `lajouzi restart backend` |
| Image cassée après un déploiement | `lajouzi logs backend`, puis `git checkout` du commit précédent et `./deploy/deploy.sh` |
| Certificat expiré | `certbot renew` puis `systemctl reload nginx` (`certbot.timer` doit être actif : `systemctl status certbot.timer`) |
| Requête lente signalée | `lajouzi logs backend backend-b \| grep -E '[0-9]{4,}ms'` (durée en ms dans le journal gunicorn), `lajouzi logs db` (requêtes SQL > 250 ms) |
| Disque plein | `docker system df`, `docker image prune -a`, vieux `backups/` |
| Restaurer la veille | `lajouzi restore backups/db-<date>.dump` |
