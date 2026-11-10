## Task workflow & code changes

This repo uses two skills to structure work:

- **`trello-tasks`** — Trello is the task manager. Track software work as cards on the **crushingviz** board.
- **`code-change-workflow`** — never commit to `main`; work on a feature branch, one branch per Trello task (stack dependent work with `gh stack`), keep PRs small, and link each PR back to its card.

Only trivial, chore-level changes may skip the Trello task; direct `main` commits require explicit user authorization. Load the relevant skill for the full instructions.

## Monorepo

This monorepo contains packages which are all children of the `/packages` directory:

```
packages/api/    — Go API service (module: crushingviz.info/api)
packages/data/   — Data migrations. Scripts for fetching/ingesting data from external sources. Data research (@crushingviz/data).
packages/types/  — Shared TS types (@crushingviz/types)
packages/web/    — Astro site
```

Root `go.work` includes `./packages/api`.

## Commands

- `./dev <db|api|web|all>` — dev entrypoint. `db` starts Postgres (Docker Compose) + runs migrations; `all` runs db+api+web.
- `bun run types:generate` — tygo: Go types → `packages/types/acled.ts`. Must run before `bun run build` / `bun run dev:web` (they auto-run it). Requires tygo installed (`go install github.com/gzuidhof/tygo@latest`).
- `bun run queries:generate` (in `packages/data`) — pgtyped: regenerate `queries.queries.ts` + `*.types.ts` from SQL.
- Migrations: `bun packages/data/migrate.ts up` (or `down`). Custom TS migrator, not a standard tool.

`bun run types:generate` — runs `tygo generate` in `packages/api` → outputs `packages/types/acled.ts`.

This must run before building the web app (`bun run build` and `bun run dev:web` auto-run it).

## Usage of `bun`

Use `bun` to install JavaScript dependencies in packages. Do not use `npm` to manage dependencies.

`bun` is used in this project as a developer toolchain. When building scripts and apps in Typescript, assume that these will be run in the Node.js runtime in production. This means these scripts should avoid using built-in Bun utilities like `Bun.SQL`. 

## Database

- Postgres 18 via Docker Compose (`compose.yml`).
- Required env vars: `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` (forms `POSTGRES_CONNECTION_STRING`).
- Migrations: `packages/data/migrations/` (numbered SQL files). Run via `./dev db` or `bun packages/data/migrate.ts up|down`.
- Schema source of truth: `crushingviz.dbml`.

## Secrets

This repo uses `direnv` which automatically loads environment variables from `.env` when a shell arrives at this directory.

## Coding conventions

- When writing sufficiently complex code, it is helpful to add a brief comment explaining its purpose. Not every change requires a comment.
- Schema source of truth: `crushingviz.dbml` (dbdiagram.io). Migrations in `packages/data/migrations/` (numbered SQL).
- Data scripts use `pg` (node-postgres) + pgtyped for type-safe raw SQL. Shared queries in `packages/data/acled/queries.sql` (`:param` syntax); single-use queries inline as `sql` tagged templates (`$param` syntax). `packages/data/db.ts` registers `pg.types.setTypeParser(3802, JSON.parse)` so jsonb parses to objects (pg returns it as a string by default).
- Do not write to or modify files named `human.{ext}` (eg. `human.md`). These are intended to be documentation maintained by humans only. You may read these files and reply to the user about them, but do not make any changes to these files.

## ACLED pipeline (`packages/data/acled/`)

Two processes coordinated via the `async_job` table:
- `download-weekly-aggregates.ts` — Playwright browser; reuses `.acled-auth.json` session, downloads region `.xlsx` into `downloads/`, records an `acled_weekly_agg_download` job.
- `ingest-weekly-aggregates.ts` — reads the latest download job, skips unchanged filenames, ingests into Postgres. No network.

`downloads/` and `.acled-auth.json` are gitignored.

## TODO
- Tests
- Type checking
- Linting
- Deployment docs
