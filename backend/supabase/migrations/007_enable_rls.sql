-- Werq (ወርቅ) — Enable Row Level Security on all tables
-- Migration: 007_enable_rls.sql

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gold_prices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gold_price_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;

-- Force RLS for table owners (except service_role bypass)
ALTER TABLE public.profiles FORCE ROW LEVEL SECURITY;
ALTER TABLE public.gold_prices FORCE ROW LEVEL SECURITY;
ALTER TABLE public.gold_price_history FORCE ROW LEVEL SECURITY;
ALTER TABLE public.subscriptions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.announcements FORCE ROW LEVEL SECURITY;
