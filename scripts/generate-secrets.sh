#!/usr/bin/env sh
# Creates .env from .env.example (if missing) and fills in any placeholder secrets.
# Safe to re-run: secrets that are already set are left alone, because changing
# CREDS_KEY/CREDS_IV breaks saved user keys and changing JWT_* logs everyone out.
set -eu

cd "$(dirname "$0")/.."

[ -f .env ] || { cp .env.example .env; echo "Created .env from .env.example"; }

rand_hex() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -hex "$1"
  else
    od -An -vtx1 -N"$1" /dev/urandom | tr -d ' \n'
  fi
}

fill() { # fill VAR BYTES
  if grep -Eq "^$1=(replace_with_.*)?$" .env; then
    value=$(rand_hex "$2")
    tmp=$(mktemp)
    sed "s|^$1=.*|$1=$value|" .env > "$tmp" && cat "$tmp" > .env && rm -f "$tmp"
    echo "Generated $1"
  else
    echo "Kept existing $1"
  fi
}

fill CREDS_KEY 32
fill CREDS_IV 16
fill JWT_SECRET 32
fill JWT_REFRESH_SECRET 32
fill MEILI_MASTER_KEY 16

echo "Done. Add your provider API keys to .env, then run: docker compose up -d"
