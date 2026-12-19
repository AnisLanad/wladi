#!/bin/sh
# Applique les migrations et collecte le statique (sauf MIGRATE_ON_START=0 : en prod,
# `lajouzi update` les execute une seule fois avant le redemarrage en cascade des
# instances, pour que gunicorn ecoute des la premiere seconde), puis lance la commande.
set -e

if [ "${MIGRATE_ON_START:-1}" != "0" ]; then
  python manage.py migrate --noinput
  python manage.py collectstatic --noinput
fi

exec "$@"
