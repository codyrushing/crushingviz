#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

# dotenvx gives process environment variables precedence over the target file.
# Run it with a clean environment so direnv-exported local `.env` values cannot
# overwrite prod secrets during encrypt/decrypt.
dotenvx_clean() {
  env -i PATH="$repo_root/node_modules/.bin:${PATH:-}" HOME="${HOME:-}" dotenvx "$@"
}

usage() {
  echo "Usage: $0 {push|pull} {local|prod}" >&2
  exit 1
}

[[ $# -eq 2 ]] || usage

action="$1"
target="$2"

case "$target" in
  local) env_file=".env" ;;
  prod) env_file=".env.prod" ;;
  *) usage ;;
esac

encrypted_file="${env_file}.encrypted"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

case "$action" in
  push)
    dotenvx_clean encrypt -f "$env_file" --stdout > "$tmpdir/$env_file"
    cp -f "$tmpdir/$env_file" "$encrypted_file"
    ;;
  pull)
    cp "$encrypted_file" "$tmpdir/$env_file"
    dotenvx_clean decrypt -f "$tmpdir/$env_file" -fk .env.keys
    cp -f "$tmpdir/$env_file" "$env_file"
    ;;
  *) usage ;;
esac
