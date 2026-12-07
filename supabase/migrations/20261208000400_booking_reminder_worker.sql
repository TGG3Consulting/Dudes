alter table public.profiles
  add column if not exists notif_booking boolean not null default false;
grant update (notif_booking) on public.profiles to authenticated;
grant select (id, full_name, preferred_language, notif_booking) on public.profiles to service_role;
grant select (id, name) on public.locations to service_role;
grant select (is_current, quiet_start, quiet_end) on public.app_settings to service_role;

create or replace function public.verify_dudes_reminder_worker(p_token text)
returns boolean
language sql
security definer
stable
set search_path = ''
as $$
  select exists (
    select 1 from vault.decrypted_secrets
    where name = 'dudes_booking_reminder_worker'
      and sha256(convert_to(decrypted_secret, 'UTF8')) = sha256(convert_to(p_token, 'UTF8'))
  );
$$;
revoke all on function public.verify_dudes_reminder_worker(text) from public, anon, authenticated;
grant execute on function public.verify_dudes_reminder_worker(text) to service_role;

create or replace function public.dispatch_dudes_booking_reminders()
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  destination text;
  token text;
begin
  select decrypted_secret into destination from vault.decrypted_secrets
    where name = 'dudes_booking_reminder_url';
  select decrypted_secret into token from vault.decrypted_secrets
    where name = 'dudes_booking_reminder_worker';
  if destination is null or destination !~ '^https://[a-z]{20}\.supabase\.co/functions/v1/(process-reminders|process-booking-reminders)$'
     or token is null or token !~ '^[0-9a-f]{64}$' then
    raise exception 'reminder_worker_not_configured';
  end if;
  return net.http_post(
    url := destination,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-dudes-reminder-worker', token),
    body := '{}'::jsonb,
    timeout_milliseconds := 10000
  );
end
$$;
revoke all on function public.dispatch_dudes_booking_reminders() from public, anon, authenticated, service_role;

create or replace function public.configure_dudes_booking_reminders(
  p_ref text, p_function text, p_active boolean
)
returns void
language plpgsql
set search_path = ''
as $$
declare
  destination_id uuid;
  destination text;
  job_name text;
  scheduled_job bigint;
begin
  if p_ref is null or p_ref !~ '^[a-z]{20}$'
     or p_function is null or p_function not in ('process-reminders', 'process-booking-reminders') then
    raise exception 'invalid_reminder_worker_target';
  end if;
  destination := 'https://' || p_ref || '.supabase.co/functions/v1/' || p_function;
  job_name := case when p_function = 'process-reminders' then 'process-reminders' else 'dudes-booking-reminders-qa' end;
  if not exists (select 1 from vault.secrets where name = 'dudes_booking_reminder_worker') then
    perform vault.create_secret(
      replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', ''),
      'dudes_booking_reminder_worker'
    );
  end if;
  select id into destination_id from vault.secrets where name = 'dudes_booking_reminder_url';
  if destination_id is null then
    perform vault.create_secret(destination, 'dudes_booking_reminder_url');
  else
    perform vault.update_secret(destination_id, destination);
  end if;
  select jobid into scheduled_job from cron.job where jobname = job_name and username = current_user;
  if scheduled_job is null then
    scheduled_job := cron.schedule(job_name, '* * * * *', 'select public.dispatch_dudes_booking_reminders()');
  end if;
  perform cron.alter_job(job_id := scheduled_job, command := 'select public.dispatch_dudes_booking_reminders()', active := p_active);
end
$$;
revoke all on function public.configure_dudes_booking_reminders(text, text, boolean) from public, anon, authenticated, service_role;
notify pgrst, 'reload schema';
