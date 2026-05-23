-- Werq (ወርቅ) — RLS policies: gold_prices
-- Source of truth; applied via migration 008_apply_policies.sql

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
