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

## Development

`./dev <db|api|web|all>` is the dev entrypoint:
- `./dev db` — start Postgres via Docker Compose + run migrations
- `./dev all` — db, api, and web concurrently
- `./dev api` — `go run main.go` in packages/api
- `./dev web` — `bun run dev` (Astro dev server)

## Type generation (tygo)

`bun run types:generate` — runs `tygo generate` in `packages/api` → outputs `packages/types/acled.ts`.

This must run before building the web app (`bun run build` and `bun run dev:web` auto-run it).

## Usage of `bun`

Use `bun` to install JavaScript dependencies in packages. Do not use `npm` to manage dependencies.

`bun` is used in this project as a developer toolchain. When building scripts and apps in Typescript, assume that these will be run in the Node.js runtime in production. This means these scripts should avoid using built-in Bun utilities like `Bun.SQL`. 

## Database

- Postgres 18 via Docker Compose (`compose.yml`).
- Required env vars: `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` (forms `POSTGRES_CONNECTION_STRING`).
- Migrations: `packages/api/migrate/migrations/` (numbered SQL files). Run via `./dev db` or `cd packages/api/migrate && go run . up`.
- Schema source of truth: `crushingviz.dbml`. Any changes to database schemas, from migrations or otherwise, should be mirrored in `crushingviz.dbml`.

## Secrets

This repo uses `direnv` which automatically loads environment variables from `.env` when a shell arrives at this directory.

## TODO
- Tests
- Type checking
- Linting
- Deployment docs
