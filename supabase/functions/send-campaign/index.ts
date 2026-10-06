import { serve } from 'https://deno.land/std@0.177.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const ONESIGNAL_APP_ID        = Deno.env.get('ONESIGNAL_APP_ID')        ?? ''
const ONESIGNAL_REST_API_KEY  = Deno.env.get('ONESIGNAL_REST_API_KEY')  ?? ''
const SUPABASE_URL            = Deno.env.get('SUPABASE_URL')            ?? ''
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

interface Campaign {
  id: string
  title: string
  body: string
  filter_language: string
  filter_min_visits: number
  filter_max_visits: number | null
  filter_min_bonus: number
  status: string
}

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { campaign_id } = await req.json()

    if (!campaign_id) {
      return new Response(JSON.stringify({ error: 'campaign_id is required' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

    // ── 1. Load campaign ───────────────────────────────────────────────────────
    const { data: campaign, error: campaignError } = await supabase
      .from('campaigns')
      .select('*')
      .eq('id', campaign_id)
      .single()

    if (campaignError || !campaign) {
      return new Response(JSON.stringify({ error: 'Campaign not found' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const c = campaign as Campaign

    // Prevent double-sending
    if (c.status === 'sent' || c.status === 'sending') {
      return new Response(JSON.stringify({ error: `Campaign already ${c.status}` }), {
        status: 409,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // ── 2. Mark as sending ─────────────────────────────────────────────────────
    await supabase
      .from('campaigns')
      .update({ status: 'sending' })
      .eq('id', campaign_id)

    // ── 3. Filter users by audience criteria ──────────────────────────────────
    let query = supabase
      .from('profiles')
      .select('id')
      .neq('role', 'admin')
      .gte('visit_count', c.filter_min_visits)
      .gte('bonus_balance', c.filter_min_bonus)

    if (c.filter_language !== 'all') {
      query = query.eq('preferred_language', c.filter_language)
    }

    if (c.filter_max_visits !== null && c.filter_max_visits !== undefined) {
      query = query.lte('visit_count', c.filter_max_visits)
    }

    const { data: users, error: usersError } = await query

    if (usersError) {
      await supabase
        .from('campaigns')
        .update({ status: 'failed' })
        .eq('id', campaign_id)
      return new Response(JSON.stringify({ error: usersError.message }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const userIds: string[] = (users ?? []).map((u: { id: string }) => u.id)

    // ── 4. Send push via OneSignal ─────────────────────────────────────────────
    if (ONESIGNAL_APP_ID && ONESIGNAL_REST_API_KEY && userIds.length > 0) {
      const onesignalBody: Record<string, unknown> = {
        app_id: ONESIGNAL_APP_ID,
        headings: { en: c.title, ru: c.title, hy: c.title },
        contents: { en: c.body,  ru: c.body,  hy: c.body  },
        include_external_user_ids: userIds,
        channel_for_external_user_ids: 'push',
        data: { type: 'promo', campaign_id },
      }

      const osRes = await fetch('https://api.onesignal.com/notifications', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Basic ${ONESIGNAL_REST_API_KEY}`,
        },
        body: JSON.stringify(onesignalBody),
      })

      if (!osRes.ok) {
        console.error('OneSignal error:', await osRes.text())
        // Non-fatal: still mark as sent with recipient count
      }
    } else if (userIds.length === 0) {
      console.log('No matching recipients, marking as sent with 0')
    }

    // ── 5. Update campaign: sent ───────────────────────────────────────────────
    await supabase
      .from('campaigns')
      .update({
        status: 'sent',
        sent_at: new Date().toISOString(),
        recipient_count: userIds.length,
      })
      .eq('id', campaign_id)

    return new Response(
      JSON.stringify({ success: true, recipient_count: userIds.length }),
      {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )
  } catch (err) {
    console.error('send-campaign error:', err)
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
