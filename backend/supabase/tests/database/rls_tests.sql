-- Werq (ወርቅ) — Supabase CLI database tests (pgTAP)
-- Run: supabase test db

BEGIN;
SELECT plan(8);

SELECT has_table('public', 'profiles');
SELECT has_table('public', 'gold_prices');
SELECT has_table('public', 'gold_price_history');
SELECT has_table('public', 'subscriptions');
SELECT has_table('public', 'announcements');

SELECT has_function('public', 'is_admin');
SELECT has_function('public', 'get_active_gold_prices', ARRAY['currency_code']);

SELECT ok(
  EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'gold_prices'
  ),
  'gold_prices published for realtime'
);

SELECT * FROM finish();
ROLLBACK;
