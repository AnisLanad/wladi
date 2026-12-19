#!/usr/bin/env bash
# Restaure un dump produit par backup.sh : ./bin/restore.sh backups/db-XXXX.dump
# ATTENTION : ecrase les donnees actuelles de la base.
source "$(dirname "$(readlink -f "$0")")/lib.sh"
dump="${1:?chemin du dump requis}"
[ -f "$dump" ] || die "fichier introuvable : $dump"
user="$(envget POSTGRES_USER)"; db="$(envget POSTGRES_DB)"
log "arret de l'API pendant la restauration"
compose stop backend scheduler
compose exec -T db pg_restore -U "$user" -d "$db" --clean --if-exists --no-owner --no-privileges < "$dump" \
  || warn "pg_restore a signale des avertissements (souvent benins : objets absents)."
compose up -d backend scheduler
wait_healthy
log "restauration terminee depuis $dump"
