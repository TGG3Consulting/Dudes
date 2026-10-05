import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return new Response(JSON.stringify({ error: 'Unauthorized', total: 0, attended: 0 }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 401,
    });
  }

  try {
    const partnerToken = Deno.env.get('ALTEGIO_PARTNER_TOKEN');
    const userToken = Deno.env.get('ALTEGIO_USER_TOKEN');
    const companyId = Deno.env.get('ALTEGIO_COMPANY_ID') ?? '40432';

    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    );
    const userClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: authHeader } } }
    );

    const { data: { user }, error: userError } = await userClient.auth.getUser();
    if (userError || !user) {
      return new Response(JSON.stringify({ error: 'Unauthorized', total: 0, attended: 0 }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 401,
      });
    }

    const { data: profile, error: profileError } = await userClient
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .maybeSingle();

    console.log('Profile lookup:', JSON.stringify({ role: profile?.role, error: profileError?.message }));

    if (profile?.role !== 'admin') {
      return new Response(JSON.stringify({ error: 'Forbidden', role: profile?.role ?? null, total: 0, attended: 0 }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 403,
      });
    }

    const altegioAuth = userToken
      ? `Bearer ${partnerToken}, User ${userToken}`
      : `Bearer ${partnerToken}`;

    const today = new Date().toISOString().split('T')[0];

    const url = new URL(`https://api.alteg.io/api/v1/records/${companyId}`);
    url.searchParams.set('start_date', today);
    url.searchParams.set('end_date', today);
    url.searchParams.set('count', '200');
    url.searchParams.set('page', '1');

    console.log('Fetching visits for today:', today, 'companyId:', companyId);

    const res = await fetch(url.toString(), {
      headers: {
        Authorization: altegioAuth,
        Accept: 'application/vnd.api.v2+json',
      },
    });

    const text = await res.text();
    console.log('Altegio response status:', res.status, 'body[:300]:', text.substring(0, 300));

    let data: { success?: boolean; data?: unknown[] };
    try {
      data = JSON.parse(text);
    } catch {
      return new Response(JSON.stringify({ error: 'Parse error', total: 0, attended: 0 }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      });
    }

    const records = (data.data as any[]) ?? [];
    // attendance: 1 = visited, 0 = not set, -1 = no-show
    // Use loose == to handle string "1" or number 1
    const nonDeleted = records.filter((r) => r.deleted !== true);
    const total = nonDeleted.length;
    // eslint-disable-next-line eqeqeq
    const attended = nonDeleted.filter((r) => r.attendance == 1).length;

    // Log first record structure for debugging
    if (records.length > 0) {
      const sample = records[0];
      console.log('Sample record fields:', JSON.stringify({
        id: sample.id,
        date: sample.date,
        datetime: sample.datetime,
        attendance: sample.attendance,
        attendanceType: typeof sample.attendance,
        status: sample.status,
        deleted: sample.deleted,
      }));
    } else {
      console.log('No records returned from Altegio for today:', today);
      console.log('Full response preview:', text.substring(0, 500));
    }

    console.log('total (non-deleted):', total, 'attended:', attended);

    return new Response(JSON.stringify({ success: true, total, attended }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    });
  } catch (err) {
    console.error('altegio-visits-today error:', err);
    return new Response(JSON.stringify({ error: String(err), total: 0, attended: 0 }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 500,
    });
  }
});
