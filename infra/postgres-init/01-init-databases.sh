#!/bin/bash
set -e

for svc in identity inventory sales master_data reporting procurement finance; do
  password_var="$(printf '%s' "$svc" | tr '[:lower:]' '[:upper:]')_DB_PASSWORD"
  password="$(printenv "$password_var")"
  if [ -z "$password" ]; then
    echo "$password_var must be set" >&2
    exit 1
  fi
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" \
    -v db_user="${svc}_user" \
    -v db_password="$password" \
    -v db_name="${svc}_db" <<-'EOSQL'
    CREATE USER :"db_user" WITH PASSWORD :'db_password';
    CREATE DATABASE :"db_name" OWNER :"db_user";
EOSQL
done
