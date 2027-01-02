#!/usr/bin/env bash
set -euo pipefail

# Manually deploy the ACLED sync job to Fly.io.
#
# Creates the Fly app and persistent volume if missing, imports secrets from a
# local env file (default .env.prod), then creates or updates a daily scheduled
# Machine that runs migrations, downloads, and ingests. The Machine stops when
# the job exits; the volume mounted at /data keeps downloaded files and the
# Playwright auth session between runs.
#
# Overridable settings:
#   ENV_FILE=.env.prod
#   FLY_ORG=personal
#   FLY_APP=crushingviz-acled
#   FLY_REGION=sjc # San Jose; nearest available Fly region to Neon us-west-2
#   FLY_VOLUME=acled_data
#   FLY_VOLUME_SIZE_GB=1
#   FLY_MACHINE_NAME=acled-sync

APP_NAME="${FLY_APP:-crushingviz-acled}"
ORG="${FLY_ORG:-personal}"
REGION="${FLY_REGION:-sjc}"
VOLUME_NAME="${FLY_VOLUME:-acled_data}"
VOLUME_SIZE_GB="${FLY_VOLUME_SIZE_GB:-1}"
MACHINE_NAME="${FLY_MACHINE_NAME:-acled-sync}"
ENV_FILE="${ENV_FILE:-.env.prod}"
DATA_DIR="/data"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
cd "$REPO_ROOT"

if ! command -v flyctl >/dev/null 2>&1; then
  echo "Error: flyctl is required (https://fly.io/docs/flyctl/install/)" >&2
  exit 1
fi
if ! command -v bun >/dev/null 2>&1; then
  echo "Error: bun is required" >&2
  exit 1
fi
if [ ! -f "$ENV_FILE" ]; then
  echo "Error: env file not found: $ENV_FILE" >&2
  echo "Run 'bun run secrets:pull:prod' first, or set ENV_FILE." >&2
  exit 1
fi

# Print only the secrets the ACLED job needs as NAME=VALUE lines for
# `flyctl secrets import`, stripping surrounding quotes from the env file.
emit_secrets() {
  ENV_FILE="$ENV_FILE" bun -e '
    const fs = require("node:fs");
    const file = process.env.ENV_FILE;
    const allowed = new Set([
      "POSTGRES_CONNECTION_STRING",
      "POSTGRES_CONNECTION_STRING_DIRECT",
      "ACLED_EMAIL",
      "ACLED_PASSWORD",
      "ACLED_KEY",
    ]);
    const values = {};
    for (const raw of fs.readFileSync(file, "utf8").split(/\r?\n/)) {
      const line = raw.trim();
      if (!line || line.startsWith("#")) continue;
      const match = /^(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$/.exec(line);
      if (!match || !allowed.has(match[1])) continue;
      let value = match[2].trim();
      const quoted =
        value.length >= 2 &&
        ((value.startsWith("\"") && value.endsWith("\"")) ||
          (value.startsWith("\x27") && value.endsWith("\x27")));
      if (quoted) value = value.slice(1, -1);
      values[match[1]] = value;
    }
    if (!values.POSTGRES_CONNECTION_STRING) {
      console.error(`Missing POSTGRES_CONNECTION_STRING in ${file}`);
      process.exit(1);
    }
    if (!values.ACLED_EMAIL) {
      console.error(`Missing ACLED_EMAIL in ${file}`);
      process.exit(1);
    }
    if (!values.ACLED_PASSWORD && !values.ACLED_KEY) {
      console.error(`Missing ACLED_PASSWORD or ACLED_KEY in ${file}`);
      process.exit(1);
    }
    for (const [key, value] of Object.entries(values)) {
      if (value.includes("\n")) {
        console.error(`Secret ${key} contains a newline; fly secrets import expects one-line values`);
        process.exit(1);
      }
      console.log(`${key}=${value}`);
    }
  '
}

app_exists() {
  flyctl apps list --json | APP_NAME="$APP_NAME" bun -e '
    const fs = require("node:fs");
    const apps = JSON.parse(fs.readFileSync(0, "utf8") || "[]");
    const name = process.env.APP_NAME;
    process.stdout.write(apps.some((app) => (app.Name ?? app.name) === name) ? "yes" : "no");
  '
}

volume_exists() {
  flyctl volumes list --app "$APP_NAME" --json | VOLUME_NAME="$VOLUME_NAME" bun -e '
    const fs = require("node:fs");
    const volumes = JSON.parse(fs.readFileSync(0, "utf8") || "[]");
    const name = process.env.VOLUME_NAME;
    process.stdout.write(volumes.some((volume) => (volume.name ?? volume.Name) === name) ? "yes" : "no");
  '
}

find_machine_id() {
  flyctl machine list --app "$APP_NAME" --json | MACHINE_NAME="$MACHINE_NAME" bun -e '
    const fs = require("node:fs");
    const machines = JSON.parse(fs.readFileSync(0, "utf8") || "[]");
    const name = process.env.MACHINE_NAME;
    const machine = machines.find((m) => (m.name ?? m.Name) === name);
    if (machine) console.log(machine.id ?? machine.ID);
  '
}

if [ "$(app_exists)" != "yes" ]; then
  echo "==> Creating Fly app $APP_NAME in org $ORG"
  flyctl apps create "$APP_NAME" --org "$ORG"
fi

if [ "$(volume_exists)" != "yes" ]; then
  echo "==> Creating volume $VOLUME_NAME (${VOLUME_SIZE_GB}GB in $REGION)"
  flyctl volumes create "$VOLUME_NAME" \
    --app "$APP_NAME" \
    --region "$REGION" \
    --size "$VOLUME_SIZE_GB" \
    --yes
fi

echo "==> Importing secrets from $ENV_FILE"
emit_secrets | flyctl secrets import --app "$APP_NAME" --stage

MACHINE_ID="$(find_machine_id)"

if [ -z "$MACHINE_ID" ]; then
  echo "==> Creating daily scheduled Machine $MACHINE_NAME"
  flyctl machine run . \
    --dockerfile Dockerfile.acled \
    --app "$APP_NAME" \
    --region "$REGION" \
    --name "$MACHINE_NAME" \
    --schedule daily \
    --restart no \
    --volume "$VOLUME_NAME:$DATA_DIR" \
    --vm-cpu-kind performance \
    --vm-cpus 1 \
    --vm-memory 4096 \
    --env "ACLED_DATA_DIR=$DATA_DIR" \
    --skip-dns-registration

  echo "Machine created; its first run starts immediately."
else
  echo "==> Updating scheduled Machine $MACHINE_ID"
  flyctl machine update "$MACHINE_ID" \
    --app "$APP_NAME" \
    --dockerfile Dockerfile.acled \
    --schedule daily \
    --restart no \
    --vm-cpu-kind performance \
    --vm-cpus 1 \
    --vm-memory 4096 \
    --env "ACLED_DATA_DIR=$DATA_DIR" \
    --skip-start \
    --yes

  echo "Machine updated; it will run at its next scheduled time."
fi

echo
echo "Follow logs:  flyctl logs --app $APP_NAME"
echo "Check status: flyctl machine list --app $APP_NAME"
