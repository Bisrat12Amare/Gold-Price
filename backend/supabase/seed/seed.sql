-- Werq (ወርቅ) — Development seed data
-- Run: supabase db reset (applies migrations + seed)
-- Or: psql -f supabase/seed/seed.sql

-- ============================================================
-- NOTE: Auth users must exist in auth.users before profiles.
-- For local dev, run scripts/create-test-users.ts first, OR
-- sign up via Supabase Auth then run the profile/admin updates below.
-- ============================================================

-- Sample gold prices (ETB per gram) — Ethiopian market reference values
INSERT INTO public.gold_prices (karat, unit, buy_price, sell_price, currency, source, display_order, is_active)
VALUES
  (24, 'gram', 9850.0000, 10120.0000, 'ETB', 'werq_seed', 1, TRUE),
  (22, 'gram', 9030.0000, 9280.0000, 'ETB', 'werq_seed', 2, TRUE),
  (21, 'gram', 8620.0000, 8860.0000, 'ETB', 'werq_seed', 3, TRUE),
  (18, 'gram', 7380.0000, 7590.0000, 'ETB', 'werq_seed', 4, TRUE),
  (24, 'tola', 114920.0000, 118080.0000, 'ETB', 'werq_seed', 5, TRUE),
  (24, 'ounce', 306400.0000, 314820.0000, 'ETB', 'werq_seed', 6, TRUE)
ON CONFLICT (karat, unit, currency) DO UPDATE SET
  buy_price = EXCLUDED.buy_price,
  sell_price = EXCLUDED.sell_price,
  source = EXCLUDED.source,
  display_order = EXCLUDED.display_order,
  is_active = EXCLUDED.is_active,
  updated_at = NOW();

-- Sample announcements
INSERT INTO public.announcements (title, body, summary, priority, is_published, published_at, target_audience)
VALUES
  (
    'ወርቅ ወደ አዲስ ስሪት ተሻሽሏል',
    'አዲሱ Werq መተግበሪያ ተጨማሪ ችሎታዎች፣ ፈጣን ዋጋ ማዘመኛ እና የታሪክ ግራፍ ያካትታል። አሁኑኑ ያዘምኑ!',
    'አዲስ ስሪት ይገኛል',
    'high',
    TRUE,
    NOW() - INTERVAL '1 day',
    'all'
  ),
  (
    'የወርቅ ዋጋ ትንተና',
    'የዓለም ገበያ ተጽእኖ ምክንያት የወርቅ ዋጋ ትንሽ ጭማሪ አሳይቷል። ዝርዝር ትንተና በመተግበሪያው ውስጥ ይመልከቱ።',
    'የዋጋ ትንተና',
    'normal',
    TRUE,
    NOW() - INTERVAL '3 hours',
    'all'
  ),
  (
    'Premium — Unlimited price alerts',
    'Upgrade to Premium for unlimited push alerts when gold prices move beyond your threshold.',
    'Premium feature highlight',
    'normal',
    TRUE,
    NOW() - INTERVAL '6 hours',
    'free'
  );

-- Promote seed admin profile (run after test admin user exists)
-- Replace UUID with your admin user id from auth.users
DO $$
DECLARE
  admin_id UUID;
BEGIN
  SELECT id INTO admin_id
  FROM auth.users
  WHERE email = 'admin@werq.app'
  LIMIT 1;

  IF admin_id IS NOT NULL THEN
    UPDATE public.profiles
    SET role = 'admin', full_name = 'Werq Admin'
    WHERE id = admin_id;

    IF NOT EXISTS (
      SELECT 1 FROM public.subscriptions
      WHERE user_id = admin_id AND status IN ('active', 'trial')
    ) THEN
      UPDATE public.subscriptions
      SET status = 'cancelled', updated_at = NOW()
      WHERE user_id = admin_id AND status IN ('active', 'trial');

      INSERT INTO public.subscriptions (user_id, plan_type, status, starts_at, ends_at, auto_renew)
      VALUES (admin_id, 'enterprise', 'active', NOW(), NOW() + INTERVAL '1 year', TRUE);
    END IF;
  END IF;
END $$;

DO $$
DECLARE
  user_id UUID;
BEGIN
  SELECT id INTO user_id
  FROM auth.users
  WHERE email = 'user@werq.app'
  LIMIT 1;

  IF user_id IS NOT NULL THEN
    UPDATE public.profiles
    SET full_name = 'Test User', preferred_currency = 'ETB'
    WHERE id = user_id;

    IF NOT EXISTS (
      SELECT 1 FROM public.subscriptions s
      WHERE s.user_id = user_id AND s.plan_type = 'premium' AND s.status = 'trial'
    ) THEN
      UPDATE public.subscriptions
      SET status = 'cancelled', updated_at = NOW()
      WHERE user_id = user_id AND status IN ('active', 'trial');

      INSERT INTO public.subscriptions (user_id, plan_type, status, starts_at, trial_ends_at)
      VALUES (user_id, 'premium', 'trial', NOW(), NOW() + INTERVAL '14 days');
    END IF;
  END IF;
END $$;
