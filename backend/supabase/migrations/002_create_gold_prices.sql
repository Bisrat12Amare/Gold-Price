-- Werq (ወርቅ) — Current gold prices (live board)
-- Migration: 002_create_gold_prices.sql

CREATE TABLE IF NOT EXISTS public.gold_prices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  karat SMALLINT NOT NULL CHECK (karat IN (24, 22, 21, 18, 14, 10)),
  unit public.price_unit NOT NULL DEFAULT 'gram',
  buy_price NUMERIC(18, 4) NOT NULL CHECK (buy_price >= 0),
  sell_price NUMERIC(18, 4) NOT NULL CHECK (sell_price >= 0),
  currency public.currency_code NOT NULL DEFAULT 'ETB',
  source TEXT NOT NULL DEFAULT 'werq_internal',
  spread_percent NUMERIC(8, 4) GENERATED ALWAYS AS (
    CASE
      WHEN buy_price > 0 THEN ROUND(((sell_price - buy_price) / buy_price) * 100, 4)
      ELSE 0
    END
  ) STORED,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  display_order SMALLINT NOT NULL DEFAULT 0,
  notes TEXT,
  updated_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT gold_prices_sell_gte_buy CHECK (sell_price >= buy_price),
  CONSTRAINT gold_prices_unique_karat_unit_currency UNIQUE (karat, unit, currency)
);

COMMENT ON TABLE public.gold_prices IS 'Current live gold prices displayed in the app.';
COMMENT ON COLUMN public.gold_prices.spread_percent IS 'Auto-calculated spread between sell and buy price.';

CREATE INDEX IF NOT EXISTS idx_gold_prices_active ON public.gold_prices(is_active) WHERE is_active = TRUE;
CREATE INDEX IF NOT EXISTS idx_gold_prices_karat ON public.gold_prices(karat);
CREATE INDEX IF NOT EXISTS idx_gold_prices_currency ON public.gold_prices(currency);
CREATE INDEX IF NOT EXISTS idx_gold_prices_display_order ON public.gold_prices(display_order);

CREATE TRIGGER set_gold_prices_updated_at
  BEFORE UPDATE ON public.gold_prices
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();
