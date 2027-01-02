#!/usr/bin/env bash
set -euo pipefail

# Runs the full ACLED weekly aggregate sync:
#   1. apply pending database migrations
#   2. download the latest region files to persistent storage
#   3. ingest those files into Postgres
#
# Configuration comes from environment variables:
#   POSTGRES_CONNECTION_STRING (or POSTGRES_CONNECTION_STRING_DIRECT)
#   ACLED_DATA_DIR (defaults to this directory for local development)
#   ACLED_EMAIL, ACLED_PASSWORD (or ACLED_KEY)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_PACKAGE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "==> Applying database migrations"
(cd "$DATA_PACKAGE_DIR" && bun run migrate.ts up)

echo "==> Downloading ACLED weekly aggregates"
bun run "$SCRIPT_DIR/download-weekly-aggregates.ts"

echo "==> Ingesting ACLED weekly aggregates"
bun run "$SCRIPT_DIR/ingest-weekly-aggregates.ts"
