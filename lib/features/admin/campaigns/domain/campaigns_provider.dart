import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'campaign_model.dart';

// ── List of all campaigns ─────────────────────────────────────────────────────

final campaignsProvider = FutureProvider.autoDispose<List<Campaign>>((
  ref,
) async {
  final data = await Supabase.instance.client
      .from('campaigns')
      .select()
      .order('created_at', ascending: false);
  return (data as List)
      .map((e) => Campaign.fromJson(e as Map<String, dynamic>))
      .toList();
});

// ── Single campaign (for edit form) ──────────────────────────────────────────

final campaignProvider = FutureProvider.autoDispose.family<Campaign?, String>((
  ref,
  id,
) async {
  final data = await Supabase.instance.client
      .from('campaigns')
      .select()
      .eq('id', id)
      .maybeSingle();
  if (data == null) return null;
  return Campaign.fromJson(data);
});

// ── Mutation helpers ──────────────────────────────────────────────────────────

/// INSERT (id == null) or UPDATE an existing campaign.
/// Returns the saved record with server-assigned id.
Future<Campaign> saveCampaign(Campaign campaign) async {
  final client = Supabase.instance.client;
  if (campaign.id == null) {
    final data = await client
        .from('campaigns')
        .insert(campaign.toJson())
        .select()
        .single();
    return Campaign.fromJson(data);
  } else {
    final data = await client
        .from('campaigns')
        .update(campaign.toJson())
        .eq('id', campaign.id!)
        .eq('status', 'draft')
        .select()
        .single();
    return Campaign.fromJson(data);
  }
}

/// Invoke send-campaign Edge Function.
Future<void> sendCampaign(String campaignId) async {
  final session = Supabase.instance.client.auth.currentSession;
  if (session == null) throw Exception('Not authenticated');
  final res = await Supabase.instance.client.functions.invoke(
    'send-campaign',
    headers: {'Authorization': 'Bearer ${session.accessToken}'},
    body: {'campaign_id': campaignId},
  );
  if (res.status != 200) {
    final errMsg =
        (res.data as Map<String, dynamic>?)?['error'] ?? 'Unknown error';
    throw Exception('send-campaign failed: $errMsg');
  }
}

/// DELETE a draft/failed campaign.
Future<void> deleteCampaign(String campaignId) async {
  await Supabase.instance.client
      .from('campaigns')
      .delete()
      .eq('id', campaignId)
      .eq('status', 'draft')
      .select('id')
      .single();
}

typedef CampaignAudience = ({int matchingClients, int pushRecipients});

Future<CampaignAudience> getCampaignAudience({
  required String filterLanguage,
  required int filterMinVisits,
  int? filterMaxVisits,
  required int filterMinBonus,
  List<String>? filterUserIds,
}) async {
  final data = await Supabase.instance.client.rpc(
    'get_dudes_campaign_audience',
    params: {
      'p_language': filterLanguage,
      'p_min_visits': filterMinVisits,
      'p_max_visits': filterMaxVisits,
      'p_min_bonus': filterMinBonus,
      'p_user_ids': filterUserIds,
    },
  ) as Map<String, dynamic>;
  return (
    matchingClients: data['matching_clients'] as int,
    pushRecipients: data['push_recipients'] as int,
  );
}
