-- Restore the admin's reminder configuration without activating the legacy sender.
create table if not exists public.reminder_configs (
  id uuid primary key default gen_random_uuid(),
  offset_minutes integer not null default 30 check (offset_minutes >= 0),
  title text not null,
  body text not null,
  language text not null default 'all' check (language in ('all', 'hy', 'ru', 'en')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.reminder_configs enable row level security;
revoke all on public.reminder_configs from public, anon, authenticated;
grant select, insert, update, delete on public.reminder_configs to authenticated;

drop policy if exists "Auth read active reminder_configs" on public.reminder_configs;
drop policy if exists "Admins manage reminder_configs" on public.reminder_configs;
create policy "Admins manage reminder_configs"
  on public.reminder_configs
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create table if not exists public.reminder_logs (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null,
  reminder_config_id uuid not null references public.reminder_configs(id) on delete cascade,
  sent_at timestamptz not null default now()
);

alter table public.reminder_logs
  add column if not exists state text not null default 'sent',
  add column if not exists updated_at timestamptz not null default now(),
  add column if not exists scheduled_for timestamptz;

update public.reminder_logs log
set scheduled_for = booking.datetime
from public.bookings booking
where log.booking_id = booking.id and log.scheduled_for is null;

alter table public.reminder_logs
  drop constraint if exists reminder_logs_booking_id_reminder_config_id_key;
create unique index if not exists reminder_instance_key
  on public.reminder_logs (booking_id, reminder_config_id, scheduled_for);

alter table public.reminder_logs enable row level security;
revoke all on public.reminder_logs from public, anon, authenticated;
grant select, insert, update on public.reminder_logs to service_role;
grant select on public.reminder_configs to service_role;

-- Older jobs were provisioned before authentication and delivery checks.
-- Leave protected installs alone and stop the old HTTP job before exposing the tables.
do $cron$
declare
  legacy_job bigint;
begin
  if to_regclass('cron.job') is null then return; end if;
  select jobid into legacy_job
  from cron.job
  where jobname = 'process-reminders' and active
    and command ilike '%net.http_post%'
    and command not ilike '%dispatch_dudes_reminders%';
  if legacy_job is not null then
    perform cron.alter_job(job_id := legacy_job, active := false);
  end if;
end
$cron$;

notify pgrst, 'reload schema';
