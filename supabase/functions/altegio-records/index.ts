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
    return new Response(JSON.stringify({ error: 'Unauthorized', data: [] }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 401,
    });
  }

  try {
    const partnerToken = Deno.env.get('ALTEGIO_PARTNER_TOKEN');
    const companyId = Deno.env.get('ALTEGIO_COMPANY_ID') ?? '40432';

    console.log('partnerToken present:', !!partnerToken, 'companyId:', companyId);

    // Verify user via their JWT
    const userClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: authHeader } } }
    );

    const { data: { user }, error: userError } = await userClient.auth.getUser();
    console.log('user id:', user?.id, 'userError:', userError?.message);

    if (userError || !user) {
      return new Response(JSON.stringify({ error: 'Unauthorized: ' + (userError?.message ?? 'no user'), data: [] }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 401,
      });
    }

    // Read own profile with user JWT — RLS recursion fixed in migration 015 (is_admin() SECURITY DEFINER)
    const { data: profile, error: profileError } = await userClient
      .from('profiles')
      .select('phone')
      .eq('id', user.id)
      .single();

    console.log('profile phone:', profile?.phone, 'profileError:', profileError?.message);

    if (profileError || !profile?.phone) {
      return new Response(
        JSON.stringify({ error: 'Phone not found: ' + (profileError?.message ?? 'null phone'), data: [] }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
      );
    }

    const phone = (profile.phone as string).replace(/\s/g, '');

    const userToken = Deno.env.get('ALTEGIO_USER_TOKEN');
    const authHeader2 = userToken
      ? `Bearer ${partnerToken}, User ${userToken}`
      : `Bearer ${partnerToken}`;
    console.log('userToken present:', !!userToken);

    // Step 1: find client_id by phone via official search endpoint
    // Docs: POST /api/v1/locations/{location_id}/clients/search with quick_search filter
    const searchRes = await fetch(
      `https://api.alteg.io/api/v1/locations/${companyId}/clients/search`,
      {
        method: 'POST',
        headers: {
          Authorization: authHeader2,
          Accept: 'application/vnd.api.v2+json',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          page: 1,
          page_size: 5,
          fields: ['id', 'phone'],
          filters: [{ type: 'quick_search', state: { value: phone } }],
        }),
      }
    );
    const searchData = await searchRes.json() as { data?: { id: number; phone?: string }[] };
    console.log('Client search status:', searchRes.status, 'found:', searchData.data?.length);

    const clientId = searchData.data?.[0]?.id;
    if (!clientId) {
      console.log('Client not found in Altegio for this phone');
      return new Response(JSON.stringify({ success: true, data: [] }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      });
    }

    // Step 2: get appointments for this client_id only
    // Docs: GET /api/v1/locations/{location_id}/appointments?client_id={id}
    const now = new Date();
    const startDate = new Date(now);
    startDate.setFullYear(now.getFullYear() - 1);
    const endDate = new Date(now);
    endDate.setMonth(now.getMonth() + 6);

    const apptUrl = new URL(`https://api.alteg.io/api/v1/locations/${companyId}/appointments`);
    apptUrl.searchParams.set('client_id', String(clientId));
    apptUrl.searchParams.set('start_date', startDate.toISOString().split('T')[0]);
    apptUrl.searchParams.set('end_date', endDate.toISOString().split('T')[0]);
    apptUrl.searchParams.set('page', '1');
    apptUrl.searchParams.set('count', '50');

    console.log('Fetching appointments for client_id:', clientId);

    const res = await fetch(apptUrl.toString(), {
      headers: { Authorization: authHeader2, Accept: 'application/vnd.api.v2+json' },
    });

    const responseText = await res.text();
    console.log('Appointments status:', res.status, 'body:', responseText.substring(0, 300));

    let altegioData: { success?: boolean; data?: unknown[] };
    try {
      altegioData = JSON.parse(responseText);
    } catch {
      return new Response(
        JSON.stringify({ error: 'Altegio non-JSON: ' + responseText.substring(0, 200), data: [] }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
      );
    }

    if (!res.ok) {
      return new Response(
        JSON.stringify({ error: `Altegio HTTP ${res.status}`, data: [] }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
      );
    }

    const records = (altegioData.data as unknown[]) ?? [];
    console.log('Appointments count for client:', records.length);

    return new Response(JSON.stringify({ success: true, data: records }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    });
  } catch (err) {
    console.error('altegio-records unhandled error:', err);
    return new Response(JSON.stringify({ error: String(err), data: [] }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 500,
    });
  }
});
