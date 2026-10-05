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
    const defaultCompanyId = Deno.env.get('ALTEGIO_COMPANY_ID');

    const body = await req.json();
    const company_id = body.company_id ?? defaultCompanyId;
    const phone: string = body.phone;
    const fullname: string = body.fullname;
    const email: string = body.email ?? '';
    const service_ids: number[] = body.service_ids;
    const staff_id: number = body.staff_id ?? 0;
    // datetime comes as ISO 8601 from Altegio slots, pass as-is
    const datetime: string = body.datetime;

    const payload = {
      phone,
      fullname,
      email,
      notify_by_sms: 6,
      notify_by_email: email ? 24 : 0,
      appointments: [
        {
          id: 1,
          services: service_ids,           // plain array of numbers: [10372779]
          staff_id: staff_id > 0 ? staff_id : 0,
          datetime,                         // ISO 8601: "2026-10-05T20:15:00+04:00"
        },
      ],
    };

    console.log('Booking payload:', JSON.stringify(payload));

    const res = await fetch(
      `https://api.alteg.io/api/v1/book_record/${company_id}`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${partnerToken}`,
          Accept: 'application/vnd.api.v2+json',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(payload),
      }
    );

    const responseText = await res.text();
    console.log('Altegio status:', res.status, 'body:', responseText.substring(0, 300));

    let data: unknown;
    try {
      data = JSON.parse(responseText);
    } catch {
      data = { error: 'non-json response', status: res.status, body: responseText.substring(0, 300) };
    }

    // Altegio returns 201 for success
    const httpStatus = res.status === 201 ? 200 : res.status;
    return new Response(JSON.stringify(data), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: httpStatus,
    });
  } catch (err) {
    console.error('altegio-book error:', err);
    return new Response(JSON.stringify({ error: String(err) }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 500,
    });
  }
});
