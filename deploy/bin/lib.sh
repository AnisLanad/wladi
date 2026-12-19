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
