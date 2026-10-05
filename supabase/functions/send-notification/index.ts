import { serve } from 'https://deno.land/std@0.177.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const ONESIGNAL_APP_ID = Deno.env.get('ONESIGNAL_APP_ID') ?? ''
const ONESIGNAL_REST_API_KEY = Deno.env.get('ONESIGNAL_REST_API_KEY') ?? ''
const SUPABASE_URL = Deno.env.get('SUPABASE_URL') ?? ''
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''

interface SendNotificationPayload {
  user_id: string        // UUID or 'all'
  title: string
  body: string
  type: 'booking_reminder' | 'order_status' | 'promo' | 'bonus' | 'system'
  data?: Record<string, unknown>
}

serve(async (req: Request) => {
  // Allow internal calls and admin calls
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  }

  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const payload: SendNotificationPayload = await req.json()
    const { user_id, title, body, type, data = {} } = payload

    if (!title || !body || !type || !user_id) {
      return new Response(JSON.stringify({ error: 'Missing required fields' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

    // ── 1. Send push via OneSignal ──────────────────────────────────────────
    if (ONESIGNAL_APP_ID && ONESIGNAL_REST_API_KEY) {
      const onesignalBody: Record<string, unknown> = {
        app_id: ONESIGNAL_APP_ID,
        headings: { en: title, ru: title },
        contents: { en: body,  ru: body  },
        data,
      }

      if (user_id === 'all') {
        onesignalBody['included_segments'] = ['All']
      } else {
        onesignalBody['include_external_user_ids'] = [user_id]
        onesignalBody['channel_for_external_user_ids'] = 'push'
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
        const err = await osRes.text()
        console.error('OneSignal error:', err)
      }
    }

    // ── 2. Insert in-app notification record(s) ─────────────────────────────
    if (user_id === 'all') {
      // For broadcasts, fetch all user IDs and bulk insert
      const { data: users } = await supabase.from('profiles').select('id')
      const rows = (users ?? []).map((u: { id: string }) => ({
        user_id: u.id,
        title,
        body,
        type,
        data,
      }))
      if (rows.length > 0) {
        await supabase.from('notifications').insert(rows)
      }
    } else {
      const { error: insertError } = await supabase.from('notifications').insert({
        user_id,
        title,
        body,
        type,
        data,
      })
      if (insertError) {
        console.error('Insert error:', JSON.stringify(insertError))
      }
    }

    return new Response(JSON.stringify({ success: true }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  } catch (err) {
    console.error('send-notification error:', err)
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
