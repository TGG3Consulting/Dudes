-- ═══════════════════════════════════════════════════════════════
-- 019_reminders.sql
-- Reminder configs & logs + pg_cron schedule
-- ═══════════════════════════════════════════════════════════════

-- ── 1. Tables ────────────────────────────────────────────────────

-- Admin-configured reminder templates
CREATE TABLE IF NOT EXISTS public.reminder_configs (
  id              uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  offset_minutes  integer     NOT NULL DEFAULT 30,   -- send N minutes before booking
  title           text        NOT NULL,
  body            text        NOT NULL,              -- supports {имя}, {мастер}, {время}, {услуга}, {салон}
  language        text        NOT NULL DEFAULT 'all', -- 'all' | 'hy' | 'ru' | 'en'
  is_active       boolean     NOT NULL DEFAULT true,
  created_at      timestamptz NOT NULL DEFAULT now()
);

-- Audit log — prevents duplicate sends
CREATE TABLE IF NOT EXISTS public.reminder_logs (
  id                  uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id          uuid        NOT NULL,           -- references public.bookings(id)
  reminder_config_id  uuid        NOT NULL REFERENCES public.reminder_configs(id) ON DELETE CASCADE,
  sent_at             timestamptz NOT NULL DEFAULT now(),
  UNIQUE (booking_id, reminder_config_id)
);

-- ── 2. Row Level Security ────────────────────────────────────────

ALTER TABLE public.reminder_configs ENABLE ROW LEVEL SECURITY;

-- Admins have full access to reminder_configs
CREATE POLICY "Admins manage reminder_configs"
  ON public.reminder_configs
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Active configs are readable by authenticated users (needed by Flutter list)
CREATE POLICY "Auth read active reminder_configs"
  ON public.reminder_configs
  FOR SELECT
  USING (is_active = true AND auth.role() = 'authenticated');

ALTER TABLE public.reminder_logs ENABLE ROW LEVEL SECURITY;

-- Only service-role can write reminder_logs (called from Edge Function)
CREATE POLICY "Service role manages reminder_logs"
  ON public.reminder_logs
  FOR ALL
  USING (auth.role() = 'service_role');

-- ── 3. pg_cron: call process-reminders every minute ─────────────
-- pg_cron + pg_net must be enabled in Supabase dashboard (Database → Extensions)
-- If not yet enabled this block will fail gracefully; enable extensions then re-run.

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_extension WHERE extname = 'pg_cron'
  ) THEN
    PERFORM cron.unschedule('process-reminders');
  END IF;
EXCEPTION WHEN OTHERS THEN
  NULL; -- pg_cron not installed yet, skip
END;
$$;

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_extension WHERE extname = 'pg_cron'
  ) AND EXISTS (
    SELECT 1 FROM pg_extension WHERE extname = 'pg_net'
  ) THEN
    PERFORM cron.schedule(
      'process-reminders',
      '* * * * *',
      $$
      SELECT net.http_post(
        url     := current_setting('app.supabase_url') || '/functions/v1/process-reminders',
        headers := jsonb_build_object(
          'Content-Type',  'application/json',
          'Authorization', 'Bearer ' || current_setting('app.supabase_service_role_key')
        ),
        body    := '{}'::jsonb
      );
      $$
    );
  END IF;
EXCEPTION WHEN OTHERS THEN
  NULL; -- pg_cron/pg_net not available, skip
END;
$$;
