#!/usr/bin/env bash
# Creates a throwaway PostgreSQL cluster, applies schema.sql and runs the security tests.
set -euo pipefail
B=$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | tail -1 || true); [ -n "$B" ] && export PATH=$B:$PATH
D=$(mktemp -d); initdb -D "$D" -U postgres -A trust >/dev/null
pg_ctl -D "$D" -o "-k $D -p 5499 -c listen_addresses=" -l "$D/log" start >/dev/null; sleep 2
trap 'pg_ctl -D "$D" stop >/dev/null; rm -rf "$D"' EXIT
psql -h "$D" -p 5499 -U postgres -qc 'create database gfs'
psql -h "$D" -p 5499 -U postgres -d gfs -q -v ON_ERROR_STOP=1 -f "$(dirname "$0")/schema.sql"
psql -h "$D" -p 5499 -U postgres -d gfs -q -v ON_ERROR_STOP=1 -f "$(dirname "$0")/test_rls.sql" 2>&1 | grep -E "PASS|FAIL|PASSED|ERROR"
