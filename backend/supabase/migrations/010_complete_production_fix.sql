-- Werq (ወርቅ) — Production repair: idempotent schema + auth profile sync
-- Run via: supabase db push

-- subscription_status on profiles (denormalized for app queries)
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS subscription_status TEXT NOT NULL DEFAULT 'free';

COMMENT ON COLUMN public.profiles.subscription_status IS 'Mirrors active subscription: free, premium, enterprise, trial';

-- Safer profile creation on auth signup (handles duplicates + missing email)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_email TEXT;
  v_name TEXT;
BEGIN
  v_email := COALESCE(
    NULLIF(TRIM(NEW.email), ''),
    NEW.raw_user_meta_data->>'email',
    'user-' || NEW.id::text || '@werq.local'
  );
  v_name := COALESCE(
    NEW.raw_user_meta_data->>'full_name',
    NEW.raw_user_meta_data->>'name',
    ''
  );

  INSERT INTO public.profiles (id, email, full_name, avatar_url, subscription_status)
  VALUES (
    NEW.id,
    v_email,
    NULLIF(v_name, ''),
    COALESCE(NEW.raw_user_meta_data->>'avatar_url', ''),
    'free'
  )
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = COALESCE(EXCLUDED.full_name, public.profiles.full_name),
    updated_at = NOW();

  RETURN NEW;
EXCEPTION
  WHEN OTHERS THEN
    RAISE WARNING 'handle_new_user failed for %: %', NEW.id, SQLERRM;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- Client-callable profile ensure (fallback if trigger delayed)
CREATE OR REPLACE FUNCTION public.ensure_profile(
  p_full_name TEXT DEFAULT NULL
)
RETURNS public.profiles
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user auth.users;
  result public.profiles;
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT * INTO v_user FROM auth.users WHERE id = auth.uid();

  INSERT INTO public.profiles (id, email, full_name, subscription_status)
  VALUES (
    auth.uid(),
    COALESCE(NULLIF(TRIM(v_user.email), ''), 'user-' || auth.uid()::text || '@werq.local'),
    p_full_name,
    'free'
  )
  ON CONFLICT (id) DO UPDATE SET
    full_name = COALESCE(EXCLUDED.full_name, public.profiles.full_name),
    email = COALESCE(EXCLUDED.email, public.profiles.email),
    updated_at = NOW()
  RETURNING * INTO result;

  IF NOT EXISTS (
    SELECT 1 FROM public.subscriptions s
    WHERE s.user_id = auth.uid() AND s.status IN ('active', 'trial')
  ) THEN
    INSERT INTO public.subscriptions (user_id, plan_type, status, starts_at)
    VALUES (auth.uid(), 'free', 'active', NOW())
    ON CONFLICT DO NOTHING;
  END IF;

  RETURN result;
END;
$$;

GRANT EXECUTE ON FUNCTION public.ensure_profile(TEXT) TO authenticated;

-- Sync subscription_status on profiles when subscription changes
CREATE OR REPLACE FUNCTION public.sync_profile_subscription_status()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE public.profiles
  SET subscription_status = CASE
    WHEN NEW.status IN ('active', 'trial') THEN NEW.plan_type::text
    ELSE 'free'
  END,
  updated_at = NOW()
  WHERE id = NEW.user_id;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_subscription_sync_profile ON public.subscriptions;
CREATE TRIGGER on_subscription_sync_profile
  AFTER INSERT OR UPDATE ON public.subscriptions
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_profile_subscription_status();

-- Allow authenticated users to insert own profile (signup fallback)
DROP POLICY IF EXISTS "profiles_insert_service" ON public.profiles;
CREATE POLICY "profiles_insert_own_signup"
  ON public.profiles FOR INSERT
  TO authenticated
  WITH CHECK (id = auth.uid());

-- Re-grant API access
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON public.profiles TO authenticated;
GRANT ALL ON public.subscriptions TO authenticated;
GRANT SELECT ON public.gold_prices TO anon, authenticated;
GRANT SELECT ON public.gold_price_history TO anon, authenticated;
GRANT SELECT ON public.announcements TO anon, authenticated;
