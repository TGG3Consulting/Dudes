import { adminClient, canSendPush, saveNotifications, sendPush } from '../_shared/notifications.ts';
import { json, readBody, RequestError, serve } from '../_shared/request.ts';

serve(async (request) => {
  const body = await readBody(request);
  const db = await adminClient(request);
  const campaignId = body.campaign_id;
  if (typeof campaignId !== 'string') throw new RequestError(400, { error: 'campaign_required' });
  const { data: current, error } = await db.from('campaigns')
    .select('*').eq('id', campaignId).maybeSingle();
  if (error) throw error;
  if (!current) throw new RequestError(404, { error: 'campaign_not_found' });
  if (current.status === 'sent') return json({ success: true, recipient_count: current.recipient_count });
  if (current.status === 'sending' && Date.now() - Date.parse(current.sending_started_at) < 120000) {
    throw new RequestError(409, { error: 'campaign_sending' });
  }
  if (!current.title.trim() || !current.body.trim()) throw new RequestError(400, { error: 'campaign_empty' });
  if (!canSendPush) throw new RequestError(503, { error: 'push_not_configured' });

  const timestamp = new Date().toISOString();
  let claim = db.from('campaigns').update({ status: 'sending', sending_started_at: timestamp })
    .eq('id', campaignId).eq('status', current.status);
  claim = current.sending_started_at
    ? claim.eq('sending_started_at', current.sending_started_at)
    : claim.is('sending_started_at', null);
  const { data: locked, error: claimError } = await claim.select('id').maybeSingle();
  if (claimError) throw claimError;
  if (!locked) throw new RequestError(409, { error: 'campaign_changed' });

  try {
    const { error: prepareError } = await db.rpc('prepare_campaign_delivery', { p_campaign_id: campaignId });
    if (prepareError) throw prepareError;
    let matched = 0;
    let acceptedBatches = 0;
    for (let offset = 0; ; offset += 50) {
      const { data: batches, error: readError } = await db.from('campaign_deliveries')
        .select('*').eq('campaign_id', campaignId).order('batch_index').range(offset, offset + 49);
      if (readError) throw readError;
      for (const batch of batches) {
        matched += batch.recipients.length;
        if (batch.state === 'complete') {
          if (batch.push_id) acceptedBatches++;
          continue;
        }
        const input = {
          recipients: batch.recipients,
          title: current.title,
          text: current.body,
          data: { type: 'promo', campaign_id: campaignId },
          key: batch.id,
        };
        const pushId = await sendPush(input);
        if (pushId) acceptedBatches++;
        await saveNotifications(db, { ...input, type: 'promo' });
        const { error: recordError } = await db.from('campaign_deliveries')
          .update({ state: 'complete', push_id: pushId }).eq('id', batch.id);
        if (recordError) throw recordError;
      }
      if (batches.length < 50) break;
    }
    if (matched === 0) {
      const { error: resetError } = await db.from('campaigns')
        .update({ status: 'draft', sending_started_at: null, audience_prepared: false })
        .eq('id', campaignId).eq('sending_started_at', timestamp);
      if (resetError) throw resetError;
      throw new RequestError(409, { error: 'campaign_no_recipients' });
    }
    const { error: finalError } = await db.from('campaigns')
      .update({ status: 'sent', recipient_count: matched, sent_at: timestamp })
      .eq('id', campaignId).eq('sending_started_at', timestamp);
    if (finalError) throw finalError;
    return json({ success: true, recipient_count: matched, push_batches: acceptedBatches });
  } catch (failure) {
    const { error: saveError } = await db.from('campaigns').update({ status: 'failed' })
      .eq('id', campaignId).eq('sending_started_at', timestamp);
    if (saveError) console.error('Cannot persist campaign failure', campaignId, saveError.code);
    if (failure instanceof RequestError) throw failure;
    throw new RequestError(502, { error: 'campaign_delivery_failed' });
  }
});
