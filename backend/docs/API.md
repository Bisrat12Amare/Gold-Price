# Werq API Reference

Base URL: `{{SUPABASE_URL}}/rest/v1`

Headers for all requests:

```
apikey: {{SUPABASE_ANON_KEY}}
Authorization: Bearer {{ACCESS_TOKEN}}
Content-Type: application/json
```

## Authentication

### Sign up

`POST {{SUPABASE_URL}}/auth/v1/signup`

```json
{
  "email": "user@werq.app",
  "password": "WerqUser123!"
}
```

### Sign in

`POST {{SUPABASE_URL}}/auth/v1/token?grant_type=password`

```json
{
  "email": "user@werq.app",
  "password": "WerqUser123!"
}
```

Response includes `access_token` and `refresh_token`. Use `access_token` as Bearer token.

### Refresh session

`POST {{SUPABASE_URL}}/auth/v1/token?grant_type=refresh_token`

```json
{
  "refresh_token": "{{REFRESH_TOKEN}}"
}
```

## Tables (PostgREST)

### Get active gold prices

`GET /rest/v1/gold_prices?is_active=eq.true&order=display_order.asc`

Public (anon key allowed).

### Get profile

`GET /rest/v1/profiles?id=eq.{{USER_ID}}&select=*`

Requires authenticated user (own profile) or admin.

### Get my subscription

`GET /rest/v1/rpc/get_my_subscription`

Requires authentication.

### Get published announcements

`GET /rest/v1/rpc/get_published_announcements`

Body (POST for RPC):

```json
{ "p_limit": 10 }
```

Or use GET with query params per PostgREST RPC rules.

### Admin: Update gold price

`PATCH /rest/v1/gold_prices?id=eq.{{PRICE_ID}}`

```json
{
  "buy_price": 9900,
  "sell_price": 10180,
  "notes": "Morning update"
}
```

Requires admin role.

### Admin: Create announcement

`POST /rest/v1/announcements`

```json
{
  "title": "Market update",
  "body": "Gold prices adjusted based on international spot rate.",
  "summary": "Price adjustment",
  "priority": "normal",
  "is_published": true,
  "target_audience": "all"
}
```

## Edge Functions

### Update gold price (validated)

`POST {{SUPABASE_URL}}/functions/v1/update-gold-price`

```json
{
  "id": "uuid-of-gold-price-row",
  "buy_price": 9900,
  "sell_price": 10180,
  "notes": "Verified update"
}
```

## RPC Functions

| Function | Params | Access |
|----------|--------|--------|
| `get_active_gold_prices` | `p_currency` | anon, authenticated |
| `get_gold_price_history` | `p_gold_price_id`, `p_limit`, `p_from` | anon, authenticated |
| `get_published_announcements` | `p_limit` | anon, authenticated |
| `get_my_subscription` | — | authenticated |
| `promote_to_admin` | `target_user_id` | admin only |
