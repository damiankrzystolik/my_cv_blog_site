#!/bin/sh
# Osobna baza i użytkownik Nextclouda w istniejącym Postgresie. Można uruchamiać wielokrotnie:
# istniejącej bazy nie rusza, tylko ustawia hasło użytkownika na to z .env.
set -eu

psql -v ON_ERROR_STOP=1 --quiet <<'SQL'
\getenv main_db PGDATABASE
\getenv nc_db NC_DB
\getenv nc_user NC_USER
\getenv nc_password NC_PASSWORD

SELECT format('CREATE ROLE %I LOGIN', :'nc_user')
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = :'nc_user') \gexec
ALTER ROLE :"nc_user" PASSWORD :'nc_password';

SELECT format('CREATE DATABASE %I OWNER %I', :'nc_db', :'nc_user')
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = :'nc_db') \gexec

-- Domyślnie każdy użytkownik Postgresa może połączyć się z każdą bazą
REVOKE CONNECT ON DATABASE :"main_db" FROM PUBLIC;
REVOKE CONNECT ON DATABASE :"nc_db" FROM PUBLIC;
SQL

echo "Baza Nextclouda gotowa: $NC_DB (użytkownik: $NC_USER)"
