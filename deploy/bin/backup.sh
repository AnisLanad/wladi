#!/usr/bin/env bash
# Sauvegarde : dump Postgres (format custom, compresse) dans backups/, 14 jours conserves.
# Option --media : ajoute une archive tar.gz du dossier media/.
source "$(dirname "$(readlink -f "$0")")/lib.sh"
stamp="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$APP_DIR/backups"
out="$APP_DIR/backups/db-$stamp.dump"
compose exec -T db pg_dump -U "$(envget POSTGRES_USER)" -Fc -Z 6 "$(envget POSTGRES_DB)" > "$out"
chmod 600 "$out"
log "base sauvegardee : $out ($(du -h "$out" | cut -f1))"
if [ "${1:-}" = "--media" ]; then
  tar -czf "$APP_DIR/backups/media-$stamp.tar.gz" -C "$APP_DIR" media
  log "media sauvegardes : backups/media-$stamp.tar.gz"
fi
find "$APP_DIR/backups" -name 'db-*.dump' -mtime +14 -delete
find "$APP_DIR/backups" -name 'media-*.tar.gz' -mtime +30 -delete
