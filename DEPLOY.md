# Werq — One-time production deploy

## Step 1: Create database (required — fixes signup)

1. Open [Supabase SQL Editor](https://supabase.com/dashboard/project/rxkrkxnoyvupsgfoprlf/sql/new)
2. Paste entire file: `backend/supabase/COMPLETE_SCHEMA.sql`
3. Click **Run**

## Step 2: Disable email confirmation (recommended for dev)

Dashboard → Authentication → Providers → Email → turn off **Confirm email**

## Step 3: Run Flutter app

```bash
cd frontend
flutter pub get
flutter run
```

Credentials in `frontend/assets/.env` must use the **anon** public key.

## Step 4: Make yourself admin

After first signup:

```sql
UPDATE public.profiles SET role = 'admin' WHERE email = 'your@email.com';
```

## Verify

- Sign up with full name, email, password, confirm password
- Kill app and reopen → still logged in
- Home shows live gold prices
- Admin tab appears after role = admin
