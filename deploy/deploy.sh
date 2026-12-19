#!/usr/bin/env bash
# Deploiement depuis le poste de travail : rsync du code + install/mise a jour sur l'hote.
#   ./deploy/deploy.sh            deploiement complet (code + install idempotente + redemarrage)
#   ./deploy/deploy.sh --dry-run  affiche ce qui serait copie
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
set -a; source deploy/deploy.env; set +a
DEPLOY_SSH_KEY="${DEPLOY_SSH_KEY/#\$HOME/$HOME}"
target="$DEPLOY_USER@$DEPLOY_HOST"
ssh_cmd="ssh -i $DEPLOY_SSH_KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"
dry=""; [ "${1:-}" = "--dry-run" ] && dry="--dry-run -v"

echo "==> cible : $target:$APP_DIR   (domaine : $SERVER_NAME)"
$ssh_cmd "$target" "mkdir -p $APP_DIR/backend"
echo "==> code backend"
rsync -az --no-owner --no-group --delete $dry --exclude-from=deploy/rsync-exclude.txt -e "$ssh_cmd" backend/ "$target:$APP_DIR/backend/"
echo "==> fichiers de deploiement (compose, nginx, scripts)"
rsync -az --no-owner --no-group $dry --exclude deploy.sh --exclude deploy.env --exclude rsync-exclude.txt --exclude .gitignore \
  -e "$ssh_cmd" deploy/ "$target:$APP_DIR/"
[ -z "$dry" ] || exit 0
echo "==> installation / mise a jour sur l'hote"
$ssh_cmd "$target" "chmod +x $APP_DIR/bin/*; SERVER_NAME='$SERVER_NAME' CERTBOT_EMAIL='${CERTBOT_EMAIL:-}' $APP_DIR/bin/install.sh"
echo "==> verification"
curl -fsS "https://$SERVER_NAME/api/health" && echo
