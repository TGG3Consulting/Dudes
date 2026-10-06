import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const body = await req.json();
    console.log('altegio-webhook payload:', JSON.stringify(body).substring(0, 500));

    // Altegio sends: { company_id, event_type, object: { id, status, visit_attendance, ... } }
    const record = body?.object ?? body?.data ?? body;

    // Statuses: 0=no_show, 1=waiting, 2=with_master, 3=served, 4=confirmed, 5=cancelled
    // visit_attendance=1 means the client actually attended
    const visitAttendance = record?.visit_attendance;
    const status = record?.status;
    const isConfirmed =
      visitAttendance === 1 || status === 3 || status === 4;

    if (!isConfirmed) {
      console.log('Not a confirmed visit, skipping. visit_attendance:', visitAttendance, 'status:', status);
      return new Response(JSON.stringify({ ok: true, skipped: true }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      });
    }

    const altegioRecordId = record?.id;
    if (!altegioRecordId) {
      console.error('No record id in webhook payload');
      return new Response(JSON.stringify({ error: 'no_record_id' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 400,
      });
    }

    // Use service role to bypass RLS
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    );

    // Find booking by altegio_record_id
    const { data: booking, error: bookingError } = await supabase
      .from('bookings')
      .select('id, user_id, price, visit_status')
      .eq('altegio_record_id', altegioRecordId)
      .maybeSingle();

    if (bookingError) {
      console.error('DB error finding booking:', bookingError);
      return new Response(JSON.stringify({ error: bookingError.message }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 500,
      });
    }

    if (!booking) {
      console.log('Booking not found for altegio_record_id:', altegioRecordId);
      // Return 200 so Altegio doesn't retry — record may be from a different channel
      return new Response(JSON.stringify({ ok: true, not_found: true }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      });
    }

    // Idempotent: skip already processed
    if (booking.visit_status !== 'pending') {
      console.log('Booking already processed:', booking.visit_status);
      return new Response(JSON.stringify({ ok: true, already_processed: true }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      });
    }

    // Get user's current visit count for loyalty tier calculation
    const { data: profile } = await supabase
      .from('profiles')
      .select('visit_count')
      .eq('id', booking.user_id)
      .maybeSingle();

    const visitCount = (profile?.visit_count as number) ?? 0;

    // Find applicable loyalty tier (highest tier the user qualifies for)
    const { data: tiers } = await supabase
      .from('loyalty_tiers')
      .select('min_visits, bonus_percent')
      .order('min_visits', { ascending: false });

    let bonusPercent = 3.0; // Bronze default
    if (tiers && tiers.length > 0) {
      for (const tier of tiers) {
        if (visitCount >= tier.min_visits) {
          bonusPercent = tier.bonus_percent as number;
          break;
        }
      }
    }

    const amount = Number(booking.price ?? 0);
    const earnAmount = Math.round(amount * bonusPercent / 100);

    console.log(
      `Confirming booking ${booking.id}: amount=${amount}, tier=${bonusPercent}%, earn=${earnAmount}`,
    );

    // Call confirm_visit_webhook RPC (service-role-safe variant, see migration 019)
    const { data: result, error: rpcError } = await supabase.rpc(
      'confirm_visit_webhook',
      {
        p_booking_id: booking.id,
        p_amount: amount,
        p_earn_amount: earnAmount,
      },
    );

    if (rpcError) {
      console.error('confirm_visit_webhook RPC error:', rpcError);
      return new Response(JSON.stringify({ error: rpcError.message }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 500,
      });
    }

    if (result && typeof result === 'object' && result.error) {
      console.error('confirm_visit_webhook logic error:', result);
      return new Response(JSON.stringify({ error: result.error }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 500,
      });
    }

    console.log('confirm_visit_webhook success:', result);
    return new Response(JSON.stringify({ ok: true, result }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    });
  } catch (err) {
    console.error('altegio-webhook unhandled error:', err);
    return new Response(JSON.stringify({ error: String(err) }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 500,
    });
  }
});

// НАСТРОЙКА: В панели Altegio (Настройки → Интеграции → Webhooks) добавить URL:
// https://ycwdiotwqirjjxzhggac.supabase.co/functions/v1/altegio-webhook
// События: record_status_changed
