# Werq (ወርቅ) Flutter App

Connected to the Supabase backend in `../backend`.

## 1. Configure Supabase credentials

Edit **`assets/.env`** (or run sync script):

```powershell
cd frontend
.\scripts\sync_env.ps1
```

**Important:** `SUPABASE_ANON_KEY` must be the **anon public** key from Supabase Dashboard → Settings → API. Do not use the `service_role` key in the Flutter app.

## 2. Push backend schema to cloud (required once)

```bash
cd ../backend
supabase link --project-ref rxkrkxnoyvupsgfoprlf
supabase db push
```

## 3. Create a user

Register in the app, or create in Supabase Dashboard → Authentication → Users, then set admin:

```sql
UPDATE public.profiles SET role = 'admin' WHERE email = 'your@email.com';
```

## 4. Run the app

```bash
cd frontend
flutter pub get
flutter run
```

Session persists across restarts via `supabase_flutter` secure storage.

## Architecture

| Layer | Location |
|-------|----------|
| Env | `lib/core/config/env_config.dart`, `assets/.env` |
| Supabase init | `lib/services/supabase_service.dart` |
| Auth | `lib/features/auth/` |
| Gold prices + Realtime | `lib/features/home/data/gold_price_repository.dart` |
| Announcements | `lib/features/home/data/announcement_repository.dart` |
| Subscriptions | `lib/features/subscription/data/subscription_repository.dart` |
| Admin | `lib/features/admin/` |
| Routes / RBAC | `lib/routes/app_router.dart` |

## Realtime

- `gold_prices` — live board (all users)
- `announcements` — published news
- `subscriptions` — filtered by `user_id` (authenticated)

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Empty prices / 404 | Run `supabase db push` on cloud project |
| Invalid login | Use anon key; confirm user exists in Auth |
| Not admin | `UPDATE profiles SET role = 'admin'` |
| Stuck on splash | Check `assets/.env` URL and key |
