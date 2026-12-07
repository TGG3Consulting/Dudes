import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../domain/campaign_model.dart';
import '../domain/campaigns_provider.dart';

class CampaignsListScreen extends ConsumerWidget {
  const CampaignsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignsAsync = ref.watch(campaignsProvider);

    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.space2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text(
        context.l10n.adminBadgeLabel,
        style: AppText.caption.copyWith(color: context.c.accent),
      ),
    );

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.campaignsTitle,
              style: AppText.headingSm.copyWith(color: context.c.ink),
            ),
            const SizedBox(width: AppSpace.space2),
            adminBadge,
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: campaignsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(context.l10n.requestFailed,
                        textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () => ref.invalidate(campaignsProvider),
                      child: Text(context.l10n.retry),
                    ),
                  ],
                ),
              ),
              data: (campaigns) {
                if (campaigns.isEmpty) {
                  return Center(
                    child: Text(
                      context.l10n.createCampaignButton,
                      style: AppText.caption.copyWith(
                        color: context.c.inkMuted,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.space5,
                    vertical: AppSpace.space4,
                  ),
                  itemCount: campaigns.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpace.space3),
                  itemBuilder: (context, i) {
                    final c = campaigns[i];
                    return GestureDetector(
                      onTap: () => context.push(
                        '/admin/campaigns/${c.id}${c.isSent ? '/stats' : ''}',
                      ),
                      child: _CampaignCard(campaign: c),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpace.space5,
              AppSpace.space3,
              AppSpace.space5,
              AppSpace.space5 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: context.c.bgBase,
              border: Border(top: BorderSide(color: context.c.line)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: campaignsAsync.hasValue && !campaignsAsync.hasError
                    ? () => context.push('/admin/campaigns/new')
                    : null,
                icon: const Icon(Icons.add),
                label: Text(context.l10n.createCampaignButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final Campaign campaign;
  const _CampaignCard({required this.campaign});

  Widget _statusBadge(BuildContext context) {
    Color bg;
    Color border;
    Color text;
    String label;

    switch (campaign.status) {
      case 'sending':
        bg = context.c.accentWash;
        border = context.c.accent;
        text = context.c.accent;
        label = context.l10n.campaignStatusSending;
        break;
      case 'sent':
        bg = context.c.successWash;
        border = context.c.success;
        text = context.c.success;
        label = context.l10n.campaignStatusSent;
        break;
      case 'failed':
        bg = context.c.errorWash;
        border = context.c.error;
        text = context.c.error;
        label = context.l10n.campaignStatusError;
        break;
      default: // draft
        bg = context.c.bgRaised;
        border = context.c.line;
        text = context.c.inkMuted;
        label = context.l10n.campaignStatusDraft;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.space2,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: border),
      ),
      child: Text(label, style: AppText.caption.copyWith(color: text)),
    );
  }

  String _audienceSummary(BuildContext context) {
    final parts = <String>[];
    if (campaign.filterLanguage != 'all') {
      parts.add(campaign.filterLanguage.toUpperCase());
    }
    if (campaign.filterMinVisits > 0) {
      parts.add(
        '${context.l10n.campaignMinVisitsLabel}: ${campaign.filterMinVisits}+',
      );
    }
    if (campaign.filterMinBonus > 0) {
      parts.add(
        '${context.l10n.campaignMinBonusLabel}: ${campaign.filterMinBonus}+',
      );
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final audienceSummary = _audienceSummary(context);

    return Container(
      padding: const EdgeInsets.all(AppSpace.space4),
      decoration: BoxDecoration(
        color: context.c.bgRaised,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        border: Border.all(color: context.c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      campaign.title,
                      style: AppText.bodySm.copyWith(color: context.c.ink),
                    ),
                    if (campaign.isSent && campaign.sentAt != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.campaignSentAtInfo(campaign.sentAtLabel),
                        style: AppText.caption.copyWith(
                          color: context.c.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.space2),
              _statusBadge(context),
            ],
          ),
          if (audienceSummary.isNotEmpty) ...[
            const SizedBox(height: AppSpace.space2),
            Text(
              audienceSummary,
              style: AppText.caption.copyWith(color: context.c.inkMuted),
            ),
          ],
          if (campaign.isSent && campaign.recipientCount != null) ...[
            const SizedBox(height: AppSpace.space3),
            Container(height: 1, color: context.c.line),
            const SizedBox(height: AppSpace.space3),
            Row(
              children: [
                _Stat(
                  label: context.l10n.statSent,
                  value: '${campaign.recipientCount}',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppText.bodySm.copyWith(color: context.c.ink)),
          Text(
            label,
            style: AppText.caption.copyWith(color: context.c.inkMuted),
          ),
        ],
      ),
    );
  }
}
