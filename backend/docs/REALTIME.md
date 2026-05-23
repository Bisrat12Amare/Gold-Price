# Werq Realtime Guide

## Enabled tables

| Table | Events | Use case |
|-------|--------|----------|
| `gold_prices` | INSERT, UPDATE, DELETE | Live price board |
| `announcements` | INSERT, UPDATE | New alerts |
| `subscriptions` | INSERT, UPDATE, DELETE | Plan status for logged-in user |

Configured in migration `009_realtime_setup.sql` with `REPLICA IDENTITY FULL`.

## Flutter subscription example

```dart
final channel = supabase.channel('gold_prices_live')
  .onPostgresChanges(
    event: PostgresChangeEvent.all,
    schema: 'public',
    table: 'gold_prices',
    filter: PostgresChangeFilter(
      type: PostgresChangeFilterType.eq,
      column: 'is_active',
      value: true,
    ),
    callback: (payload) {
      print('Price update: ${payload.newRecord}');
    },
  )
  .subscribe();
```

## User-specific subscriptions filter

```dart
.onPostgresChanges(
  event: PostgresChangeEvent.all,
  schema: 'public',
  table: 'subscriptions',
  filter: PostgresChangeFilter(
    type: PostgresChangeFilterType.eq,
    column: 'user_id',
    value: supabase.auth.currentUser!.id,
  ),
  callback: (_) { /* refresh UI */ },
)
```

## RLS and Realtime

Realtime respects RLS. Anonymous clients receive events only for rows they can `SELECT`. Published announcements and active gold prices are readable by `anon`.

## Production checklist

1. Enable Realtime in Supabase Dashboard → Database → Replication.
2. Confirm tables appear under `supabase_realtime` publication.
3. Use `access_token` on Realtime connection when subscribing to `subscriptions`.
4. Unsubscribe channels in `dispose()` to avoid leaks.
