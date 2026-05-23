-- Werq (ወርቅ) — Apply all RLS policies (mirrors supabase/policies/*.sql)
-- Migration: 008_apply_policies.sql

-- ========== PROFILES ==========
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_select_admin_all" ON public.profiles;
DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_update_admin" ON public.profiles;
DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_delete_admin" ON public.profiles;

CREATE POLICY "profiles_select_own"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (id = auth.uid());

CREATE POLICY "profiles_select_admin_all"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (public.is_admin());

CREATE POLICY "profiles_update_own"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (id = auth.uid())
  WITH CHECK (
    id = auth.uid()
    AND role = (SELECT role FROM public.profiles WHERE id = auth.uid())
  );

CREATE POLICY "profiles_update_admin"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "profiles_insert_own"
  ON public.profiles FOR INSERT
  TO authenticated
  WITH CHECK (id = auth.uid());

CREATE POLICY "profiles_delete_admin"
  ON public.profiles FOR DELETE
  TO authenticated
  USING (public.is_admin());

-- ========== GOLD PRICES ==========
DROP POLICY IF EXISTS "gold_prices_select_public" ON public.gold_prices;
DROP POLICY IF EXISTS "gold_prices_insert_admin" ON public.gold_prices;
DROP POLICY IF EXISTS "gold_prices_update_admin" ON public.gold_prices;
DROP POLICY IF EXISTS "gold_prices_delete_admin" ON public.gold_prices;

CREATE POLICY "gold_prices_select_public"
  ON public.gold_prices FOR SELECT
  TO anon, authenticated
  USING (is_active = TRUE OR public.is_admin());

CREATE POLICY "gold_prices_insert_admin"
  ON public.gold_prices FOR INSERT
  TO authenticated
  WITH CHECK (public.is_admin());

CREATE POLICY "gold_prices_update_admin"
  ON public.gold_prices FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "gold_prices_delete_admin"
  ON public.gold_prices FOR DELETE
  TO authenticated
  USING (public.is_admin());

-- ========== GOLD PRICE HISTORY ==========
DROP POLICY IF EXISTS "gold_price_history_select_public" ON public.gold_price_history;
DROP POLICY IF EXISTS "gold_price_history_insert_admin" ON public.gold_price_history;
DROP POLICY IF EXISTS "gold_price_history_delete_admin" ON public.gold_price_history;

CREATE POLICY "gold_price_history_select_public"
  ON public.gold_price_history FOR SELECT
  TO anon, authenticated
  USING (TRUE);

CREATE POLICY "gold_price_history_insert_admin"
  ON public.gold_price_history FOR INSERT
  TO authenticated
  WITH CHECK (public.is_admin());

CREATE POLICY "gold_price_history_delete_admin"
  ON public.gold_price_history FOR DELETE
  TO authenticated
  USING (public.is_admin());

-- ========== SUBSCRIPTIONS ==========
DROP POLICY IF EXISTS "subscriptions_select_own" ON public.subscriptions;
DROP POLICY IF EXISTS "subscriptions_select_admin" ON public.subscriptions;
DROP POLICY IF EXISTS "subscriptions_insert_own" ON public.subscriptions;
DROP POLICY IF EXISTS "subscriptions_update_own" ON public.subscriptions;
DROP POLICY IF EXISTS "subscriptions_update_admin" ON public.subscriptions;
DROP POLICY IF EXISTS "subscriptions_delete_admin" ON public.subscriptions;

CREATE POLICY "subscriptions_select_own"
  ON public.subscriptions FOR SELECT
  TO authenticated
  USING (user_id = auth.uid());

CREATE POLICY "subscriptions_select_admin"
  ON public.subscriptions FOR SELECT
  TO authenticated
  USING (public.is_admin());

CREATE POLICY "subscriptions_insert_own"
  ON public.subscriptions FOR INSERT
  TO authenticated
  WITH CHECK (user_id = auth.uid());

CREATE POLICY "subscriptions_update_own"
  ON public.subscriptions FOR UPDATE
  TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

CREATE POLICY "subscriptions_update_admin"
  ON public.subscriptions FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "subscriptions_delete_admin"
  ON public.subscriptions FOR DELETE
  TO authenticated
  USING (public.is_admin());

-- ========== ANNOUNCEMENTS ==========
DROP POLICY IF EXISTS "announcements_select_published" ON public.announcements;
DROP POLICY IF EXISTS "announcements_select_admin" ON public.announcements;
DROP POLICY IF EXISTS "announcements_insert_admin" ON public.announcements;
DROP POLICY IF EXISTS "announcements_update_admin" ON public.announcements;
DROP POLICY IF EXISTS "announcements_delete_admin" ON public.announcements;

CREATE POLICY "announcements_select_published"
  ON public.announcements FOR SELECT
  TO anon, authenticated
  USING (
    is_published = TRUE
    AND published_at IS NOT NULL
    AND published_at <= NOW()
    AND (expires_at IS NULL OR expires_at > NOW())
  );

CREATE POLICY "announcements_select_admin"
  ON public.announcements FOR SELECT
  TO authenticated
  USING (public.is_admin());

CREATE POLICY "announcements_insert_admin"
  ON public.announcements FOR INSERT
  TO authenticated
  WITH CHECK (public.is_admin());

CREATE POLICY "announcements_update_admin"
  ON public.announcements FOR UPDATE
  TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY "announcements_delete_admin"
  ON public.announcements FOR DELETE
  TO authenticated
  USING (public.is_admin());

-- Grants for API roles
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON public.gold_prices TO anon, authenticated;
GRANT SELECT ON public.gold_price_history TO anon, authenticated;
GRANT SELECT ON public.announcements TO anon, authenticated;
GRANT ALL ON public.profiles TO authenticated;
GRANT ALL ON public.gold_prices TO authenticated;
GRANT ALL ON public.gold_price_history TO authenticated;
GRANT ALL ON public.subscriptions TO authenticated;
GRANT ALL ON public.announcements TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_authenticated() TO anon, authenticated;
