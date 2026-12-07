import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../domain/campaigns_provider.dart';

final _deliveryTotalsProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, campaignId) {
  return Supabase.instance.client
      .from('dudes_campaign_delivery_totals')
      .select('audience, accepted_push_batches')
      .eq('campaign_id', campaignId)
      .maybeSingle();
});

class CampaignStatsScreen extends ConsumerWidget {
  const CampaignStatsScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaign = ref.watch(campaignProvider(campaignId));
    final totals = ref.watch(_deliveryTotalsProvider(campaignId));
    final l10n = context.l10n;
    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        titleText: l10n.campaignStatsHeading,
      ),
      body: campaign.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(campaignProvider(campaignId)),
            child: Text(l10n.retry),
          ),
        ),
        data: (value) {
          if (value == null) {
            return Center(child: Text(l10n.campaignStatsUnavailable));
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpace.space5),
            children: [
              Text(
                value.title,
                style: AppText.headingSm.copyWith(color: context.c.ink),
              ),
              if (value.sentAt != null)
                _ResultLine(l10n.campaignSentAtInfo(value.sentAtLabel)),
              totals.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => TextButton(
                  onPressed: () =>
                      ref.invalidate(_deliveryTotalsProvider(campaignId)),
                  child: Text(l10n.retry),
                ),
                data: (row) => Column(
                  children: [
                    _ResultLine(
                      l10n.campaignAudienceAtSendLabel,
                      '${row?['audience'] ?? value.recipientCount ?? '—'}',
                    ),
                    if (row != null)
                      _ResultLine(
                        l10n.campaignPushAcceptedBatches,
                        '${row['accepted_push_batches']}',
                      )
                    else
                      _ResultLine(l10n.campaignStatsUnavailable),
                  ],
                ),
              ),
              if (value.body.trim().isNotEmpty) _ResultLine(value.body),
            ],
          );
        },
      ),
    );
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine(this.label, [this.value]);

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.space3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.bodyMd.copyWith(color: context.c.ink),
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: AppSpace.space3),
            Text(value!, style: AppText.bodyMd.copyWith(color: context.c.ink)),
          ],
        ],
      ),
    );
  }
}
