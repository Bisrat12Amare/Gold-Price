#!/usr/bin/env bash
# Werq (ወርቅ) — Unix setup script
# Run: chmod +x scripts/setup.sh && ./scripts/setup.sh

set -euo pipefail
cd "$(dirname "$0")/.."

echo "=== Werq Backend Setup ==="

if ! command -v supabase &> /dev/null; then
  echo "Install Supabase CLI: https://supabase.com/docs/guides/cli"
  exit 1
fi

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

echo "Starting local Supabase..."
supabase start

SUPABASE_URL=$(supabase status -o json | jq -r '.API_URL')
ANON_KEY=$(supabase status -o json | jq -r '.ANON_KEY')
SERVICE_KEY=$(supabase status -o json | jq -r '.SERVICE_ROLE_KEY')
DB_URL=$(supabase status -o json | jq -r '.DB_URL')

cat > .env <<EOF
SUPABASE_URL=${SUPABASE_URL}
SUPABASE_ANON_KEY=${ANON_KEY}
SUPABASE_SERVICE_ROLE_KEY=${SERVICE_KEY}
DATABASE_URL=${DB_URL}
WERQ_ADMIN_EMAIL=admin@werq.app
WERQ_ADMIN_PASSWORD=WerqAdmin123!
WERQ_USER_EMAIL=user@werq.app
WERQ_USER_PASSWORD=WerqUser123!
EOF

echo "Resetting database..."
supabase db reset

if command -v npm &> /dev/null; then
  npm install
  npm run setup
fi

echo ""
echo "Setup complete!"
echo "Studio: http://127.0.0.1:54323"
