# Werq Database Schema

## Entity relationship

```mermaid
erDiagram
    auth_users ||--|| profiles : "1:1"
    profiles ||--o{ subscriptions : "has"
    profiles ||--o{ gold_prices : "updates"
    gold_prices ||--o{ gold_price_history : "logs"
    profiles ||--o{ announcements : "creates"

    profiles {
        uuid id PK
        text email
        user_role role
        currency_code preferred_currency
    }

    gold_prices {
        uuid id PK
        smallint karat
        price_unit unit
        numeric buy_price
        numeric sell_price
    }

    gold_price_history {
        uuid id PK
        uuid gold_price_id FK
        timestamptz recorded_at
    }

    subscriptions {
        uuid id PK
        uuid user_id FK
        subscription_plan plan_type
        subscription_status status
    }

    announcements {
        uuid id PK
        text title
        boolean is_published
    }
```

## Tables summary

### profiles

Extends Supabase Auth. Auto-created on signup.

### gold_prices

Current live prices. Unique on `(karat, unit, currency)`. History auto-recorded via trigger.

### gold_price_history

Append-only audit/chart data.

### subscriptions

One active/trial subscription per user (partial unique index).

### announcements

Published rows visible to anon; admins see drafts.

## Enums

- `user_role`: user, admin
- `subscription_plan`: free, premium, enterprise
- `subscription_status`: active, cancelled, expired, trial, pending
- `price_unit`: gram, ounce, tola, kilogram
- `announcement_priority`: low, normal, high, urgent
- `currency_code`: ETB, USD, EUR, GBP, SAR, AED
