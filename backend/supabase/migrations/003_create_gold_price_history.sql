-- Werq (ወርቅ) — Historical gold price snapshots
-- Migration: 003_create_gold_price_history.sql

CREATE TABLE IF NOT EXISTS public.gold_price_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  gold_price_id UUID NOT NULL REFERENCES public.gold_prices(id) ON DELETE CASCADE,
  karat SMALLINT NOT NULL CHECK (karat IN (24, 22, 21, 18, 14, 10)),
  unit public.price_unit NOT NULL,
  buy_price NUMERIC(18, 4) NOT NULL CHECK (buy_price >= 0),
  sell_price NUMERIC(18, 4) NOT NULL CHECK (sell_price >= 0),
  currency public.currency_code NOT NULL,
  source TEXT NOT NULL DEFAULT 'werq_internal',
  change_buy NUMERIC(18, 4),
  change_sell NUMERIC(18, 4),
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  recorded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  CONSTRAINT gold_price_history_sell_gte_buy CHECK (sell_price >= buy_price)
);

COMMENT ON TABLE public.gold_price_history IS 'Append-only history of gold price changes for charts and audit.';

CREATE INDEX IF NOT EXISTS idx_gold_price_history_gold_price_id ON public.gold_price_history(gold_price_id);
CREATE INDEX IF NOT EXISTS idx_gold_price_history_recorded_at ON public.gold_price_history(recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_gold_price_history_karat_currency ON public.gold_price_history(karat, currency);

-- Partition-friendly composite index for time-series queries
CREATE INDEX IF NOT EXISTS idx_gold_price_history_timeseries
  ON public.gold_price_history(gold_price_id, recorded_at DESC);
