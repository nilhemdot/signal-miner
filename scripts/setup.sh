#!/usr/bin/env bash
# Prepare a dev or cloud machine: Python dependencies, a running local Postgres,
# and the throwaway test admin role the suite connects as. Safe to run again.
# Needs root (or sudo) for the Postgres service and the postgres OS user.
set -euo pipefail
cd "$(dirname "$0")/.."

uv sync --extra enrich

if ! pg_isready -q -h localhost; then
    service postgresql start
fi
for _ in $(seq 1 20); do pg_isready -q -h localhost && break; sleep 0.5; done
pg_isready -h localhost

# Test-only login, the same one CI uses (tests/conftest.py, .github/workflows/ci.yml).
if ! su postgres -c "psql -tAc \"SELECT 1 FROM pg_roles WHERE rolname = 'sm_admin'\"" | grep -q 1; then
    su postgres -c "psql -qc \"CREATE ROLE sm_admin LOGIN SUPERUSER PASSWORD 'sm_admin'\""
fi
echo "setup ok: run 'uv run pytest'"
