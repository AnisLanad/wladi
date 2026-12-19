#!/usr/bin/env bash
# Fonctions communes aux scripts de /srv/lajouzi/bin (source par install.sh, lajouzi, backup.sh, restore.sh).
set -euo pipefail

APP_DIR="${APP_DIR:-$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)}"
ENV_FILE="$APP_DIR/.env"
APP_USER="${APP_USER:-lajouzi}"
SITE_LINK="/etc/nginx/sites-enabled/zz-lajouzi"   # prefixe zz- : le site deja present sur l'hote reste le serveur par defaut

log()  { printf '\033[1;34m[lajouzi]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[lajouzi] %s\033[0m\n' "$*" >&2; }
die()  { printf '\033[1;31m[lajouzi] %s\033[0m\n' "$*" >&2; exit 1; }

# Lit une cle du .env sans le "sourcer" (les valeurs peuvent contenir < > espaces).
envget() { grep -E "^$1=" "$ENV_FILE" 2>/dev/null | head -1 | cut -d= -f2- || true; }
# Remplace (ou ajoute) une cle dans le .env.
envset() {
  local key="$1" value="$2"
  if grep -qE "^$key=" "$ENV_FILE"; then
    python3 - "$ENV_FILE" "$key" "$value" <<'PY'
import sys, pathlib
p, key, value = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3]
p.write_text("".join(f"{key}={value}\n" if l.startswith(f"{key}=") else l for l in p.read_text().splitlines(True)))
PY
  else
    printf '%s=%s\n' "$key" "$value" >> "$ENV_FILE"
  fi
}

compose() { docker compose --project-directory "$APP_DIR" -f "$APP_DIR/docker-compose.yml" "$@"; }

need_root() { [ "$(id -u)" -eq 0 ] || die "a lancer en root (sudo)."; }

wait_healthy() {
  local port="${1:-$(envget BACKEND_PORT)}"; port="${port:-8010}"
  local i
  for i in $(seq 1 60); do
    if curl -fsS "http://127.0.0.1:${port}/api/health" >/dev/null 2>&1; then
      log "API en bonne sante sur 127.0.0.1:${port}."
      return 0
    fi
    sleep 2
  done
  warn "l'API ne repond pas apres 120 s. Logs : lajouzi logs backend"
  return 1
}

backend_ports() { local a b; a="$(envget BACKEND_PORT)"; b="$(envget BACKEND_PORT_B)"; echo "${a:-8010} ${b:-8011}"; }

# Admin Next.js (service `admin`) : domaine (vide = pas d'admin heberge) et port loopback.
ADMIN_SITE_LINK="/etc/nginx/sites-enabled/zz-lajouzi-admin"
admin_port() { local p; p="$(envget ADMIN_PORT)"; echo "${p:-8030}"; }
admin_enabled() { [ -n "$(envget ADMIN_SERVER_NAME)" ]; }

# Tous les services sauf l'admin (gere a part : son image vient du poste de travail).
backend_services() { compose config --services | grep -vx admin; }

wait_admin() {
  local i port; port="$(admin_port)"
  for i in $(seq 1 30); do
    if curl -fsS -o /dev/null "http://127.0.0.1:${port}/login" 2>/dev/null; then
      log "admin en ligne sur 127.0.0.1:${port}."
      return 0
    fi
    sleep 2
  done
  return 1
}

# Demarre / met a jour l'admin si son domaine est configure. Jamais fatal : le backend est deja a jour.
update_admin() {
  admin_enabled || return 0
  if ! docker image inspect lajouzi-admin:prod >/dev/null 2>&1; then
    warn "image lajouzi-admin:prod absente (envoyee par deploy/deploy.sh depuis le poste de travail) : admin non demarre."
    return 0
  fi
  log "admin Next.js : demarrage / mise a jour"
  if compose up -d admin && wait_admin; then return 0; fi
  warn "l'admin ne repond pas sur 127.0.0.1:$(admin_port) : lajouzi logs admin"
}

# Rend un template nginx de nginx/ avec les valeurs du .env.
render_template() {
  local src="$1" dst="$2" port port_b
  read -r port port_b <<<"$(backend_ports)"
  sed -e "s|__SERVER_NAME__|$(envget SERVER_NAME)|g" -e "s|__APP_DIR__|$APP_DIR|g" \
      -e "s|__BACKEND_PORT__|$port|g" -e "s|__BACKEND_PORT_B__|$port_b|g" \
      -e "s|__ADMIN_SERVER_NAME__|$(envget ADMIN_SERVER_NAME)|g" -e "s|__ADMIN_PORT__|$(admin_port)|g" \
      "$APP_DIR/nginx/$src" > "$APP_DIR/nginx/$dst"
}

# Teste la configuration nginx de tout l'hote puis recharge. En cas d'echec, retire le site
# admin (seul fichier susceptible de citer un certificat absent) pour ne jamais laisser l'hote
# (sites partages avec d'autres applications) avec une configuration invalide.
nginx_reload() {
  if nginx -t 2>/dev/null; then systemctl reload nginx; return 0; fi
  warn "nginx -t echoue :"; nginx -t || true
  if [ -L "$ADMIN_SITE_LINK" ]; then
    rm -f "$ADMIN_SITE_LINK"
    warn "site admin retire ; nouvel essai"
    nginx -t && systemctl reload nginx && return 0
  fi
  die "configuration nginx invalide : corriger puis 'lajouzi nginx'"
}

# Demande un certificat Let's Encrypt pour un domaine (adresse de contact facultative).
issue_cert() {
  local domain="$1" email; email="$(envget CERTBOT_EMAIL)"
  local contact=(--register-unsafely-without-email); [ -z "$email" ] || contact=(-m "$email")
  certbot certonly --webroot -w /var/www/certbot -d "$domain" --non-interactive --agree-tos --key-type ecdsa "${contact[@]}"
}

# Rend et active les sites nginx (API, puis admin si son domaine et son certificat existent).
# Premier passage pour l'admin : bloc HTTP seul + certbot (un echec n'empeche pas le reste).
render_nginx() {
  render_template site.conf.template site.conf
  ln -sfn "$APP_DIR/nginx/site.conf" "$SITE_LINK"
  local admin_sn; admin_sn="$(envget ADMIN_SERVER_NAME)"
  if [ -z "$admin_sn" ]; then
    rm -f "$ADMIN_SITE_LINK"
  elif [ -f "/etc/letsencrypt/live/$admin_sn/fullchain.pem" ]; then
    render_template admin.conf.template admin.conf
    ln -sfn "$APP_DIR/nginx/admin.conf" "$ADMIN_SITE_LINK"
  elif [ "${1:-}" = "--issue-cert" ]; then
    log "pas encore de certificat pour $admin_sn : configuration HTTP temporaire + certbot"
    render_template admin.http.conf.template admin.conf
    ln -sfn "$APP_DIR/nginx/admin.conf" "$ADMIN_SITE_LINK"
    nginx_reload
    if issue_cert "$admin_sn"; then
      render_template admin.conf.template admin.conf
    else
      warn "certbot a echoue pour $admin_sn (admin non publie, l'API n'est pas concernee)."
      rm -f "$ADMIN_SITE_LINK"
    fi
  else
    warn "pas de certificat pour $admin_sn : lancer 'lajouzi install' pour l'obtenir."
    rm -f "$ADMIN_SITE_LINK"
  fi
  nginx_reload
}

# Redemarre les deux instances gunicorn l'une apres l'autre : nginx bascule sur celle qui
# reste en ligne (proxy_next_upstream), l'API ne cesse jamais de repondre.
rolling_restart() {
  local ports; read -r port_a port_b <<<"$(backend_ports)"
  local pair
  for pair in "backend-b:$port_b" "backend:$port_a"; do
    local svc="${pair%%:*}" port="${pair##*:}"
    log "redemarrage de $svc (l'autre instance continue de servir)"
    compose up -d --no-deps --force-recreate "$svc"
    wait_healthy "$port" || die "$svc ne repond pas : lajouzi logs $svc"
  done
}
