-- Werq (ወርቅ) — RLS policies: gold_price_history
-- Source of truth; applied via migration 008_apply_policies.sql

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
