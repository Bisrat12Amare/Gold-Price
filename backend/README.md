# Werq (ወርቅ) Backend

Production-ready Supabase backend for the **Werq** real-time gold price tracking Flutter app.

## Tech stack

- Supabase (Auth, Database, Realtime, Edge Functions)
- PostgreSQL 15
- Row Level Security (RLS)
- Flutter client services (reference implementations)

## Project structure

```
backend/
├── supabase/
│   ├── config.toml              # Local Supabase CLI config
│   ├── seed.sql                 # CLI seed entry point
│   ├── migrations/              # Ordered SQL migrations
│   ├── policies/                # RLS policy source files
│   ├── seed/                    # Seed data + sample inserts
│   ├── functions/               # Edge Functions (Deno)
│   ├── config/                  # JSON reference configs
│   └── tests/database/          # pgTAP database tests
├── services/flutter/            # Flutter Supabase service layer
├── docs/                        # API, Auth, Realtime, Schema docs
├── scripts/                     # Setup & test user scripts
├── tests/                       # Postman + extra SQL tests
├── .env.example
├── package.json
└── README.md
```

## Quick start (local)

### Prerequisites

- [Supabase CLI](https://supabase.com/docs/guides/cli)
- [Node.js](https://nodejs.org/) 18+ (for test user script)
- Docker Desktop (for local Supabase)

### Windows

```powershell
cd backend
.\scripts\setup.ps1
```

### macOS / Linux

```bash
cd backend
chmod +x scripts/setup.sh
./scripts/setup.sh
```

### Manual steps

```bash
cd backend
cp .env.example .env
supabase start
supabase db reset
npm install
npm run setup
```

After setup:

| Service | URL |
|---------|-----|
| API | http://127.0.0.1:54321 |
| Studio | http://127.0.0.1:54323 |
| Inbucket (email) | http://127.0.0.1:54324 |

## Test accounts

| Email | Password | Role |
|-------|----------|------|
| admin@werq.app | WerqAdmin123! | admin |
| user@werq.app | WerqUser123! | user |

## Database tables

| Table | Description |
|-------|-------------|
| `profiles` | User profiles (extends auth.users) |
| `gold_prices` | Live gold price board |
| `gold_price_history` | Price change history / charts |
| `subscriptions` | User plans (free, premium, enterprise) |
| `announcements` | Platform announcements |

## Security model

- **Public read**: active `gold_prices`, published `announcements`, all `gold_price_history`
- **Authenticated**: own `profiles`, own `subscriptions`
- **Admin only**: write `gold_prices`, `announcements`, promote users

Helper functions: `is_admin()`, `is_authenticated()`

## Realtime channels

Subscribe from Flutter to:

- `gold_prices` — live price board
- `announcements` — new alerts
- `subscriptions` — plan changes (filter by `user_id`)

See [docs/REALTIME.md](docs/REALTIME.md).

## Flutter integration

Copy `services/flutter/*.dart` into your Flutter project:

```yaml
dependencies:
  supabase_flutter: ^2.8.0
  flutter_riverpod: ^2.6.1
```

```dart
await WerqSupabaseClient.initialize(
  url: dotenv.env['SUPABASE_URL']!,
  anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
);

final prices = await GoldPriceService().fetchActivePrices();
GoldPriceService().watchLivePrices().listen((list) { /* update UI */ });
```

## Deploy to production

```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase db push
supabase functions deploy update-gold-price
```

Set secrets:

```bash
supabase secrets set --env-file .env.production
```

## API testing

Import Postman collection:

`tests/postman/Werq-Supabase.postman_collection.json`

Set variables `SUPABASE_URL` and `SUPABASE_ANON_KEY` from your project.

## Migrations order

1. `00000000000000_extensions.sql` — enums, extensions
2. `001_create_profiles.sql`
3. `002_create_gold_prices.sql`
4. `003_create_gold_price_history.sql`
5. `004_create_subscriptions.sql`
6. `005_create_announcements.sql`
7. `006_functions_and_triggers.sql`
8. `007_enable_rls.sql`
9. `008_apply_policies.sql`
10. `009_realtime_setup.sql`

## Documentation

- [API Reference](docs/API.md)
- [Authentication](docs/AUTH.md)
- [Realtime](docs/REALTIME.md)
- [Schema](docs/SCHEMA.md)

## License

Proprietary — Werq project.
