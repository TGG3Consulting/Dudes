import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { canSendPush, saveNotifications, sendPush } from '../_shared/notifications.ts';
import { json, RequestError, serve } from '../_shared/request.ts';

const salonZone = 'Asia/Yerevan';
const localClock = new Intl.DateTimeFormat('en-GB', {
  timeZone: salonZone, hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
});

function quietAt(now: Date, start: string, end: string) {
  const time = localClock.format(now);
  const from = start.slice(0, 5), to = end.slice(0, 5);
  return from < to ? time >= from && time < to : from > to && (time >= from || time < to);
}

function fill(template: string, tokens: Record<string, string>) {
  return template.replace(/\{([^}]+)\}/g, (original, name) => tokens[name] ?? original);
}

serve(async (request) => {
  if (request.method !== 'POST') throw new RequestError(405, { error: 'method_not_allowed' });
  const token = request.headers.get('x-dudes-reminder-worker');
  if (!token || !/^[0-9a-f]{64}$/.test(token)) {
    throw new RequestError(403, { error: 'reminder_worker_required' });
  }
  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: allowed, error: authError } = await db.rpc('verify_dudes_reminder_worker', { p_token: token });
  if (authError) throw authError;
  if (allowed !== true) throw new RequestError(403, { error: 'reminder_worker_required' });
  const { data: settings, error: settingsError } = await db.from('app_settings')
    .select('quiet_start, quiet_end').eq('is_current', true).single();
  if (settingsError) throw settingsError;
  const now = new Date();
  if (quietAt(now, settings.quiet_start, settings.quiet_end)) return json({ sent: 0, quiet: true });

  const { data: configs, error: configError } = await db.from('reminder_configs')
    .select('*').eq('is_active', true);
  if (configError) throw configError;

  let sent = 0, failed = 0, inboxOnly = 0;
  for (const config of configs) {
    if (!config.title.trim() || !config.body.trim()) {
      failed++;
      continue;
    }
    const due = now.getTime() + config.offset_minutes * 60_000;
    const oldest = new Date(config.offset_minutes === 0
      ? now.getTime() - 2 * 60_000
      : Math.max(now.getTime(), due - 30 * 60_000)).toISOString();
    const latest = new Date(due).toISOString();
    for (let offset = 0; ; offset += 100) {
      const { data: bookings, error: bookingError } = await db.from('bookings')
        .select('id, user_id, altegio_record_id, datetime, service_name, staff_name, locations(name)')
        .eq('status', 'confirmed').eq('visit_status', 'pending')
        .not('altegio_record_id', 'is', null)
        .gt('datetime', oldest).lte('datetime', latest)
        .order('datetime').order('id').range(offset, offset + 99);
      if (bookingError) throw bookingError;
      if (!bookings.length) break;
      const { data: profiles, error: profileError } = await db.from('profiles')
        .select('id, full_name, notif_booking, preferred_language')
        .in('id', [...new Set(bookings.map((booking) => booking.user_id))]);
      if (profileError) throw profileError;
      const people = new Map(profiles.map((profile) => [profile.id, profile]));
      for (const booking of bookings) {
        const person = people.get(booking.user_id);
        if (!person?.notif_booking || (config.language !== 'all' && config.language !== person.preferred_language)) continue;
        const stamp = new Date().toISOString();
        const lock = {
          booking_id: booking.id,
          reminder_config_id: config.id,
          scheduled_for: booking.datetime,
          state: 'sending',
          updated_at: stamp,
        };
        const { data: inserted, error: insertError } = await db.from('reminder_logs')
          .upsert(lock, { onConflict: 'booking_id,reminder_config_id,scheduled_for', ignoreDuplicates: true })
          .select('id').maybeSingle();
        if (insertError) throw insertError;
        let log = inserted;
        if (!log) {
          const expired = new Date(now.getTime() - 120000).toISOString();
          const { data: restarted, error: restartError } = await db.from('reminder_logs')
            .update({ state: 'sending', updated_at: stamp })
            .eq('booking_id', booking.id).eq('reminder_config_id', config.id)
            .eq('scheduled_for', booking.datetime)
            .or(`state.eq.failed,and(state.eq.sending,updated_at.lt.${expired})`).select('id').maybeSingle();
          if (restartError) throw restartError;
          log = restarted;
        }
        if (!log) continue;
        const location = Array.isArray(booking.locations) ? booking.locations[0] : booking.locations;
        const language = person.preferred_language === 'hy' ? 'hy-AM'
          : person.preferred_language === 'en' ? 'en-GB' : 'ru-RU';
        const tokens = {
          'имя': person.full_name ?? '',
          'мастер': booking.staff_name ?? '',
          'время': new Intl.DateTimeFormat(language, {
            timeZone: salonZone, day: 'numeric', month: 'long', hour: '2-digit', minute: '2-digit',
          }).format(new Date(booking.datetime)),
          'услуга': booking.service_name ?? '',
          'салон': location?.name ?? '',
        };
        const input = {
          recipients: [person.id],
          title: fill(config.title, tokens),
          text: fill(config.body, tokens),
          key: log.id,
          data: {
            route: `/my-bookings/${booking.altegio_record_id}`,
            booking_id: booking.id,
          },
        };

        let savedInApp = false;
        try {
          await saveNotifications(db, { ...input, type: 'booking_reminder' });
          savedInApp = true;
          const pushId = canSendPush && Deno.env.get('DUDES_BOOKING_REMINDER_INBOX_ONLY') !== 'true'
            ? await sendPush(input) : null;
          const { error } = await db.from('reminder_logs')
            .update({ state: pushId ? 'sent' : 'inbox_only', sent_at: new Date().toISOString() })
            .eq('id', log.id).eq('updated_at', stamp);
          if (error) throw error;
          if (pushId) sent++;
          else inboxOnly++;
        } catch {
          failed++;
          if (savedInApp) inboxOnly++;
          const { error } = await db.from('reminder_logs').update({ state: 'failed' }).eq('id', log.id).eq('updated_at', stamp);
          if (error) throw error;
        }
      }
      if (bookings.length < 100) break;
    }
  }
  return json({ sent, failed, inbox_only: inboxOnly, active_rules: configs.length });
});
