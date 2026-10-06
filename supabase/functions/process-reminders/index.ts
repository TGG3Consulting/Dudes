import { serve } from 'https://deno.land/std@0.177.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? ''
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''

// ── Token substitution ────────────────────────────────────────────────────────
function applyTokens(
  template: string,
  ctx: {
    clientName: string
    staffName: string
    datetime: string
    serviceName: string
    salon: string
  },
): string {
  return template
    .replaceAll('{имя}', ctx.clientName)
    .replaceAll('{мастер}', ctx.staffName)
    .replaceAll('{время}', ctx.datetime)
    .replaceAll('{услуга}', ctx.serviceName)
    .replaceAll('{салон}', ctx.salon)
}

function formatDatetime(iso: string): string {
  try {
    const d = new Date(iso)
    const pad = (n: number) => String(n).padStart(2, '0')
    return `${pad(d.getDate())}.${pad(d.getMonth() + 1)} ${pad(d.getHours())}:${pad(d.getMinutes())}`
  } catch {
    return iso
  }
}

// ── Main handler ──────────────────────────────────────────────────────────────
serve(async (_req: Request) => {
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  }

  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

    // 1. Load all active reminder configs
    const { data: configs, error: cfgErr } = await supabase
      .from('reminder_configs')
      .select('*')
      .eq('is_active', true)

    if (cfgErr) throw cfgErr
    if (!configs || configs.length === 0) {
      return new Response(JSON.stringify({ processed: 0, reason: 'no active configs' }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const now = new Date()
    let totalSent = 0

    for (const cfg of configs) {
      const offsetMs = cfg.offset_minutes * 60 * 1000

      // Window: [now + offset - 1min, now + offset + 1min)
      const windowStart = new Date(now.getTime() + offsetMs - 60_000).toISOString()
      const windowEnd = new Date(now.getTime() + offsetMs + 60_000).toISOString()

      // 2. Find bookings in this window, not cancelled, not yet reminded by this config
      const { data: bookings, error: bkErr } = await supabase
        .from('bookings')
        .select(`
          id,
          user_id,
          service_name,
          staff_name,
          datetime,
          status,
          profiles!user_id (
            full_name,
            phone
          )
        `)
        .gte('datetime', windowStart)
        .lt('datetime', windowEnd)
        .neq('status', 'cancelled')

      if (bkErr) {
        console.error('bookings query error:', bkErr)
        continue
      }
      if (!bookings || bookings.length === 0) continue

      // 3. Find already-sent logs for this config
      const bookingIds = bookings.map((b: { id: string }) => b.id)
      const { data: logs } = await supabase
        .from('reminder_logs')
        .select('booking_id')
        .eq('reminder_config_id', cfg.id)
        .in('booking_id', bookingIds)

      const sentBookingIds = new Set((logs ?? []).map((l: { booking_id: string }) => l.booking_id))

      // 4. Send notifications for un-notified bookings
      for (const booking of bookings) {
        if (sentBookingIds.has(booking.id)) continue

        const profile = Array.isArray(booking.profiles) ? booking.profiles[0] : booking.profiles
        const clientName: string = (profile as { full_name?: string; phone?: string } | null)?.full_name
          || (profile as { full_name?: string; phone?: string } | null)?.phone
          || 'Клиент'

        const ctx = {
          clientName,
          staffName: booking.staff_name ?? '',
          datetime: formatDatetime(booking.datetime),
          serviceName: booking.service_name ?? '',
          salon: "Dude's Barber Shop",
        }

        const title = applyTokens(cfg.title, ctx)
        const body = applyTokens(cfg.body, ctx)

        // 5. Call send-notification Edge Function
        try {
          await fetch(`${SUPABASE_URL}/functions/v1/send-notification`, {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              Authorization: `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`,
            },
            body: JSON.stringify({
              user_id: booking.user_id,
              title,
              body,
              type: 'booking_reminder',
              data: {
                booking_id: booking.id,
                reminder_config_id: cfg.id,
              },
            }),
          })
        } catch (sendErr) {
          console.error('send-notification error for booking', booking.id, sendErr)
          continue
        }

        // 6. Insert reminder log (UNIQUE prevents duplicates)
        const { error: logErr } = await supabase
          .from('reminder_logs')
          .insert({
            booking_id: booking.id,
            reminder_config_id: cfg.id,
          })

        if (logErr && logErr.code !== '23505') {
          // 23505 = unique_violation — already sent, ignore
          console.error('reminder_logs insert error:', logErr)
        } else {
          totalSent++
        }
      }
    }

    return new Response(JSON.stringify({ processed: totalSent }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  } catch (err) {
    console.error('process-reminders fatal error:', err)
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
