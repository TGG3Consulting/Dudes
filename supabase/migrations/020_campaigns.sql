-- Add preferred_language to profiles for campaign audience filtering
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS preferred_language text NOT NULL DEFAULT 'ru'
    CHECK (preferred_language IN ('hy', 'ru', 'en'));

-- Campaigns table
CREATE TABLE public.campaigns (
  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  title          text        NOT NULL,
  body           text        NOT NULL,
  -- Audience filters
  filter_language  text      NOT NULL DEFAULT 'all'
                               CHECK (filter_language IN ('all', 'hy', 'ru', 'en')),
  filter_min_visits  integer NOT NULL DEFAULT 0,
  filter_max_visits  integer,                         -- NULL = no upper limit
  filter_min_bonus   integer NOT NULL DEFAULT 0,
  -- Status lifecycle
  status         text        NOT NULL DEFAULT 'draft'
                               CHECK (status IN ('draft', 'sending', 'sent', 'failed')),
  recipient_count integer,                            -- filled on send
  sent_at        timestamptz,
  created_at     timestamptz NOT NULL DEFAULT now(),
  created_by     uuid        REFERENCES public.profiles(id) ON DELETE SET NULL
);

ALTER TABLE public.campaigns ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins manage campaigns" ON public.campaigns
  FOR ALL
  USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );

GRANT SELECT, INSERT, UPDATE, DELETE ON public.campaigns TO authenticated;
