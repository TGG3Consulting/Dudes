import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { authenticate, RequestError } from './request.ts';

export const appId = Deno.env.get('ONESIGNAL_APP_ID');
const pushKey = Deno.env.get('ONESIGNAL_REST_API_KEY');
export const canSendPush = Boolean(appId && pushKey);

export function internalClient(request: Request) {
  const token = Deno.env.get('DUDES_CRON_TOKEN');
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!token || request.headers.get('Authorization') !== `Bearer ${token}`) {
    throw new RequestError(403, { error: 'cron_token_required' });
  }
  if (!serviceKey) throw new RequestError(503, { error: 'service_not_configured' });
  return createClient(Deno.env.get('SUPABASE_URL')!, serviceKey);
}

export async function adminClient(request: Request) {
  const auth = await authenticate(request);
  const { data, error } = await auth.client.rpc('is_admin');
  if (error) throw error;
  if (!data) throw new RequestError(403, { error: 'admin_required' });
  return auth.admin;
}

export const preference = {
  booking_reminder: 'notif_booking',
  order_status: 'notif_orders',
  promo: 'notif_promo',
  bonus: 'notif_bonus',
  system: null,
} as const;

export type NotificationType = keyof typeof preference;

export async function sendPush(input: {
  recipients: string[];
  title: string;
  text: string;
  data: Record<string, unknown>;
  key: string;
}) {
  if (!canSendPush) throw new RequestError(503, { error: 'push_not_configured' });
  if (input.recipients.length === 0) return null;
  const response = await fetch('https://api.onesignal.com/notifications?c=push', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Key ${pushKey}` },
    body: JSON.stringify({
      app_id: appId,
      target_channel: 'push',
      include_aliases: { external_id: input.recipients },
      headings: { en: input.title },
      contents: { en: input.text },
      data: input.data,
      idempotency_key: input.key,
    }),
    signal: AbortSignal.timeout(10000),
  });
  if (!response.ok) throw new RequestError(502, { error: 'push_rejected' });
  const payload = await response.json();
  return typeof payload?.id === 'string' && payload.id.length > 0 ? payload.id : null;
}

export async function saveNotifications(
  db: Awaited<ReturnType<typeof adminClient>>,
  input: {
    recipients: string[];
    title: string;
    text: string;
    type: NotificationType;
    data: Record<string, unknown>;
    key: string;
  },
) {
  if (input.recipients.length === 0) return;
  const { error } = await db.from('notifications').upsert(input.recipients.map((userId) => ({
    user_id: userId,
    title: input.title,
    body: input.text,
    type: input.type,
    data: input.data,
    delivery_key: input.key,
  })), { onConflict: 'user_id,delivery_key', ignoreDuplicates: true });
  if (error) throw error;
}
