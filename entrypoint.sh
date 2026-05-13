#!/bin/bash
set -e

PG_VERSION=$(ls /etc/postgresql/)
PG_DATA="/var/lib/postgresql/$PG_VERSION/main"
PG_CONF="/etc/postgresql/$PG_VERSION/main/postgresql.conf"
PG_BIN="/usr/lib/postgresql/$PG_VERSION/bin"
POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-postgres}"

if [ ! -f "$PG_DATA/PG_VERSION" ]; then
    gosu postgres "$PG_BIN/initdb" -D "$PG_DATA"
fi

gosu postgres "$PG_BIN/postgres" -D "$PG_DATA" -c "config_file=$PG_CONF" &
PG_PID=$!

until pg_isready -q 2>/dev/null; do sleep 1; done

gosu postgres psql -c "ALTER USER postgres WITH PASSWORD '$POSTGRES_PASSWORD';"

if ! gosu postgres psql -lqt | cut -d \| -f 1 | grep -qw example_db; then
    gosu postgres createdb example_db
    gosu postgres psql -d example_db -f /docker-entrypoint-initdb.d/setup.sql
fi

gosu postgres psql -d example_db -f /docker-entrypoint-initdb.d/masking.sql

shutdown_postgres() {
    gosu postgres "$PG_BIN/pg_ctl" -D "$PG_DATA" stop -m fast
}
trap shutdown_postgres SIGTERM SIGINT

wait $PG_PID
