# @crushingviz/data

This package is responsible for fetching, transforming, and ultimately ingesting data into the database.  It will be structured as multiple sub-packages or scripts to ingest data from different sources (eg. ACLED weekly fetch)

## Migrations

Schema migrations are SQL files in `migrations/`, following the naming pattern `{version}_{description}.up.sql` / `{version}_{description}.down.sql`. Each migration is applied in its own transaction; applied versions are tracked in the `schema_migrations` table.

These files are the source of truth for the database schema — `sqlc` in `packages/api` parses them (ignoring the `.down.sql` files) to generate Go types. Add a migration rather than editing an already-applied one.

```bash
# apply all pending migrations (also done by ./dev db)
bun migrate.ts up

# revert the most recent migration
bun migrate.ts down

# migrate to a specific version
bun migrate.ts up-to 3
bun migrate.ts down-to 1

# show current schema version
bun migrate.ts status
```

Bun loads `.env` from the working directory automatically, so running from the repo root just works — no env wrapper needed.

## ACLED weekly aggregates deployment

The ACLED download and ingest scripts run as a daily scheduled Fly Machine in the `crushingviz-acled` app:

- The container runs `packages/data/acled/run-sync.sh`, which applies pending database migrations (`bun run migrate.ts up`) before downloading and then ingesting.
- A persistent Fly Volume (`acled_data`) is mounted at `/data`; `ACLED_DATA_DIR=/data` puts downloaded `.xlsx` files in `/data/downloads` and the Playwright session in `/data/.acled-auth.json` so both survive between runs.
- The Machine uses `--schedule daily` and `--restart no`: it starts on schedule, exits when the sync finishes, and stays stopped until the next run.
- Chromium runs headed under `xvfb-run` in the Playwright container image (`Dockerfile.acled`).
- The Machine uses a 1-vCPU/4GB `performance` instance because region `.xlsx` files contain up to ~300k rows; parsing is done in dense mode to keep memory usage down.

Deploy manually from the repo root:

```bash
bun run secrets:pull:prod   # if .env.prod is not already present locally
bun run deploy:acled
```

The deploy script creates the app and volume if needed, imports the required secrets from `.env.prod` (`POSTGRES_CONNECTION_STRING`, `ACLED_EMAIL`, `ACLED_PASSWORD`/`ACLED_KEY`), and creates the scheduled Machine on first deploy or updates its image on later deploys. Override defaults with `ENV_FILE`, `FLY_ORG`, `FLY_APP`, `FLY_REGION`, `FLY_VOLUME`, `FLY_VOLUME_SIZE_GB`, or `FLY_MACHINE_NAME`.

Useful commands:

```bash
flyctl logs --app crushingviz-acled          # live logs
flyctl machine list --app crushingviz-acled  # machine state (should be stopped between runs)
```

Logs are retained in Fly's log search for 7 days; each run also records status/duration in the `async_job` table. If ACLED rejects automated login on the server, seed `/data/.acled-auth.json` on the volume with a fresh local session via a temporary Machine mounted on the same volume. Fly scheduled Machines cannot be started manually; destroying and recreating the Machine with the deploy script triggers an immediate run while keeping the volume (and its persisted files) intact.
