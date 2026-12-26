#!/usr/bin/env bash

set -euo pipefail

: "${BASE_SHA:?BASE_SHA is required}"
: "${GITHUB_WORKSPACE:?GITHUB_WORKSPACE is required}"
: "${RUNNER_TEMP:?RUNNER_TEMP is required}"
: "${FLYWAY_PASSWORD:?FLYWAY_PASSWORD is required}"

export PGHOST=127.0.0.1
export PGPORT=5432
export PGUSER=ci_admin
export PGPASSWORD="$FLYWAY_PASSWORD"

UPGRADE_DB="shopkart_upgrade"

BASELINE_DIR=$(mktemp -d "${RUNNER_TEMP}/baseline.XXXXXX")

trap 'rm -rf "$BASELINE_DIR"' EXIT

echo "========================================"
echo "STEP 1: Create upgrade testing database"
echo "========================================"

createdb --maintenance-db=postgres "$UPGRADE_DB"

export FLYWAY_URL="jdbc:postgresql://127.0.0.1:5432/${UPGRADE_DB}"

echo "========================================"
echo "STEP 2: Retrieve approved migrations"
echo "========================================"

git archive "$BASE_SHA" migrations/ |
    tar -x -C "$BASELINE_DIR"

chmod 755 "$BASELINE_DIR" "$BASELINE_DIR/migrations"

ls -lh "$BASELINE_DIR/migrations"

echo "========================================"
echo "STEP 3: Deploy historical schema"
echo "========================================"

MIGRATIONS_DIR="$BASELINE_DIR/migrations" \
    ./scripts/flyway-ci.sh migrate

echo "========================================"
echo "STEP 4: Insert existing business records"
echo "========================================"

psql -d "$UPGRADE_DB" \
    -v ON_ERROR_STOP=1 \
    -f tests/upgrade_seed.sql

echo "========================================"
echo "STEP 5: Apply proposed migrations"
echo "========================================"

./scripts/flyway-ci.sh info

./scripts/flyway-ci.sh migrate

echo "========================================"
echo "STEP 6: Validate migration history"
echo "========================================"

./scripts/flyway-ci.sh validate

echo "========================================"
echo "STEP 7: Verify existing data"
echo "========================================"

psql -d "$UPGRADE_DB" \
    -v ON_ERROR_STOP=1 \
    -f tests/upgrade_validation.sql

echo "========================================"
echo "DATABASE UPGRADE TESTING PASSED"
echo "========================================"
