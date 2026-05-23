-- Werq (ወርቅ) — RLS policies: subscriptions
-- Source of truth; applied via migration 008_apply_policies.sql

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
