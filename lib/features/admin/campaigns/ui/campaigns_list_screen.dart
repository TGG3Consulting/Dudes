import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../../widgets/theme_toggle_button.dart' show ThemeToggleButton;
import '../../domain/admin_provider.dart';

enum _CampaignStatus { scheduled, draft, sent, error }

class CampaignsListScreen extends ConsumerWidget {
  const CampaignsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(adminClientsProvider);
    final totalClients = clientsAsync.valueOrNull?.length ?? 0;

    final adminBadge = Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space2, vertical: 2),
      decoration: BoxDecoration(
        color: context.c.accentWash,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: context.c.accent),
      ),
      child: Text(context.l10n.adminBadgeLabel,
          style: AppText.caption.copyWith(color: context.c.accent)),
    );

    final campaigns = [
      _Campaign(
        title: context.l10n.campaignListTitle1,
        dateLabel: context.l10n.campaignListDate1,
        status: _CampaignStatus.scheduled,
        audienceSummary: context.l10n.campaignListAudience1,
        recipients: 128,
      ),
      _Campaign(
        title: context.l10n.campaignListTitle2,
        dateLabel: '',
        status: _CampaignStatus.draft,
        audienceSummary: context.l10n.campaignListAudience2,
        recipients: 0,
      ),
      _Campaign(
        title: context.l10n.campaignDemoTitle,
        dateLabel: context.l10n.campaignListDate3,
        status: _CampaignStatus.sent,
        audienceSummary: '',
        recipients: 342,
        delivered: 331,
        opened: 96,
        booked: 41,
      ),
      _Campaign(
        title: context.l10n.campaignListTitle4,
        dateLabel: context.l10n.campaignListDate4,
        status: _CampaignStatus.error,
        audienceSummary: context.l10n.campaignListAudience4,
        recipients: 0,
      ),
    ];

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.campaignsTitle,
                style: AppText.headingSm.copyWith(color: context.c.ink)),
            const SizedBox(width: AppSpace.space2),
            adminBadge,
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.space5, vertical: AppSpace.space4),
              children: campaigns.map((c) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.space3),
                    child: GestureDetector(
                      onTap: () => context.push('/admin/campaigns/${c.title}'),
                      child: _CampaignCard(campaign: c),
                    ),
                  )).toList(),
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
                onPressed: () => context.push('/admin/campaigns/new'),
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
  final _Campaign campaign;
  const _CampaignCard({required this.campaign});

  Widget _statusBadge(BuildContext context) {
    Color bg;
    Color border;
    Color text;
    String label;
    switch (campaign.status) {
      case _CampaignStatus.scheduled:
        bg = context.c.accentWash;
        border = context.c.accent;
        text = context.c.accent;
        label = context.l10n.campaignStatusScheduled;
        break;
      case _CampaignStatus.draft:
        bg = context.c.bgRaised;
        border = context.c.line;
        text = context.c.inkMuted;
        label = context.l10n.campaignStatusDraft;
        break;
      case _CampaignStatus.sent:
        bg = context.c.successWash;
        border = context.c.success;
        text = context.c.success;
        label = context.l10n.campaignStatusSent;
        break;
      case _CampaignStatus.error:
        bg = context.c.errorWash;
        border = context.c.error;
        text = context.c.error;
        label = context.l10n.campaignStatusError;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.space2, vertical: 1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        border: Border.all(color: border),
      ),
      child: Text(label, style: AppText.caption.copyWith(color: text)),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    Text(campaign.title,
                        style: AppText.bodySm.copyWith(color: context.c.ink)),
                    if (campaign.dateLabel.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(campaign.dateLabel,
                          style: AppText.caption
                              .copyWith(color: context.c.inkMuted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.space2),
              _statusBadge(context),
            ],
          ),
          if (campaign.audienceSummary.isNotEmpty) ...[
            const SizedBox(height: AppSpace.space2),
            Text(campaign.audienceSummary,
                style: campaign.status == _CampaignStatus.error
                    ? AppText.caption.copyWith(color: context.c.error)
                    : AppText.caption.copyWith(color: context.c.inkMuted)),
          ],
          if (campaign.status == _CampaignStatus.sent) ...[
            const SizedBox(height: AppSpace.space3),
            Container(height: 1, color: context.c.line),
            const SizedBox(height: AppSpace.space3),
            Row(
              children: [
                _Stat(label: context.l10n.statDelivered, value: '${campaign.delivered}'),
                _Stat(label: context.l10n.statOpened, value: '${campaign.opened}'),
                _Stat(label: context.l10n.statBooked, value: '${campaign.booked}'),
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
          Text(value,
              style: AppText.bodySm.copyWith(color: context.c.ink)),
          Text(label,
              style: AppText.caption.copyWith(color: context.c.inkMuted)),
        ],
      ),
    );
  }
}

class _Campaign {
  final String title;
  final String dateLabel;
  final _CampaignStatus status;
  final String audienceSummary;
  final int recipients;
  final int delivered;
  final int opened;
  final int booked;

  const _Campaign({
    required this.title,
    required this.dateLabel,
    required this.status,
    required this.audienceSummary,
    required this.recipients,
    this.delivered = 0,
    this.opened = 0,
    this.booked = 0,
  });
}
