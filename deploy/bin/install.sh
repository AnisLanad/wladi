#!/usr/bin/env bash
# Installation / mise a jour idempotente de Lajouzi sur l'hote (Ubuntu 22.04+ / Debian 12+).
# Prerequis : ce dossier copie dans $APP_DIR (defaut /srv/lajouzi) avec backend/ a l'interieur.
# Premier lancement : SERVER_NAME=<domaine> ./bin/install.sh   (ensuite le domaine est lu dans .env)
#
# Etapes : paquets -> utilisateur systeme -> dossiers -> .env -> pare-feu -> nginx + certificat
#          -> hooks (renouvellement TLS, sauvegarde cron) -> conteneurs -> compte admin.
source "$(dirname "$(readlink -f "$0")")/lib.sh"
need_root
cd "$APP_DIR"

# --- 1. Paquets de l'hote --------------------------------------------------------
export DEBIAN_FRONTEND=noninteractive
missing=()
for pkg in nginx certbot curl rsync python3; do command -v "$pkg" >/dev/null 2>&1 || missing+=("$pkg"); done
if [ ${#missing[@]} -gt 0 ]; then
  log "installation des paquets : ${missing[*]}"
  apt-get update -qq && apt-get install -y -qq "${missing[@]}"
fi
if ! command -v docker >/dev/null 2>&1; then
  log "installation de Docker (script officiel)"
  curl -fsSL https://get.docker.com | sh
fi
docker compose version >/dev/null 2>&1 || die "le plugin 'docker compose' est absent."
if [ ! -f /etc/docker/daemon.json ]; then
  cat > /etc/docker/daemon.json <<'JSON'
{
  "log-driver": "json-file",
  "log-opts": { "max-size": "20m", "max-file": "5" },
  "live-restore": true,
  "no-new-privileges": true
}
JSON
  systemctl restart docker
fi
if ! command -v fail2ban-client >/dev/null 2>&1; then
  log "installation de fail2ban"
  apt-get install -y -qq fail2ban
fi
if [ ! -f /etc/fail2ban/jail.local ] && [ ! -f /etc/fail2ban/jail.d/lajouzi.local ]; then
  cat > /etc/fail2ban/jail.d/lajouzi.local <<'INI'
[DEFAULT]
backend = systemd
bantime  = 1h
findtime = 10m
maxretry = 5
ignoreip = 127.0.0.1/8 ::1

[sshd]
enabled = true
mode = aggressive

[nginx-limit-req]
enabled = true
logpath = /var/log/nginx/*error.log
maxretry = 20

[nginx-botsearch]
enabled = true
logpath = /var/log/nginx/*access.log
INI
  systemctl enable --now fail2ban && systemctl restart fail2ban
fi

# --- 2. Utilisateur systeme (proprietaire des fichiers media/static) --------------
if ! id "$APP_USER" >/dev/null 2>&1; then
  if ! getent passwd 1500 >/dev/null; then
    useradd --system --uid 1500 --user-group --shell /usr/sbin/nologin --home-dir "$APP_DIR" --no-create-home "$APP_USER"
  else
    useradd --system --user-group --shell /usr/sbin/nologin --home-dir "$APP_DIR" --no-create-home "$APP_USER"
  fi
  log "utilisateur $APP_USER cree (uid $(id -u "$APP_USER"))."
fi
APP_UID="$(id -u "$APP_USER")"; APP_GID="$(id -g "$APP_USER")"

# --- 3. Dossiers persistants -------------------------------------------------------
mkdir -p data/postgres media static backups secrets nginx /var/www/certbot
chown root:root "$APP_DIR" && chown -R root:root "$APP_DIR/backend" "$APP_DIR/bin" "$APP_DIR/nginx"
chown "$APP_USER:$APP_USER" media static secrets
chmod 755 media static && chmod 700 secrets data
chmod 750 backups

# --- 4. Fichier .env -----------------------------------------------------------------
if [ ! -f "$ENV_FILE" ]; then
  [ -n "${SERVER_NAME:-}" ] || die "premier lancement : indiquer le domaine, ex. SERVER_NAME=api.exemple.com ./bin/install.sh"
  cp .env.example "$ENV_FILE"
  chmod 600 "$ENV_FILE"
  pg_pass="$(openssl rand -hex 24)"
  envset DJANGO_SECRET_KEY "$(openssl rand -base64 48 | tr -d '\n=/+')"
  envset POSTGRES_PASSWORD "$pg_pass"
  envset DATABASE_URL "postgres://lajouzi:${pg_pass}@db:5432/lajouzi"
  envset INTEGRATIONS_ENCRYPTION_KEY "$(openssl rand -base64 32 | tr '+/' '-_')"
  envset SERVER_NAME "$SERVER_NAME"
  envset DJANGO_ALLOWED_HOSTS "$SERVER_NAME,127.0.0.1,localhost"
  envset CSRF_TRUSTED_ORIGINS "https://$SERVER_NAME"
  envset CERTBOT_EMAIL "${CERTBOT_EMAIL:-}"
  log ".env genere (secrets aleatoires) pour $SERVER_NAME."
fi
envset APP_UID "$APP_UID"
envset APP_GID "$APP_GID"
# Admin Next.js : domaine transmis par deploy.sh (deploy.env), port loopback libre sur l'hote.
[ -z "${ADMIN_SERVER_NAME:-}" ] || envset ADMIN_SERVER_NAME "$ADMIN_SERVER_NAME"
[ -n "$(envget ADMIN_PORT)" ] || envset ADMIN_PORT 8030
SERVER_NAME="$(envget SERVER_NAME)"; [ -n "$SERVER_NAME" ] || die "SERVER_NAME absent du .env"
BACKEND_PORT="$(envget BACKEND_PORT)"; BACKEND_PORT="${BACKEND_PORT:-8010}"
[ -n "$(envget BACKEND_PORT_B)" ] || envset BACKEND_PORT_B 8011
BACKEND_PORT_B="$(envget BACKEND_PORT_B)"
CERTBOT_EMAIL="$(envget CERTBOT_EMAIL)"

# --- 5. Pare-feu ---------------------------------------------------------------------
if command -v ufw >/dev/null 2>&1; then
  if ufw status | grep -q "Status: inactive"; then
    log "activation de ufw (22 limite, 80, 443)"
    ufw default deny incoming && ufw default allow outgoing
    ufw limit 22/tcp comment 'SSH (limite)'
    ufw allow 80/tcp comment 'HTTP' && ufw allow 443/tcp comment 'HTTPS'
    ufw --force enable
  else
    ufw status | grep -qE '^80/tcp' || ufw allow 80/tcp comment 'HTTP'
    ufw status | grep -qE '^443/tcp' || ufw allow 443/tcp comment 'HTTPS'
  fi
fi

# --- 6. nginx + certificats TLS ---------------------------------------------------
cert_dir="/etc/letsencrypt/live/$SERVER_NAME"
if [ ! -f "$cert_dir/fullchain.pem" ]; then
  log "pas encore de certificat pour $SERVER_NAME : configuration HTTP temporaire + certbot"
  render_template site.http.conf.template site.conf
  ln -sfn "$APP_DIR/nginx/site.conf" "$SITE_LINK"
  nginx_reload
  issue_cert "$SERVER_NAME" \
    || die "certbot a echoue : verifier que $SERVER_NAME pointe bien vers cette machine (port 80 ouvert)."
fi
# Site de l'API + site de l'admin (certificat demande au premier passage ; un echec ne bloque pas l'API).
render_nginx --issue-cert
log "nginx : site $SERVER_NAME -> 127.0.0.1:$BACKEND_PORT + 127.0.0.1:$BACKEND_PORT_B"
ADMIN_SERVER_NAME="$(envget ADMIN_SERVER_NAME)"
[ ! -L "$ADMIN_SITE_LINK" ] || log "nginx : site $ADMIN_SERVER_NAME -> 127.0.0.1:$(admin_port) (admin Next.js)"

# Recharge nginx apres chaque renouvellement de certificat (valable pour tous les sites de l'hote).
hook=/etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh
if [ ! -f "$hook" ]; then
  mkdir -p "$(dirname "$hook")"
  printf '#!/bin/sh\nnginx -t && systemctl reload nginx\n' > "$hook" && chmod +x "$hook"
fi

# --- 7. Sauvegarde quotidienne + commande globale --------------------------------
cat > /etc/cron.d/lajouzi-backup <<CRON
# Sauvegarde quotidienne de la base Lajouzi (dumps dans $APP_DIR/backups, 14 jours conserves)
30 3 * * * root $APP_DIR/bin/backup.sh >> $APP_DIR/backups/backup.log 2>&1
CRON
chmod 644 /etc/cron.d/lajouzi-backup
chmod +x "$APP_DIR"/bin/*.sh "$APP_DIR/bin/lajouzi"
ln -sfn "$APP_DIR/bin/lajouzi" /usr/local/bin/lajouzi

# --- 8. Conteneurs -----------------------------------------------------------------
"$APP_DIR/bin/lajouzi" update

# --- 9. Compte administrateur (une seule fois) -----------------------------------
if ! compose exec -T backend python manage.py shell -c "import sys; from django.contrib.auth import get_user_model as g; sys.exit(0 if g().objects.filter(is_superuser=True).exists() else 1)" >/dev/null 2>&1; then
  "$APP_DIR/bin/lajouzi" create-admin "admin@${SERVER_NAME}"
fi

log "termine. API : https://$SERVER_NAME/api/health   Django admin : https://$SERVER_NAME/admin/"
[ ! -L "$ADMIN_SITE_LINK" ] || log "admin Next.js : https://$ADMIN_SERVER_NAME/login"
