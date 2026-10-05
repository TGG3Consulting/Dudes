const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  const url = new URL(req.url);
  const companyId = url.searchParams.get('company_id') ?? Deno.env.get('ALTEGIO_COMPANY_ID');
  const staffId = url.searchParams.get('staff_id') ?? '-1';
  const date = url.searchParams.get('date') ?? '';
  const serviceIds = url.searchParams.getAll('service_ids[]');
  const partnerToken = Deno.env.get('ALTEGIO_PARTNER_TOKEN');

  const params = new URLSearchParams();
  serviceIds.forEach((id) => params.append('service_ids[]', id));

  const res = await fetch(
    `https://api.alteg.io/api/v1/book_times/${companyId}/${staffId}/${date}?${params}`,
    {
      headers: {
        Authorization: `Bearer ${partnerToken}`,
        Accept: 'application/json',
      },
    }
  );

  const data = await res.json();
  return new Response(JSON.stringify(data), {
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    status: res.status,
  });
});
