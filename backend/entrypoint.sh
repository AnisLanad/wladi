#!/bin/sh
# Applique les migrations puis demarre la commande passee en argument.
set -e

python manage.py migrate --noinput
python manage.py collectstatic --noinput

exec "$@"
