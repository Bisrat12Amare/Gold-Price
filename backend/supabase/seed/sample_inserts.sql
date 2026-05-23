-- Werq (ወርቅ) — Manual sample inserts for testing
-- Usage: psql $DATABASE_URL -f supabase/seed/sample_inserts.sql

-- Additional USD prices for multi-currency testing
INSERT INTO public.gold_prices (karat, unit, buy_price, sell_price, currency, source, display_order)
VALUES
  (24, 'gram', 78.5000, 80.2000, 'USD', 'werq_manual', 10),
  (22, 'gram', 72.1000, 73.8000, 'USD', 'werq_manual', 11)
ON CONFLICT (karat, unit, currency) DO UPDATE SET
  buy_price = EXCLUDED.buy_price,
  sell_price = EXCLUDED.sell_price,
  updated_at = NOW();

-- Draft announcement (admin only visibility)
INSERT INTO public.announcements (title, body, priority, is_published, target_audience)
VALUES (
  'Draft: Holiday hours',
  'Our trading desk will have reduced hours during the holiday.',
  'low',
  FALSE,
  'all'
);

-- Simulate price change (triggers history insert)
UPDATE public.gold_prices
SET buy_price = buy_price + 10, sell_price = sell_price + 10
WHERE karat = 24 AND unit = 'gram' AND currency = 'ETB';

SELECT 'Sample inserts applied.' AS status;
