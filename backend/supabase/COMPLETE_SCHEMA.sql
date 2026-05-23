-- ============================================================
-- Werq (ወርቅ) — COMPLETE SCHEMA (paste in Supabase SQL Editor)
-- Project: rxkrkxnoyvupsgfoprlf
-- Run this ONCE if migrations were never pushed to cloud
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA extensions;

DO $$ BEGIN CREATE TYPE public.user_role AS ENUM ('user', 'admin');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE public.subscription_plan AS ENUM ('free', 'premium', 'enterprise');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE public.subscription_status AS ENUM ('active', 'cancelled', 'expired', 'trial', 'pending');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE public.price_unit AS ENUM ('gram', 'ounce', 'tola', 'kilogram');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE public.announcement_priority AS ENUM ('low', 'normal', 'high', 'urgent');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE public.currency_code AS ENUM ('ETB', 'USD', 'EUR', 'GBP', 'SAR', 'AED');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END; $$;

-- PROFILES
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  full_name TEXT,
  avatar_url TEXT,
  phone TEXT,
  role public.user_role NOT NULL DEFAULT 'user',
  subscription_status TEXT NOT NULL DEFAULT 'free',
  preferred_currency public.currency_code NOT NULL DEFAULT 'ETB',
  language TEXT NOT NULL DEFAULT 'am',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  last_seen_at TIMESTAMPTZ,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- GOLD PRICES
CREATE TABLE IF NOT EXISTS public.gold_prices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  karat SMALLINT NOT NULL DEFAULT 24 CHECK (karat IN (24, 22, 21, 18, 14, 10)),
  unit public.price_unit NOT NULL DEFAULT 'gram',
  buy_price NUMERIC(18, 4) NOT NULL DEFAULT 0 CHECK (buy_price >= 0),
  sell_price NUMERIC(18, 4) NOT NULL DEFAULT 0 CHECK (sell_price >= 0),
  currency public.currency_code NOT NULL DEFAULT 'ETB',
  source TEXT NOT NULL DEFAULT 'werq_internal',
  spread_percent NUMERIC(8, 4) GENERATED ALWAYS AS (
    CASE WHEN buy_price > 0 THEN ROUND(((sell_price - buy_price) / buy_price) * 100, 4) ELSE 0 END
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

-- GOLD PRICE HISTORY
CREATE TABLE IF NOT EXISTS public.gold_price_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  gold_price_id UUID NOT NULL REFERENCES public.gold_prices(id) ON DELETE CASCADE,
  karat SMALLINT NOT NULL,
  unit public.price_unit NOT NULL,
  buy_price NUMERIC(18, 4) NOT NULL,
  sell_price NUMERIC(18, 4) NOT NULL,
  currency public.currency_code NOT NULL,
  source TEXT NOT NULL DEFAULT 'werq_internal',
  change_buy NUMERIC(18, 4),
  change_sell NUMERIC(18, 4),
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  recorded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL
);

-- SUBSCRIPTIONS
CREATE TABLE IF NOT EXISTS public.subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  plan_type public.subscription_plan NOT NULL DEFAULT 'free',
  status public.subscription_status NOT NULL DEFAULT 'active',
  starts_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ends_at TIMESTAMPTZ,
  trial_ends_at TIMESTAMPTZ,
  auto_renew BOOLEAN NOT NULL DEFAULT FALSE,
  payment_provider TEXT,
  external_subscription_id TEXT,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_subscriptions_one_active_per_user
  ON public.subscriptions(user_id) WHERE status IN ('active', 'trial');

-- ANNOUNCEMENTS
CREATE TABLE IF NOT EXISTS public.announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  summary TEXT,
  priority public.announcement_priority NOT NULL DEFAULT 'normal',
  is_published BOOLEAN NOT NULL DEFAULT FALSE,
  published_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  target_audience TEXT NOT NULL DEFAULT 'all',
  image_url TEXT,
  action_url TEXT,
  created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- AUTH TRIGGER: auto profile + subscription
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_email TEXT; v_name TEXT;
BEGIN
  v_email := COALESCE(NULLIF(TRIM(NEW.email), ''), NEW.raw_user_meta_data->>'email', 'user-' || NEW.id::text || '@werq.local');
  v_name := COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', '');
  INSERT INTO public.profiles (id, email, full_name, subscription_status)
  VALUES (NEW.id, v_email, NULLIF(v_name, ''), 'free')
  ON CONFLICT (id) DO UPDATE SET email = EXCLUDED.email, full_name = COALESCE(EXCLUDED.full_name, public.profiles.full_name), updated_at = NOW();
  RETURN NEW;
END; $$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

CREATE OR REPLACE FUNCTION public.handle_new_user_subscription()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  INSERT INTO public.subscriptions (user_id, plan_type, status, starts_at)
  VALUES (NEW.id, 'free', 'active', NOW()) ON CONFLICT DO NOTHING;
  RETURN NEW;
END; $$;

DROP TRIGGER IF EXISTS on_profile_created_subscription ON public.profiles;
CREATE TRIGGER on_profile_created_subscription AFTER INSERT ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.handle_new_user_subscription();

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin' AND is_active = TRUE);
$$;

CREATE OR REPLACE FUNCTION public.ensure_profile(p_full_name TEXT DEFAULT NULL)
RETURNS public.profiles LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_user auth.users; result public.profiles;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;
  SELECT * INTO v_user FROM auth.users WHERE id = auth.uid();
  INSERT INTO public.profiles (id, email, full_name, subscription_status)
  VALUES (auth.uid(), COALESCE(NULLIF(TRIM(v_user.email), ''), 'user-' || auth.uid()::text || '@werq.local'), p_full_name, 'free')
  ON CONFLICT (id) DO UPDATE SET full_name = COALESCE(EXCLUDED.full_name, public.profiles.full_name), updated_at = NOW()
  RETURNING * INTO result;
  RETURN result;
END; $$;

GRANT EXECUTE ON FUNCTION public.ensure_profile(TEXT) TO authenticated;

CREATE OR REPLACE FUNCTION public.get_active_gold_prices(p_currency public.currency_code DEFAULT 'ETB')
RETURNS SETOF public.gold_prices LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT * FROM public.gold_prices WHERE is_active = TRUE AND currency = p_currency ORDER BY display_order ASC, karat DESC;
$$;
GRANT EXECUTE ON FUNCTION public.get_active_gold_prices(public.currency_code) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.get_gold_price_history(p_gold_price_id UUID, p_limit INTEGER DEFAULT 100, p_from TIMESTAMPTZ DEFAULT NULL)
RETURNS SETOF public.gold_price_history LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT * FROM public.gold_price_history WHERE gold_price_id = p_gold_price_id AND (p_from IS NULL OR recorded_at >= p_from)
  ORDER BY recorded_at DESC LIMIT LEAST(p_limit, 500);
$$;
GRANT EXECUTE ON FUNCTION public.get_gold_price_history(UUID, INTEGER, TIMESTAMPTZ) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.get_published_announcements(p_limit INTEGER DEFAULT 20)
RETURNS SETOF public.announcements LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT * FROM public.announcements WHERE is_published = TRUE AND published_at <= NOW()
  AND (expires_at IS NULL OR expires_at > NOW()) ORDER BY published_at DESC LIMIT LEAST(p_limit, 50);
$$;
GRANT EXECUTE ON FUNCTION public.get_published_announcements(INTEGER) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.get_my_subscription()
RETURNS public.subscriptions LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT s.* FROM public.subscriptions s WHERE s.user_id = auth.uid() AND s.status IN ('active', 'trial')
  ORDER BY s.created_at DESC LIMIT 1;
$$;
GRANT EXECUTE ON FUNCTION public.get_my_subscription() TO authenticated;

-- RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gold_prices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gold_price_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
CREATE POLICY "profiles_select_own" ON public.profiles FOR SELECT TO authenticated USING (id = auth.uid());
DROP POLICY IF EXISTS "profiles_select_admin_all" ON public.profiles;
CREATE POLICY "profiles_select_admin_all" ON public.profiles FOR SELECT TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own" ON public.profiles FOR UPDATE TO authenticated USING (id = auth.uid()) WITH CHECK (id = auth.uid());
DROP POLICY IF EXISTS "profiles_update_admin" ON public.profiles;
CREATE POLICY "profiles_update_admin" ON public.profiles FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "profiles_insert_own_signup" ON public.profiles;
CREATE POLICY "profiles_insert_own_signup" ON public.profiles FOR INSERT TO authenticated WITH CHECK (id = auth.uid());

DROP POLICY IF EXISTS "gold_prices_select_public" ON public.gold_prices;
CREATE POLICY "gold_prices_select_public" ON public.gold_prices FOR SELECT TO anon, authenticated USING (is_active = TRUE OR public.is_admin());
DROP POLICY IF EXISTS "gold_prices_insert_admin" ON public.gold_prices;
CREATE POLICY "gold_prices_insert_admin" ON public.gold_prices FOR INSERT TO authenticated WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "gold_prices_update_admin" ON public.gold_prices;
CREATE POLICY "gold_prices_update_admin" ON public.gold_prices FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "gold_prices_delete_admin" ON public.gold_prices;
CREATE POLICY "gold_prices_delete_admin" ON public.gold_prices FOR DELETE TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "gold_price_history_select_public" ON public.gold_price_history;
CREATE POLICY "gold_price_history_select_public" ON public.gold_price_history FOR SELECT TO anon, authenticated USING (TRUE);

DROP POLICY IF EXISTS "subscriptions_select_own" ON public.subscriptions;
CREATE POLICY "subscriptions_select_own" ON public.subscriptions FOR SELECT TO authenticated USING (user_id = auth.uid());
DROP POLICY IF EXISTS "subscriptions_select_admin" ON public.subscriptions;
CREATE POLICY "subscriptions_select_admin" ON public.subscriptions FOR SELECT TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS "subscriptions_insert_own" ON public.subscriptions;
CREATE POLICY "subscriptions_insert_own" ON public.subscriptions FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid());
DROP POLICY IF EXISTS "subscriptions_update_own" ON public.subscriptions;
CREATE POLICY "subscriptions_update_own" ON public.subscriptions FOR UPDATE TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
DROP POLICY IF EXISTS "subscriptions_update_admin" ON public.subscriptions;
CREATE POLICY "subscriptions_update_admin" ON public.subscriptions FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "announcements_select_published" ON public.announcements;
CREATE POLICY "announcements_select_published" ON public.announcements FOR SELECT TO anon, authenticated
  USING (is_published = TRUE AND published_at IS NOT NULL AND published_at <= NOW() AND (expires_at IS NULL OR expires_at > NOW()));
DROP POLICY IF EXISTS "announcements_select_admin" ON public.announcements;
CREATE POLICY "announcements_select_admin" ON public.announcements FOR SELECT TO authenticated USING (public.is_admin());
DROP POLICY IF EXISTS "announcements_insert_admin" ON public.announcements;
CREATE POLICY "announcements_insert_admin" ON public.announcements FOR INSERT TO authenticated WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "announcements_update_admin" ON public.announcements;
CREATE POLICY "announcements_update_admin" ON public.announcements FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "announcements_delete_admin" ON public.announcements;
CREATE POLICY "announcements_delete_admin" ON public.announcements FOR DELETE TO authenticated USING (public.is_admin());

-- Realtime
DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.gold_prices;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.announcements;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.subscriptions;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

ALTER TABLE public.gold_prices REPLICA IDENTITY FULL;
ALTER TABLE public.announcements REPLICA IDENTITY FULL;
ALTER TABLE public.subscriptions REPLICA IDENTITY FULL;

-- Seed prices
INSERT INTO public.gold_prices (karat, unit, buy_price, sell_price, currency, source, display_order, is_active)
VALUES
  (24, 'gram', 9850, 10120, 'ETB', 'werq_seed', 1, TRUE),
  (22, 'gram', 9030, 9280, 'ETB', 'werq_seed', 2, TRUE),
  (21, 'gram', 8620, 8860, 'ETB', 'werq_seed', 3, TRUE),
  (18, 'gram', 7380, 7590, 'ETB', 'werq_seed', 4, TRUE)
ON CONFLICT (karat, unit, currency) DO UPDATE SET
  buy_price = EXCLUDED.buy_price, sell_price = EXCLUDED.sell_price, updated_at = NOW();

INSERT INTO public.announcements (title, body, summary, priority, is_published, published_at, target_audience)
SELECT 'Welcome to Werq', 'Track live gold prices in Ethiopia.', 'Welcome', 'high', TRUE, NOW(), 'all'
WHERE NOT EXISTS (SELECT 1 FROM public.announcements WHERE title = 'Welcome to Werq');

SELECT 'Werq schema ready' AS status;
