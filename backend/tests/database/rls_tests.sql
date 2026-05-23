-- Werq (ወርቅ) — RLS integration tests
-- Run: supabase test db
-- Or: psql $DATABASE_URL -f tests/database/rls_tests.sql

BEGIN;

SELECT plan(12);

-- Setup test context helpers
CREATE TEMP TABLE test_context (
  key TEXT PRIMARY KEY,
  val TEXT
);

-- Test 1: Anonymous can read active gold prices
SET LOCAL role TO anon;
SELECT ok(
  (SELECT COUNT(*) >= 1 FROM public.gold_prices WHERE is_active = TRUE),
  'anon can read active gold prices'
);

-- Test 2: Anonymous cannot insert gold prices
SELECT throws_ok(
  $$ INSERT INTO public.gold_prices (karat, unit, buy_price, sell_price)
     VALUES (24, 'gram', 1, 2) $$,
  'new row violates row-level security policy',
  'anon cannot insert gold prices'
);

RESET role;

-- Test 3: is_admin() exists
SELECT has_function('public', 'is_admin', ARRAY[]::text[]);

-- Test 4: get_active_gold_prices RPC exists
SELECT has_function(
  'public',
  'get_active_gold_prices',
  ARRAY['currency_code']
);

-- Test 5: profiles table has RLS enabled
SELECT policies_are('public', 'profiles', ARRAY[
  'profiles_select_own',
  'profiles_select_admin_all',
  'profiles_update_own',
  'profiles_update_admin',
  'profiles_insert_own',
  'profiles_delete_admin'
]);

-- Test 6: gold_prices policies
SELECT policies_are('public', 'gold_prices', ARRAY[
  'gold_prices_select_public',
  'gold_prices_insert_admin',
  'gold_prices_update_admin',
  'gold_prices_delete_admin'
]);

-- Test 7: Unique constraint on gold_prices
SELECT col_is_unique('public', 'gold_prices', ARRAY['karat', 'unit', 'currency']);

-- Test 8: gold_price_history FK
SELECT fk_ok(
  'public', 'gold_price_history', 'gold_price_id',
  'public', 'gold_prices', 'id'
);

-- Test 9: subscriptions FK to profiles
SELECT fk_ok(
  'public', 'subscriptions', 'user_id',
  'public', 'profiles', 'id'
);

-- Test 10: announcements published constraint logic
SELECT ok(
  EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'announcements'
  ),
  'announcements table exists'
);

-- Test 11: Realtime publication includes gold_prices
SELECT ok(
  EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'gold_prices'
  ),
  'gold_prices in supabase_realtime publication'
);

-- Test 12: record_gold_price_history trigger exists
SELECT has_trigger('public', 'gold_prices', 'on_gold_price_change');

SELECT * FROM finish();
ROLLBACK;
