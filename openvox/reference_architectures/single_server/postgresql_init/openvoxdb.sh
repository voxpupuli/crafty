#!/bin/sh
# Runs once, when PostgreSQL initialises an empty data directory.
#
# Creates the database and the two users from OpenVoxDB's "Using PostgreSQL"
# documentation: openvoxdb owns the tables, openvoxdb_read can only read them.
# Neither is a superuser.
set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
  -v password="$OPENVOXDB_POSTGRES_PASSWORD" \
  -v read_password="$OPENVOXDB_POSTGRES_READ_PASSWORD" <<'EOSQL'
CREATE ROLE openvoxdb LOGIN PASSWORD :'password';
CREATE ROLE openvoxdb_read LOGIN PASSWORD :'read_password';
-- Lets openvoxdb end a read query that blocks partition clean-up.
GRANT openvoxdb_read TO openvoxdb;

CREATE DATABASE openvoxdb ENCODING 'UTF8';
\connect openvoxdb

CREATE EXTENSION IF NOT EXISTS pg_trgm;

REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT CREATE ON SCHEMA public TO openvoxdb;
ALTER DEFAULT PRIVILEGES FOR USER openvoxdb IN SCHEMA public GRANT SELECT ON TABLES TO openvoxdb_read;
ALTER DEFAULT PRIVILEGES FOR USER openvoxdb IN SCHEMA public GRANT USAGE ON SEQUENCES TO openvoxdb_read;
ALTER DEFAULT PRIVILEGES FOR USER openvoxdb IN SCHEMA public GRANT EXECUTE ON FUNCTIONS TO openvoxdb_read;
EOSQL
