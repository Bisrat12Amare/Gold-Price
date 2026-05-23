-- Werq (ወርቅ) — Supabase Realtime publication setup
-- Migration: 009_realtime_setup.sql

-- Add tables to supabase_realtime publication for live updates
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'gold_prices'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.gold_prices;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'announcements'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.announcements;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'subscriptions'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.subscriptions;
  END IF;
END $$;

-- Replica identity FULL ensures UPDATE/DELETE events include old record data
ALTER TABLE public.gold_prices REPLICA IDENTITY FULL;
ALTER TABLE public.announcements REPLICA IDENTITY FULL;
ALTER TABLE public.subscriptions REPLICA IDENTITY FULL;

COMMENT ON TABLE public.gold_prices IS 'Realtime: subscribe to postgres_changes on gold_prices for live price board.';
COMMENT ON TABLE public.announcements IS 'Realtime: subscribe to postgres_changes on announcements for live alerts.';
COMMENT ON TABLE public.subscriptions IS 'Realtime: subscribe to postgres_changes on subscriptions for plan status updates.';
