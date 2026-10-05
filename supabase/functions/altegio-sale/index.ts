import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  try {
    const partnerToken = Deno.env.get('ALTEGIO_PARTNER_TOKEN');
    const userToken = Deno.env.get('ALTEGIO_USER_TOKEN');
    const defaultCompanyId = Deno.env.get('ALTEGIO_COMPANY_ID');

    const body = await req.json();
    const company_id = body.company_id ?? defaultCompanyId;
    const order_id: string = body.order_id;
    const comment: string = body.comment ?? `Онлайн-заказ ${order_id ?? ''}`;

    if (!order_id) {
      return new Response(JSON.stringify({ error: 'order_id required' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400,
      });
    }

    const altegioAuth = userToken
      ? `Bearer ${partnerToken}, User ${userToken}`
      : `Bearer ${partnerToken}`;
    const altegioHeaders = {
      Authorization: altegioAuth,
      Accept: 'application/vnd.api.v2+json',
      'Content-Type': 'application/json',
    };

    // 1. Fetch order items with altegio_product_id from Supabase
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    );

    const { data: orderItems, error: dbError } = await supabase
      .from('order_items')
      .select('product_id, product_name, price, quantity, products(altegio_product_id)')
      .eq('order_id', order_id);

    if (dbError || !orderItems) {
      console.error('[altegio-sale] DB error:', dbError);
      return new Response(JSON.stringify({ error: 'Failed to fetch order items' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 500,
      });
    }

    // Filter only items that have altegio_product_id mapped
    const mappedItems = orderItems.filter((i: any) => {
      const pid = (i.products as any)?.altegio_product_id;
      return pid != null && pid !== '';
    });

    if (mappedItems.length === 0) {
      console.log('[altegio-sale] No items with altegio_product_id — skipping Altegio sync');
      return new Response(JSON.stringify({ success: true, skipped: true, reason: 'no_mapped_products' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200,
      });
    }

    // 2. Get the for_sale storage
    const storagesRes = await fetch(
      `https://api.alteg.io/api/v1/storages/${company_id}`,
      { headers: altegioHeaders }
    );
    const storagesBody = await storagesRes.json();
    const storages: any[] = storagesBody?.data ?? [];
    // Prefer storage with for_sale=1, fallback to first
    const storage = storages.find((s: any) => s.for_sale === 1) ?? storages[0];

    if (!storage) {
      console.error('[altegio-sale] No storages found for company', company_id);
      return new Response(JSON.stringify({ error: 'No storage found' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 422,
      });
    }

    // 3. Build transactions array
    const transactions = mappedItems.map((i: any) => ({
      good_id: parseInt((i.products as any).altegio_product_id),
      operation_unit_type: 1,
      amount: i.quantity,
      cost_per_unit: i.price,
      discount: 0,
      cost: i.price * i.quantity,
      client_id: 0,
      supplier_id: 0,
      comment: i.product_name,
    }));

    // 4. Create sale operation (type_id=1 = Sale)
    const now = new Date().toISOString();
    const saleRes = await fetch(
      `https://api.alteg.io/api/v1/storage_operations/operation/${company_id}`,
      {
        method: 'POST',
        headers: altegioHeaders,
        body: JSON.stringify({
          type_id: 1,
          storage_id: storage.id,
          create_date: now,
          comment,
          team_member_id: 0,
          transactions,
        }),
      }
    );

    const saleBody = await saleRes.json();
    console.log('[altegio-sale] status:', saleRes.status, 'body:', JSON.stringify(saleBody).substring(0, 300));

    if (!saleRes.ok || saleBody?.success === false) {
      return new Response(JSON.stringify({ error: 'Altegio sale failed', details: saleBody }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 422,
      });
    }

    return new Response(JSON.stringify({ success: true, document_id: saleBody?.data?.document?.id }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200,
    });

  } catch (err) {
    console.error('[altegio-sale] exception:', err);
    return new Response(JSON.stringify({ error: String(err) }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 500,
    });
  }
});
