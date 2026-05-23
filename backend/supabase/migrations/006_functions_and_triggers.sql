-- Werq (ወርቅ) — Business logic functions and triggers
-- Migration: 006_functions_and_triggers.sql

-- Record price history whenever gold_prices row changes
CREATE OR REPLACE FUNCTION public.record_gold_price_history()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  prev_buy NUMERIC(18, 4);
  prev_sell NUMERIC(18, 4);
BEGIN
  IF TG_OP = 'UPDATE' THEN
    prev_buy := OLD.buy_price;
    prev_sell := OLD.sell_price;

    IF OLD.buy_price IS DISTINCT FROM NEW.buy_price
       OR OLD.sell_price IS DISTINCT FROM NEW.sell_price
       OR OLD.currency IS DISTINCT FROM NEW.currency THEN
      INSERT INTO public.gold_price_history (
        gold_price_id,
        karat,
        unit,
        buy_price,
        sell_price,
        currency,
        source,
        change_buy,
        change_sell,
        recorded_by
      ) VALUES (
        NEW.id,
        NEW.karat,
        NEW.unit,
        NEW.buy_price,
        NEW.sell_price,
        NEW.currency,
        NEW.source,
        NEW.buy_price - prev_buy,
        NEW.sell_price - prev_sell,
        NEW.updated_by
      );
    END IF;
  ELSIF TG_OP = 'INSERT' THEN
    INSERT INTO public.gold_price_history (
      gold_price_id,
      karat,
      unit,
      buy_price,
      sell_price,
      currency,
      source,
      change_buy,
      change_sell,
      recorded_by
    ) VALUES (
      NEW.id,
      NEW.karat,
      NEW.unit,
      NEW.buy_price,
      NEW.sell_price,
      NEW.currency,
      NEW.source,
      0,
      0,
      NEW.updated_by
    );
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_gold_price_change ON public.gold_prices;
CREATE TRIGGER on_gold_price_change
  AFTER INSERT OR UPDATE ON public.gold_prices
  FOR EACH ROW
  EXECUTE FUNCTION public.record_gold_price_history();

-- Set updated_by from current user on gold price writes
CREATE OR REPLACE FUNCTION public.set_gold_price_updated_by()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.uid() IS NOT NULL THEN
    NEW.updated_by := auth.uid();
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS set_gold_price_updated_by_trigger ON public.gold_prices;
CREATE TRIGGER set_gold_price_updated_by_trigger
  BEFORE INSERT OR UPDATE ON public.gold_prices
  FOR EACH ROW
  EXECUTE FUNCTION public.set_gold_price_updated_by();

-- Auto-set published_at when publishing announcements
CREATE OR REPLACE FUNCTION public.handle_announcement_publish()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.is_published = TRUE AND NEW.published_at IS NULL THEN
    NEW.published_at := NOW();
  END IF;

  IF NEW.is_published = FALSE THEN
    NEW.published_at := NULL;
  END IF;

  IF auth.uid() IS NOT NULL AND TG_OP = 'INSERT' THEN
    NEW.created_by := auth.uid();
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_announcement_publish ON public.announcements;
CREATE TRIGGER on_announcement_publish
  BEFORE INSERT OR UPDATE ON public.announcements
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_announcement_publish();

-- RPC: Get active gold prices (public, optimized for Flutter)
CREATE OR REPLACE FUNCTION public.get_active_gold_prices(
  p_currency public.currency_code DEFAULT 'ETB'
)
RETURNS SETOF public.gold_prices
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT *
  FROM public.gold_prices
  WHERE is_active = TRUE
    AND currency = p_currency
  ORDER BY display_order ASC, karat DESC;
$$;

GRANT EXECUTE ON FUNCTION public.get_active_gold_prices(public.currency_code) TO anon, authenticated;

-- RPC: Get price history for charts
CREATE OR REPLACE FUNCTION public.get_gold_price_history(
  p_gold_price_id UUID,
  p_limit INTEGER DEFAULT 100,
  p_from TIMESTAMPTZ DEFAULT NULL
)
RETURNS SETOF public.gold_price_history
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT *
  FROM public.gold_price_history
  WHERE gold_price_id = p_gold_price_id
    AND (p_from IS NULL OR recorded_at >= p_from)
  ORDER BY recorded_at DESC
  LIMIT LEAST(p_limit, 500);
$$;

GRANT EXECUTE ON FUNCTION public.get_gold_price_history(UUID, INTEGER, TIMESTAMPTZ) TO anon, authenticated;

-- RPC: Get published announcements
CREATE OR REPLACE FUNCTION public.get_published_announcements(
  p_limit INTEGER DEFAULT 20
)
RETURNS SETOF public.announcements
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT *
  FROM public.announcements
  WHERE is_published = TRUE
    AND published_at <= NOW()
    AND (expires_at IS NULL OR expires_at > NOW())
  ORDER BY
    CASE priority
      WHEN 'urgent' THEN 1
      WHEN 'high' THEN 2
      WHEN 'normal' THEN 3
      WHEN 'low' THEN 4
    END,
    published_at DESC
  LIMIT LEAST(p_limit, 50);
$$;

GRANT EXECUTE ON FUNCTION public.get_published_announcements(INTEGER) TO anon, authenticated;

-- RPC: Get current user subscription
CREATE OR REPLACE FUNCTION public.get_my_subscription()
RETURNS public.subscriptions
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT s.*
  FROM public.subscriptions s
  WHERE s.user_id = auth.uid()
    AND s.status IN ('active', 'trial')
  ORDER BY s.created_at DESC
  LIMIT 1;
$$;

GRANT EXECUTE ON FUNCTION public.get_my_subscription() TO authenticated;

-- RPC: Promote user to admin (service role / migration only — blocked for regular users via RLS)
CREATE OR REPLACE FUNCTION public.promote_to_admin(target_user_id UUID)
RETURNS public.profiles
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  result public.profiles;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Only admins can promote users';
  END IF;

  UPDATE public.profiles
  SET role = 'admin'
  WHERE id = target_user_id
  RETURNING * INTO result;

  IF result IS NULL THEN
    RAISE EXCEPTION 'User not found: %', target_user_id;
  END IF;

  RETURN result;
END;
$$;

GRANT EXECUTE ON FUNCTION public.promote_to_admin(UUID) TO authenticated;

COMMENT ON FUNCTION public.get_active_gold_prices IS 'Returns all active gold prices for a currency.';
COMMENT ON FUNCTION public.get_gold_price_history IS 'Returns historical price snapshots for charts.';
COMMENT ON FUNCTION public.get_published_announcements IS 'Returns live published announcements.';
COMMENT ON FUNCTION public.get_my_subscription IS 'Returns the authenticated user active subscription.';
