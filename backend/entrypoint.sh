#!/bin/sh
set -eu

: "${DJANGO_SECRET_KEY:?Set DJANGO_SECRET_KEY in .env}"
: "${POSTGRES_DB:?Set POSTGRES_DB in .env}"

python manage.py migrate --noinput
python manage.py collectstatic --noinput

exec "$@"
