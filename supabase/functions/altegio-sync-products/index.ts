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

    const body = await req.json().catch(() => ({}));
    const company_id = body.company_id ?? defaultCompanyId;

    const altegioAuth = userToken
      ? `Bearer ${partnerToken}, User ${userToken}`
      : `Bearer ${partnerToken}`;
    const altegioHeaders = {
      Authorization: altegioAuth,
      Accept: 'application/vnd.api.v2+json',
      'Content-Type': 'application/json',
    };

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    );

    // 1. Get for_sale storage id
    const storagesRes = await fetch(
      `https://api.alteg.io/api/v1/storages/${company_id}`,
      { headers: altegioHeaders },
    );
    const storagesBody = await storagesRes.json();
    const storages: any[] = storagesBody?.data ?? [];
    const forSaleStorage = storages.find((s: any) => s.for_sale === 1) ?? storages[0];
    const forSaleStorageId: number | null = forSaleStorage?.id ?? null;
    console.log('[sync] for_sale storage:', forSaleStorageId, forSaleStorage?.title);

    // 2. Get all products (paginated)
    const allProducts: any[] = [];
    let page = 1;
    while (true) {
      const listRes = await fetch(
        `https://api.alteg.io/api/v1/locations/${company_id}/products?page=${page}&count=100`,
        { headers: altegioHeaders },
      );
      const listBody = await listRes.json();
      const chunk: any[] = listBody?.data ?? [];
      if (chunk.length === 0) break;
      allProducts.push(...chunk);
      if (chunk.length < 100) break;
      page++;
    }
    console.log('[sync] total products from Altegio:', allProducts.length);

    if (allProducts.length === 0) {
      return new Response(
        JSON.stringify({ success: true, synced: 0, message: 'No products in Altegio' }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // 3. For each product, fetch detail (actual_amounts = stock per storage)
    let synced = 0;
    for (const p of allProducts) {
      const goodId: number = p.good_id ?? p.id;
      if (!goodId) continue;

      // Fetch individual product for stock data
      let stock = 0;
      try {
        const detailRes = await fetch(
          `https://api.alteg.io/api/v1/locations/${company_id}/products/${goodId}`,
          { headers: altegioHeaders },
        );
        const detailBody = await detailRes.json();
        const detail = Array.isArray(detailBody?.data) ? detailBody.data[0] : detailBody?.data;
        if (detail && Array.isArray(detail.actual_amounts)) {
          if (forSaleStorageId != null) {
            const entry = detail.actual_amounts.find((a: any) => a.storage_id === forSaleStorageId);
            stock = Math.max(0, Math.floor(entry?.amount ?? 0));
          } else {
            // Sum all storages if no for_sale storage found
            stock = Math.max(0, Math.floor(
              detail.actual_amounts.reduce((sum: number, a: any) => sum + (a.amount ?? 0), 0)
            ));
          }
        }
      } catch (e) {
        console.warn(`[sync] failed to get detail for good_id=${goodId}:`, e);
      }

      // price: Altegio stores cost in minor units (× 100), divide to get AMD
      const rawCost: number = p.cost ?? 0;
      const price: number = rawCost > 0 ? rawCost / 100 : 0;

      const name: string = p.title ?? p.value ?? `Товар ${goodId}`;

      // Try update first, then insert (avoids onConflict constraint issues)
      const { data: existing } = await supabase
        .from('products')
        .select('id')
        .eq('altegio_product_id', String(goodId))
        .maybeSingle();

      let error: any = null;
      if (existing?.id) {
        const res = await supabase
          .from('products')
          .update({ name, price, stock, is_active: true })
          .eq('id', existing.id);
        error = res.error;
      } else {
        const res = await supabase
          .from('products')
          .insert({ name, price, stock, is_active: true, altegio_product_id: String(goodId) });
        error = res.error;
      }

      if (error) {
        console.error(`[sync] error for good_id=${goodId}:`, error.message);
        if (synced === 0 && allProducts.indexOf(p) === 0) {
          // Return first error immediately for debugging
          return new Response(
            JSON.stringify({ success: false, error: error.message, good_id: goodId, name }),
            { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 422 },
          );
        }
      } else {
        synced++;
      }
    }

    console.log(`[sync] done. synced=${synced} / total=${allProducts.length}`);
    return new Response(
      JSON.stringify({ success: true, synced, total: allProducts.length }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    console.error('[sync] exception:', err);
    return new Response(
      JSON.stringify({ error: String(err) }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 500 },
    );
  }
});
