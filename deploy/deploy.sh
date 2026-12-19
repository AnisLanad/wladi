#!/usr/bin/env bash
# Deploiement depuis le poste de travail : rsync du code + install/mise a jour sur l'hote.
#   ./deploy/deploy.sh            deploiement complet (code + install idempotente + redemarrage)
#   ./deploy/deploy.sh --dry-run  affiche ce qui serait copie
# Admin Next.js (si ADMIN_SERVER_NAME est defini dans deploy.env) : image linux/amd64 construite ici
# avec Docker puis envoyee a l'hote, uniquement si le code de admin/ a change.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
set -a; source deploy/deploy.env; set +a
DEPLOY_SSH_KEY="${DEPLOY_SSH_KEY/#\$HOME/$HOME}"
target="$DEPLOY_USER@$DEPLOY_HOST"
# Une seule connexion SSH partagee par toutes les etapes : le pare-feu de l'hote (ufw limit)
# refuse les connexions trop rapprochees.
ssh_cmd="ssh -i $DEPLOY_SSH_KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o ControlMaster=auto -o ControlPath=$HOME/.ssh/cm-lajouzi-%C -o ControlPersist=120"
trap '$ssh_cmd -O exit "$target" >/dev/null 2>&1 || true' EXIT
dry=""; [ "${1:-}" = "--dry-run" ] && dry="--dry-run -v"
ADMIN_SERVER_NAME="${ADMIN_SERVER_NAME:-}"
admin_api="https://$SERVER_NAME"

# Empreinte du code de l'admin (fichiers suivis + nouveaux, hors tests) et de l'URL de l'API.
admin_hash() {
  (cd admin && {
    echo "$admin_api"
    git ls-files -co --exclude-standard -- . ':!:tests' ':!:e2e' | sort | while IFS= read -r f; do
      if [ -f "$f" ]; then shasum -a 256 "$f"; fi
    done
  } | shasum -a 256 | cut -c1-16)
}

deploy_admin_image() {
  [ -n "$ADMIN_SERVER_NAME" ] || return 0
  echo "==> admin Next.js (image construite sur ce poste)"
  if ! docker info >/dev/null 2>&1; then
    echo "!! Docker n'est pas demarre sur ce poste : admin non mis a jour (le backend l'est)." >&2
    return 0
  fi
  local hash remote
  hash="$(admin_hash)"
  remote="$($ssh_cmd "$target" "docker image inspect -f '{{index .Config.Labels \"lajouzi.admin.hash\"}}' lajouzi-admin:prod 2>/dev/null" || true)"
  if [ "$remote" = "$hash" ]; then
    echo "    image deja a jour sur l'hote ($hash)"
    return 0
  fi
  docker build --platform linux/amd64 --provenance=false \
    --build-arg NEXT_PUBLIC_API_BASE_URL="$admin_api" --label "lajouzi.admin.hash=$hash" \
    -t lajouzi-admin:prod admin/ || return 1
  echo "    envoi de l'image ($hash)"
  docker save --platform linux/amd64 lajouzi-admin:prod | gzip -1 | $ssh_cmd "$target" "gunzip | docker load" || return 1
}

echo "==> cible : $target:$APP_DIR   (domaine : $SERVER_NAME${ADMIN_SERVER_NAME:+ ; admin : $ADMIN_SERVER_NAME})"
$ssh_cmd "$target" "mkdir -p $APP_DIR/backend"
echo "==> code backend"
rsync -az --no-owner --no-group --delete $dry --exclude-from=deploy/rsync-exclude.txt -e "$ssh_cmd" backend/ "$target:$APP_DIR/backend/"
echo "==> fichiers de deploiement (compose, nginx, scripts)"
rsync -az --no-owner --no-group $dry --exclude deploy.sh --exclude deploy.env --exclude rsync-exclude.txt --exclude .gitignore \
  -e "$ssh_cmd" deploy/ "$target:$APP_DIR/"
[ -z "$dry" ] || exit 0
# Un echec cote admin ne bloque jamais le deploiement du backend.
deploy_admin_image || echo "!! admin : construction ou envoi de l'image en echec, admin non mis a jour." >&2
echo "==> installation / mise a jour sur l'hote"
$ssh_cmd "$target" "chmod +x $APP_DIR/bin/*; SERVER_NAME='$SERVER_NAME' ADMIN_SERVER_NAME='$ADMIN_SERVER_NAME' CERTBOT_EMAIL='${CERTBOT_EMAIL:-}' $APP_DIR/bin/install.sh"
echo "==> verification"
curl -fsS "https://$SERVER_NAME/api/health" && echo
if [ -n "$ADMIN_SERVER_NAME" ]; then
  code="$(curl -sS -o /dev/null -w '%{http_code}' "https://$ADMIN_SERVER_NAME/login" || true)"
  echo "admin https://$ADMIN_SERVER_NAME/login -> $code"
  # Sans session, /dashboard doit rediriger vers le domaine public (jamais vers localhost).
  echo "admin /dashboard -> $(curl -sS -o /dev/null -w '%{http_code} %{redirect_url}' "https://$ADMIN_SERVER_NAME/dashboard" || true)"
fi
