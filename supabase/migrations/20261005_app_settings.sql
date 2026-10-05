-- app_settings: single-row table for app-wide configuration
CREATE TABLE IF NOT EXISTS public.app_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cancel_before_minutes INTEGER NOT NULL DEFAULT 120,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins can manage settings"
  ON public.app_settings FOR ALL
  USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );

CREATE POLICY "Authenticated users can read settings"
  ON public.app_settings FOR SELECT
  USING (auth.uid() IS NOT NULL);

-- Ensure exactly one row exists
INSERT INTO public.app_settings (cancel_before_minutes)
SELECT 120
WHERE NOT EXISTS (SELECT 1 FROM public.app_settings);
