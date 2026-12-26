#!/usr/bin/env bash

set -euo pipefail

docker run --rm \
  --network host \
  -v "${MIGRATIONS_DIR:-${GITHUB_WORKSPACE}/migrations}:/flyway/sql:ro" \
  -e FLYWAY_URL \
  -e FLYWAY_USER \
  -e FLYWAY_PASSWORD \
  -e FLYWAY_LOCATIONS \
  -e FLYWAY_CONNECT_RETRIES \
  -e FLYWAY_VALIDATE_ON_MIGRATE \
  -e FLYWAY_VALIDATE_MIGRATION_NAMING \
  -e FLYWAY_CLEAN_DISABLED \
  "${FLYWAY_IMAGE}" "$@"
