-- Werq (ወርቅ) — Platform announcements
-- Migration: 005_create_announcements.sql

CREATE TABLE IF NOT EXISTS public.announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL CHECK (char_length(title) >= 3 AND char_length(title) <= 200),
  body TEXT NOT NULL CHECK (char_length(body) >= 1 AND char_length(body) <= 5000),
  summary TEXT CHECK (summary IS NULL OR char_length(summary) <= 300),
  priority public.announcement_priority NOT NULL DEFAULT 'normal',
  is_published BOOLEAN NOT NULL DEFAULT FALSE,
  published_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  target_audience TEXT NOT NULL DEFAULT 'all' CHECK (target_audience IN ('all', 'premium', 'free', 'admin')),
  image_url TEXT,
  action_url TEXT,
  created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT announcements_published_requires_date CHECK (
    (is_published = FALSE) OR (published_at IS NOT NULL)
  ),
  CONSTRAINT announcements_expires_after_publish CHECK (
    expires_at IS NULL OR published_at IS NULL OR expires_at > published_at
  )
);

COMMENT ON TABLE public.announcements IS 'Broadcast announcements shown in the Werq app.';

CREATE INDEX IF NOT EXISTS idx_announcements_published ON public.announcements(is_published, published_at DESC)
  WHERE is_published = TRUE;
CREATE INDEX IF NOT EXISTS idx_announcements_priority ON public.announcements(priority);
CREATE INDEX IF NOT EXISTS idx_announcements_expires_at ON public.announcements(expires_at)
  WHERE expires_at IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_announcements_created_by ON public.announcements(created_by);

CREATE TRIGGER set_announcements_updated_at
  BEFORE UPDATE ON public.announcements
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();
