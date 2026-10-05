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
    const partnerToken = Deno.env.get('ALTEGIO_PARTNER_TOKEN');
    const userToken = Deno.env.get('ALTEGIO_USER_TOKEN');
    const defaultCompanyId = Deno.env.get('ALTEGIO_COMPANY_ID');

    const body = await req.json();
    const company_id = body.company_id ?? defaultCompanyId;
    const record_id: number = body.record_id;

    if (!record_id) {
      return new Response(JSON.stringify({ error: 'record_id required' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 400,
      });
    }

    const altegioAuth = userToken
      ? `Bearer ${partnerToken}, User ${userToken}`
      : `Bearer ${partnerToken}`;

    // Try 1: B2B endpoint — requires location management rights (added in Altegio admin)
    console.log(`[cancel] DELETE /locations/${company_id}/appointments/${record_id}`);
    const res = await fetch(
      `https://api.alteg.io/api/v1/locations/${company_id}/appointments/${record_id}`,
      {
        method: 'DELETE',
        headers: {
          Authorization: altegioAuth,
          Accept: 'application/vnd.api.v2+json',
          'Content-Type': 'application/json',
        },
      }
    );

    const responseText = await res.text();
    console.log(`[cancel] status: ${res.status} body: ${responseText.substring(0, 200)}`);

    if (res.status === 204 || res.ok) {
      return new Response(JSON.stringify({ success: true }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      });
    }

    // Try 2: public booking API with record_hash from DB
    const authHeader = req.headers.get('Authorization');
    if (authHeader) {
      try {
        const supabaseAdmin = createClient(
          Deno.env.get('SUPABASE_URL')!,
          Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
        );
        const { data: booking } = await supabaseAdmin
          .from('bookings')
          .select('record_hash')
          .eq('altegio_record_id', record_id)
          .maybeSingle();
        const recordHash = booking?.record_hash as string | null;
        console.log(`[cancel] record_hash from DB: ${recordHash ? 'found' : 'null'}`);

        if (recordHash) {
          const res2 = await fetch(
            `https://api.alteg.io/api/v1/user/records/${record_id}/${recordHash}`,
            {
              method: 'DELETE',
              headers: {
                Authorization: altegioAuth,
                Accept: 'application/vnd.api.v2+json',
                'Content-Type': 'application/json',
              },
            }
          );
          const text2 = await res2.text();
          console.log(`[cancel] attempt2 status: ${res2.status} body: ${text2.substring(0, 200)}`);
          if (res2.status === 204 || res2.ok) {
            return new Response(JSON.stringify({ success: true }), {
              headers: { ...corsHeaders, 'Content-Type': 'application/json' },
              status: 200,
            });
          }
        }
      } catch (e) {
        console.log(`[cancel] DB/attempt2 error: ${e}`);
      }
    }

    let data: unknown;
    try { data = JSON.parse(responseText); } catch { data = { error: `HTTP ${res.status}`, body: responseText }; }
    return new Response(JSON.stringify(data), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: res.status,
    });

  } catch (err) {
    console.error('altegio-cancel error:', err);
    return new Response(JSON.stringify({ error: String(err) }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 500,
    });
  }
});
