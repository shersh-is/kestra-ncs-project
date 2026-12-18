#!/bin/bash
set -euo pipefail

psql -v ON_ERROR_STOP=1 \
    --username "$POSTGRES_USER" \
    --dbname "$POSTGRES_DB" \
    --set=app_password="$KESTRA_DB_PASSWORD" <<'SQL'

CREATE ROLE kestra WITH
    LOGIN
    PASSWORD :'app_password'
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOREPLICATION
    NOBYPASSRLS;

ALTER DATABASE kestra OWNER TO kestra;

\connect kestra

ALTER SCHEMA public OWNER TO kestra;

SQL
