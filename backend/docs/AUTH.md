# Werq Authentication Guide

## Overview

Werq uses **Supabase Auth** with email/password. User data lives in `public.profiles`, linked 1:1 to `auth.users`.

## Roles

| Role | Description |
|------|-------------|
| `user` | Default. Read prices, manage own profile/subscription |
| `admin` | Update gold prices, manage announcements, view all profiles |

Role is stored in `profiles.role` and checked by `public.is_admin()` for RLS.

## Sign-up flow

1. Client calls `auth.signUp(email, password)`.
2. Trigger `on_auth_user_created` inserts `profiles` row.
3. Trigger `on_profile_created_subscription` creates free `subscriptions` row.

## Persistent sessions (Flutter)

```dart
await Supabase.initialize(
  url: supabaseUrl,
  anonKey: anonKey,
  authOptions: const FlutterAuthClientOptions(
    authFlowType: AuthFlowType.pkce,
    autoRefreshToken: true,
  ),
);
```

Listen for auth changes:

```dart
Supabase.instance.client.auth.onAuthStateChange.listen((data) {
  final event = data.event;
  final session = data.session;
});
```

## Promoting the first admin

After creating `admin@werq.app`:

```sql
UPDATE public.profiles SET role = 'admin' WHERE email = 'admin@werq.app';
```

Or run `npm run setup` after `supabase db reset`.

## Security rules

- Never embed `SUPABASE_SERVICE_ROLE_KEY` in the Flutter app.
- Users cannot self-promote to admin (RLS blocks `role` changes on own profile).
- Deactivated users (`is_active = false`) fail `is_admin()` checks.
