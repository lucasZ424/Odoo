#!/bin/sh
set -eu

psql --set=ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  --set=odoo_password="$ODOO_DB_PASSWORD" <<'SQL'
CREATE ROLE odoo_dev WITH LOGIN PASSWORD :'odoo_password' CREATEDB NOSUPERUSER NOCREATEROLE NOREPLICATION;
SQL
