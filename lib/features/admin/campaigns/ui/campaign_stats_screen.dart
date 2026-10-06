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

class CampaignStatsScreen extends ConsumerWidget {
  final String campaignId;
  const CampaignStatsScreen({super.key, required this.campaignId});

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

    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.campaignStatsTitle,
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
              children: [
                // Title card
                Container(
                  padding: const EdgeInsets.all(AppSpace.space4),
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.campaignDemoTitle,
                          style: AppText.bodyMd.copyWith(color: context.c.ink)),
                      const SizedBox(height: 2),
                      Text(context.l10n.campaignSentAt(context.l10n.campaignSentAtDemoArg),
                          style: AppText.caption
                              .copyWith(color: context.c.inkMuted)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                // Stats grid
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                          label: context.l10n.statSent, value: '342'),
                    ),
                    const SizedBox(width: AppSpace.space3),
                    Expanded(
                      child: _StatCard(
                          label: context.l10n.statDelivered, value: '331'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.space3),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                          label: context.l10n.statOpened, value: '96'),
                    ),
                    const SizedBox(width: AppSpace.space3),
                    Expanded(
                      child: _StatCard(
                          label: context.l10n.statBooked,
                          value: '41',
                          sub: '12%'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.space4),

                Text(context.l10n.campaignAudienceAtSendLabel,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),

                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      _KVRow(label: context.l10n.filterLabelNotVisited, value: '45 ${context.l10n.unitDays}'),
                      _KVRow(label: context.l10n.filterLabelVisitsFrom, value: '2'),
                      _KVRow(label: context.l10n.filterLabelLanguage, value: context.l10n.campaignAudienceLangDemo, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.space4),

                Text(context.l10n.campaignTextsLabel,
                    style: AppText.caption
                        .copyWith(color: context.c.inkMuted)),
                const SizedBox(height: AppSpace.space2),

                Container(
                  decoration: BoxDecoration(
                    color: context.c.bgRaised,
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    border: Border.all(color: context.c.line),
                  ),
                  child: Column(
                    children: [
                      _TextRow(lang: context.l10n.langTabHay, text: context.l10n.campaignDemoBodyHay),
                      _TextRow(lang: context.l10n.langTabRus, text: context.l10n.campaignDemoBodyRus),
                      _TextRow(
                          lang: context.l10n.langTabEng,
                          text: context.l10n.campaignDemoBodyEng,
                          isLast: true),
                    ],
                  ),
                ),
              ],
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
                icon: const Icon(Icons.repeat),
                label: Text(context.l10n.repeatCampaignButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  const _StatCard({required this.label, required this.value, this.sub});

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
          Text(label,
              style: AppText.caption.copyWith(color: context.c.inkMuted)),
          const SizedBox(height: AppSpace.space1),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value,
                  style: AppText.amountMd.copyWith(color: context.c.ink)),
              if (sub != null) ...[
                const SizedBox(width: AppSpace.space1),
                Text(sub!,
                    style: AppText.bodySm
                        .copyWith(color: context.c.accent)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _KVRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  const _KVRow(
      {required this.label, required this.value, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space3),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: context.c.line)),
      ),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: AppText.caption
                      .copyWith(color: context.c.inkMuted))),
          Text(value,
              style: AppText.bodySm.copyWith(color: context.c.ink)),
        ],
      ),
    );
  }
}

class _TextRow extends StatelessWidget {
  final String lang;
  final String text;
  final bool isLast;
  const _TextRow(
      {required this.lang, required this.text, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.space4, vertical: AppSpace.space3),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: context.c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Text(lang,
                style: AppText.caption.copyWith(color: context.c.inkMuted)),
          ),
          Expanded(
              child: Text(text,
                  style: AppText.bodySm.copyWith(color: context.c.ink))),
        ],
      ),
    );
  }
}
