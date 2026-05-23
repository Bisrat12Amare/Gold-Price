#!/usr/bin/env bash
# Werq (ወርቅ) — Re-apply RLS policies from policies/ folder (manual repair)
set -euo pipefail
cd "$(dirname "$0")/../supabase"

DB_URL="${DATABASE_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"

for f in policies/*.sql; do
  echo "Applying $f..."
  psql "$DB_URL" -f "$f"
done

echo "All policies applied."
